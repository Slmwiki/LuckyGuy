#!/usr/bin/env python3
# ‡ Tail of a .t.md file: read it, recompute chk, raise the version.
# Author: Claude (Anthropic AI model), author_type AI; commissioned by A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy)
"""Check: python3 tools/tmd.py check FILE.t.md ...  -> OK / MISMATCH / no tail (stdlib only).
chk is an integrity check, not a signature: it does not protect against forgery.
python3 tools/tmd.py FILE...  - recompute chk (and raise ver if the text changed).
As a module: retail(path, tail=None) - write a tail (new or existing) with a correct chk."""
import hashlib, json, os, sys
from datetime import datetime, timezone, timedelta

def split(text):
    """Body and tail. The line break before <!-- belongs to the tail and is not part of chk."""
    t = text.rstrip()
    i = t.rfind("<!--{")
    if i < 0 or not t.endswith("}-->"):
        return text.rstrip("\n"), None
    body = t[:i]
    return (body[:-1] if body.endswith("\n") else body), json.loads(t[i + 4:-3])

def chk(stem, content, tail):
    T = tail.get("T", {})
    o = {"id": stem, "title": T.get("title"), "tags": tail.get("d3"), "content": content, "links": tail.get("d2")}
    # Core recipe (25.11.2026): keys in the order id, title, tags, content, links; no sorting.
    # Until 24.11.2026 the project used sort_keys=True (own dialect); T.prev of the first
    # version after the switch still holds a sum in that old dialect.
    s = json.dumps(o, separators=(",", ":"), ensure_ascii=False)
    return "sha256:" + hashlib.sha256(s.encode("utf-8")).hexdigest()[:16].upper()

def stem_of(path):
    b = os.path.basename(path)
    return b[:-5] if b.endswith(".t.md") else b  # README.md -> id "README.md"

def retail(path, tail=None, force=False):
    text = open(path, encoding="utf-8").read()
    content, old = split(text)
    if tail is None:
        tail = old
    T = tail.setdefault("T", {})
    new = chk(stem_of(path), content, tail)
    if old and old.get("T", {}).get("chk") == new and not force:
        return new, False
    if old and old.get("T", {}).get("chk"):
        T["prev"] = old["T"]["chk"]
        T["ver"] = int(old["T"].get("ver", 0)) + 1
    T.setdefault("ver", 1)
    T["mod"] = datetime.now(timezone(timedelta(hours=1))).strftime("%Y%m%d%H%M%S000")
    T["chk"] = new
    open(path, "w", encoding="utf-8").write(content + "\n<!--" + json.dumps(tail, ensure_ascii=False) + "-->\n")
    return new, True

def check(path):
    content, tail = split(open(path, encoding="utf-8").read())
    if not tail: return None
    return tail.get("T", {}).get("chk") == chk(stem_of(path), content, tail)

if __name__ == "__main__":
    if sys.argv[1:2] == ["check"]:
        for p in sys.argv[2:]: print(p, {True: "OK", False: "MISMATCH", None: "no tail"}[check(p)])
    else:
        for p in sys.argv[1:]:
            print(p, *retail(p))
