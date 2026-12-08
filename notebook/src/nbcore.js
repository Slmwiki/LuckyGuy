"use strict";
/* NB core, clone4 beta. Pure: no DOM, no storage, no network, no clock or randomness of its own.
   One entry point: createCore(deps). deps.now() and deps.makeId() are injected; the hash is SHA-256 in plain JS,
   the same canon and sum as tools/nb_tools.py, so a record signed here verifies there and back.
   Not in the core: theme, language, storage, network, licences. Encryption will be part of the core (not yet built). */
function createCore(deps) {
  deps = deps || {};
  const CORE_IDS = Object.freeze((deps.coreIds || ['CONSTITUTION', 'FORMAT', 'PROTOCOL', 'MARKER_AGREEMENT']).slice());   // the core sum covers these (ids come from the caller's config)
  const BASE_NB = 'base';                                   // base records: frozen, change only with the Constitution
  const MARK = Object.freeze({ attention: '°', ok: '•', repaired: '▪︎', machine: '‡', human: '♡', closed: '§', commerce: '€' });
  const NOT_RECOMMENDED = Object.freeze(['♣', '♥', '♠']);   // not recommended: attention, never a reject
  const DIALECT = Object.freeze({ '¥': '€' });              // old signs read as new ones, nothing is rewritten
  const KEY_RE = /^(?:\d{8,17}[-.])?[^\W_][\w-]*$/u;

  /* ---- SHA-256, plain JS: works on file://, http and https alike ---- */
  const K = [0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,
    0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
    0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,
    0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
    0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,
    0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2];
  function utf8(s) {
    const out = []; s = String(s);
    for (let i = 0; i < s.length; i++) {
      let c = s.charCodeAt(i);
      if (c >= 0xd800 && c < 0xdc00 && i + 1 < s.length) { const d = s.charCodeAt(i + 1); if (d >= 0xdc00 && d < 0xe000) { c = 0x10000 + ((c - 0xd800) << 10) + (d - 0xdc00); i++; } }
      if (c < 0x80) out.push(c);
      else if (c < 0x800) out.push(0xc0 | c >> 6, 0x80 | c & 63);
      else if (c < 0x10000) out.push(0xe0 | c >> 12, 0x80 | c >> 6 & 63, 0x80 | c & 63);
      else out.push(0xf0 | c >> 18, 0x80 | c >> 12 & 63, 0x80 | c >> 6 & 63, 0x80 | c & 63);
    }
    return out;
  }
  function sha256(s) {
    const b = utf8(s), len = b.length, total = ((len + 9 + 63) >> 6) << 6, m = new Uint8Array(total);
    m.set(b); m[len] = 0x80;
    const dv = new DataView(m.buffer); dv.setUint32(total - 8, Math.floor(len / 0x20000000)); dv.setUint32(total - 4, (len * 8) >>> 0);
    const w = new Uint32Array(64), r = (x, n) => (x >>> n) | (x << (32 - n)), H = [0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19];
    for (let o = 0; o < total; o += 64) {
      for (let i = 0; i < 16; i++) w[i] = dv.getUint32(o + i * 4);
      for (let i = 16; i < 64; i++) { const s0 = r(w[i-15],7) ^ r(w[i-15],18) ^ (w[i-15] >>> 3), s1 = r(w[i-2],17) ^ r(w[i-2],19) ^ (w[i-2] >>> 10); w[i] = (w[i-16] + s0 + w[i-7] + s1) >>> 0; }
      let [a, b2, c, d, e, f, g, h] = H;
      for (let i = 0; i < 64; i++) {
        const t1 = (h + (r(e,6) ^ r(e,11) ^ r(e,25)) + ((e & f) ^ (~e & g)) + K[i] + w[i]) >>> 0, t2 = ((r(a,2) ^ r(a,13) ^ r(a,22)) + ((a & b2) ^ (a & c) ^ (b2 & c))) >>> 0;
        h = g; g = f; f = e; e = (d + t1) >>> 0; d = c; c = b2; b2 = a; a = (t1 + t2) >>> 0;
      }
      H[0]=(H[0]+a)>>>0; H[1]=(H[1]+b2)>>>0; H[2]=(H[2]+c)>>>0; H[3]=(H[3]+d)>>>0; H[4]=(H[4]+e)>>>0; H[5]=(H[5]+f)>>>0; H[6]=(H[6]+g)>>>0; H[7]=(H[7]+h)>>>0;
    }
    return H.map(x => x.toString(16).padStart(8, '0')).join('');
  }
  const sum16 = s => sha256(s).slice(0, 16).toUpperCase();

  /* ---- record ---- */
  const clone = x => JSON.parse(JSON.stringify(x));
  const canon = t => JSON.stringify({ id: t.id, title: t.title, tags: t.tags || [], content: t.parsed.content, links: [...(t.parsed.links || [])].sort() });
  const makeChk = t => 'sha256:' + sum16(canon(t));
  function verifyChk(t) {
    const c = String((t.parsed.tail || {}).chk || '');
    if (!c) return 'not signed';
    const h = c.replace(/^(sha256|chk):/, '');            // chk: is a dialect of sha256: (same canon, same hash)
    return h === sum16(canon(t)) ? 'matches' : 'DOES NOT MATCH';
  }
  const isBase = t => !!t && (t.parsed?.tail?.notebook === BASE_NB || CORE_IDS.includes(t.id));
  const signs = tags => (tags || []).map(x => DIALECT[x] || x);

  function validateRecord(t) {
    const why = [], att = [];
    if (!t || typeof t !== 'object') return { ok: false, mark: null, why: ['not an object'], attention: [] };
    if (typeof t.id !== 'string' || !KEY_RE.test(t.id)) why.push('not a valid key');
    if (typeof t.title !== 'string' || !t.title) why.push('no title');
    if (!Array.isArray(t.tags)) why.push('no tags');
    const p = t.parsed;
    if (!p || typeof p.content !== 'string' || !Array.isArray(p.links)) why.push('no body or links');
    else if (!p.tail || !Number.isInteger(p.tail.ver) || p.tail.ver < 1) why.push('no tail');   // a record without a tail is not valid
    else {
      if (!/^\d{8,17}$/.test(String(p.tail.mod || ''))) att.push('no valid time');
      if (!p.tail.owner) att.push('no author');
      if (p.tail.chk && verifyChk(t) !== 'matches') att.push('sum does not match');
    }
    const nr = (t.tags || []).filter(x => NOT_RECOMMENDED.includes(x));
    if (nr.length) att.push('not recommended sign: ' + nr.join(''));
    const ok = !why.length;
    return { ok, mark: ok ? (att.length ? MARK.attention : MARK.ok) : null, why, attention: att };
  }

  /* ---- packet: [key(body)(links)(tags+<!--{tail}-->)] ---- */
  const escapeStr = s => String(s ?? '').replace(/\\/g, '\\\\').replace(/\(/g, '\\(').replace(/\)/g, '\\)').replace(/\+/g, '\\+').replace(/\n/g, '\\n');
  const escapeT = s => escapeStr(s).replace(/\|/g, '\\|');
  function unescapeStr(s) { let r = ''; for (let i = 0; i < s.length; i++) { if (s[i] === '\\' && i + 1 < s.length) { r += s[i+1] === 'n' ? '\n' : s[i+1]; i++; } else r += s[i]; } return r; }
  function splitUnescaped(s, sep) { const o = []; let c = ''; for (let i = 0; i < s.length; i++) { if (s[i] === '\\' && i + 1 < s.length) { c += s[i] + s[i+1]; i++; } else if (s[i] === sep) { o.push(c); c = ''; } else c += s[i]; } o.push(c); return o; }
  function buildPacket(t) {          // the tail carries what the record holds; the core invents nothing (no licence, no origin)
    const T = Object.assign({}, t.parsed.tail, { title: t.title });
    const j = JSON.stringify(T).replace(/</g, '\\u003c').replace(/>/g, '\\u003e');
    return '[' + t.id + '(' + escapeStr(t.parsed.content) + ')(' + (t.parsed.links || []).join(',') + ')(' + (t.tags || []).map(escapeT).join('|') + '+<!--' + j + '-->)]';
  }
  function parsePacket(text) {
    const s = String(text ?? '').trim();
    if (s[0] !== '[') return { error: 'not a packet' };
    let inner = s.slice(1, s.endsWith(']') ? -1 : undefined), T = null, remark = '';
    const ts = inner.lastIndexOf('<!--');
    if (ts < 0) return parsePipes(inner);                           // the older form: read, never written
    const te = inner.indexOf('-->', ts);
    if (te < 0) return { error: 'the tail is not closed' };
    try { T = JSON.parse(inner.slice(ts + 4, te)); } catch (e) { return { error: 'the tail is not JSON' }; }
    if (!T || typeof T !== 'object' || Array.isArray(T)) return { error: 'the tail is not an object' };
    const after = inner.slice(te + 3).trim().replace(/^\)/, '').replace(/\)$/, '').trim();
    if (after) remark = after;                                      // a remark after the tail: moved out of the brackets (▪︎)
    inner = inner.slice(0, ts);
    if (!inner.endsWith('+')) return { error: 'no + before the tail' };
    inner = inner.slice(0, -1) + ')';
    const p0 = inner.indexOf('(');
    if (p0 <= 0) return { error: 'no key' };
    const g = []; let i = p0;
    while (i < inner.length) {
      if (inner[i] !== '(') return { error: 'text between fields' };
      let depth = 0, j = i, v = '';
      for (; j < inner.length; j++) {
        const c = inner[j];
        if (c === '\\' && j + 1 < inner.length) { v += c + inner[j+1]; j++; continue; }
        if (c === '(') { if (++depth > 1) v += c; continue; }
        if (c === ')') { if (--depth === 0) break; v += c; continue; }
        v += c;
      }
      if (depth) return { error: 'a field is not closed' };
      g.push(v); i = j + 1;
    }
    if (g.length !== 3) return { error: 'expected four fields' };
    return { a: inner.slice(0, p0), d1: unescapeStr(g[0]), d2: g[1].split(',').map(x => x.trim()).filter(Boolean),
      tags: splitUnescaped(g[2], '|').map(unescapeStr).filter(Boolean), T, remark, dialect: 'json' };
  }
  function fields(inner) {
    const p0 = inner.indexOf('(');
    if (p0 <= 0) return { error: 'no key' };
    const g = []; let i = p0;
    while (i < inner.length) {
      if (inner[i] !== '(') return { error: 'text between fields' };
      let depth = 0, j = i, v = '';
      for (; j < inner.length; j++) {
        const c = inner[j];
        if (c === '\\' && j + 1 < inner.length) { v += c + inner[j+1]; j++; continue; }
        if (c === '(') { if (++depth > 1) v += c; continue; }
        if (c === ')') { if (--depth === 0) break; v += c; continue; }
        v += c;
      }
      if (depth) return { error: 'a field is not closed' };
      g.push(v); i = j + 1;
    }
    if (g.length !== 3) return { error: 'expected four fields' };
    return { a: inner.slice(0, p0), g };
  }
  function parsePipes(inner) {
    const f = fields(inner); if (f.error) return f;
    const parts = splitUnescaped(f.g[2], '+'), T = {};
    splitUnescaped(parts.slice(1).join('+'), '|').forEach(kv => {
      const m = /^([a-z]+)=([\s\S]*)$/.exec(unescapeStr(kv)); if (!m) return;
      T[m[1]] = m[1] === 'ver' ? parseInt(m[2], 10) : m[1] === 'public' ? m[2] === 'true' : m[2];
    });
    return { a: f.a, d1: unescapeStr(f.g[0]), d2: f.g[1].split(',').map(x => x.trim()).filter(Boolean),
      tags: splitUnescaped(parts[0].replace(/^tags=/, ''), '|').map(unescapeStr).filter(Boolean), T, remark: '', dialect: 'pipes' };
  }
  function packetToRecord(p) {
    const T = Object.assign({}, p.T), title = typeof T.title === 'string' && T.title ? T.title : p.a; delete T.title;
    if (!Number.isInteger(T.ver) || T.ver < 1) T.ver = 1;
    const r = { id: p.a, title, tags: p.tags.slice(), parsed: { content: p.d1, links: p.d2, tail: T } };
    if (p.remark) r.parsed.remark = p.remark;
    return r;
  }
  function readPackets(text) {
    const out = {}, rejected = [], repaired = [];
    String(text ?? '').replace(/\r/g, '').split(/\n(?=\s*\[)/).forEach((chunk, n) => {
      if (!chunk.trim().startsWith('[')) return;
      const p = parsePacket(chunk);
      if (p.error) { rejected.push({ at: n + 1, why: p.error }); return; }
      const r = packetToRecord(p);
      if (p.remark) repaired.push(r.id);
      const prev = out[r.id];
      if (!prev || r.parsed.tail.ver > prev.parsed.tail.ver) out[r.id] = r;
    });
    return { records: out, rejected, repaired };
  }

  /* ---- core sum and check ---- */
  function coreSum(coll) {
    const lines = CORE_IDS.filter(k => coll && coll[k]).sort().map(k => k + ' ' + sum16(canon(coll[k])));
    return sum16(lines.join('\n'));
  }
  function verifyCore(coll, expected) {     // expected: the sum pinned by the owner; without it a re-signed forgery passes
    const missing = CORE_IDS.filter(k => !coll || !coll[k]);
    const tampered = CORE_IDS.filter(k => coll && coll[k] && verifyChk(coll[k]) !== 'matches');
    const sum = coreSum(coll || {}), pinned = expected ? sum === expected : null;
    return { ok: !missing.length && !tampered.length && pinned !== false, sum, pinned, missing, tampered };
  }

  /* ---- merge: plan, then apply; divergences stay visible as forks ---- */
  function planMerge(base, incoming, opts) {
    opts = opts || {};
    const plan = { add: [], update: [], same: [], fork: [], older: [], baseBlocked: [], bad: [], why: {} };
    for (const [id, rec] of Object.entries(incoming || {})) {
      const v = validateRecord(rec);
      if (!v.ok) { plan.bad.push(id); plan.why[id] = v.why.join('; '); continue; }
      const cur = base && base[id];
      if ((cur && isBase(cur)) || isBase(rec)) {          // base records change only with the owner's confirmation at the gate
        if (!opts.ownerConfirmed) { plan.baseBlocked.push(id); plan.why[id] = 'base record: needs the owner'; continue; }
        if (verifyChk(rec) !== 'matches') { plan.baseBlocked.push(id); plan.why[id] = 'base record: sum'; continue; }
      }
      if (!cur) plan.add.push(id);
      else if (canon(rec) === canon(cur)) plan.same.push(id);
      else if (rec.parsed.tail.ver > cur.parsed.tail.ver) plan.update.push(id);
      else if (rec.parsed.tail.ver < cur.parsed.tail.ver) plan.older.push(id);
      else plan.fork.push(id);
    }
    return plan;
  }
  function applyMerge(base, incoming, plan) {
    const out = clone(base || {});
    [...plan.add, ...plan.update].forEach(id => { out[id] = clone(incoming[id]); });
    plan.fork.forEach(id => {                              // both versions stay; the person decides
      const r = clone(incoming[id]), fid = id + '-fork-' + sum16(canon(r)).slice(0, 6).toLowerCase();
      r.id = fid; r.tags = [...r.tags.filter(x => x !== 'fork'), 'fork']; r.parsed.links = [...new Set([...r.parsed.links, id])];
      out[fid] = r;
    });
    return out;
  }

  /* ---- create, save, empty clone ---- */
  const ts = d => (d instanceof Date ? d : new Date(d)).toISOString().replace(/\D/g, '');
  const now = () => ts(deps.now ? deps.now() : 0);
  function createRecord(input) {
    const mod = now(), id = input.id || (deps.makeId ? deps.makeId() : 'N-' + mod);
    const r = { id, title: String(input.title || id), tags: (input.tags || []).slice(),
      parsed: { content: String(input.content || ''), links: (input.links || []).slice(),
        tail: { ver: 1, mod, chk: '', fmt: 1, owner: String(input.owner || 'unknown'), notebook: String(input.notebook || 'stream'),
          public: !(input.tags || []).some(x => x === MARK.human || x === MARK.closed) } } };
    r.parsed.tail.chk = makeChk(r);
    return r;
  }
  function revise(rec, change, owner) {                     // a new version: never the same version rewritten
    const r = clone(rec);
    if ('title' in change) r.title = change.title;
    if ('tags' in change) r.tags = change.tags.slice();
    if ('content' in change) r.parsed.content = change.content;
    Object.assign(r.parsed.tail, { ver: r.parsed.tail.ver + 1, mod: now(), owner: owner || r.parsed.tail.owner,
      par: r.parsed.tail.chk || '', public: !r.tags.some(x => x === MARK.human || x === MARK.closed) });
    r.parsed.tail.chk = makeChk(r);
    return r;
  }
  function emptyClone(coll) {                               // what the Download button takes: base records only
    const out = {};
    Object.values(coll || {}).filter(isBase).forEach(r => { out[r.id] = clone(r); });
    return out;
  }

  return Object.freeze({ CORE_IDS, MARK, sha256, escapeStr, escapeT, unescapeStr, splitUnescaped, sum16, canon, makeChk, verifyChk, isBase, signs, validateRecord,
    buildPacket, parsePacket, packetToRecord, readPackets, coreSum, verifyCore, planMerge, applyMerge,
    createRecord, revise, emptyClone, ts });
}
