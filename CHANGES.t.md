# How changes are made

A short note for sponsors and reviewers: how this folder changes over time, shown on the real history of the public repository https://codeberg.org/LuckyGuy/NotizBuch.

## The author's position

The notebook keeps its own versions. Every `.t.md` record carries in its tail a version number `ver`, the time `mod`, the checksum `chk` of its content and `prev`, the checksum of the previous version. The chain of `prev` links shows the whole history inside the files themselves, without any outside service. An external repository is therefore not needed for the project to work. The code is published on Codeberg out of respect for the open-source requirement, so that anyone can read, download and check it.

## ‡ The example: three uploads

All three uploads form one line of history. Nothing was overwritten (no force push); each upload is a normal commit on top of the previous one.

| Commit | Time (Berlin) | Files | Index | What changed |
| --- | --- | --- | --- | --- |
| `3536e5e` | 24.11.2026, 10:55 | 29 | ver 5 | First import: ESP32 gateway, atomic packet, journal, index |
| `3a06c1e` | 25.11.2026, 00:30 | 33 | ver 13 | Checksum recipe of the core, tails for every README, `SHA256SUMS`, first design prototype OnePearl v0.1 |
| `eaadb37` | 25.11.2026, 11:32 | 34 | ver 19 | "Who owns what", OPT_OUT wording (Art. 4 DSM), single-origin note, terms Notizbuch/SlmWiki, checker `tools/tmd.py` |

The way a change travels:

1. The author decides; the decision is written into the journal `JRN-GRANT.t.md` as a dated entry. Entries written by the machine are marked ‡.
2. The source file is changed. Its tail gets `ver` + 1, a new `chk`, and `prev` = the old `chk`.
3. A script rebuilds this folder: it copies the sources, writes `INDEX.t.json` and `SHA256SUMS`, and stops if any hash or the JSON is wrong.
4. Checks before upload: `python3 tools/tmd.py check $(find . -name '*.md')`, `sha256sum -c SHA256SUMS`, `python3 -m json.tool INDEX.t.json`.
5. Upload to Codeberg only after the author's "yes", then a fresh clone is checked the same way.

## ‡ How to check it yourself

- History of the repository: `git log --oneline` shows the three commits above, one line, oldest at the bottom.
- Files as uploaded: `sha256sum -c SHA256SUMS` in a fresh clone.
- History inside a file: the tail of `JRN-GRANT.t.md` holds its version and the checksum of the previous version; `python3 tools/tmd.py check JRN-GRANT.t.md` recomputes the checksum.

`chk` proves that a file arrived whole. It is not a signature and does not protect against deliberate forgery.
<!--{"d2": ["JRN-GRANT", "NB-KOOFR-INDEX", "README"], "d3": ["changes", "sponsors", "en"], "T": {"owner": "HUMAN", "edited_by": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 1, "lang": "en", "title": "How changes are made", "ver": 1, "mod": "20261125113650000", "chk": "sha256:A9AD0FDAE0EA0000"}}-->
