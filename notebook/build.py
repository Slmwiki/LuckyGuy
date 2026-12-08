#!/usr/bin/env python3
"""Build clone4 beta from one source: the empty clone(s) for the repository and the showcase for Codeberg Pages.
Run: python3 -I build.py   ->  dist/NotizBuch-empty.html, pages/index.html, pages/empty-<lang>.html
The core sum must be the same in every output; the build stops otherwise. Grant records and the theme are not in the core sum."""
import json, hashlib, zlib, base64, re, os, sys, time, glob

ROOT = os.path.dirname(os.path.abspath(__file__))
VER = 'vL1.9.5 · vD2.9.3 · Core α4 pure'
CORE_IDS = ['CONSTITUTION', 'FORMAT', 'PROTOCOL', 'MARKERS-AGREEMENT']
SHOW_THEME = 'THEME-NEON'
LANGS = ['en'] + sorted(re.sub(r'^LANG-|\.md$', '', os.path.basename(p)).lower() for p in glob.glob(os.path.join(ROOT, 'lang', 'LANG-*.md')))
TS = os.environ.get('NB_BUILD_TS') or time.strftime('%Y%m%d%H%M%S', time.gmtime()) + '000'

def sum16(s): return hashlib.sha256(s.encode('utf-8')).hexdigest()[:16].upper()
def canon(r): return json.dumps({'id': r['id'], 'title': r['title'], 'tags': r['tags'], 'content': r['parsed']['content'], 'links': sorted(r['parsed']['links'])}, ensure_ascii=False, separators=(',', ':'))
def core_sum(d): return sum16('\n'.join(k + ' ' + sum16(canon(d[k])) for k in sorted(CORE_IDS) if k in d))

OWNERS = json.load(open(os.path.join(ROOT, 'src/records/_owners.json'), encoding='utf-8'))
def load(path, notebook=None):
    head, body = open(path, encoding='utf-8').read().split('\n---\n', 1)
    m = json.loads(head); tags = m['tags']
    r = {'id': m['id'], 'title': m['title'], 'tags': tags, 'created': TS, 'modified': TS, 'history': [],
         'parsed': {'anchor': m['id'], 'content': body.rstrip('\n'), 'links': m.get('links', []), 'data': {'tags': '|'.join(tags)},
                    'tail': {'ver': 1, 'mod': TS, 'chk': '', 'fmt': 1, 'owner': OWNERS.get(m['id'], 'system'),
                             'public': '♡' not in tags and '§' not in tags, 'notebook': notebook or m.get('notebook', 'core')}}}
    return r
def sign(r): r['parsed']['tail']['chk'] = 'sha256:' + sum16(canon(r)); return r
def rec(id_, title, tags, content, links=()):
    return sign({'id': id_, 'title': title, 'tags': tags, 'created': TS, 'modified': TS, 'history': [],
                 'parsed': {'anchor': id_, 'content': content, 'links': list(links), 'data': {'tags': '|'.join(tags)},
                            'tail': {'ver': 1, 'mod': TS, 'chk': '', 'fmt': 1, 'owner': 'system', 'public': True, 'notebook': 'core'}}})

BASE = {r['id']: r for r in (load(p) for p in sorted(glob.glob(os.path.join(ROOT, 'src/records/*.md'))))}
LAYERS = {r['id']: r for r in (load(p) for p in sorted(glob.glob(os.path.join(ROOT, 'lang/*.md'))))}
THEMES = {r['id']: r for r in (load(p) for p in sorted(glob.glob(os.path.join(ROOT, 'themes/*.md'))))}
GRANT = {r['id']: r for r in (load(p, 'grant') for p in sorted(glob.glob(os.path.join(ROOT, 'grant/*.md'))))}

def variant(lang, show, fname):
    d = {k: json.loads(json.dumps(v)) for k, v in {**BASE, **LAYERS}.items()}
    if show: d.update({k: json.loads(json.dumps(v)) for k, v in {**THEMES, **GRANT}.items()})
    lin = d['LINEAGE']; lin['parsed']['content'] += '\n' + ' | '.join([TS, 'build', '-', '-', VER, '{PIN}', fname])
    defaults = ['# Defaults', '', '// Applied once, when the browser has no choice of its own for the key. Format: key | value.']
    if show and SHOW_THEME in d: defaults.append('nb_theme | ' + SHOW_THEME)
    if lang != 'en': defaults.append('nb_lang | ' + lang)
    d['DEFAULTS'] = rec('DEFAULTS', 'Defaults: look and language', ['settings', 'meta', '○'], '\n'.join(defaults), ['CONSTITUTION'])
    pin = core_sum(d)
    lin['parsed']['content'] = lin['parsed']['content'].replace('{PIN}', pin)
    for r in d.values(): sign(r)
    return d, pin

def llms(d, pin):
    L = ['# NotizBuch (' + VER + ') · https://codeberg.org/LuckyGuy/NotizBuch', 'generated: ' + TS[:8] + ' ' + TS[8:12] + ' UTC | reply-language: en | core: ' + pin,
         'Read top to bottom. The human layer (♡) is never included. Internal notes (§) are left out.']
    for title, k in [('project', 'PROJECT'), ('constitution', 'CONSTITUTION'), ('format', 'FORMAT'), ('protocol', 'PROTOCOL'), ('core rules', 'CORE_RULES'),
                     ('markers', 'MARKERS-AGREEMENT'), ('vocabulary', 'VOCABULARY'), ('copyright', 'COPYRIGHT')]:
        if k in d: L += ['', '## ' + title, d[k]['parsed']['content'].strip()]
    g = [r for r in d.values() if r['parsed']['tail']['notebook'] == 'grant' and r['parsed']['tail']['public']]
    if g: L += ['', '## grant (index)'] + [r['id'] + ' | ' + r['title'] for r in sorted(g, key=lambda r: r['id'])]
    return '\n'.join(L).replace('--', '- -')

SHELL = open(os.path.join(ROOT, 'src/shell.html'), encoding='utf-8').read()
CORE_JS = open(os.path.join(ROOT, 'src/nbcore.js'), encoding='utf-8').read()
def html(d, pin):
    s = SHELL
    i, j = s.index('<script id="nb-core">\n') + len('<script id="nb-core">\n'), s.index('</script>', s.index('<script id="nb-core">'))
    s = s[:i] + CORE_JS + s[j:]                                              # the core comes from src/nbcore.js, one copy
    co = zlib.compressobj(9, zlib.DEFLATED, -15)
    z = base64.b64encode(co.compress(json.dumps({'t': d, 'l': [{'ts': TS, 'op': 'create', 'id': 'LINEAGE', 'title': 'build ' + VER, 'owner': 'SY', 'ver': 1}]}, ensure_ascii=False, separators=(',', ':')).encode()) + co.flush()).decode()
    J = lambda v: json.dumps(v, ensure_ascii=False).replace('<', '\\u003c')
    for pat, val in [(r'const DATA_Z = "[^"]*"', 'const DATA_Z = ' + J(z)), (r'const SNAPSHOT_AT = "[^"]*"', 'const SNAPSHOT_AT = ' + J(TS)),
                     (r'const NOTEBOOK_TITLE = "[^"]*"', 'const NOTEBOOK_TITLE = "NotizBuch"'), (r'let NB_ID = "[^"]*"', 'let NB_ID = ""'),
                     (r'let ROOT_PASS = "[^"]*"', 'let ROOT_PASS = ""'), (r'let CORE_PIN_FILE = "[^"]*"', 'let CORE_PIN_FILE = ' + J(pin))]:
        s, n = re.subn(pat, lambda m: val, s, count=1)
        if n != 1: sys.exit('data block: ' + pat)
    a, b = s.index('<!--LLMS_START') + len('<!--LLMS_START'), s.index('LLMS_END-->')
    return s[:a] + '\n' + llms(d, pin) + '\n' + s[b:]

def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True); open(path, 'w', encoding='utf-8').write(text)

pins = {}
for lang in LANGS:
    d, pins['empty-' + lang] = variant(lang, False, 'empty-' + lang + '.html')
    write(os.path.join(ROOT, 'pages', 'empty-' + lang + '.html'), html(d, pins['empty-' + lang]))
    if lang == 'en': write(os.path.join(ROOT, 'dist', 'NotizBuch-empty.html'), html(d, pins['empty-en']))
d, pins['index'] = variant('en', True, 'index.html')
write(os.path.join(ROOT, 'pages', 'index.html'), html(d, pins['index']))
write(os.path.join(ROOT, 'pages', 'llms.txt'), llms(d, pins['index']) + '\n')
if len(set(pins.values())) != 1: sys.exit('core sums differ: ' + json.dumps(pins))
print('core sum', pins['index'], '| outputs:', ', '.join(sorted(pins)), '| grant records:', len(GRANT), '| langs:', ' '.join(LANGS))
