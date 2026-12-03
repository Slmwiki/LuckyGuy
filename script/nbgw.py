# ‡ NB-gateway core: logic of the ESP32 gateway for atoms Id(a;b;c+t).
# Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev.
# ‡ Machine-written code. NOT run on ESP32 hardware; logic tested on host (CPython), see README.
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev
#
# No hardware here: this file runs unchanged on MicroPython (ESP32) and on CPython (host tests).
# Hardware glue (ESP-NOW, UART, RTC) lives in main.py.

import json
import hashlib
import binascii

BAD = "•"  # • mark for invalid packets


# ------------------------------------------------------------ parse (tail read from the end)
def parse(s):
    """Id(a;b;c+t) -> (id, a, b, c, T) or raises ValueError(reason).
    Tail is read from the end: the rightmost '+{' whose remainder is a JSON object wins."""
    if not s or "\n" in s or "\r" in s:
        raise ValueError("newline")
    if s[-2:] != "})":
        raise ValueError("no_tail")
    i = len(s) - 2
    while True:
        i = s.rfind("+{", 0, i)
        if i < 0:
            raise ValueError("no_tail")
        try:
            T = json.loads(s[i + 1:-1])
        except ValueError:
            continue
        if type(T) is dict:
            break
    head = s[:i]
    p = head.find("(")
    if p < 1:
        raise ValueError("no_id")
    key = head[:p]
    if "(" in key or ")" in key or ";" in key or "+" in key:
        raise ValueError("bad_id")
    body = head[p + 1:].split(";")
    if len(body) != 3:
        raise ValueError("fields")
    return key, body[0], body[1], body[2], T


# ------------------------------------------------------------ canonical JSON for chk
def _jstr(s):
    # same output as Python json.dumps(s, ensure_ascii=False)
    out = ['"']
    for ch in s:
        o = ord(ch)
        if ch == '"':
            out.append('\\"')
        elif ch == "\\":
            out.append("\\\\")
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif ch == "\b":
            out.append("\\b")
        elif ch == "\f":
            out.append("\\f")
        elif o < 0x20:
            out.append("\\u%04x" % o)
        else:
            out.append(ch)
    out.append('"')
    return "".join(out)


def cjson(v):
    """Compact JSON, keys sorted, UTF-8 (= json.dumps(sort_keys=True, separators=(',',':'), ensure_ascii=False)).
    Supports str, int, bool, None, list, dict - enough for chk."""
    if v is None:
        return "null"
    if v is True:
        return "true"
    if v is False:
        return "false"
    if type(v) is int:
        return str(v)
    if type(v) is str:
        return _jstr(v)
    if type(v) in (list, tuple):
        return "[" + ",".join(cjson(x) for x in v) + "]"
    if type(v) is dict:
        return "{" + ",".join(_jstr(k) + ":" + cjson(v[k]) for k in sorted(v)) + "}"
    raise ValueError("cjson_type")


def chk16(obj):
    """'sha256:' + first 16 hex (upper) of sha256(cjson(obj))."""
    h = hashlib.sha256(cjson(obj).encode()).digest()
    return "sha256:" + binascii.hexlify(h).decode()[:16].upper()


def chk_tmd(id_, title, tags, content, links):
    # Core recipe (from 3.12.2026, SPEC-T-FORMATS-v0 3.2): keys in the fixed order id, title, tags,
    # content, links (the keys are not sorted); a list of links is sorted (25.11-3.12: as given, fmt 1).
    # Built by hand because MicroPython dicts do not promise insertion order.
    if isinstance(links, list):
        links = sorted(links)
    s = ("{" + '"id":' + cjson(id_) + ',"title":' + cjson(title) + ',"tags":' + cjson(tags)
         + ',"content":' + cjson(content) + ',"links":' + cjson(links) + "}")
    h = hashlib.sha256(s.encode()).digest()
    return "sha256:" + binascii.hexlify(h).decode()[:16].upper()


def chk_packet(key, a, b, c, T):
    # ‡ machine proposal: .t.md formula applied to the packet via the ATOM table
    #   Id->id, a(d1)->content, b(d2)->links, c(d3)->tags, T.title->title ("" if absent)
    return chk_tmd(key, T.get("title", ""), c, a, b)


# ------------------------------------------------------------ fixed queue
class Ring:
    def __init__(self, n):
        self.buf = [None] * n
        self.n = n
        self.head = 0
        self.size = 0
        self.dropped = 0

    def push(self, x):
        if self.size == self.n:
            self.dropped += 1  # full: newest is refused, nothing in the queue is overwritten
            return False
        self.buf[(self.head + self.size) % self.n] = x
        self.size += 1
        return True

    def pop(self):
        if not self.size:
            return None
        x = self.buf[self.head]
        self.buf[self.head] = None
        self.head = (self.head + 1) % self.n
        self.size -= 1
        return x

    def __len__(self):
        return self.size


# ------------------------------------------------------------ gateway
DEFAULT = {
    "id": "NB-gw",     # Id of gateway's own atoms (config, LOG, stat)
    "q": 64,           # queue, packets
    "chk": "packet",   # "packet" = verify T.chk if present; "off" = pass through unchecked
    "src": False,      # add sender MAC to tail as "src"
    "max": 250,        # max packet bytes (ESP-NOW v1)
    "stat_s": 60,      # stat atom period, s (0 = off)
}


class Gateway:
    """handle(raw, mac) -> stamps & queues valid atoms; drain(write) -> sends queued lines."""

    def __init__(self, cfg_tail, clock):
        self.cfg = dict(DEFAULT)
        self.cfg.update(cfg_tail)
        self.clock = clock  # () -> ts string
        self.q = Ring(int(self.cfg["q"]))
        self.n = {"rx": 0, "ok": 0, "bad": 0, "chk_ok": 0, "chk_bad": 0}

    def _log(self, reason, raw, mac=None):
        # LOG atom: NB-gw(•;LOG;reason+{ts, raw[, src]}) - goes the same wire, after the data
        T = {"ts": self.clock(), "raw": raw}
        if mac is not None:
            T["src"] = mac
        self.n["bad"] += 1
        self.q.push(self.cfg["id"] + "(" + BAD + ";LOG;" + reason + "+" + cjson(T) + ")")

    def handle(self, raw, mac=None):
        self.n["rx"] += 1
        try:
            s = raw.decode() if type(raw) is not str else raw
        except Exception:
            self._log("utf8", binascii.hexlify(raw).decode(), mac)
            return False
        if len(s.encode()) > self.cfg["max"]:
            self._log("size", s[:64], mac)
            return False
        try:
            key, a, b, c, T = parse(s)
        except ValueError as e:
            self._log(str(e), s, mac)
            return False
        if "chk" in T and self.cfg["chk"] != "off":
            try:
                good = chk_packet(key, a, b, c, T) == T["chk"]
            except ValueError:
                good = False
            if not good:
                self.n["chk_bad"] += 1
                self._log("chk", s, mac)
                return False
            self.n["chk_ok"] += 1
        # stamp: append to the end of the tail, nothing existing is changed
        add = {"ts_gw" if "ts" in T else "ts": self.clock()}
        if self.cfg["src"] and mac is not None:
            add["src"] = mac
        ext = cjson(add)[1:-1]
        out = s[:-2] + ("," if len(T) else "") + ext + "})"
        if self.q.push(out):
            self.n["ok"] += 1
            return True
        return False  # queue full: counted in q.dropped

    def drain(self, write, limit=8):
        k = 0
        while k < limit and len(self.q):
            write(self.q.pop() + "\n")
            k += 1
        return k

    def stat(self):
        T = dict(self.n)
        T["drop_q"] = self.q.dropped
        T["inq"] = len(self.q)
        T["ts"] = self.clock()
        return self.cfg["id"] + "(stat;" + str(self.n["ok"]) + ";" + str(self.n["bad"]) + "+" + cjson(T) + ")"

    def control(self, line):
        """Line from Pi. Atom with Id == cfg id: its tail is merged into config.
        Returns T for the caller (main.py sets RTC on T['now'])."""
        key, a, b, c, T = parse(line)
        if key != self.cfg["id"]:
            raise ValueError("not_for_gw")
        for k in T:
            if k != "q":  # queue size is fixed at boot
                self.cfg[k] = T[k]
        return T
