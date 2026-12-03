#!/usr/bin/env python3
# ‡ Machine-written code. Author: Claude (Anthropic AI model), author_type AI;
# commissioned by A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy)
"""pack.py: NotizBuch .t.json packets: a package (notes carried with their content)
and an index (files listed by reference). Python 3 standard library only.

Both have the same form as INDEX.t.json, the atom in JSON: {"id", "head", "body", "foot", "T"}.
T.chk = "sha256:" + first 16 hex (upper case) of SHA-256 over the compact JSON of
{"id","head","body","foot"} in this order, keys not sorted, UTF-8, non-ASCII kept.

  python3 tools/pack.py build OUT.t.json --title "..." --by "..." [--from "src|n"] [--paths] FILE...
  python3 tools/pack.py check PACK.t.json [--members]
  python3 tools/pack.py unpack PACK.t.json DIR
  python3 tools/pack.py index DIR    (writes DIR/INDEX.t.json and DIR/SHA256SUMS; INDEX.t.md is written from it by hand)
"""
import argparse, hashlib, json, os, re, sys, time

NOTE = (('.t.md', 't.md'), ('.t.txt', 't.txt'), ('.md', 'md'), ('.txt', 'txt'))
RULE_CHK = ("sha256, first 16 hex of {id,head,body,foot} in this order, keys not sorted, "
            "compact, UTF-8")
RULE_HASH = ("sha256 of the whole file as stored (raw bytes), lower-case hex, as printed by "
             "sha256sum; check: sha256sum -c SHA256SUMS")


def now():
    return time.strftime('%Y%m%d%H%M%S000', time.localtime())


def seal(obj):
    c = json.dumps({k: obj[k] for k in ('id', 'head', 'body', 'foot')},
                   ensure_ascii=False, separators=(',', ':'))
    return 'sha256:' + hashlib.sha256(c.encode('utf-8')).hexdigest()[:16].upper()


# ---------------------------------------------------------------- notes (.t.md tails)
def split_tail(text):
    """Body and tail of a note; the line break before <!-- belongs to the tail."""
    t = text.rstrip()
    i = t.rfind('<!--{')
    if i < 0 or not t.endswith('}-->'):
        return text, None
    body = t[:i]
    return (body[:-1] if body.endswith('\n') else body), json.loads(t[i + 4:-3])


def note_chk(id_, content, tail, legacy=False, sort_links=True):
    """Sum of a note, as tools/tmd.py: the list of links sorted (fmt 2, from 3.12.2026).
    sort_links=False: fmt 1 dialect (links as written); legacy=True: the sort_keys dialect before 25.11.2026."""
    T = tail.get('T', {})
    links = tail.get('d2')
    if sort_links and not legacy and isinstance(links, list):
        links = sorted(links)
    o = {'id': id_, 'title': T.get('title'), 'tags': tail.get('d3'), 'content': content,
         'links': links}
    c = json.dumps(o, ensure_ascii=False, separators=(',', ':'), sort_keys=legacy)
    return 'sha256:' + hashlib.sha256(c.encode('utf-8')).hexdigest()[:16].upper()


def note_id(path):
    b = path.replace(os.sep, '/').rsplit('/', 1)[-1]
    return re.sub(r'\.t\.(md|txt|html|js|json)$', '', b)  # README.md -> id "README.md", as tools/tmd.py


def key_and_kind(path, with_path=False):
    p = path.replace(os.sep, '/')
    head, name = (p.rsplit('/', 1) if '/' in p else ('', p))
    for ext, kind in NOTE:
        if name.lower().endswith(ext):
            stem = name[:-len(ext)]
            break
    else:
        kind = name.rsplit('.', 1)[1] if '.' in name else 'file'
        stem = name  # code and data keep their extension in the key
    stem = stem.replace('.', '_')
    return ((head + '/' + stem) if (with_path and head) else stem), kind


# ---------------------------------------------------------------- package
def build(a):
    files = []
    for fn in a.files:
        key, kind = key_and_kind(fn, a.paths)
        raw = open(fn, 'rb').read()
        text = raw.decode('utf-8')
        f = {'key': key, 'kind': kind, 'bytes': len(raw),
             'sha256': hashlib.sha256(raw).hexdigest(), 'content': text}
        if a.paths:
            f['path'] = fn.replace(os.sep, '/')
        files.append(f)
    groups = {}
    for f in files:
        groups.setdefault(f['key'], []).append(f)
    for k, g in groups.items():  # README.md next to README.t.md
        if len(g) > 1:
            for f in g:
                if not f['kind'].startswith('t.'):
                    f['key'] = k + '_' + f['kind']
    keys = [f['key'] for f in files]
    if len(set(keys)) != len(keys):
        raise SystemExit('duplicate keys in package')
    name = os.path.basename(a.out)
    if not name.endswith('.t.json'):
        raise SystemExit('package name must end with .t.json')
    src = []
    for s in a.src:
        where, _, n = s.rpartition('|')
        src.append({'src': where or s, 'n': int(n) if n.isdigit() else None})
    obj = {
        'id': name[:-len('.t.json')],
        'head': {'kind': 'pack', 'title': a.title, 'machine_mark': '‡', 'tz': 'Europe/Berlin'},
        'body': {'files': files},
        'foot': {'build': 'tools/pack.py', 'by': a.by, 'from': src, 'count': len(files),
                 'keys': keys, 'hash': RULE_HASH, 'chk': RULE_CHK},
        'T': {'ver': a.ver, 'mod': a.mod or now(), 'owner': a.owner, 'public': True, 'fmt': 1},
    }
    obj['T']['chk'] = seal(obj)
    if a.prev:
        obj['T']['prev'] = a.prev
    open(a.out, 'w', encoding='utf-8').write(json.dumps(obj, ensure_ascii=False, indent=1) + '\n')
    print(a.out, obj['T']['chk'], len(files), 'files')


def check(path, members=False):
    obj = json.load(open(path, encoding='utf-8'))
    bad = []
    if list(obj) != ['id', 'head', 'body', 'foot', 'T']:
        bad.append('form is not {id, head, body, foot, T}')
    if obj['head'].get('kind') == 'pack' and obj.get('id') != os.path.basename(path)[:-len('.t.json')]:
        bad.append('id does not match the file name')
    if seal(obj) != obj['T'].get('chk'):
        bad.append('seal does not match: content changed after packing')
    files = obj['body']['files']
    if obj['head'].get('kind') == 'pack':
        if [f['key'] for f in files] != obj['foot'].get('keys'):
            bad.append('foot.keys does not list the files inside')
        if obj['foot'].get('count') != len(files):
            bad.append('count does not match')
    for f in files:
        if 'content' in f and hashlib.sha256(f['content'].encode('utf-8')).hexdigest() != f['sha256']:
            bad.append('sha256 of %s does not match' % f['key'])
    for f in files:
        if 'content' not in f:
            continue
        body, t = split_tail(f['content'])
        nid = note_id(f.get('path') or (f['key'] + '.' + f['kind']))
        if t is None:
            mark, why = '°', 'no tail: foreign text'
        elif not members:
            mark, why = '▪︎', 'owner %s' % t.get('T', {}).get('owner', '?')
        elif note_chk(nid, body, t) == t.get('T', {}).get('chk'):
            mark, why = '▪︎', 'owner %s, own tail OK' % t.get('T', {}).get('owner', '?')
        elif note_chk(nid, body, t, sort_links=False) == t.get('T', {}).get('chk'):
            mark, why = '°', 'fmt 1 sum (links not sorted): accepted as a dialect'
        elif note_chk(nid, body, t, legacy=True) == t.get('T', {}).get('chk'):
            mark, why = '°', 'older sum (keys sorted): accepted as a dialect'
        else:
            mark, why = '•', 'own tail does not match'
        print('  %s %-36s %-6s %s' % (mark, f['key'], f['kind'], why))
    print('package:' if obj['head'].get('kind') == 'pack' else 'index:', 'OK' if not bad else 'FAILED: ' + '; '.join(bad))
    return not bad


def unpack(path, out):
    if not check(path):
        raise SystemExit('not unpacked: check failed')
    obj = json.load(open(path, encoding='utf-8'))
    for f in obj['body']['files']:
        p = os.path.join(out, *f['path'].split('/')) if f.get('path') else os.path.join(out, f['key'] + '.' + f['kind'])
        os.makedirs(os.path.dirname(p) or out, exist_ok=True)
        if os.path.exists(p):
            print('  kept existing, not overwritten:', p)
            continue
        open(p, 'wb').write(f['content'].encode('utf-8'))
    print('unpacked into', out, '(the human decides what goes into the notebook)')


# ---------------------------------------------------------------- index of a folder
def index(root):
    ip = os.path.join(root, 'INDEX.t.json')
    old = json.load(open(ip, encoding='utf-8')) if os.path.exists(ip) else None
    src = {e['path']: e.get('source') for e in (old['body']['files'] if old else [])}
    skip = {'INDEX.t.json', 'INDEX.t.md', 'SHA256SUMS'}
    paths = []
    for d, ds, fs in os.walk(root):
        ds[:] = sorted(x for x in ds if not x.startswith('.') and x != '__pycache__')
        for f in sorted(fs):
            rel = os.path.relpath(os.path.join(d, f), root).replace(os.sep, '/')
            if not f.startswith('.') and rel not in skip:
                paths.append(rel)
    top = sorted(p for p in paths if '/' not in p)
    paths = top + [p for p in paths if '/' in p]
    files = []
    for rel in paths:
        raw = open(os.path.join(root, rel), 'rb').read()
        e = {'path': rel, 'bytes': len(raw), 'sha256': hashlib.sha256(raw).hexdigest(), 'source': src.get(rel)}
        if rel.endswith('.md') or rel.endswith('.t.html'):
            _, t = split_tail(raw.decode('utf-8'))
            if t:
                T = t.get('T', {})
                for k in ('title', 'ver', 'mod', 'chk', 'owner', 'public'):
                    if k in T:
                        e[k] = T[k]
        files.append(e)
    head = dict(old['head']) if old else {'kind': 'index', 'machine_mark': '‡', 'tz': 'Europe/Berlin'}
    obj = {'id': old['id'] if old else 'INDEX', 'head': head, 'body': {'files': files},
           'foot': {'build': 'tools/pack.py index', 'hash': RULE_HASH, 'chk': RULE_CHK},
           'T': {'ver': (old['T']['ver'] + 1) if old else 1, 'mod': now(), 'owner': 'SLM', 'public': True, 'fmt': 1}}
    obj['T']['chk'] = seal(obj)
    if old:
        obj['T']['prev'] = old['T']['chk']
    open(ip, 'w', encoding='utf-8').write(json.dumps(obj, ensure_ascii=False, indent=1) + '\n')
    with open(os.path.join(root, 'SHA256SUMS'), 'w', encoding='utf-8') as s:
        for e in files:
            s.write('%s  %s\n' % (e['sha256'], e['path']))
    return obj


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    sp = ap.add_subparsers(dest='cmd', required=True)
    b = sp.add_parser('build'); b.add_argument('out'); b.add_argument('files', nargs='+')
    b.add_argument('--title', required=True); b.add_argument('--by', required=True)
    b.add_argument('--owner', default='SLM'); b.add_argument('--from', dest='src', action='append', default=[])
    b.add_argument('--ver', type=int, default=1); b.add_argument('--prev', default='')
    b.add_argument('--mod', default=''); b.add_argument('--paths', action='store_true')
    c = sp.add_parser('check'); c.add_argument('path'); c.add_argument('--members', action='store_true')
    u = sp.add_parser('unpack'); u.add_argument('path'); u.add_argument('out')
    i = sp.add_parser('index'); i.add_argument('root')
    a = ap.parse_args()
    if a.cmd == 'build':
        build(a)
    elif a.cmd == 'check':
        sys.exit(0 if check(a.path, a.members) else 1)
    elif a.cmd == 'unpack':
        unpack(a.path, a.out)
    else:
        o = index(a.root)
        print('INDEX.t.json ver', o['T']['ver'], o['T']['chk'], len(o['body']['files']), 'files')
