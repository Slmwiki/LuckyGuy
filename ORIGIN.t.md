# ORIGIN: the author of the atomic packet

Status: public edition of ORIGIN (the full record is kept in the closed section). Immutable once accepted (append-only); a correction is a new record that links to this one.

## Author
- Original author: A. Lunev (HUMAN). Mark: SOLOMON, 金符人, Grobleen; ✶; #A57C12.
- Rights holder: the author. A licence grants the right to use; it does not transfer authorship (DE § 13 UrhG).
- Three concepts, kept apart: authorship (who created), rights holding (who holds the economic rights), licensing (how others may use).

## Original works
PROTOCOL; ATOMIC PACKET Id(a;b;c+t); ATOMIC STRUCTURE; FORMAT (.t.md and the .t family);
PRIMITIVES: the library of interface primitives and the method: a model only chooses from the closed set, a script draws from the library.

## Parts (the repository is being split)
- esp32: the lower level, sensor to ESP32 gateway.
- Knopf: the button and its primitives.
- Notizbuch (FOSS): the open notebook, the part of the grant.
- SlmWiki: the place where language models and the human work together, as it grew historically. Closed for now (§) until it is put in order; its licence is chosen when it opens.
In the repository the parts are branches: main (Notizbuch and the specification of the formats), esp32, knopf, slmwiki (open base: constitution, papers), tools, pages.
Every part keeps this ORIGIN as its start; each part's own licence is in its own NOTICE and in the tails of its files.

## Licences
- SCRIPT (code): Apache-2.0
- PROTOCOL (specification text): MIT
- FORMAT (specification text): MIT
- TAIL (the tail of a record, as in the notebook application): MIT, as stated in `notebook/README.md`
- CONTENT (the author's own texts: specifications, ORIGIN, documentation): CC-BY-4.0
- Records written by other people belong to their authors (owner of each record); they choose their own licence in their own tail.
- The tail is open: every extension carries its own licence in its own tail. Nothing is inherited implicitly.
- Every copy of the code or the specification keeps the notice "Original Author: A. Lunev (SOLOMON), see ORIGIN" (MIT notice, Apache NOTICE, CC-BY attribution).

## Names
- SlmWiki: the place where human and machine work together (machine-first). Internal use since 2026-11-10; first public mention 2026-11-24 10:55 Berlin, Codeberg LuckyGuy/NotizBuch, commit 3536e5e "Initial import", file JRN-GRANT.t.md; tag slmwiki-first-mention (https://codeberg.org/LuckyGuy/NotizBuch/src/tag/slmwiki-first-mention).
- Notizbuch: the same core with layers for human comfort.

## Evidence
| date | what | where | strength |
|---|---|---|---|
| 2024-04-12 | seal and seal terms dated 2024-04-12 (SlmWiki-seal-2024-04-12.jpg; 金符人-seal-terms-2024-04-12.html), with the drafts of the evolution of SlmWiki | history/, Koofr | the date rests on the mark inside the documents; what they show: [to be stated by the author] |
| 2026-12-03 10:29:20 GMT | the list of SHA-256 sums of the 14 files of history/ (SHA256-2024.txt, sha256 13be75ed537ed92a9d3368814835ef1249a714529aa4cc387be322806e009a0c) existed no later than this time | FreeTSA RFC 3161, serial 0x0B0135EF, Verification: OK; OpenTimestamps pending | third-party time; proves the files are unchanged since this time, not their 2024 date |
| 2026-05-03 | the primitives matrix of the button ☯ (жжпримитив.html, 3.68 KB) | the author's phone, Download/ | date set by the device; unchanged since 2026-12-03 10:29:20 GMT (in the FreeTSA-stamped list) |
| 2026-11-10 | earliest SlmWiki records (P-SLM; PACKET-SPECv3 2026-11-11) | the author's files | dates set by the author |
| 2026-11-17 | Appendix E, Perspectives of SlmWiki Evolution: the author's text; a model wrote itself in as author, corrected | corrected edition: commit 82832191ecca3dfc641c96fd6693ec0404365fb3, tag appendix-e-v3, https://codeberg.org/LuckyGuy/NotizBuch/src/commit/82832191ecca3dfc641c96fd6693ec0404365fb3/docs/appendix-e/APPENDIX-E.t.html; original as received: sha256 7c24c565369fc2bb9c2424c0216e562a189161023270b3365e3faf5683945061 | third-party date of the commit; authorship by the author's word (APPENDIX-E-AUTHORSHIP) |
| 2026-11-24 | first public commit | Codeberg | third-party date |

## Not covered
The format and the protocol as ideas are not protected by copyright (CJEU C-406/10); only their texts and the code are. Names are protected separately (Werktitel, trademark). Questions for a lawyer, not legal advice.
<!--{"d2": ["SPEC-T-FORMATS-v0", "APPENDIX-E"], "d3": ["©", "○"], "COPYRIGHT": {"PROJECT": "Notizbuch", "KIND": "FOSS", "SCRIPT": "Apache-2.0", "PROTOCOL": "MIT", "FORMAT": "MIT", "CONTENT": "CC-BY-4.0", "T": {"origin": "SOLOMON, 金符人, Grobleen; ✶; #A57C12", "author_type": "HUMAN", "inheritance": "EXPLICIT"}}, "T": {"ver": 3, "mod": "20261208194137000", "chk": "sha256:41B1C9A92755319D", "fmt": 2, "owner": "AL", "src": "HY", "lic": "CC-BY-4.0", "copy": "(c) 2026 A. Lunev", "title": "ORIGIN: the author of the atomic packet (public edition)", "prev": "sha256:2F8D896181A3BE88"}}-->
