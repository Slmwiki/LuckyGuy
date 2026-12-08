#!/usr/bin/env python3
"""Smoke test of the built files in Chrome: core and pin, every sum, theme and language defaults, the static empty download, Root re-pin.
Run after build.py:  python3 -I tests/test_clone.py  (needs playwright and Chrome)."""
import asyncio, json, os, sys, threading, http.server, functools
from playwright.async_api import async_playwright
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CHROME = os.environ.get('CHROME', '/usr/bin/google-chrome')
fails = []
def ok(name, cond): print(('PASS ' if cond else 'FAIL ') + name); (None if cond else fails.append(name))

def serve():
    h = functools.partial(http.server.SimpleHTTPRequestHandler, directory=os.path.join(ROOT, 'pages'))
    h.log_message = lambda *a: None
    srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), h)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    return srv

PROBE = '''async () => {
  const v = await coreCheck(), d = getStorage();
  const sums = await Promise.all(Object.values(d).map(t => verifyChk(t)));
  return { sum: v.sum, pinned: v.pinned, ok: v.ok, allSigned: sums.every(x => x === 'matches'),
    freedoms: /Freedom from hallucination/.test(d.CONSTITUTION.parsed.content), noBans: !/Two bans/.test(d.CONSTITUTION.parsed.content),
    ids: Object.keys(d).filter(k => !PANEL_DEFAULTS[k]).sort(), lang: getLang(), theme: getTheme(),
    acc: getComputedStyle(document.documentElement).getPropertyValue('--acc').trim(), ver: NB_SUBTITLE };
}'''

async def main():
    srv = serve(); base = 'http://127.0.0.1:%d/' % srv.server_address[1]
    async with async_playwright() as p:
        b = await p.chromium.launch(executable_path=CHROME, args=['--no-sandbox'])
        async def page(url):
            pg = await b.new_page(viewport={'width': 412, 'height': 900}, accept_downloads=True); errs = []
            pg.on('pageerror', lambda e: errs.append(str(e))); pg.on('dialog', lambda dl: asyncio.ensure_future(dl.accept()))
            await pg.goto(url); await pg.wait_for_timeout(900); return pg, errs
        res = {}
        for name, url in [('empty file', 'file://' + os.path.join(ROOT, 'dist/NotizBuch-empty.html')), ('empty-de', base + 'empty-de.html'), ('index', base + 'index.html')]:
            pg, errs = await page(url); r = await pg.evaluate(PROBE); res[name] = r
            ok(name + ': no errors', not errs); ok(name + ': core verifies and is pinned', r['ok'] and r['pinned']); ok(name + ': every record signed', r['allSigned'])
            ok(name + ': Constitution of freedoms', r['freedoms'] and r['noBans'])
            if name == 'index':
                ok('index: theme on', r['theme'] == 'THEME-NEON')
                async with pg.expect_download() as dl: await pg.evaluate('exportEmpty()')
                ok('index: download gives the checked empty file', (await dl.value).suggested_filename == 'empty-en.html')
            if name == 'empty-de': ok('empty-de: German by default', r['lang'] == 'de')
            if name == 'empty file':
                ok('empty: no theme, no grant', r['theme'] == '' and 'THEME-NEON' not in r['ids'])
                re_pin = await pg.evaluate('''async () => {
                  const d = getStorage(); d.CONSTITUTION.parsed.content += '\\n(owner edit)'; d.CONSTITUTION.parsed.tail.chk = await makeChk(d.CONSTITUTION); saveStorage(d);
                  const before = await coreCheck(); rootMode = true; buildRootBox();
                  const btn = [...document.querySelectorAll('#rootBody button')].find(x => /Pin the current core sum/.test(x.textContent)); btn.click();
                  await new Promise(r => setTimeout(r, 300)); const after = await coreCheck();
                  const html = await buildHtml(getTimestamp()); return { before: before.pinned, after: after.pinned, saved: html.includes('let CORE_PIN_FILE = "' + after.sum + '"') };
                }''')
                ok('Root: an owner edit un-pins, the pin button re-pins, the pin is saved in the file', re_pin == {'before': False, 'after': True, 'saved': True})
            await pg.close()
        ok('one core sum in every output', len({r['sum'] for r in res.values()}) == 1)
        print(json.dumps({k: {'sum': v['sum'], 'ver': v['ver'], 'records': len(v['ids'])} for k, v in res.items()}, ensure_ascii=False))
        await b.close()
    srv.shutdown()
    sys.exit(1 if fails else 0)
asyncio.run(main())
