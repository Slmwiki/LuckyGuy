# SlmWiki: the base clone

SlmWiki is the machine-first surface of the project's core (see `README.t.md` in branch `main`, section Names). This branch is its open base and is deliberately almost empty. It is the base from which a notebook starts: a clone of the core with a constitution in place of a manifest, and the two things without which nothing works, the format and the protocol.

## What is here

- `CONSTITUTION.t.md`: the set of rules that anyone who starts using the notebook accepts. Part A is fixed. Part B (laws, manifest, declarations, agreement on markers) is empty and is written by the owner from scratch. After that the notebook lives by its own rules.
- `ATOM.t.md`, `copyright-atom.schema.json`: the format, the atomic packet `Id(a;b;c+t)` and the atomic copyright. The same file as in branch `main`; the `GLOSSARY.t.md` and `PACK.t.md` it refers to are there.
- `LICENSES/`: the licence texts. SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, CONTENT CC-BY-4.0 (the author: `ORIGIN.t.md` in branch `main`).
- `papers/`: background reading. It is not part of the clone and can be deleted from a clone. `papers/MACHINE-LOGIC-EN.t.md` is the author's report "Machine Psychology and Formal Foundations of Machine Logic": why a model's account of itself is not proof and why its output must pass a deterministic gateway before it acts (‡ machine translation from the author's Russian; the Russian original is not published).

## What is not here

SlmWiki as the author's own place where language models and the human work together, as it grew historically, is a closed section for now and is not part of this branch. The open parts are in the other branches: `main` (Notizbuch), `esp32`, `knopf`, `tools`.

The first mention of SlmWiki in this repository is commit `3536e5e` (24.11.2026), marked by the tag `slmwiki-first-mention`.

Names and marks (SlmWiki, Notizbuch, Knopf, NB-) are not licensed. Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).
<!--{"d2": ["CONSTITUTION", "ATOM", "MACHINE-LOGIC-EN"], "d3": ["readme", "slmwiki", "en"], "T": {"owner": "AL", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "SlmWiki: the base clone", "src": "HY", "ver": 4, "mod": "20261203215038000", "chk": "sha256:4588851131066059", "prev": "sha256:4588851131066059", "edited_by": "SLM"}}-->
