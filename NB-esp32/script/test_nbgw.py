#!/usr/bin/env python3
# ‡ Host tests for nbgw.py (CPython). Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev.
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev
# Run: python3 test_nbgw.py [path/to/journal]   (stdlib only)
import json, os, random, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "synth-esp32"))
import nbgw
from nbgw import parse, cjson, chk_tmd, chk_packet, Ring, Gateway, BAD

R = []
def ok(name, cond, info=""):
    R.append((name, bool(cond)))
    print(("PASS " if cond else "FAIL ") + name + ("" if cond else "  " + str(info)))

ts_n = [0]
def clock():
    ts_n[0] += 1
    return "20261124%09d" % ts_n[0]

# 1. cjson == json.dumps(sort_keys, compact, ensure_ascii=False)
rng = random.Random(1)
alpha = 'aZ09 "\\\n\t\r\b\f\x01\x1f;+{}()•‡金标准·✶ä'
def rnd(d=0):
    k = rng.randint(0, 5 if d < 3 else 2)
    if k == 0: return "".join(rng.choice(alpha) for _ in range(rng.randint(0, 8)))
    if k == 1: return rng.randint(-10**6, 10**6)
    if k == 2: return rng.choice([True, False, None])
    if k == 3: return [rnd(d + 1) for _ in range(rng.randint(0, 3))]
    return {"".join(rng.choice(alpha) for _ in range(rng.randint(0, 4))): rnd(d + 1) for _ in range(rng.randint(0, 3))}
bad = [v for v in (rnd() for _ in range(3000))
       if cjson(v) != json.dumps(v, sort_keys=True, separators=(",", ":"), ensure_ascii=False)]
ok("cjson matches json.dumps on 3000 random values", not bad, bad[:1])

# 2. chk_tmd reproduces T.chk of real .t.md files (verified formula)
TAIL = re.compile(r"\n?<!--(\{[^\n]*\})-->\s*$")
jdir = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "journal")
if len(sys.argv) == 1 and not os.path.isdir(jdir):
    jdir = os.path.join(HERE, "..", "..")  # public repository: journal and notes lie in the root
files = [os.path.join(jdir, f) for f in sorted(os.listdir(jdir)) if f.endswith(".t.md")] if os.path.isdir(jdir) else []
files.append(os.path.join(HERE, "..", "ATOM.t.md"))
for p in files:
    txt = open(p, encoding="utf-8").read()
    m = TAIL.search(txt)
    t = json.loads(m.group(1)); T = t["T"]
    stem = os.path.basename(p)[:-len(".t.md")]
    got = chk_tmd(stem, T.get("title"), t.get("d3"), txt[:m.start()], t.get("d2"))
    ok("chk .t.md " + os.path.basename(p), got == T.get("chk"), (got, T.get("chk")))

# 3. parser on packets of the simulation (gw_sim.make_packet) + same accept/stamp as gw_sim
import gw_sim
g = Gateway({}, clock)
sim_bad = 0
for i in range(2000):
    pk = gw_sim.make_packet(rng, i % 50, i, 66, 121)
    key, a, b, c, T = parse(pk)
    sim_ok = gw_sim.ATOM_RE.match(pk) is not None
    if not (sim_ok and key == "S%02d" % (i % 50) and T["n"] == i): sim_bad += 1
    g.handle(pk.encode(), "aabbccddeeff")
    out = g.q.pop()
    T2 = parse(out)[4]
    if out[:-2].find(pk[:-2]) != 0 or set(T2) - set(T) != {"ts"}: sim_bad += 1
ok("2000 sim packets parse, stamp only adds ts", sim_bad == 0, sim_bad)

# 4. tail read from the end
cases = {
    'S1(t;1;C+{})': ("S1", "t", "1", "C", {}),
    'S1(t;1;C+{"cfg":"a+{b}"})': ("S1", "t", "1", "C", {"cfg": "a+{b}"}),
    'S1(t;1+2;C+{"x":{"y":1}})': ("S1", "t", "1+2", "C", {"x": {"y": 1}}),
    'S1(t;1;C+{"s":"})"})': ("S1", "t", "1", "C", {"s": "})"}),
    'ESP32(SCRIPT;PROTOKOL;FORMAT+{"cfg":1})': ("ESP32", "SCRIPT", "PROTOKOL", "FORMAT", {"cfg": 1}),
    'K(金;标;准+{"o":"金标准·✶"})': ("K", "金", "标", "准", {"o": "金标准·✶"}),
}
for s, exp in cases.items():
    try: got = parse(s)
    except ValueError as e: got = str(e)
    ok("parse " + s, got == exp, got)

# 5. invalid packets -> • LOG, nothing forwarded, raw kept unchanged
invalid = {
    "S1(t;1;C)": "no_tail", "S1(t;1+{})": "fields", "S1(t;1;2;3+{})": "fields",
    "(t;1;C+{})": "no_id", "S1(t;1;C+[1])": "no_tail", "S1(t;1;C+{bad})": "no_tail",
    "S1(t;1;C+{})\n": "newline", "": "newline", "S)1(t;1;C+{})": "bad_id",
    'S1(t;1;C+{"n":1}) ': "no_tail",
}
for s, reason in invalid.items():
    g = Gateway({}, clock)
    r = g.handle(s.encode())
    line = g.q.pop()
    key, a, b, c, T = parse(line)
    ok("invalid %r -> • LOG %s" % (s, reason), r is False and key == "NB-gw" and a == BAD and b == "LOG"
       and c == reason and T["raw"] == s and len(g.q) == 0, (line,))
g = Gateway({}, clock)
g.handle(b"\xff\xfeS1"); ok("non-UTF-8 -> • LOG utf8", parse(g.q.pop())[3] == "utf8")
g.handle(("S1(t;" + "x" * 300 + ";C+{})").encode()); ok("> 250 B -> • LOG size", parse(g.q.pop())[3] == "size")

# 6. T.chk: verified if present, mismatch -> • LOG, not forwarded
key, a, b, c = "S07", "temp", "21.50", "C"
T = {"n": 1, "title": "kitchen"}
T["chk"] = chk_packet(key, a, b, c, T)
good = "%s(%s;%s;%s+%s)" % (key, a, b, c, json.dumps(T, separators=(",", ":"), ensure_ascii=False))
g = Gateway({}, clock)
ok("chk correct -> forwarded", g.handle(good) and g.n["chk_ok"] == 1 and parse(g.q.pop())[2] == "21.50")
ok("chk wrong value -> • LOG chk", not g.handle(good.replace("21.50", "21.51")) and parse(g.q.pop())[3] == "chk")
g2 = Gateway({"chk": "off"}, clock)
ok("chk off -> forwarded unchecked", g2.handle(good.replace("21.50", "21.51")))

# 7. existing ts is not overwritten
g = Gateway({"src": True}, clock)
g.handle('S1(t;1;C+{"ts":"x"})', "aabb")
T = parse(g.q.pop())[4]
ok("sensor ts kept, gateway adds ts_gw (+src)", T["ts"] == "x" and "ts_gw" in T and T["src"] == "aabb")

# 8. queue 64: order kept, 65th refused and counted, nothing overwritten
g = Gateway({}, clock)
res = [g.handle('S1(t;%d;C+{})' % i) for i in range(70)]
out = []
g.drain(out.append, limit=1000)
vals = [parse(x.strip())[2] for x in out]
ok("queue 64: 64 kept in order, 6 dropped", res.count(True) == 64 and g.q.dropped == 6
   and vals == [str(i) for i in range(64)], (res.count(True), g.q.dropped))
r = Ring(3)
for i in range(3): r.push(i)
r.pop(); r.push(3)
ok("ring wraps around", [r.pop() for _ in range(3)] == [1, 2, 3] and r.pop() is None)

# 9. config from the tail of config.t; control line from Pi
cfg = parse(open(os.path.join(HERE, "config.t"), encoding="utf-8").read().strip())[4]
g = Gateway(cfg, clock)
ok("config.t -> q 64", g.q.n == 64 and g.cfg["chk"] == "packet")
T = g.control('NB-gw(set;time;-+{"now":"20261124012600000","stat_s":10,"q":8})')
ok("control merges tail, q fixed", g.cfg["stat_s"] == 10 and g.q.n == 64 and T["now"].startswith("2026"))
try: g.control('X(set;time;-+{})'); ok("control rejects foreign Id", False)
except ValueError: ok("control rejects foreign Id", True)
ok("stat atom parses", parse(g.stat())[0] == "NB-gw")

n_ok = sum(1 for _, c in R if c)
print("\n%d/%d passed" % (n_ok, len(R)))
sys.exit(0 if n_ok == len(R) else 1)
