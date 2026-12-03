# ‡ Core test report: 65 of 65 checks in jsdom

A report, not code. The notebook code is not published yet; it will be published later, and until then an outside reader cannot rerun these tests. The file hashes below fix exactly which files were tested, so a later publication can be matched against this report.

## What was tested

The core build vL1.3 of 22 Nov 2026. In this build the reader layer (the Knopf button, leaves, file adapters, reader and writer, settings) was moved into the core, so that one HTML file holds everything. The run was made on these files:

| File | Bytes | sha256 |
| --- | --- | --- |
| `SlmWiki_vL1.3.html` (the tested build) | 248703 | `aa53d8f919edd26be138d3bb55a042bc9dfaaac2f8a7888156c651f375b15fed` |
| `SlmWiki_vL1.1.html` (the earlier core, for the compatibility checks) | 153031 | `3b8a3541810f0294bf5ef21faebf6cc7e9a0abe3bcb3ba73e618827dca86076d` |
| `test_l13.js` (the 32 new checks) | 12561 | `7b488229fde9f024d10210045128d38920af90306cd26bd7243c35d6cfd4c9d0` |
| `test_dom.js` (the test harness) | 8081 | `907f4adf6a3198546854e2bcadc9247f371779504d96ccea81d8d5db5df9a505` |

The build ran on 22 Nov 2026 from 12:17:59 to 12:20:46 Berlin time; the start and end marks are stored inside the built file. There is no git commit for this run: the build was made outside a repository, so the file hashes take the place of a commit hash.

## How it was run

In Node.js with jsdom, a simulated browser DOM. The exact command line and the versions of Node.js and jsdom were not recorded at the time; they will be added when the code is published.

## Result

65 of 65 checks passed: the 33 checks of the earlier core, run again on vL1.3, and 32 new checks.

The new checks, by group: start without errors (A); button and menu (B); files inside the notebook (C); a write through the reader creates a new version (D); core protection: a write into a protected record is rejected and the version does not change (E); shared settings (F); Escape key (G); `.t.md` export and checksums (H); the saved file (I); an old notebook in the new core (J); new data in the old shell (K); the old button behind a switch (L).

Backward compatibility, both ways:
- A vL1.1 notebook opens in vL1.3 without errors; its record keeps its author.
- vL1.3 data, with edits, versions and history, opens in the original vL1.1 shell without errors.
- The original reader layer reads the vL1.3 file: all 12 records.
- Records exported as `.t.md`: the checksums recomputed from the files match, 7 of 7 signed records.

One real defect in the core was found by these tests and fixed: the full editor overwrote the record data and lost its marks.

## Limits

- jsdom only. No real browser and no phone were used, so IndexedDB and the File System Access API were not checked.
- Not reproducible from outside until the code is published.

## Source

The author's evidence card "Integration of the layer into the core" (card 3, 22 Nov 2026) with the full migration report and the hashes of all source files; the journal `JRN-GRANT.t.md`, 25 Nov 2026, 15:44.
<!--{"d2": ["JRN-GRANT", "COMPLIANCE"], "d3": ["test", "core", "jsdom"], "T": {"owner": "AL", "edited_by": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "src": "HY", "cred": "fact", "ev": "jsdom 65/65 @ sha256:aa53d8f919edd26b (SlmWiki_vL1.3.html)", "title": "Core test report: 65 of 65 checks in jsdom", "ver": 1, "mod": "20261203213903000", "chk": "sha256:0747D1AB9EFE9DE4"}}-->
