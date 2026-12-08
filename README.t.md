# Notizbuch: open materials

Open materials for the Prototype Fund application "Notizbuch – a personal data architecture built on EU law" (round 03, line Innovation, submitted 29.11.2026), in the repository https://codeberg.org/LuckyGuy/NotizBuch. Additional materials are on Koofr: https://k00.fr/zmw8wn7q

## EU data principles in the data itself

Notizbuch is not another note-taking app but an architecture that embeds European data-protection principles into the data itself, rather than relying on settings or contractual promises: portability (GDPR Art. 20, Data Act), data protection by design (GDPR Art. 25), erasure (GDPR Art. 17, planned as cryptographic erasure), transparency of AI-made content (AI Act Art. 50, marks HU/HY/AI and ‡), human oversight of AI, and a machine-readable text and data mining reservation (DSM Directive, Art. 4). Each record carries its version, checksum, licence and origin in its tail, so these properties travel with the data and are not lost on export or migration.

This repository follows the same rules: machine entries are marked ‡, every version links to the previous one by checksum, and nothing is published without the author's decision. The map of principle, mechanism and current status is `COMPLIANCE.t.md`. This is an architectural approach in the spirit of these laws, not a legal certification and not legal advice.

## Who owns what

Your notes are yours: the content of a notebook (NBW) belongs to the person who writes it, together with the notebook file itself – to keep, copy, move or delete. The log (LOG) is written by the system and stays inside the same file. The system – core, format, protocol and scripts – is the project's work and is open source (FOSS): anyone may use, study, change and share it under the licences already decided: SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, TAIL MIT, CONTENT CC-BY-4.0 (see `ORIGIN.t.md`). The notebook application in `notebook/` states its licences in `notebook/README.md`: the same parts and, in addition, TAIL MIT (the tail of a record). Copyright on the project's work stays with the author (A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy)), copyright on a user's notes stays with that user.

**The notebook.** The notebook application is in the folder `notebook/` (clone4 beta, published 08.12.2026): a notebook in one HTML file that opens in any browser, without a server and without an account. `notebook/dist/NotizBuch-empty.html` is the empty clone, ready to use; `notebook/src/` holds its sources (`nbcore.js`, the pure core; `shell.html`, the interface around it; `records/`, the base records: constitution, format, protocol, rules); `notebook/build.py` builds every output from these sources and stops if the core sum differs between them. How to build and test, and the licence of each part, are in `notebook/README.md`. The showcase built from the same sources is on the branch `pages`. `history/Notebook_OnePearl_v0.1.html` is the first design prototype with minimal logic, kept unchanged as a historical document.

For machines: start with `INDEX.t.json`. It lists every file with path, size, sha256, version and the checksum `chk` from its tail. `INDEX.t.md` is the same table for people. The sha256 is taken over the whole file as stored in the repository (raw bytes, lower-case hex). To verify every file at once: `sha256sum -c SHA256SUMS`. Download files raw (git clone or the "Raw" link), not as rendered text: rendering changes bytes.

Machine access: raw URLs work without scripts, in the form `https://codeberg.org/LuckyGuy/NotizBuch/raw/branch/main/<file>`.

## Reading order

1. `COMPLIANCE.t.md` – EU data principles in the data itself: principle, mechanism, status.
2. `PARADOX-EN.t.md` – the idea: why an object loses its properties when it moves between systems.
3. `GLOSSARY.t.md` – the project's own words: trunk (anchor), body, tail, banks and stream, the flow from the pea field to the funnel.
4. `ATOM.t.md` – the atomic packet `1h(2;3;4+t)` = `Id(a;b;c+t)` and the atomic copyright.
5. `PACK.t.md` – the `.t.json` package: many notes in one file, sealed by one checksum.
6. Branch `esp32` – the lowest level: ESP32 gateway script, simulated gateway test, comparison with Zigbee, code provenance (see Branches below).
7. `JRN-GRANT.t.md` – the application journal: dated entries, versions linked by checksums. This is also the planned form of progress reports.

## Contents

| Path | What it is | Language |
| --- | --- | --- |
| `README.md` | Short pointer shown on the repository page | en |
| `README.t.md` | This description | en |
| `COMPLIANCE.t.md` | EU data principles in the data itself: GDPR Art. 17, 20, 25, Data Act, AI Act, DSM Art. 4 mapped to mechanisms and status | en |
| `PARADOX-EN.t.md` | Note "The Data Representation Paradox" | en |
| `GLOSSARY.t.md` | Glossary of the project's words, with references | en |
| `PACK.t.md` | What a `.t.json` package is | en |
| `JRN-GRANT.t.md` | Grant application journal; entries marked ‡ were written by the machine | en (translated from the Russian original ‡) |
| `ATOM.t.md`, `copyright-atom.schema.json` | The atomic packet and the atomic copyright; schema of the copyright block | en, json |
| `LICENSES/` | Full licence texts: Apache-2.0, MIT, CC-BY-4.0 | en |
| `notebook/` | The notebook application, clone4 beta, as given by the author: sources `src/`, `build.py`, language layer `lang/` (German ‡), theme `themes/`, grant records for the showcase `grant/`, smoke test `tests/`, the empty clone `dist/NotizBuch-empty.html`; see `notebook/README.md` | en (base records also in a Russian layer) |
| `history/Notebook_OnePearl_v0.1.html` | First design prototype with minimal logic; historical, not edited | ru (interface) |
| `docs/appendix-e/APPENDIX-E.t.html` | Appendix E to UI-HEX-PROTOCOL, "Perspectives of SlmWiki Evolution": corrected edition (rev. 3), author A. Lunev, references checked | en (translation machine-assisted ‡) |
| `docs/appendix-e/APPENDIX-E-AUTHORSHIP.t.md` | Authorship note for Appendix E: who the author is and what was corrected | ru |
| `history/appendix-e/Appendix-E_as-received.html` | Appendix E as first received, with a wrong author line naming a language model; evidence, not edited | en |
| `docs/spec/SPEC-T-FORMATS-v0.t.md` | Specification of the `.t` family (`.t.md`, `.t.txt`, `.t.js`, `.t.html`, `.t.json`, `.t.zip`), format `fmt: 2`; draft taken into work | en (translation machine-assisted ‡) |
| `docs/reports/RESULT_core-3-0_tests_20261203.t.md` | Test report: 65 of 65 checks in jsdom on core build vL1.3, anchored by file hashes; the code is published later | en ‡ |
| `ORIGIN.t.md`, `NOTICE` | The author of the atomic packet and the licences of the project (public edition) | en |
| `SO_avatar_1024.jpg` | Project avatar (caption below) | – |
| `CHANGES.t.md` | How changes are made: the history of uploads and how to check it | en |
| `llms.txt` | Entry point for machines: raw links to the main files | en |
| `INDEX.t.json`, `INDEX.t.md`, `SHA256SUMS` | ‡ Index of the folder and file hashes, built by script | en, json |
| branch `tools` | ‡ `tools/tmd.py` (checker for `.t.md` tails) and `tools/pack.py` (builds, checks and unpacks `.t.json` packages): Python standard library only, written by the machine, kept in their own branch; `t2/`: the reference reader and tests of the specification | en |

The repository is in English. Other languages will be added later as layers: first the European base languages (German, Italian, Spanish, French), then others.

## Branches

The repository is split into branches; history is kept, nothing was rewritten.

| Branch | What it holds |
| --- | --- |
| `main` | Notizbuch: this description, format, glossary, journal, and the notebook application in `notebook/` (this branch) |
| `esp32` | NB-esp32: gateway script, simulated test, Zigbee comparison, provenance, licences (own application) |
| `slmwiki` | The open base of SlmWiki: the constitution (rules accepted by anyone who starts a notebook; format and protocol are fixed in it), the format `ATOM.t.md` and the licence texts; deliberately almost empty. Its folder `papers/` holds background reading that is not part of the clone: the report on machine psychology and the formal foundations of machine logic |
| `tools` | Reusable scripts: the tail checker and the package tool (written by the machine, author_type AI); `t2/`, the reference reader and tests of the specification (HY) |
| `knopf` | Knopf 3.0, the last edition for TiddlyWiki 5.x: package, install notes, screenshots |
| `pages` | The web page https://luckyguy.codeberg.page/NotizBuch/ (Codeberg Pages): the showcase of the notebook (`index.html`), the empty clone in English and German (`empty-en.html`, `empty-de.html`), its `llms.txt`, and the German page of the Prototype Fund application (`bewerbung-de.html`, ‡ machine translation); built from `notebook/` |

The tag `pf-2026-submitted` marks the state of `main` when the Prototype Fund application was submitted (commit e6fc5f7, 26.11.2026, 00:41 Berlin time); at that time the ESP32 materials were in the folder `NB-esp32/` of `main`, and the scripts in `tools/`. The tag `slmwiki-first-mention` marks the first commit that names SlmWiki (commit 3536e5e, 24.11.2026).

## Names

Notizbuch and SlmWiki share one core. SlmWiki is its machine-first surface with minimum presentation; Notizbuch is the same core with layers for people (CSS, themes, panels, templates).

## Layers, names and versions

The project is built in layers, and each layer has its own version. This is the reason for two kinds of confusion that a reader will meet in the files: the same notebook appears under different names, and the version numbers do not run in one line.

**Layers.**
- The **core** holds the data and the rules: the atomic packet `Id(a;b;c+t)`, the tail, the checksum, the log.
- The **logic** is what the interface does on top of the core: which actions exist, how a record is created, searched, linked.
- The **design** is how that looks and feels: shapes, themes, palettes, sizes, sides for the left or right hand.

Core, logic and design are versioned separately (in the files: `vL` for logic, `vD` for design, and the core has its own number). A new theme raises only the design number; a new action raises only the logic number; a change of the packet rules raises the core number. Example: the prototype `history/Notebook_OnePearl_v0.1.html` is logic 0.1 and design 0.1; the last TiddlyWiki edition of Knopf (branch `knopf`) is logic 3.0 and design 3.0, while the core was already further on.

**How the layers fit together.** According to the author's experience of the builds, integrating the layers and separating them again goes through without pain: no errors have come from it. Only minor friction appears when logic is merged. This is expected: the logic works at the joint between the system and the content, and that joint is the machine's area of responsibility. Each agent that takes part in a build (the models used as tools) has its own personal approach to that joint, so the same step can look slightly different depending on who did it; the tails and checksums make such differences visible instead of hiding them.

**Why the names differ.** One core is shown through different surfaces, and each surface got its own name at the time it was made: SlmWiki (the machine-first surface), Notizbuch (the same core with layers for people), the button Knopf, the prototype OnePearl, and the `NB-` prefix for shared concepts (NB-gateway, NB-server, NB-taker, NB-logs, NB-esp32). They are views of one structure, not separate products. In older files the notebook is still called by the name it had then; those files are kept unchanged as history.

**Why the versions differ.** A version number in a file name or title (`v0.1`, `3.0`) belongs to one layer, not to the project as a whole. The `ver` in a `.t.md` tail is a third, unrelated counter: how many times that one file was changed, linked by `prev` and `chk` (see File format). The index `INDEX.t.json` has its own `ver` too. When two numbers look contradictory, check which layer each belongs to.


## File format

A `.t.md` file is ordinary Markdown with a one-line tail at the end: `<!--{"d2":[…],"d3":[…],"T":{…}}-->`. `d2` are links, `d3` are tags, `T` holds version, time, owner and `chk`. The file reads in any editor or browser, without a server. NotizBuch is not a new file format: it extends Markdown.

`chk` = `sha256:` + the first 16 hex digits (upper case) of SHA-256 over the JSON `{id, title, tags, content, links}`: `id` is the file name without `.t.md`, `title` is `T.title`, `tags` is `d3`, `content` is the text up to the line break before the tail, `links` is `d2`, sorted (as the core does; from 3 Dec 2026); keys in exactly this order (not sorted), no spaces, UTF-8. The full description of the format family is `docs/spec/SPEC-T-FORMATS-v0.t.md`. `chk` shows that the file arrived whole; it is an integrity check, not a signature and not protection against forgery. Check every tail with `python3 tools/tmd.py check $(find . -name '*.md')` (Python 3, standard library only; the script is in branch `tools`). Older sums (links not sorted: `fmt: 1`; before 25 Nov 2026 the keys sorted) are accepted as a dialect for backward compatibility; readers rewrite nothing, a new version is written by the new rules.

A `.t.json` package carries many notes (a few, or a hundred) in one JSON file. Its tail, the last members of the file, says who built it, from which sources and which notes it carries; one checksum seals the whole package, and every note keeps its own tail. See `PACK.t.md`; build and check with `tools/pack.py` (branch `tools`).

In tails, `T.owner` says whose record it is: the author (`AL` = A. Lunev, or `HUMAN` in older tails); `SLM`, the machine, only for files built by a script, such as the index. A machine that edits a record never becomes its owner: its edit is recorded in `edited_by`. The copyright block's `author_type` says where the text comes from: HU human, HY human and AI together, AI machine. HY can change to HU after the author's own edits.

## Avatar

![Avatar](SO_avatar_1024.jpg)

Visualisierung nach dem mathematischen Modell „Compound of 3 Tetrahedra“ (UC23), University of Toronto Scientific Instruments Collection, Inv.-Nr. 2016.mat.11, Coxeter Collection; Hersteller unbekannt. Visualisierung: A. Lunev, CC-BY-4.0. Quelle: https://utsic.utoronto.ca/wpm_instrument/mathematical-model-compound-of-3-tetrahedra/

## Copyright

Atomic copyright by part: SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, CONTENT CC-BY-4.0 (see `ORIGIN.t.md`); the notebook application adds TAIL MIT (`notebook/README.md`); the author is recorded in `ORIGIN.t.md`. 金标准·✶ is the historical base: it never changes, and backward-compatible checks are made against it. Schema: `copyright-atom.schema.json`; full licence texts: `LICENSES/`. Names and marks (Notizbuch, SlmWiki, Knopf, NB-) are not licensed.

Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy). Entries and code marked ‡ were made by the machine (Claude, author_type AI) at the author's request.
<!--{"d2": ["NB-KOOFR-INDEX", "COMPLIANCE", "PARADOX-EN", "GLOSSARY", "ATOM", "PACK", "JRN-GRANT"], "d3": ["readme", "en"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "Notizbuch: open materials", "ver": 23, "mod": "20261208194137000", "chk": "sha256:7A8C5A124D49D75F", "prev": "sha256:D498ED201F415778", "edited_by": "SLM"}}-->
