# NB-esp32

Materials for a separate NLnet application: the lowest level of the atomic structure `Id(a;b;c+t)`, that is `ESP32(SCRIPT; PROTOKOL; FORMAT + TAIL)`. In the Prototype Fund application the ESP32 is only mentioned in Card 1.

## What is here

- `ATOM.t.md`: the atomic packet: structure, vocabulary, copyright block.
- `ZIGBEE.t.md`: the atom compared with Zigbee (briefly Matter/Thread/MQTT), households in Germany (Bitkom), a section for security people: the gateway log, threats, what `T.chk` gives, what to add.
- `copyright-atom.schema.json`: the schema of the COPYRIGHT block.
- `PROVENANCE.t.md`: provenance of the code: authorship, dependencies, search for matches.
- `LICENSES/`: full licence texts, Apache-2.0, MIT, CC-BY-4.0.
- `synth-esp32/`: a synthetic test of the ESP32 gateway:
  - `README.t.md`: the model and where its numbers come from;
  - `gw_sim.py`: the gateway model;
  - `run_tests.py`: scenarios E1–E4;
  - `results.json`, `results.md`: results.
- `script/`: ‡ the gateway script NB-gw (MicroPython); author Claude (Anthropic AI model), author_type AI, SCRIPT Apache-2.0:
  - `README.t.md`: build, flashing, configuration, what is tested and what is not;
  - `nbgw.py`: the core: parsing `Id(a;b;c+t)`, tail from the end, `T.chk`, time mark, queue of 64, LOG `•`;
  - `main.py`: ESP-NOW → UART → Raspberry Pi;
  - `config.t`: the script configuration in the tail of an atom;
  - `test_nbgw.py`, `test_result.txt`: tests on the host (31/31 in this branch; the number depends on how many `.t.md` files are found next to the script: it was 38/38 while this folder sat inside `main`);
  - `sec_check.py`, `sec_check.txt`: ‡ threat check: what the gateway does not block yet (replay, forged `chk`, spoofing, control over UART, queue flooding).

## Status

‡ The ESP32 is confirmed only by simulation (a discrete-event model on the host), not on hardware. The gateway script is written and its logic is tested on the host; it has not run on an ESP32.

## Copyright

Atomic copyright by part: SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT MIT, CONTENT CC-BY-4.0; the author and the licences are recorded in `ORIGIN.t.md` (branch `main`). Full licence texts are in `LICENSES/`. File hashes: `SHA256SUMS`, check with `sha256sum -c SHA256SUMS`.

Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).

| Layer | Licence |
| --- | --- |
| SCRIPT | Apache-2.0 |
| PROTOCOL | MIT |
| FORMAT | MIT |
| CONTENT | CC-BY-4.0 |

## Other branches

`ATOM.t.md` refers to `GLOSSARY.t.md` and `PACK.t.md`: they are in branch `main` of this repository, together with the project description. The scripts `tools/tmd.py` and `tools/pack.py` mentioned in the texts are in branch `tools`.

## Open

- Gateway protection: a signature `T.sig` with a key per device, a counter `T.n` against replay, a limit per sender (see `ZIGBEE.t.md`).
<!--{"d2": ["ATOM", "ZIGBEE", "PROVENANCE", "NB-KOOFR-INDEX"], "d3": ["readme", "nb-esp32"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "NB-esp32", "ver": 7, "mod": "20261203215038000", "prev": "sha256:129EDA2AA4E2E5AE", "src": "HY", "chk": "sha256:129EDA2AA4E2E5AE", "edited_by": "SLM"}}-->
