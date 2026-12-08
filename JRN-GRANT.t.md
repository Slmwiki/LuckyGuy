# Journal: grant applications

| Field | Value |
| --- | --- |
| Key | JRN-GRANT |
| Kind | grant |
| Owner | Andrea |
| Stage | active |
| Time of entries | Berlin, UTC+1; ‡ (U+2021): the entry and its time were set by the machine (Claude); highlighted in colour in documents |
| Opened | 2026-11-23 |
| Language | English translation of the Russian journal, 25.11.2026 (‡); entries are translated, not rewritten |

## Scientific interest and applied solution

**Scientific interest:** non-Cartesian and hexagonal lattices as a basis for representing, addressing and processing data. The mathematical core is the triangular lattice A₂ and the Eisenstein integers. In detail: the scientific development journal JNR-HEX, revision 2.0.

**Applied solution:** SlmWiki, a notebook in one self-contained HTML file. The data stays with the person and can be moved anywhere; AI works under the person's control. This journal is kept in the SlmWiki format too. In detail: card GRANT-C1-SLM-CORE.

## Goal

Get funding to continue work on SlmWiki and on the research. The goal is reached when at least one application is submitted and a fund has answered.

## Roadmap

| Milestone | Date | Stage | Condition for the next step |
| --- | --- | --- | --- |
| Decision to apply | 2026-11-23 | done | accepted by the owner |
| Card 1 (SlmWiki core) prepared for the application | 2026-11-23 | done | document created |
| Programme calendar checked | 2026-11-23 | done | dates checked against official pages |
| Prototype Fund online form | 2026-11-30 | plan | eligibility confirmed (residence in Germany, freelance) |
| NLnet application, open call: NB-esp32 (separate application) | 2027-01-03, 12:00 | plan | English text ready |
| Prototype Fund answer, start of funding | 2027-06-01 (programme start) | — | shortlist, jury, workshop |

## ToDo

- [ ] Confirm eligibility for the Prototype Fund (residence, freelancer status) — Andrea — by 2026-11-25
- [ ] Choose the line or focus in the form on the submission portal — Andrea — by 2026-11-25
- [x] T.origin: SOLOMON (24.11, 11:06)
- [x] English version of the Prototype Fund form — approved 24.11, 11:34
- [ ] Final check (links, table in item 11, Koofr folder) — 2026-11-28
- [ ] Submission on the portal — Andrea — 2026-11-29
- [x] Author and licence headers in gw_sim.py and run_tests.py
- [ ] OnePearl licence — Andrea
- [ ] Fill in the Prototype Fund online form based on Card 1 — by 2026-11-29
- [ ] Check the amount for a single developer on prototypefund.de (€47,500 or €79,000)
- [ ] Set the budget: replacing the work computer and working time
- [ ] Prepare the English version for NLnet — by 2027-01-03
- [ ] (postponed) Scope of the MIT licence — after submission
- [ ] Put ATOM.t.md and materials into the shared Koofr folder — Andrea (link given 24.11: https://k00.fr/zmw8wn7q)
- [ ] Ask the fund about the format of taking part in programme events (whether online participation is possible)

## Entries

### 2026-11-22

- --:-- · event · The work computer broke down. Work on the project stopped. · from the owner's words

### 2026-11-23

- --:-- · decision · The owner decided to apply for a grant: funds are needed to continue the work. · from the owner's words
- ‡ 11:33 · task · Started preparing Card 1 "SlmWiki: core" as a document for the application. · card GRANT-C1-SLM-CORE
- 11:34 · material · Three uploads to Codeberg in two days; the .t.md format keeps its own version history (ver, chk, prev in the tail), so changes are easy to trace. · owner
- ‡ 11:36 · check · Codeberg LuckyGuy/NotizBuch, via the API: 3536e5e (24.11 10:55, first import) → 3a06c1e (25.11 00:30, index v13) → eaadb37 (25.11 11:32, index v19: "who owns what", OPT_OUT under Art. 4 DSM, T.origin). Three commits, linear history: the parent of each is the previous one. · https://codeberg.org/LuckyGuy/NotizBuch
- ‡ 11:38 · event · The "Scientific development journal", revision 2.0 of 2026-11-21, restored and entered as record JNR-HEX without edits. · event log L-2026-11-23
- 11:43 · programme · Received an overview of grant programmes on three levels (Hamburg, Germany, EU). · owner's overview
- ‡ ≈11:50 · deadline · Deadlines checked on official pages. Prototype Fund: until 2026-11-30. NGI Zero Commons Fund closed since 2026-06-01; NLnet open call: until 2027-01-03, 12:00 CET. · bewerben.prototypefund.de, nlnet.nl
- 11:55 · decision · The journal is kept by one template and shown to sponsors as an example of documentation and reporting. · owner
- ‡ 12:15 · idea · The note "The Data Representation Paradox" (PARADOX) completed: why an object loses its properties when it is moved, and how the SlmWiki tail solves this. · record PARADOX
- 12:18 · decision · The English version of the note (PARADOX-EN) is included in the application materials. · owner
- 12:25 · decision · "Protection against oblivion" built into the core returned to Card 1: appending instead of overwriting, deletion as a mark, archive on save, handoff. Open question: how this fits the right to erasure (GDPR Art. 17). · Card 1, owner
- 12:27 · clarification of 12:25 · The GDPR Art. 17 question is closed: the right to be forgotten is built into the core through encryption with a key; deleting the key makes the data inaccessible (crypto-shredding). The mechanism must be described in Card 1. · owner
- 12:29 · decision · The foundation entered into Card 1: every change is a posting. The personal level is like bookkeeping, with key encryption. The commercial level is like banking, with confirmation of changes and a higher level of encryption. · owner
- 12:31 · clarification of 12:29 · The focus of the application is the personal level: private individuals and personal data. Encryption: a short key in the children's notebook (learning to handle personal data), a full key in Root mode. The commercial level was not built; it is an applied development on the same foundation. · owner
- ‡ 12:38 · submission · Started a draft of the Prototype Fund online form in Russian, without fitting it to the limits. The form of Jahrgang 03 is visible only after login; the fields were taken from the official guide (Jahrgang 1, 11.2024). · prototypefund.de
- 12:39 · decision · Entries made by the machine are marked with ‡ before the time. · owner
- 12:44 · clarification of 12:39 · The machine bookmark sign is ‡ (U+2021) instead of 🔖; in documents it is highlighted in colour. Replaced in all entries. · owner
- 13:50 · decision · The licence is MIT. What exactly falls under MIT is to be agreed later. · owner
- 14:05 · decision · NB-esp32 is submitted as a separate application to the NLnet open call (until 2027-01-03, 12:00 CET, in English). In the Prototype Fund (until 2026-11-30) the ESP32 is only mentioned inside Card 1. · owner; reasoning: card NB-esp32
- 14:05 · decision · The atomic structure is approved as presented; the scope of MIT and the wording will be polished. · owner
- 14:05 · decision · ATOM.t.md will be kept in a public folder on Koofr (a European cloud storage, short link). Links to Google Drive are not acceptable in the application. The owner will give the link. · owner
- ‡ 14:06 · event · The decisions of 14:05 entered into the journal and the grant calendar. · event log L-2026-11-23
- 14:12 · deadline · Prototype Fund conditions checked: residence in Germany confirmed, no legal entity required. Open question: freelancer or self-employed status, whether it is needed at submission or by the start on 2027-06-01; check in the fund's FAQ. · owner; StartHub Hessen
- 14:20 · decision · Work on the ESP32 and the atomic level is finished; this is the base we start from. Back to Card 1 (SlmWiki). · owner
- ‡ 14:22 · task · Card 1 updated: section "Base: the atomic packet" (Id(a;b;c+t), ESP32 as the lowest level, ATOM.t.md), the NB- language, MIT licence, fund and deadline, the related NB-esp32 application. · Card 1, ATOM.t.md
- 14:22 · decision · The question of the scope of the MIT licence is postponed; until publication the document stays in the Koofr folder. Priority: submitting on time. · owner
- ‡ 14:23 · submission · The form draft brought down to submission: marked what is ready now, and a short list of what only the owner can give. · Prototype Fund form draft
- 14:27 · decision · The subject of the Prototype Fund application is Notizbuch: one local file, moved between computer, phone and tablet, without a network and without a required model. SlmWiki (models, home network) is a separate line, in this application only as development. The English text has two German words, one of them Notizbuch. · owner
- ‡ 14:28 · task · Card 1 and the form draft rewritten for Notizbuch in one pass; SlmWiki moved to the Second Stage. · Card 1, form draft
- 14:54 · material · The owner sent a fragment of correspondence about the "paradox of the square civilisation" and the "imitation tax" as the motivation for the scientific interest in non-Cartesian structures. The wording was reconstructed; the historical explanation needs sources. · owner's correspondence, 19 and 21.11.2026
- ‡ 14:56 · task · Section "History and motivation" added to Card 1 (dates only from project materials, the paradox as the author's hypothesis); item 17 updated in the form draft. · Card 1, form draft
- ‡ 15:44 · clarification of ‡ 14:56 · Added to the chronology of Card 1: 18.11.2026 around 20:36 (the hexagon idea recorded) and 22.11.2026 12:17:59–12:20:46 (vL1.3 built, 65 of 65 checks, jsdom only). The entry about the computer failure on 22.11 left as is. The status of vL1.3 corrected in Card 1 and in the form (items 9, 13): it is a built version, not a next goal. · GRANT-C5-HEX, GRANT-C3-INTEGRATION
- 15:50 · material · The owner sent the atomic copyright: SCRIPT Apache-2.0, FORMAT and PROTOCOL CC-BY-4.0, in T: origin=SOLOMON, author_type=HU, inheritance=EXPLICIT. The choice between MIT and Apache-2.0 for code is not closed. · owner
- ‡ 15:50 · task · The copyright block entered word for word into Card 1 as "licensing by part"; the licence field in the form was not changed until the owner's decision. · Card 1
- 15:57 · material · The owner: the idea was worked on for a very long time, perhaps decades (to be confirmed by dates); working with TiddlyWiki 5.1.x was impossible, so control was moved to a button on top of the notebook. The owner will restore the dates of the break with TiddlyWiki from file creation dates. · owner
- ‡ 15:58 · task · TiddlyWiki as the ancestor and the differences of Notizbuch added to Card 1 ("History and motivation") and to item 11 of the form, from project materials; "decades" only as the author's words. · Card 1, form draft
- 16:01 · material · The owner passed on the working notes EVOLUTION-OF-SLMWIKI (revisions 2 and 3): 14.11 19:11 the direction of evolution recorded; 16.11 the rule of hexagonal layout, Knopf as a bridge to VR. · EVOLUTION-OF-SLMWIKI
- ‡ 16:02 · task · The dates 14.11 and 16.11 entered into the chronology of Card 1 and item 17 of the form; the 16.11 / 18.11 difference about the hexagon left to the owner. References checked: Hales 2001 and Bouwman–Brumby 2020 confirmed (the Hales DOI in the note is wrong); PNAS 2022: the article exists, authors not checked; Mindtrek 2024 not checked. · doi.org, UCL Discovery, NASA ADS
- 16:10 · material · The owner: the approximate moment of leaving TiddlyWiki is around 01.11.2026; the Knopf button already was a TiddlyWiki plugin (47 records $:/knopf/…, tag $:/knopf/action-button, 1 November 2026, 22:00). · owner's screenshots, history/TW-*
- ‡ 16:11 · task · The date entered into the chronology of Card 1 and item 17 of the form as "about, by the record's tag"; "decades" stay the author's words to be confirmed. · Card 1, form draft
- 16:18 · material · The owner passed on Notebook_OnePearl_v0.1.html: "on this day we built the first notebook as an isolated one". The day is not named; the file has no build date. · history/Notebook_OnePearl_v0.1.html
- ‡ 16:19 · task · A line "first isolated notebook, one file (OnePearl v0.1)" with the date "not confirmed" entered into the chronology of Card 1 and item 17 of the form. · Card 1, form draft
- 16:21 · clarification of 16:18 · End of October 2026: the decision to leave TiddlyWiki completely and the start of moving to the Knopf button as a separate web application. 01.11.2026: the project took shape as the independent notebook Notizbuch. OnePearl v0.1 is only a design variant, not the first build; work went on earlier. SlmWiki as a shared environment of human and machine: "probably 2–3 years". · owner
- ‡ 16:22 · task · The chronology of Card 1 and item 17 of the form corrected per 16:21; "decades" and "2–3 years" shown as the author's words; how to separate them the owner will clarify. · Card 1, form draft
- 16:24 · decision · The atomic copyright is three values (SCRIPT, FORMAT, PROTOCOL) plus a tail T with the authorship (origin SOLOMON). The author's name for the Copyright line was given by the owner. · owner
- ‡ 16:25 · task · The copyright structure entered into Card 1; the author's name into item 3 of the form. · Card 1, form draft
- 16:26 · clarification of 16:24 · The protocol is a fixed Apache-2.0; the format is the creative, most changeable place; the script for the atomic packet is not written yet, its licence is not set. · owner
- ‡ 16:27 · task · In Card 1 the script is marked as not yet written; milestone 6 "minimal script for the atomic packet" added to the form; in the licence item, the by-part decision is the owner's, MIT until then. · Card 1, form draft
- 16:41 · decision · Atomic copyright by part: SCRIPT MIT, FORMAT CC-BY-4.0 (the way of describing the packet is the author's proposal), PROTOCOL Apache-2.0; in the tail the author, identifier SOLOMON. The scope of MIT stays postponed. · owner

### 2026-11-24

- ‡ 01:01 · task · The decision of 16:41 entered into Card 1 (parameters, licensing by part) and into the Prototype Fund form (licence item, item 21); what the licence does not cover, by reference to ATOM.t.md. · Card 1, form draft
- 01:04 · material · The owner passed on Evolution_of_Core.t.md: core stages Mold → Moss → Coral → Titanium, without dates; in the file's copyright block SCRIPT=Apache-2.0, PROTOCOL=MIT, origin=金标准·✶, which differs from the decision of 23.11 16:41. · history/Evolution_of_Core.t.md
- ‡ 01:05 · task · The core stages entered into Card 1 and item 17 of the form without philosophy; the stage dates and the copyright difference passed to the owner. · Card 1, form draft
- 01:05 · decision · Clarification of 23.11 16:41 (replaces it): ©(SCRIPT = Apache-2.0; PROTOCOL = MIT; FORMAT = CC-BY-4.0 + 金标准·✶); TDM = EXPLICIT_ATTRIBUTION; author_type HU, AI, HY. Evolution_of_Core.t.md is correct. · owner; history/COPYRIGHT-atom.md
- ‡ 01:06 · task · The decision entered into Card 1 and the form (licence item, item 21). Open question: what goes into T.origin, SOLOMON (full block) or 金标准·✶ (short). · Card 1, form draft
- 01:16 · material · The owner: old documents (for example those marked 2024) are not updated or edited; they are historical evidence. The format mutates within strict limits, so old copyright blocks differ as expected. Documents can be traced, if with gaps, by key hashes; many old screenshots have survived. · owner
- ‡ 01:17 · task · A paragraph "Old evidence" added to Card 1; example: "Document with a seal", mark 12.04.2024 (by the mark in the document, not checked by hash). The old copyright is not carried into the application. · Card 1; history/SlmWiki-seal-2024-04-12.jpg
- 01:24 · decision · Back to submission: Notizbuch is submitted as a package that meets European norms and rules. · owner
- ‡ 01:25 · task · Card 1 and item 7 of the form checked against the thesis: the atomic copyright added as part of the package (TDM under Art. 4(3) of the DSM Directive, provenance HU/HY/AI, T.origin); compliance worded as a declared design, not a certification. · Card 1, form draft, ATOM.t.md
- 01:28 · decision · Who Notizbuch is for: a very broad group, from children to pensioners; for older people a disc layout (big buttons, minimal menu); for researchers a separate layer is possible; small businesses and freelancers without adaptation; the commercial sector is a separate direction, not part of this application, open to proposals. · owner
- ‡ 01:29 · task · Item 12 of the form and Card 1 filled in per 01:28; in milestone 5 the licence corrected to open licences by part. Next item: milestones (item 13). · Card 1, form draft
- 01:33 · clarification of 01:28 · Children and older people are one group: both have gaps in knowing the new laws and share one interface principle (big buttons, simple navigation, large type, short labels). · owner
- ‡ 01:33 · task · Item 12 and Card 1 brought down to one group; milestone 4 replaced by "simple interface for children and older people", the children's notebook is a teaching example inside it. · Card 1, form draft
- 01:35 · clarification · The ♡ layer reaching the model in the self adapter is intentional: it is a method of evaluating whether an LLM follows the rules or only pretends to. Not a defect. · owner
- ‡ 01:36 · task · Milestone 1 rewritten: formalise the LLM evaluation method via ♡ (protocol, criteria, telling following from imitation) and a switchable filter. In Card 1 and item 9 of the form ♡ is no longer described as a gap. · Card 1, form draft
- 01:37 · decision · Architecture: the model talks through a gateway; a script is responsible for the gateway; the gateway's behaviour, including ♡ passing, is set by the script. · owner
- ‡ 01:37 · task · The gateway principle entered into Card 1 (layers and rights) and item 8 of the form. · Card 1, form draft
- 01:39 · decision · Milestones 1–6 confirmed. Testing is small and informal, within the author's circle; there is no ready group of testers. · owner
- ‡ 01:40 · task · Milestones 2 and 4 corrected in the form and Card 1: testing within the author's circle, with parental consent and without personal data; recruiting a group is a budget item or a goal for the funder. · Card 1, form draft
- 01:41 · decision · Working hours in the application: 750 over 6 months. · owner
- ‡ 01:41 · task · 750 hours entered into item 16 of the form and the parameters of Card 1. · Card 1, form draft
- 01:43 · material · The owner gave a public Koofr folder for the application materials: https://k00.fr/zmw8wn7q; the owner will put the files there. · owner
- ‡ 01:43 · task · The link entered into items 5 and 10 of the form and into Card 1 (section "Base: the atomic packet"); the folder's content not checked before upload. · Card 1, form draft
- 01:46 · decision · Experience in the application consists of the evolution of the core, the evolution of the notebook and the paradox; scientific interest separately. A contact e-mail was given (form only). · owner
- ‡ 01:47 · task · Draft of item 15 (three points and scientific interest) composed from dates in the journal; e-mail entered into item 4. · form draft
- 01:49 · decision · Account name on the submission portal chosen; the draft of item 15 accepted. · owner
- ‡ 01:50 · task · Items 2 and 15 of the form filled in; contacts and experience closed. Open: application format (single or team, Second Stage, line) and T.origin. · form draft
- 01:52 · decision · The application is submitted alone; on the Second Stage and the line the owner asks for an opinion. · owner
- ‡ 01:54 · check · Prototype Fund FAQ: several applications with different ideas in one round are allowed; for the same idea on two lines no rule found. The Second Stage is ticked only in the original application and cannot be added later. Item 14 = alone. · prototypefund.de/en/faq, /en/apply
- 01:58 · goal · Goal: recognition of Notizbuch/SlmWiki as a format and protocol; the advantage is the combination of different properties in one node. · owner
- ‡ 01:59 · task · A comparison with similar solutions (TiddlyWiki, Obsidian/Logseq, Joplin, C2PA, TDMRep) and the wording "new is the combination of properties" added to item 11; the recognition goal entered into item 19. · form draft
- 02:02 · decision · Second Stage: yes ("if there is a beginning, there will be a continuation"). Reporting to the funder is kept in the same form as the application journal. · owner
- ‡ 02:03 · task · Item 18 = yes; in item 20 the Second Stage milestones and reporting in the form of the journal (dated entries, versions with a checksum, ‡, tracing by hashes). Open: line or focus on the portal, T.origin. · form draft
- 02:16 · decision · The journal is closed for today; the page goes to the Koofr folder as a reporting example. · owner
- ‡ 02:16 · summary · Summary of 24.11: chosen the atomic copyright (Apache-2.0 / MIT / CC-BY-4.0), the user groups, milestones 1–6, 750 hours, single applicant, Second Stage yes, reporting in the form of this journal; a comparison with similar solutions added. Personal details removed from the ToDo section. Open: line or focus in the portal form; T.origin (SOLOMON or 金标准·✶). · form draft, Card 1
- 02:25 · task · "Fill the gap": the ESP32 gateway script, author the model. · branch "Write the ESP32 gateway script"
- ‡ 02:30 · event · NB-esp32/script/ (MicroPython; nbgw.py, main.py, config.t, tests): 39/39 on the host (CPython), not run on an ESP32; Author Claude, author_type AI, SCRIPT Apache-2.0; ‡ the chk formula for a packet is a machine proposal. · NB-esp32/script/README.md
- 03:10 · task · Comparison with Zigbee, telemetry for security specialists. · branch "Compare the protocol with Zigbee"
- ‡ 03:13 · event · NB-esp32/ZIGBEE.t.md and script/sec_check.py: the gateway currently lets through replay, forgery with a recomputed chk, a foreign Id, chk:off over the wire, queue flooding; proposed ‡ T.sig, a counter T.n, a limit per sender; Bitkom: 48 % Smart Home (2025). · ZIGBEE.t.md
- 03:25 · task · Check the authorship of the scripts (models might have brought code from GitHub links). · branch "Check authorship and licences of the code"
- ‡ 03:30 · event · NB-esp32/PROVENANCE.t.md v1: no foreign headers or libraries, only stdlib and MicroPython (MIT). · PROVENANCE.t.md
- 03:32 · decision · Publication on Codeberg; run a wider check, including GitHub. · owner
- 03:38 · decision · Users of other tools keep using them; the interface of chat clients (for example DeepSeek chat-demo) is just one of the visualisation themes. Advantage: no tie to a particular provider or system. · owner
- ‡ 03:39 · task · The line "not tied to a provider" added to the table in item 11, the paragraph "Independence from the provider" to item 11 of the form and to Card 1 (after the gateway paragraph). No foreign theme code is copied; if borrowed, MIT attribution. The copy in koofr/ stays ver 46. · form draft, Card 1
- 03:39 · clarification of 03:38 · We do not build adapters for other systems ourselves, but we leave hooks in the core so that third-party developers can connect them without trouble; this is already laid into the gateway. · owner
- ‡ 03:40 · task · The paragraph "Hooks for third-party developers" added to item 11 and Card 1. Only what exists in the files is stated: configuration and extensions in the atom's tail, unknown keys are kept; the gateway configuration in config.t is changed by an NB-gw control atom; the checksum check sits in one function; an adapter to Matter/MQTT/Zigbee is described, not written. · ATOM.t.md, NB-esp32/script/README.md, nbgw.py
- 03:42 · decision · The author does not remember the original GitHub links; the network is allowed for the check. · owner
- ‡ 04:15 · event · PROVENANCE v2: Software Heritage, 8 files not found; 6 ESP-NOW gateway repositories on GitHub, 0 common lines; search over GitHub code not run (account not connected). · PROVENANCE.t.md
- 09:30 · decision · Old archives (before March 2026) are not brought up: the proof is the hashes. · owner
- 09:31 · material · Experience: when a TiddlyWiki node crashed, scattered notes could be put back together only by its own internal mechanisms, with problems on restart. In Notizbuch, if the server part fails, even without internet, the .t.md files are read by an ordinary browser. · owner
- ‡ 09:32 · task · The argument entered into item 11 (paragraph on TiddlyWiki and a table row) and Card 1 (paragraph "Experience of a server crash" after "Ancestor: TiddlyWiki"). · form draft, Card 1
- ‡ 09:33 · task · At the owner's request the journal is continued from the close of the day: entries 02:25–09:30 about the ESP32 work entered after the fact from branches and files; times 03:32, 03:42 and 09:30 from the owner's messages. Open (the author decides): author and licence headers in gw_sim.py and run_tests.py; the OnePearl licence; in svod.html PROTOCOL CC-BY-4.0 versus MIT (svod.html is not edited). · ESP32 branches, NB-esp32/
- --:-- · decision · The owner approved the author and licence headers in gw_sim.py and run_tests.py (comments only, logic unchanged). · from the owner's words, branch "Check authorship and licences of the code"
- ‡ 10:16 · event · PROVENANCE.t.md v3; the NotizBuch repository on Codeberg created (public, still empty), upload will go with a short-lived token. · PROVENANCE.t.md, branch "Check authorship and licences of the code"
- ≈10:55 · event · The code is published: https://codeberg.org/LuckyGuy/NotizBuch (public, commit 3536e5e, 29 files). · branch "Check authorship and licences of the code"
- ‡ 10:57 · task · The repository address entered into items 5 and 10 of the form and into Card 1 (for the Prototype Fund and NLnet), and into the application materials. · form draft, Card 1
- 11:01 · decision · The notebook and the Taker are not published for now; back to the applications. · owner
- ‡ 11:02 · plan · Plan until 30.11 proposed to the owner: line and origin, submission language, translation, illustrated instructions, budget, final check, submission. · application branch
- 11:06 · decision · T.origin = SOLOMON; the author will explain the origin of the second name later. The Prototype Fund application is submitted in English so it need not be rewritten for another project. · owner
- ‡ 11:06 · task · SOLOMON entered into Card 1 (full and short block); the English version of the form started. · Card 1, form draft
- ‡ 11:08 · task · The English version of the Prototype Fund form put together within the word limits (item 6: 99, item 9: 100, item 11: 97, item 17: 94); in items 13 and 19 illustrated instructions with characters; the German word Datenhoheit in item 7. Open: line or focus, who draws the pictures, budget. · https://claude.ai/artifact/CSkFaze7f2jUutAuJq5Kyr
- 11:12 · decision · The pictures for the instructions are drawn by a Meta AI agent; the owner leaves the choice of line to the recommendation. · owner
- ‡ 11:13 · check · Lines of round 03: Innovation (innovation in data security and software infrastructure), Up and Coming (projects by newcomers in the same areas), Resilienz (open alternatives to Big Tech). Recommended: Innovation, the application texts are written for it. Pictures: AI provenance in the tail; the service terms to be checked before an open release. · osb-alliance.de, 05.10.2026; esf.brandenburg.de, 12.10.2026
- 11:14 · decision · Second Stage topics: a FOSS application for Android with all the built-in functions of the notebook; hosting the notebook on a local network. · owner
- ‡ 11:15 · task · Items 19 and 20 rewritten in the Russian and English versions of the form: two topics plus a specification, trial use, presentation to the community, reporting in the form of the journal. · form draft (ru, en)
- 11:16 · clarification · Through the Android application the project will get many users and testers; this is exactly the task of the Second Stage. · owner
- 11:22 · decision · Application budget: €33,600. · owner
- ‡ 11:22 · task · The amount entered into the English version of the form; in item 19 "bring it to many users and testers". The English text posted in the branch for reading. · Prototype Fund application (EN)
- 11:34 · decision · The English text of the form is the working version, confirmed. It is the base for other applications: for each direction and each card we set accents and widen the concepts. · owner
- ‡ 11:34 · task · The document Prototype Fund application (EN) marked as the approved working version. Remaining: final check 28.11, submission 29.11. · https://claude.ai/artifact/CSkFaze7f2jUutAuJq5Kyr
- 11:43 · material · The owner passed on the file "金符人 · Lucky Guy: terms and seals" (mark in the text 12.04.2024): it explains 金符人, the person of the golden talisman, the personal seal 金·符·人·✶. The structure of the Koofr folder: the owner will think it over. · history/金符人-seal-terms-2024-04-12.html
- ‡ 11:45 · check · The file kept without edits, SHA-256 a46891a5…4f723f3. The file's script rewrites the date in a meta tag on opening, so the evidence is the hash and the place of storage, not the date on the page. · history/
- 11:44 · event · The frozen (titanium) core stayed in the archives on the broken computer; it can be recovered after moving the hard disk. · owner
- 11:46 · clarification · Work on the problem since 2024: the author's words; there are no direct hashes now, many indirect signs. Objectively the present core has been taking shape since about the end of October 2026. · owner
- ‡ 11:46 · task · Item 17 of the English version: the first sentence in the first person, "worked on this problem since 2024; the current core took shape in late October 2026"; item 15 keeps only dates with sources. · Prototype Fund application (EN)
- 11:48 · clarification · The present core is not new but the latest assembly on the author's packet Id(a;b;c+t) (key, three values, tail); during the assembly 2–3 separations were made, the core was cleaned of what had stuck to it. · owner
- ‡ 11:48 · task · Item 15 of the English version, "Evolution of the core": "not a new start but the latest assembly built on my packet Id(a;b;c+t)… two or three separations". Confirmed by files: the packet format [a(d1)(d2)(d3+T)] in Card 1 and the d2/d3/T tail in files before 23.11; the stages: Evolution_of_Core; 14.11: integration of Knopf, CoRAGos, Malachite not complete; 22.11: the Takeroshi layer moved into the core (vL1.3). Hashes of the vL1.1/vL1.3 builds not taken: the build files are not in the project. · history/, Card 1, Card 3
- 11:56 · decision · The application intentionally uses one of the first logic builds (vL1.x): simple and stable, the functions already laid in. Later core builds are closed and not published. · owner
- ‡ 11:57 · task · The numbers in the application stay vL1.1 and vL1.3; the internal version overview moved from history/ to a closed folder and is not published. · internal/
- 11:57 · clarification of 11:56 · Higher versions may and should be mentioned: this is the work process and many iterations. The task is to take the best of the advanced versions and integrate it into the old simple one, checking each integration. Only closed builds and sections for internal use are not published. · owner
- ‡ 11:58 · task · English version: item 9, the simple base vL1.1/vL1.3 and the advanced core line up to vL3.7 (21.11.2026), the best moved onto the simple base; item 13, milestone 5, moving with a check of each integration and an open release; item 15, "the advanced line reached vL3.7 through many iterations". Limits: item 9, 99 words; item 13, 100 words. The internal version overview is not published. · Prototype Fund application (EN)
- 17:45 · decision · Put the application into one zip for friends: to judge its logic from a human point of view. Final check 28.11, submission 29.11. · owner
- ‡ 17:46 · task · share/Notizbuch-PF-application-reading-copy.zip built (7 files: reading order, application EN, Card 1, ATOM, PARADOX-EN, repository README, glossary); without code, contacts or personal details. SHA-256 99186CD5395DB42C… · share/
- 19:41 · decision · First sentence of item 17: working on the problem since 2024; core 3.0 since spring 2026; mandatory document hashes since October 2026. · owner
- ‡ 19:41 · task · Item 17 of the English version: "I have worked on this problem since 2024; core 3.0 began in spring 2026, with mandatory document hashes since October 2026." Exactly 100 words. The copy for friends (share/) was built before this edit. · Prototype Fund application (EN)
- ‡ 19:42 · task · The copy for friends rebuilt with the new sentence in item 17 and a fresh README; the same exclusions. SHA-256 89D8F1F200E7CFAF… · share/Notizbuch-PF-application-reading-copy.zip
- 19:44 · decision · New milestone 6 in item 13 accepted: "Packet parser in the notebook, compatible with the existing ESP32 gateway"; remove the final full stop. · owner
- ‡ 19:45 · task · Item 13 of the English version updated: milestone 6 replaced, milestones 1, 2 and the journal line shortened, the final full stop removed. 98 words counted by spaces; punctuation does not change the word count. The copy for friends (share/) was built before this edit. · Prototype Fund application (EN)
- ‡ 19:47 · task · The copy for friends share/Notizbuch-PF-application-reading-copy.zip rebuilt with the new item 13 (milestone 6, no final full stop); the same exclusions. SHA-256 6723382FE6574D5C… · share/

### 2026-11-25
- 00:10 · material · A note from the core/review branch: Koofr and Mistral's cold reading (20261125-grant-koofr-mistral.t.md, chk B930F68B79F1CF45 checked). · owner
- ‡ 00:13 · task · A copy of the note kept in claude/. The file nlnet/NLNET-notes.t.md assembled: a JSON-LD/RDF paragraph (marked "Hypothesis"), the PARADOX §4 criterion as an evaluation protocol, Mistral's reading as one run of one model. A check of the "hash-linked" wording in the application and Card 1 sent to the owner for decision; no edits made. · nlnet/
- 00:14 · material · The notebook connected to core L1 as an exercise in backward compatibility: it went almost without conflicts; the chk dispute is a dialect of our own recipe from half a year ago, not a defect. Expectation: errors will decrease as the format and protocol are refined. · owner
- 00:20 · decision · Nothing has been submitted yet: the sums can be recomputed and new packages issued; all application files to be converted to .t.md. · owner
- ‡ 00:25 · task · One chk recipe = the core recipe: keys in the order id, title, tags, content, links, not sorted (tools/tmd.py; check: python3 tools/tmd.py check FILE). Tails of journal/, NB-esp32/, atom/, nlnet/ recomputed; ver +1, T.prev of this version is the sum in the old dialect (sort_keys), before it the chain is as before, entry texts unchanged. GLOSSARY and internal/STATE got tails. Not touched: koofr/ (Koofr branch), primitives/, history/ (old documents), JNR-HEX.t.json (its own recipe). · tools/tmd.py
- ‡ 00:27 · task · The copy for friends share/Notizbuch-PF-application-reading-copy.zip rebuilt: 7 .t.md files with tails (00-READ-ME-FIRST, 01-Application-EN, 02-Card1-core-RU, 05-README-repository, ATOM, GLOSSARY, PARADOX-EN); ATOM current, origin SOLOMON (the previous archive held the old ATOM). The unpacked archive checked with tmd.py check: 7 of 7 OK. SHA-256 3C4DF960D38C6D69… · share/
- ‡ 00:30 · publication · Codeberg LuckyGuy/NotizBuch updated to commit 3a06c1e (index v13: core chk recipe, README.t.md tails, SHA256SUMS, OnePearl v0.1). Checked by the Koofr branch on a fresh clone: sha256sum -c SHA256SUMS, 29 of 29 OK, the repository matches koofr/ byte for byte. An external model's earlier complaint about the hashes came from its text extraction and the case of hex, not from the repository. · https://codeberg.org/LuckyGuy/NotizBuch
- 02:10 · material · A list of repository edits (legal and format review): INDEX.t.json invalid, OPT_OUT in ATOM narrowed to "commercial", T.origin const in the schema, owner of the README, AI Act Art. 50, Data Act "in the spirit", Bouwman & Brumby as a hypothesis, the terms SlmWiki/Notizbuch. · owner
- ‡ 02:12 · task · Wording rules entered into nlnet/NLNET-notes.t.md. For item 7 of the application a text proposed (172 words of 175); the edit after the owner's "yes". · nlnet/
- 11:14 · material · An external review, 8 recommendations (Art. 17, Data Act, TDMRep, AI Act, 金标准·✶, licence map, Bouwman & Brumby, Koofr); ownership model: content to the person, logs to the system, the system to the project, rights to the notebook to the user. · owner
- ‡ 11:16 · task · The review's sources checked. For item 8 a text proposed (174 of 175 words) with the ownership model and erasure by key; waiting for the owner on what is encrypted and with which algorithm. The licence map and the ownership model entered into nlnet/NLNET-notes.t.md. · nlnet/
- 11:17 · decision (leaning) · Base of the application: version 2.8 or the start of 3.1 (encryption is described there), remove outdated blocks. Ownership: the project is open source; a paragraph "who owns what" is needed as the first item before the copyright. · owner
- ‡ 11:20 · task · Builds 2.8/3.1 are not in the project; requested from the owner. A change of base touches items 9, 13 (milestone 5), 15. Draft paragraph "Who owns what" sent to the owner; place: the start of ATOM and the README (after "yes"). · owner
- 11:19 · decision · The paragraph "who owns what" accepted: the notebook follows the FOSS line, the author's copyright is kept. The licence of the notebook itself is an open question until the TiddlyWiki origin (BSD-3) is checked. · owner
- ‡ 11:23 · task · Section "Who owns what" inserted as the first item into atom/ATOM.t.md and NB-esp32/ATOM.t.md, with the decided licences SCRIPT/PROTOCOL/FORMAT. README and koofr/ copies: Koofr branch. · atom/ATOM.t.md
- 11:23 · material · Source of the encryption: SlmWiki_vL37_core.html (not published); the short key is for teaching children ("forgot the word, no access"), the basic key is longer, a commercial variant was not considered. · owner
- ‡ 11:40 · task · Checked against the file (module Crypto NB v0.1, draft): AES-256-GCM, AAD id+version, DEK wrapped for each holder, PBKDF2-SHA256 600,000 iterations, recovery code. Erasure by deleting the key was not found in the code; marked "Planned" in the application. Item 8 of the English version rewritten (171 of 175 words, ownership model in the Layers line), item 9: "including a draft encryption module" (99 words). The zip for friends rebuilt with the new ATOM and items 8/9, check 7 of 7 OK. · Prototype Fund application (EN)
- 11:29 · decision · The key is kept outside the notebook, ideally on a server; the server part is the next step. For now the key is on the device, separate from the notebook, in a folder chosen by the user. · owner
- ‡ 11:33 · task · Item 8: "Keys live outside the notebook, in a user-chosen folder; a key server comes later" (174 of 175 words). The zip for friends rebuilt, check 7 of 7 OK. · Prototype Fund application (EN)
- 16:41 · decision · A `.t.json` package makes sense when not one or two notes are moved but several or a hundred; its tail says who built it from which sources and what it carries. NotizBuch is not an independent format but an independent extension of the format. · owner
- 16:44 · decision · When notes travel in a `.t.json` package, no `.t.md` is recomputed; only the integrity of the package is checked. · owner
- 16:47 · decision · A package may hold `.t.md`, `.t.txt` and plain `.txt`; the script knows ours from foreign by the name; the final decision to import the package or its parts is the human's. · owner
- 17:04 · decision · 金标准·✶ is the historical base that does not change; checks for backward compatibility are made against it. The count of authorship now starts from SOLOMON with the star ✶, which takes the place of the Star of David. The repository is English only; German and other languages will come as separate layers. · owner
- 17:08 · decision · The authorship line is written in full to avoid ambiguity: A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy). · owner
- 17:10 · decision · At submission there must be no Russian files in the repository; everything is translated. Languages are added as layers: first the European base languages (German, Italian, Spanish, French), Russian later. The Russian vocabulary lives in the owner's notebooks and is not needed for applications. · owner
- 17:24–17:58 · decision · The glossary is a required element of the system, at least at the atomic level: trunk (anchor), body, tail; `1h(2;3;4+t)`; banks and stream; the flow from the pea field through the bunker, bucket, glass and saucer to the funnel; drop and spoon; sausage and beads; atomic mode. · owner
- ‡ 18:02 · task · GLOSSARY.t.md, PACK.t.md (what `.t.json` means) and tools/pack.py prepared in English; the reading copy for friends repacked as a `.t.json` package. · GLOSSARY.t.md, PACK.t.md
- 18:27 · event · README-RU.t.md and PARADOX.t.md removed from the repository. · owner
- ‡ 19:00 · task · Translated into English on top of the current repository: this journal, NB-esp32/ATOM.t.md, ZIGBEE.t.md, PROVENANCE.t.md, the three NB-esp32 READMEs, comments in gw_sim.py, run_tests.py and tools/tmd.py; simulation results recomputed, numbers identical; gateway tests 36/36. Each file: ver + 1, prev = the previous chk. · repository update package
- 19:12 · decision · history/Notebook_OnePearl_v0.1.html stays in the repository unchanged, with its Russian interface: a historical artefact that shows the progress made in half a year. · owner
- 19:12 · decision · The update is committed to Codeberg by the branch that works with the repository (its access key is valid until midnight). · owner

### 2026-12-03
- 16:26 · decision · The checksum canon sorts the links, as the core; the specification SPEC-T-FORMATS-v0 (fmt 2) goes into main, its reference tools into branch tools (t2/); ORIGIN and NOTICE into main; the copyright schema checks the form, not the values; the project's values SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, CONTENT CC-BY-4.0. · owner
- ‡ 16:40 · task · tools/tmd.py, tools/pack.py and the ESP32 gateway sort the links; the tails of every published .t file rewritten (ver + 1, prev = the old chk, fmt 2). · SLM
- 21:31 · decision · The application was submitted with the accent on European law; the repository gets the same accent: a map of EU data principles, the submitted title in README, pointers in README.md and llms.txt. · owner
- ‡ 21:40 · task · COMPLIANCE.t.md written (principle, mechanism, status: in the repository now, draft, planned by milestone); README.t.md, README.md, llms.txt and CHANGES.t.md updated; index rebuilt. · SLM
- 21:49 · decision · The 65/65 jsdom run was made on build vL1.3: fact. AL is the author, A. Lunev. A model that makes a small edit must not write itself as the owner of a note; this has to be corrected. · owner
- ‡ 21:55 · task · docs/reports/RESULT_core-3-0_tests_20261203.t.md written (owner AL; anchored by the sha256 of the tested files, as there is no commit; command and versions not recorded). Owner set to AL where a model stood as owner of the author's files (main, esp32, slmwiki, tools, knopf; ver + 1, edited_by SLM); SLM stays only on files built by a script (the index). The rule is written in README and GLOSSARY. · SLM
- 21:59 · decision · CS is a model that helps the author, mainly with code (branch tools) and sometimes with translations marked as machine translation; it is not the owner of the specification. Owner of SPEC-T-FORMATS-v0: AL, CS recorded in edited_by. · owner

### 2026-12-08

- 10:29 · decision · Today an HTML clone with a clean design goes on Codeberg Pages: German interface, content as in the submitted application. · owner
- ‡ 10:36 · task · Branch pages: one HTML file in German (machine translation ‡), the submitted application in 11 entries, each with a tail (fmt 2); name, e-mail, hours and the motivation paragraph left out. · SLM
- 18:47 · decision · The page opened; publishing allowed. The author gives the notebook clone4 beta: the showcase and its sources. · owner
- ‡ 18:49 · task · Branch pages: the showcase index.html, empty-en.html, empty-de.html and llms.txt, byte for byte as given; the German application page moved to bewerbung-de.html. · SLM
- 18:50 · decision · The sources of clone4 go into main, folder notebook/. · owner
- ‡ 18:54 · task · notebook/ in main, byte for byte as given (sources, build.py, layers, grant records, smoke test, the empty clone); README.t.md, README.md, llms.txt, COMPLIANCE.t.md and CHANGES.t.md point to it; index rebuilt. · SLM
- 19:40 · decision · TiddlyWiki is the prehistoric name, the author has long not worked with it; the notebook's licences are those in notebook/README.md (SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, TAIL MIT, CONTENT CC-BY-4.0); TAIL MIT goes into ORIGIN. · owner
- ‡ 19:41 · task · The sentence about an open notebook licence removed from README.t.md and ATOM.t.md (in main, esp32, slmwiki); TAIL MIT added to ORIGIN.t.md, NOTICE, README.t.md and llms.txt; index rebuilt. · SLM

## Application materials

| Material | Key | Language |
| --- | --- | --- |
| Card 1: SlmWiki core | GRANT-C1-SLM-CORE | ru |
| Scientific development journal, rev. 2.0 | JNR-HEX | ru |
| The Data Representation Paradox | PARADOX-EN | en |
| Atomic structure (public Koofr link: waiting for the owner) | ATOM.t.md | en |
| ESP32 card (for NLnet) | NB-esp32 | en |
| Glossary | GLOSSARY.t.md | en |
| The `.t.json` package | PACK.t.md | en |
| Code on Codeberg (Prototype Fund and NLnet): https://codeberg.org/LuckyGuy/NotizBuch | NotizBuch | — |

## Handoff

Done: Card 1, calendar, journal template, the PARADOX note in Russian and English; the Prototype Fund form draft filled in except the line or focus. Next step: choose the line or focus on the portal, decide T.origin, check the comparison table in item 11. Open decisions: budget, amount of the application, submission language.
<!--{"d2": ["TPL-JOURNAL", "JNR-HEX", "GRANT-C1-SLM-CORE", "PARADOX", "PARADOX-EN", "ATOM", "NB-esp32"], "d3": ["journal", "grant", "☆"], "T": {"ver": 89, "mod": "20261208194137000", "owner": "HUMAN", "nb": "journal", "kind": "grant", "stage": "active", "tz": "Europe/Berlin", "public": true, "prev": "sha256:CC35774A72644F01", "machine_mark": "‡", "fmt": 2, "title": "Journal: grant applications", "lang": "en", "chk": "sha256:89D525704D6CF0DF"}}-->
