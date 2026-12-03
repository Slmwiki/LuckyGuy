# tools: reusable scripts

Small scripts for the `.t` family (`.t.md`, `.t.html`, `.t.json`, `.t.zip`), Python standard library and `sh` only. They are kept in their own branch so that nobody has to invent such tools again. The format itself is described in `docs/spec/SPEC-T-FORMATS-v0.t.md` in branch `main`.

## Authorship

`tools/tmd.py` and `tools/pack.py` were written by a language model (Claude, Anthropic), author_type AI, at the request of the author. The reference tools in `t2/` are the author's work written with a language model (src HY, machine-made parts ‡). The author, A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy), holds the copyright. Licence: Apache-2.0 (SCRIPT). The headers of the files say the same. No human rewrite of the code has been made yet; if the author rewrites them, the headers change accordingly.

## What is here

- `tools/tmd.py`: reads the tail of a `.t.md` or `.t.html` file and recomputes `chk` (the list of links sorted, as the core does; from 3 Dec 2026). `python3 tools/tmd.py check FILE.t.md …` only checks and names a sum of the older dialect (`fmt: 1`, links not sorted) as such; without `check` it rewrites the tails and writes `fmt: 2`.
- `LICENSES/Apache-2.0.txt`: the licence text.
- `tools/pack.py`: builds, checks and unpacks `.t.json` packages and builds the index (`build`, `check`, `unpack`, `index`). See `PACK.t.md` in branch `main`.
- `t2/nb_t2.py`: reference reader of the format `fmt: 2` (dialects, the `src` scale, `.t.js` and `.t.html`, the © gate); `t2/test-t2.py`: its tests, `python3 -I t2/test-t2.py t2`; `t2/verify2.sh`: archive check with `sh` and `sha256sum` (files against `INDEX.t.md`, and the tail of the index through the key `raw`).

Use them on a copy of the notebook or the repository, from any folder: `python3 tools/tmd.py check $(find . -name '*.md')`, `python3 tools/pack.py check INDEX.t.json`.
<!--{"d2": ["PACK", "README", "SPEC-T-FORMATS-v0"], "d3": ["readme", "tools", "en"], "T": {"owner": "AL", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "tools: reusable scripts", "src": "HY", "ver": 3, "mod": "20261203215038000", "chk": "sha256:4786EF0EC0B21679", "prev": "sha256:4786EF0EC0B21679", "edited_by": "SLM"}}-->
