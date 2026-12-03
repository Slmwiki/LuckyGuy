# tools: reusable scripts

Two small scripts for the `.t.md` / `.t.json` family, Python standard library only. They are kept in their own branch so that nobody has to invent such tools again.

## Authorship

Both scripts were written by a language model (Claude, Anthropic), author_type AI, at the request of the author. The author, A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy), holds the copyright. Licence: Apache-2.0 (SCRIPT). The headers of the files say the same. No human rewrite of the code has been made yet; if the author rewrites them, the headers change accordingly.

## What is here

- `tools/tmd.py`: reads the tail of a `.t.md` file and recomputes `chk`. `python3 tools/tmd.py check FILE.t.md …` only checks; without `check` it rewrites the tails.
- `LICENSES/Apache-2.0.txt`: the licence text.
- `tools/pack.py`: builds, checks and unpacks `.t.json` packages and builds the index (`build`, `check`, `unpack`, `index`). See `PACK.t.md` in branch `main`.

Use them on a copy of the notebook or the repository, from any folder: `python3 tools/tmd.py check $(find . -name '*.md')`, `python3 tools/pack.py check INDEX.t.json`.
<!--{"d2": ["PACK", "README"], "d3": ["readme", "tools", "en"], "T": {"owner": "SLM", "public": true, "machine_mark": "‡", "fmt": 1, "lang": "en", "title": "tools: reusable scripts", "src": "HY", "ver": 1, "mod": "20261203123119000", "chk": "sha256:326E2D25A1F9C9D3"}}-->
