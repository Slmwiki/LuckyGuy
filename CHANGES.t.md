# How changes are made

A short note for sponsors and reviewers: how this folder changes over time, shown on the real history of the public repository https://codeberg.org/LuckyGuy/NotizBuch.

## The author's position

The notebook keeps its own versions. Every `.t.md` record carries in its tail a version number `ver`, the time `mod`, the checksum `chk` of its content and `prev`, the checksum of the previous version. The chain of `prev` links shows the whole history inside the files themselves, without any outside service. An external repository is therefore not needed for the project to work. The code is published on Codeberg out of respect for the open-source requirement, so that anyone can read, download and check it.

## ‡ The example: the uploads so far

All uploads form one line of history. Nothing was overwritten (no force push); each upload is a normal commit on top of the previous one.

| Commit | Time (Berlin) | Files | Index | What changed |
| --- | --- | --- | --- | --- |
| `3536e5e` | 24.11.2026, 10:55 | 29 | ver 5 | First import: ESP32 gateway, atomic packet, journal, index |
| `3a06c1e` | 25.11.2026, 00:30 | 33 | ver 13 | Checksum recipe of the core, tails for every README, `SHA256SUMS`, first design prototype OnePearl v0.1 |
| `eaadb37` | 25.11.2026, 11:32 | 34 | ver 19 | "Who owns what", OPT_OUT wording (Art. 4 DSM), single-origin note, terms Notizbuch/SlmWiki, checker `tools/tmd.py` |
| `7f4308b` | 25.11.2026, 11:40 | 35 | ver 20 | This note `CHANGES.t.md`; the notebook keeps its own versions |
| web edits | 25.11.2026, about 18:30 | 33 | ver 20 | By the owner in the Codeberg editor: `README.md` and `README.t.md` rewritten for an English-only repository; `README-RU.t.md` and `PARADOX.t.md` removed |
| `4046c5c` | 26.11.2026, 00:07 | 36 | ver 21 | Everything in English: `JRN-GRANT.t.md` and `NB-esp32/` translated (each file ver + 1, `prev` = the old `chk`); new `GLOSSARY.t.md`, `PACK.t.md` (what `.t.json` means) and `tools/pack.py` (builds and checks `.t.json` packets, rebuilds this index) |
| `534313d`, `8e13292` | 26.11.2026, 00:26–00:31 | 37 | ver 21–22 | `llms.txt`, the entry point for machines; raw URLs for machine access |
| `e6fc5f7` | 26.11.2026, 00:41 | 38 | ver 23 | `MANIFEST.t.md` (rules of conduct); the state of the Prototype Fund application, tag `pf-2026-submitted` |
| `21cd71d` | 03.12.2026, 09:52 | 22 | ver 24 | The repository is split into branches `main`, `esp32`, `knopf`, `pages` (new, no shared history); `NB-esp32/` moved out of `main` (the atomic packet, its schema and the licence texts stay in `main`) |
| `6b3c34c`, `1c218d6` | 03.12.2026, 09:54–09:58 | 22 | ver 25–26 | README: layers, names and versions; how the layers fit together |
| `2db2fdf` | 03.12.2026, 12:31 | 19 | ver 27 | New branches `slmwiki` (open base: constitution, format, licences) and `tools` (the scripts, written by the machine); `MANIFEST.t.md` leaves `main` (the manifest is kept in a closed section); tag `slmwiki-first-mention` on `3536e5e`; links fixed |
| `d05bc7f` | 03.12.2026, 13:42 | 19 | ver 28 | `PARADOX-EN.t.md` rewritten as a companion to the essay on the third vector; branch `slmwiki` gets the folder `papers/` with the report on machine logic (‡ machine translation), linked from `PARADOX-EN.t.md` and `llms.txt` |
| `8283219` | 03.12.2026, 15:10 | 22 | ver 29 | Appendix E: corrected edition and authorship note in `docs/appendix-e/`, the original as received (wrong author line) in `history/appendix-e/`, unchanged; tag `appendix-e-v3` |
| `5868827` | 03.12.2026, 15:18 | 22 | ver 30 | Appendix E authorship note, version 2: the permanent link (commit `8283219`), the FreeTSA time stamp, the author's confirmation |
| `97201e6` | 03.12.2026, 18:35 | 25 | ver 31 | Specification of the `.t` family (`fmt: 2`) in `docs/spec/`; `ORIGIN.t.md` and `NOTICE`; the checksum sorts the links, as the core: the tails of all `.t` files in every branch rewritten (`ver` + 1, `fmt: 2`); the copyright schema checks the form, not the values; branch `tools` gets `t2/` |
| `d126a3e` | 03.12.2026, 21:34 | 26 | ver 32 | Accent on EU law, after the submitted application: new `COMPLIANCE.t.md` (principle, mechanism, status); `README.t.md` names the application by its submitted title and opens with EU data principles; `README.md` and `llms.txt` point to it |
| `cd717f9` | 03.12.2026, 21:58 | 27 | ver 33 | Test report `docs/reports/RESULT_core-3-0_tests_20261203.t.md` (65 of 65 checks in jsdom, build vL1.3; no code); owner set to the author (`AL`) where a model stood as owner, in every branch; `SLM` stays only on files built by a script |
| `6a0ea2f` | 03.12.2026, 21:59 | 27 | ver 34 | `docs/spec/SPEC-T-FORMATS-v0.t.md`: owner set to the author (`AL`); CS, the model that helped write it, recorded in `edited_by` |
| `a429e1c` | 08.12.2026, 18:54 | 57 | ver 35 | The notebook application, clone4 beta, in `notebook/` as given by the author: sources, `build.py`, layers, smoke test and the empty clone `notebook/dist/NotizBuch-empty.html`; `README.t.md`, `README.md`, `llms.txt` and `COMPLIANCE.t.md` point to it. Branch `pages` (own `SHA256SUMS`) holds the showcase built from the same sources and the German page of the application |
| this upload | 08.12.2026 | 57 | ver 36 | The notebook's licences stated as the author gave them: the sentence about an open licence (a TiddlyWiki origin check, long outdated) removed from `README.t.md` and `ATOM.t.md`, which now point to `notebook/README.md`; TAIL MIT added to `ORIGIN.t.md`, `NOTICE`, `README.t.md` and `llms.txt`; `ATOM.t.md` renewed in the branches `esp32` and `slmwiki` as well |

The way a change travels:

1. The author decides; the decision is written into the journal `JRN-GRANT.t.md` as a dated entry. Entries written by the machine are marked ‡.
2. The source file is changed. Its tail gets `ver` + 1, a new `chk`, and `prev` = the old `chk`.
3. A script rebuilds the index (the scripts are in branch `tools`): `python3 tools/pack.py index .` writes `INDEX.t.json` and `SHA256SUMS`; `python3 tools/pack.py check INDEX.t.json` stops if the seal or the JSON is wrong.
4. Checks before upload: `python3 tools/tmd.py check $(find . -name '*.md')`, `sha256sum -c SHA256SUMS`, `python3 tools/pack.py check INDEX.t.json`.
5. Upload to Codeberg only after the author's "yes", then a fresh clone is checked the same way.

## ‡ How to check it yourself

- History of the repository: `git log --oneline` shows the commits above, one line, oldest at the bottom.
- Files as uploaded: `sha256sum -c SHA256SUMS` in a fresh clone.
- History inside a file: the tail of `JRN-GRANT.t.md` holds its version and the checksum of the previous version; `python3 tools/tmd.py check JRN-GRANT.t.md` (script from branch `tools`) recomputes the checksum.
- Branches: `git branch -r` lists them; each holds its own `SHA256SUMS`.

`chk` proves that a file arrived whole. It is not a signature and does not protect against deliberate forgery.
<!--{"d2": ["JRN-GRANT", "NB-KOOFR-INDEX", "README"], "d3": ["changes", "sponsors", "en"], "T": {"owner": "HUMAN", "edited_by": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "How changes are made", "ver": 13, "mod": "20261208194137000", "prev": "sha256:3FF9EEA7D85A19FC", "chk": "sha256:9724FDBF5F3666EA"}}-->
