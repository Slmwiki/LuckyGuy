# Notizbuch: open materials

Supplementary materials for the Prototype Fund application "Notizbuch – a personal notebook in one local file" (round 03, line Innovation). The same folder is shared on Koofr (https://k00.fr/zmw8wn7q) and in the repository https://codeberg.org/LuckyGuy/NotizBuch.

**What is not here yet.** The notebook application itself is not published at this stage. `history/Notebook_OnePearl_v0.1.html` is the first design prototype with minimal logic, kept unchanged as a historical document.

For machines: start with `INDEX.t.json`. It lists every file with path, size, sha256, version and the checksum `chk` from its tail. `INDEX.t.md` is the same table for people. The sha256 is taken over the whole file as stored in the repository (raw bytes, lower-case hex). To verify every file at once: `sha256sum -c SHA256SUMS`. Download files raw (git clone or the "Raw" link), not as rendered text: rendering changes bytes.

## Reading order

1. `PARADOX-EN.t.md` – the idea: why an object loses its properties when it moves between systems.
2. `NB-esp32/ATOM.t.md` – the atomic packet `Id(a;b;c+t)` and the atomic copyright (Russian, with an English section "How It Works").
3. `NB-esp32/` – the lowest level: ESP32 gateway script, simulated gateway test, comparison with Zigbee, code provenance.
4. `JRN-GRANT.t.md` – the application journal (Russian): dated entries, versions linked by checksums. This is also the planned form of progress reports.

## Contents

| Path | What it is | Language |
| --- | --- | --- |
| `README.t.md`, `README-RU.t.md` | This description | en, ru |
| `PARADOX-EN.t.md`, `PARADOX.t.md` | Note "The Data Representation Paradox" | en, ru |
| `JRN-GRANT.t.md` | Grant application journal; entries marked ‡ were written by the machine | ru |
| `NB-esp32/` | Atomic packet, ESP32 gateway (MicroPython, host tests), simulation, Zigbee comparison, provenance report, licence texts | mostly ru, code en |
| `history/Notebook_OnePearl_v0.1.html` | First design prototype with minimal logic; historical, not edited | ru (interface) |
| `SO_avatar_1024.jpg` | Project avatar (caption below) | – |
| `INDEX.t.json`, `INDEX.t.md` | ‡ Index of the folder, built by script | ru, json |

English versions of the Russian files are in progress; they will be added next to the originals with the suffix `-EN`.

## File format

A `.t.md` file is ordinary Markdown with a one-line tail at the end: `<!--{"d2":[…],"d3":[…],"T":{…}}-->`. `d2` are links, `d3` are tags, `T` holds version, time, owner and `chk`. The file reads in any editor or browser, without a server.

`chk` = `sha256:` + the first 16 hex digits (upper case) of SHA-256 over the JSON `{id, title, tags, content, links}`: `id` is the file name without `.t.md`, `title` is `T.title`, `tags` is `d3`, `content` is the text up to the line break before the tail, `links` is `d2`; keys sorted, no spaces, UTF-8. `chk` shows that the file arrived whole; it is not an author's signature.

In tails, `T.owner` says whose record it is (HUMAN or SLM, the machine). The copyright block's `author_type` says where the text comes from: HU human, HY human and AI together, AI machine. HY can change to HU after the author's own edits.

## Avatar

![Avatar](SO_avatar_1024.jpg)

Visualisierung nach dem mathematischen Modell „Compound of 3 Tetrahedra“ (UC23), University of Toronto Scientific Instruments Collection, Inv.-Nr. 2016.mat.11, Coxeter Collection; Hersteller unbekannt. Visualisierung: A. Lunev, CC-BY-4.0. Quelle: https://utsic.utoronto.ca/wpm_instrument/mathematical-model-compound-of-3-tetrahedra/

## Copyright

Atomic copyright by part: SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT CC-BY-4.0, TDM EXPLICIT_ATTRIBUTION, origin SOLOMON. Schema: `NB-esp32/copyright-atom.schema.json`; full licence texts: `NB-esp32/LICENSES/`. Names and marks (Notizbuch, SlmWiki, Knopf, NB-) are not licensed.

Copyright (c) 2026 A. Lunev. Entries and code marked ‡ were made by the machine (Claude, author_type AI) at the author's request.
<!--{"d2": ["README-RU", "NB-KOOFR-INDEX", "PARADOX-EN", "ATOM", "JRN-GRANT"], "d3": ["readme", "en"], "T": {"owner": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 1, "lang": "en", "title": "Notizbuch: open materials", "ver": 4, "mod": "20261125002427000", "chk": "sha256:5480762C72E3794D", "prev": "sha256:0A240FBE4CB815E8"}}-->
