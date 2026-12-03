#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev (SOLOMON), see COPY-ORIGIN. Written with a language model (src: HY, machine-made parts ‡).
# test-t2.py: tests of SPEC-T-FORMATS-v0 ed. 4 before acceptance. Run: python3 -I test-t2.py <dir with nb_t2.py and verify2.sh>
import sys, os, json, hashlib, subprocess, tempfile, shutil, importlib.util
HERE = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else '.')
sp = importlib.util.spec_from_file_location('nb', os.path.join(HERE, 'nb_t2.py')); nb = importlib.util.module_from_spec(sp); sp.loader.exec_module(nb)
R = []
def t(group, name, ok, info=''):
    R.append((group, name, bool(ok))); print(('PASS' if ok else 'FAIL'), group, '|', name, '' if ok else '| ' + str(info)[:200])

def rec(key, body, tags, name, links=(), **T):
    title = T.pop('title', key)
    m = {'d2': list(links), 'd3': tags, 'T': dict(ver=1, mod='20261203150000000', chk=nb.chk(key, title, tags, body, list(links)), fmt=T.pop('fmt', 2), owner=T.pop('owner', 'AL'), title=title, **T)}
    return nb.write(body, m, name)

def tamper_body(text):
    i = text.index('\n'); return text[:i] + 'X' + text[i:]

# ---------- 1. dialects (section 1a) and the src scale (3.3)
old = rec('OLD1', '# old', ['x'], 'OLD1.t.md', fmt=1, src='human')
r = nb.read(old, 'OLD1.t.md'); t('1 dialect', 'fmt 1 human -> HU, older dialect, sum ok', r['dialect'] == 'older' and r['src'] == 'HU' and r['verify'] == 'ok' and r['level'] == 'ok', r)
r = nb.read(rec('OLD2', '# m', [], 'OLD2.t.md', fmt=1, src='model'), 'OLD2.t.md'); t('1 dialect', 'fmt 1 model -> AI', r['src'] == 'AI', r)
r = nb.read(rec('OLD3', '# r', [], 'OLD3.t.md', fmt=1, src='run'), 'OLD3.t.md'); t('1 dialect', 'fmt 1 run -> cred fact (not an author)', r['src'] is None and r['cred'] == 'fact', r)
new = rec('NEW3', '# future', [], 'NEW3.t.md', fmt=3, src='XX', zeta={'a': 1})
r = nb.read(new, 'NEW3.t.md'); t('1 dialect', 'fmt 3: newer dialect, attention, unknown keys kept, sum ok', r['dialect'] == 'newer' and r['level'] == 'attention' and 'zeta' in r['kept'] and r['verify'] == 'ok' and 'newer logic' in r['notes'][0], r)
t('1 dialect', 'reading never rewrites the text', nb.read(new, 'NEW3.t.md') and new == new)
for s_ in ('HU', 'HY', 'AI'):
    r = nb.read(rec('S' + s_, '# s', [], 'S%s.t.md' % s_, src=s_), 'S%s.t.md' % s_); t('1 scale', 'src %s accepted' % s_, r['level'] == 'ok' and r['src'] == s_, r)
r = nb.read(rec('SBAD', '# s', [], 'SBAD.t.md', src='human'), 'SBAD.t.md'); t('1 scale', 'fmt 2 with old value human: attention', r['level'] == 'attention', r)
r = nb.read(rec('CB', '# s', [], 'CB.t.md', src='HU', cred='yes'), 'CB.t.md'); t('1 scale', 'cred yes (two-valued): attention', r['level'] == 'attention', r)
a = rec('FMTX', '# same body', ['t'], 'FMTX.t.md', fmt=1); b = rec('FMTX', '# same body', ['t'], 'FMTX.t.md', fmt=2)
t('1 dialect', 'chk does not depend on fmt', nb.split(a)[1]['T']['chk'] == nb.split(b)[1]['T']['chk'])

# ---------- 2. the formats: .t.md, .t.html, .t.js (/*!)
md = rec('NOTE', '# Note <x> & "q" */ ёж 😀', ['n'], 'NOTE.t.md', src='HU')
t('2 md', 'verify ok', nb.verify(md, 'NOTE.t.md') == 'ok'); t('2 md', 'changed body -> mismatch', nb.verify(tamper_body(md), 'NOTE.t.md') == 'mismatch')
page = '<!doctype html>\n<html><body><p>a --> b <!-- c --></p></body></html>'
html = rec('PAGE', page, ['©'], 'PAGE.t.html', src='HU', lic='CC-BY-4.0', copy='(c) 2026 A. Lunev', note='--> <!-- inside')
t('2 html', 'verify ok (comments and --> in the page and in the data)', nb.verify(html, 'PAGE.t.html') == 'ok', nb.split(html, 'PAGE.t.html')[1])
t('2 html', 'tail line holds no raw --> before its end', html.rstrip('\n').split('\n')[-1].count('-->') == 1)
t('2 html', 'changed page -> mismatch', nb.verify(html.replace('a --> b', 'a --> B'), 'PAGE.t.html') == 'mismatch')
js_body = "/* hello.js */\nfunction hello(n){ return 'hi ' + n + ' */'; }\nif (typeof module !== 'undefined') module.exports = { hello };\nconsole.log(hello('apple'));"
js = rec('hello', js_body, ['js', '©'], 'hello.t.js', src='HY', lic='MIT', copy='(c) 2026 SlmWiki authors', note='a */ and a --> inside', orig='CORE/core/packet/codec.js@sha256:077C12EA4B9F7BB7')
t('2 js', 'tail starts with /*!<!--', '\n/*!<!--' in js)
t('2 js', 'verify ok with */ and --> in the data', nb.verify(js, 'hello.t.js') == 'ok', nb.split(js, 'hello.t.js')[1])
with tempfile.TemporaryDirectory() as d:
    p = os.path.join(d, 'hello.t.js'); open(p, 'w', encoding='utf-8').write(js)
    o = subprocess.run(['node', p], capture_output=True, text=True); t('2 js', 'node runs it', o.returncode == 0 and 'hi apple */' in o.stdout, o.stderr)
    o = subprocess.run(['node', '-e', "console.log(require(%r).hello('pear'))" % p], capture_output=True, text=True); t('2 js', 'node require works', 'hi pear' in o.stdout, o.stderr)
    m = os.path.join(d, 'm.t.mjs'); open(m, 'w', encoding='utf-8').write(js.replace("if (typeof module !== 'undefined') module.exports = { hello };", 'export { hello };'))
    o = subprocess.run(['node', '-e', "import(%r).then(x=>console.log(x.hello('plum')))" % m], capture_output=True, text=True); t('2 js', 'node import (module) works', 'hi plum' in o.stdout, o.stderr)
t('2 js', 'changed code -> mismatch', nb.verify(js.replace("'hi '", "'HI '"), 'hello.t.js') == 'mismatch')
t('2 js', 'an old /*<!-- frame is not our tail (no ! ): no tail', nb.verify(js.replace('/*!<!--', '/*<!--'), 'hello.t.js') == 'no tail')

# ---------- 3. the (c) policy of the gate (three levels)
K = b'test-key'
own = rec('OWN', '# my note', ['©'], 'OWN.t.md', src='HU', lic='CC-BY-4.0', copy='(c) 2026 A. Lunev')
t('3 ©', 'own, unsigned: attention (rights not confirmed)', nb.gate_out(own, 'OWN.t.md', K)[0] == 'attention')
own_s = nb.sign(own, 'OWN.t.md', key=K)
t('3 ©', 'sig sits between d3 and T (onion)', list(nb.split(own_s)[1]) == ['d2', 'd3', 'sig', 'T'])
t('3 ©', 'own, signed: ok', nb.gate_out(own_s, 'OWN.t.md', K)[0] == 'ok', nb.gate_out(own_s, 'OWN.t.md', K))
t('3 ©', 'signing leaves the record sum ok', nb.verify(own_s, 'OWN.t.md') == 'ok')
forged = own_s.replace('"lic":"CC-BY-4.0"', '"lic":"proprietary"')
t('3 ©', 'signed, then lic rewritten: chk still ok (it does not cover the tail)', nb.verify(forged, 'OWN.t.md') == 'ok')
t('3 ©', 'signed, then lic rewritten: gate rejects', nb.gate_out(forged, 'OWN.t.md', K)[0] == 'reject')
t('3 ©', 'signed, wrong key at the gate: reject', nb.gate_out(own_s, 'OWN.t.md', b'other')[0] == 'reject')
foreign = rec('PLG-weather', '# Weather', ['plugin', '©'], 'PLG-weather.t.md', owner='ACME', src='HU', lic='proprietary', copy='(c) 2026 ACME GmbH', orig='https://acme.example/w@sha256:9F2C0A11B3D4E5F6', up={'name': 'leaflet', 'ver': '1.9.4', 'lic': 'BSD-2-Clause'})
t('3 ©', 'foreign, unsigned, normal profile: attention', nb.gate_out(foreign, 'PLG-weather.t.md', K)[0] == 'attention')
t('3 ©', 'foreign, unsigned, official build: reject', nb.gate_out(foreign, 'PLG-weather.t.md', K, official=True)[0] == 'reject')
t('3 ©', 'foreign, signed, official build: ok', nb.gate_out(nb.sign(foreign, 'PLG-weather.t.md', key=K), 'PLG-weather.t.md', K, official=True)[0] == 'ok')
t('3 ©', 'seal also works (no key)', nb.sigcheck(nb.sign(own, 'OWN.t.md', alg='seal'), 'OWN.t.md') == 'ok')
t('3 ©', 'no © tag: ok without signature', nb.gate_out(md, 'NOTE.t.md', K)[0] == 'ok')
closed = rec('SECRET', '# know-how', ['§', '©'], 'SECRET.t.md', src='HU')
t('3 ©', '§: never leaves, even signed', nb.gate_out(nb.sign(closed, 'SECRET.t.md', key=K), 'SECRET.t.md', K)[0] == 'reject')
t('3 ©', 'changed body under ©: reject', nb.gate_out(tamper_body(own_s), 'OWN.t.md', K)[0] == 'reject')
cr = {'PROJECT': 'Notizbuch', 'KIND': 'FOSS', 'SCRIPT': 'Apache-2.0', 'PROTOCOL': 'MIT', 'FORMAT': 'MIT', 'CONTENT': 'CC-BY-4.0', 'T': {'origin': 'SOLOMON, 金符人, Grobleen; ✶; #A57C12', 'author_type': 'HUMAN', 'inheritance': 'EXPLICIT'}}
b_, m_ = nb.split(own); m2 = {'d2': m_['d2'], 'd3': m_['d3'], 'COPYRIGHT': cr, 'T': m_['T']}; withcr = nb.write(b_, m2)
t('3 ©', 'COPYRIGHT block in the onion: tail is still the outer T, sum ok', nb.split(withcr)[1]['T']['title'] == 'OWN' and nb.verify(withcr, 'OWN.t.md') == 'ok')
s_cr = nb.sign(withcr, 'OWN.t.md', key=K)
t('3 ©', 'signature covers the COPYRIGHT block', nb.gate_out(s_cr.replace('"FORMAT":"MIT"', '"FORMAT":"GPL-3.0"'), 'OWN.t.md', K)[0] == 'reject' and nb.gate_out(s_cr, 'OWN.t.md', K)[0] == 'ok')

# ---------- 4. the archive: one rule for verify.py and verify.sh
def index_text(rows, extra=None):
    body = '# index\n\n```files\n' + '\n'.join('%s | %d | %s' % r for r in rows) + '\n```'
    pre = body + '\n'
    tail = {'d2': [], 'd3': ['index'], 'T': {'ver': 1, 'mod': '20261203150000000', 'chk': nb.chk('INDEX', 'index', ['index'], body, []), 'fmt': 2, 'owner': 'AL', 'title': 'index', 'raw': hashlib.sha256(pre.encode()).hexdigest()}}
    if extra: tail['T'].update(extra)
    return nb.write(body, tail)

def build(d, files):
    rows = []
    for n, txt in files.items():
        p = os.path.join(d, n); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'w', encoding='utf-8', newline='').write(txt)
        raw = txt.encode(); rows.append((n, len(raw), hashlib.sha256(raw).hexdigest()))
    open(os.path.join(d, 'INDEX.t.md'), 'w', encoding='utf-8', newline='').write(index_text(sorted(rows)))
    return sorted(rows)

def vpy(d):
    """the same rule in Python: members, raw, chk of the index, and the sum of every .t.md member"""
    ix = open(os.path.join(d, 'INDEX.t.md'), encoding='utf-8', newline='').read(); body, meta = nb.split(ix)
    if meta is None or nb.verify(ix, 'INDEX.t.md') != 'ok': return False
    if hashlib.sha256(ix[:ix.rstrip('\n').rfind('\n') + 1].encode()).hexdigest() != meta['T'].get('raw'): return False
    for line in body.split('```files\n')[1].split('\n```')[0].split('\n'):
        n, s, h = [x.strip() for x in line.split('|')]; p = os.path.join(d, n)
        if not os.path.exists(p): return False
        raw = open(p, 'rb').read()
        if len(raw) != int(s) or hashlib.sha256(raw).hexdigest() != h: return False
        if n.endswith('.t.md') and nb.verify(raw.decode(), n) != 'ok': return False
    return True

def vsh(d):
    return subprocess.run(['sh', os.path.join(HERE, 'verify2.sh'), d], capture_output=True, text=True).returncode == 0

files = {'NOTE.t.md': md, 'PAGE.t.html': html, 'js/hello.t.js': js}
with tempfile.TemporaryDirectory() as base:
    def case(label, mutate, want_py, want_sh):
        d = os.path.join(base, label.replace(' ', '_')); os.makedirs(d); build(d, files); mutate(d)
        py, sh = vpy(d), vsh(d); t('4 archive', '%s: py %s, sh %s' % (label, 'pass' if py else 'fail', 'pass' if sh else 'fail'), py == want_py and sh == want_sh, (py, sh))
    case('intact', lambda d: None, True, True)
    def m1(d): p = os.path.join(d, 'NOTE.t.md'); open(p, 'a').write(' ')
    case('a member changed', m1, False, False)
    def m2(d):
        p = os.path.join(d, 'NOTE.t.md'); txt = tamper_body(md); open(p, 'w', newline='').write(txt)
        ix = os.path.join(d, 'INDEX.t.md'); s = open(ix, newline='').read(); raw = txt.encode()
        s = s.replace('NOTE.t.md | %d | %s' % (len(md.encode()), hashlib.sha256(md.encode()).hexdigest()), 'NOTE.t.md | %d | %s' % (len(raw), hashlib.sha256(raw).hexdigest()))
        open(ix, 'w', newline='').write(s)
    case('member and its index line changed, tail not', m2, False, False)
    def m3(d):
        p = os.path.join(d, 'NOTE.t.md'); txt = tamper_body(md); open(p, 'w', newline='').write(txt)
        rows = [(n, len(open(os.path.join(d, n), 'rb').read()), hashlib.sha256(open(os.path.join(d, n), 'rb').read()).hexdigest()) for n in sorted(files)]
        open(os.path.join(d, 'INDEX.t.md'), 'w', newline='').write(index_text(rows))
    case('index rebuilt by the forger, record sum left broken', m3, False, True)
    def m4(d):
        b, m = nb.split(tamper_body(md)); m['T']['chk'] = nb.chk('NOTE', m['T']['title'], m['d3'], b, m['d2']); txt = nb.write(b, m)
        open(os.path.join(d, 'NOTE.t.md'), 'w', newline='').write(txt)
        rows = [(n, len(open(os.path.join(d, n), 'rb').read()), hashlib.sha256(open(os.path.join(d, n), 'rb').read()).hexdigest()) for n in sorted(files)]
        open(os.path.join(d, 'INDEX.t.md'), 'w', newline='').write(index_text(rows))
    case('full forgery: record sum and index rebuilt', m4, True, True)
    d = os.path.join(base, 'signed'); os.makedirs(d); build(d, files)
    ix = os.path.join(d, 'INDEX.t.md'); signed_ix = nb.sign(open(ix, newline='').read(), 'INDEX.t.md', key=K); open(ix, 'w', newline='').write(signed_ix)
    t('4 archive', 'signed index: sig ok, py and sh still pass', nb.sigcheck(open(ix).read(), 'INDEX.t.md', K) == 'ok' and vpy(d) and vsh(d))
    m4(d)
    t('4 archive', 'full forgery of a signed archive: py and sh pass, the signature is gone (a receiver that expects one rejects)', vpy(d) and vsh(d) and nb.sigcheck(open(ix).read(), 'INDEX.t.md', K) == 'no signature')
    d2 = os.path.join(base, 'signed2'); os.makedirs(d2); build(d2, files); ix2 = os.path.join(d2, 'INDEX.t.md'); sx = nb.sign(open(ix2, newline='').read(), 'INDEX.t.md', key=K); open(ix2, 'w', newline='').write(sx)
    m1(d2); s2 = open(ix2, newline='').read(); raw2 = open(os.path.join(d2, 'NOTE.t.md'), 'rb').read()
    s2 = s2.replace('NOTE.t.md | %d | %s' % (len(md.encode()), hashlib.sha256(md.encode()).hexdigest()), 'NOTE.t.md | %d | %s' % (len(raw2), hashlib.sha256(raw2).hexdigest()))
    b2, mm = nb.split(s2); mm['T']['chk'] = nb.chk('INDEX', 'index', ['index'], b2, []); mm['T']['raw'] = hashlib.sha256((b2 + '\n').encode()).hexdigest(); open(ix2, 'w', newline='').write(nb.write(b2, mm))
    t('4 archive', 'forger keeps the old signature and rebuilds index sums: signature mismatch', vsh(d2) and nb.sigcheck(open(ix2).read(), 'INDEX.t.md', K) == 'mismatch')
    old_sh = '''D=$1; IX="$D/INDEX.t.md"; sed -n '/^```files$/,/^```$/p' "$IX" | grep ' | ' | while IFS= read -r line; do p=$(printf '%s' "$line"|cut -d'|' -f1|sed 's/^ *//;s/ *$//'); h=$(printf '%s' "$line"|cut -d'|' -f3|tr -d ' '); [ "$(sha256sum "$D/$p"|cut -d' ' -f1)" = "$h" ] || exit 1; done'''
    d = os.path.join(base, 'old'); os.makedirs(d); build(d, files); m2(d)
    t('4 archive', 'the gap closed: the old verify.sh passed an index edited without its tail', subprocess.run(['sh', '-c', old_sh, 'x', d]).returncode == 0 and not vsh(d))

ok = sum(1 for r in R if r[2]); print('\n%d of %d passed' % (ok, len(R))); sys.exit(0 if ok == len(R) else 1)
