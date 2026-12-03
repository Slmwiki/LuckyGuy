#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev (SOLOMON), see COPY-ORIGIN. Written with a language model (src: HY, machine-made parts ‡).
"""nb_t2.py: reference reader of the .t family, fmt 2 (SPEC-T-FORMATS-v0, ed. 4). Draft for the tests; stdlib only.
Covers: the tail of .t.md / .t.html / .t.js (/*!<!--...-->*/); dialects (fmt); the src scale HU|HY|AI; the (c) policy of the gate
(three levels: ok / attention / reject); the SIG-PKG v0 hmac and seal check of a record (independent reading of the spec)."""
import json, re, hashlib, hmac

FMT = 2
KEY_RE = re.compile(r'^(?:\d{8,17}[-.])?[^\W_][\w-]*$', re.U)
OLD_SRC = {'human': ('HU', None), 'model': ('AI', None), 'run': (None, 'fact')}   # fmt 1 dialect -> fmt 2


def normalize(t):
    return t.lstrip('﻿').replace('\r\n', '\n').replace('\r', '\n')


def frame_of(name):
    return ('/*!<!--', '-->*/') if name.endswith('.t.js') else ('<!--', '-->')


def split(text, name='x.t.md'):
    """(body, meta) or (text, None). The tail is the last frame at the end whose JSON has a T object."""
    o, c = frame_of(name)
    t = normalize(text); s = t[:-1] if t.endswith('\n') else t
    i = s.rfind(o)
    if i >= 0 and s.endswith(c) and (i == 0 or s[i - 1] == '\n'):
        try:
            meta = json.loads(s[i + len(o):-len(c)])
        except ValueError:
            meta = None
        if isinstance(meta, dict) and isinstance(meta.get('T'), dict):
            body = s[:i]
            return (body[:-1] if body.endswith('\n') else body), meta
    return t, None


def dump(meta, name='x.t.md'):
    j = json.dumps(meta, ensure_ascii=False, separators=(',', ':')).replace('<', '\\u003c').replace('>', '\\u003e')
    return j.replace('/', '\\/') if name.endswith('.t.js') else j


def write(body, meta, name='x.t.md'):
    o, c = frame_of(name)
    return body + '\n' + o + dump(meta, name) + c + '\n'


def key_of(name):
    return re.sub(r'\.t\.(md|txt|html|js|json)$', '', name.split('/')[-1])


def chk(key, title, tags, content, links):
    c = json.dumps({"id": key, "title": title, "tags": tags, "content": content, "links": sorted(links)}, ensure_ascii=False, separators=(',', ':'))
    return 'sha256:' + hashlib.sha256(c.encode('utf-8')).hexdigest()[:16].upper()


def verify(text, name):
    body, meta = split(text, name)
    if meta is None:
        return 'no tail'
    k = key_of(name)
    if not KEY_RE.match(k):
        return 'bad key'
    T = meta['T']
    return 'ok' if chk(k, T.get('title', k), meta.get('d3', []), body, meta.get('d2', [])) == T.get('chk') else 'mismatch'


def read(text, name):
    """what a fmt-2 reader reports: dialect, src, cred, notes. It never rewrites the file."""
    body, meta = split(text, name)
    if meta is None:
        return {'level': 'reject', 'why': 'no tail'}
    T = dict(meta['T']); notes = []
    f = T.get('fmt', 1)
    if f > FMT:
        dialect = 'newer'; notes.append('newer dialect (fmt %s): read what is known, keep the rest, use the newer logic' % f)
    elif f < FMT:
        dialect = 'older'
        if T.get('src') in OLD_SRC:
            s, c = OLD_SRC[T['src']]; notes.append('fmt 1 src %r read as %s' % (T['src'], s or 'cred ' + c))
            T['src'] = s
            if c: T['cred'] = c
    else:
        dialect = 'same'
    if dialect != 'newer' and T.get('src') not in (None, 'HU', 'HY', 'AI'):
        notes.append('unknown src %r' % T.get('src'))
    if T.get('cred') not in (None, 'fact', 'notfact', 'maybe'):
        notes.append('unknown cred %r' % T.get('cred'))
    return {'level': 'ok' if not notes or dialect == 'older' and all(n.startswith('fmt 1') for n in notes) else 'attention',
            'dialect': dialect, 'src': T.get('src'), 'cred': T.get('cred'), 'verify': verify(text, name), 'notes': notes, 'kept': sorted(T)}


# ---- SIG-PKG v0 for one record (hmac and seal), read from the spec: payload SIGPKG1\nalg\nkid\nsigned\nseq\n<canonical>
def canon(body, meta, name):
    m = {k: v for k, v in meta.items() if k != 'sig'}
    return write(body, m, name)


def payload(alg, kid, signed, seq, c):
    return ('SIGPKG1\n%s\n%s\n%s\n%d\n%s' % (alg, kid, signed, seq, c)).encode('utf-8')


def sign(text, name, alg='hmac', key=b'', kid='k1', signed='20261203150000000', seq=1, lvl='test', by='CS'):
    body, meta = split(text, name)
    c = canon(body, meta, name)
    p = payload(alg, kid if alg != 'seal' else '-', signed, seq, c)
    val = hashlib.sha256(p).hexdigest() if alg == 'seal' else hmac.new(key, p, hashlib.sha256).hexdigest()
    m = {}
    for k, v in meta.items():          # the onion: sig goes between d3 and T
        if k == 'T':
            m['sig'] = {'alg': alg, 'lvl': lvl, 'kid': kid if alg != 'seal' else '-', 'signed': signed, 'seq': seq, 'by': by, 'val': val}
        if k != 'sig':
            m[k] = v
    return write(body, m, name)


def sigcheck(text, name, key=b''):
    body, meta = split(text, name)
    s = meta.get('sig') if meta else None
    if not s:
        return 'no signature'
    c = canon(body, meta, name)
    p = payload(s['alg'], s['kid'], s['signed'], s['seq'], c)
    want = hashlib.sha256(p).hexdigest() if s['alg'] == 'seal' else hmac.new(key, p, hashlib.sha256).hexdigest()
    return 'ok' if hmac.compare_digest(want, s['val']) else 'mismatch'


# ---- the (c) policy of the gate (recommendation of ed. 4, section 9, point 6)
def gate_out(text, name, key=b'', official=False):
    """level for a record leaving through the gate: ok / attention / reject, with the reason"""
    body, meta = split(text, name)
    if meta is None:
        return 'reject', 'no tail'
    tags, T = meta.get('d3', []), meta['T']
    if '§' in tags:
        return 'reject', '§: closed, never leaves'
    if verify(text, name) != 'ok':
        return 'reject', 'record sum differs'
    if '©' not in tags:
        return 'ok', ''
    foreign = bool(T.get('orig') or T.get('up')) and T.get('owner') not in ('AL', 'CS')
    sc = sigcheck(text, name, key)
    if sc == 'mismatch':
        return 'reject', '©: signature does not hold (rights changed?)'
    if sc == 'ok':
        return 'ok', '©: rights signed'
    if foreign and official:
        return 'reject', '©: foreign component unsigned in an official build'
    return 'attention', '©: rights not confirmed (no signature)'
