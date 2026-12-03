# NB-gateway: the ESP32 gateway script

‡ Machine-written code. Author: Claude (Anthropic AI model), author_type AI, commissioned by A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy). SCRIPT Apache-2.0, Copyright (c) 2026 A. Lunev aka SOLOMON ✶ (Codeberg: LuckyGuy).

‡ **Not run on an ESP32**: there is no board. The logic is tested on the host (CPython); see "What is tested".

## What it does

Sensors → ESP-NOW → gateway → UART (a wire, not the same air) → Raspberry Pi. One line = one atom.

1. Takes a packet `Id(a;b;c+t)` and reads the tail from the end: the rightmost `+{`, after which a JSON object runs up to `})`.
2. Checks the format: a key without `( ) ; +`, exactly three fields, the tail is an object, UTF-8, no line break, ≤ 250 B.
3. If the tail has `chk`, checks it.
4. Puts a time mark at the end of the tail: `"ts"`. If `ts` is already there, it is left alone and `"ts_gw"` is added. Nothing else in the packet changes.
5. A wrong packet is not corrected and not forwarded: the gateway writes a LOG atom `NB-gw(•;LOG;<reason>+{"ts":…,"raw":"<the packet as it came>"})` to the same wire.
6. Queue of 64 packets. When it is full, the new packet is dropped and counted (`drop_q`); old ones are not overwritten.
7. Every `stat_s` seconds it sends `NB-gw(stat;ok;bad+{rx,ok,bad,chk_ok,chk_bad,drop_q,inq,ts})`.

## Why MicroPython

Shorter and easier to read than ESP-IDF C: ESP-NOW, UART and RTC take a line each. The logic (`nbgw.py`) has no hardware calls and runs the same in MicroPython and CPython, so it can be tested on the host. If speed becomes a limit, the core ports to C one to one.

## Files

- `nbgw.py`: the core: parser, check, `chk`, time mark, queue, LOG.
- `main.py`: hardware: ESP-NOW, UART, RTC, main loop.
- `config.t`: the script configuration: an atom `NB-gw(SCRIPT;PROTOKOL;FORMAT+{…})` with the configuration in the tail.
- `test_nbgw.py`: tests on the host; `test_result.txt`: their output.

## Build and flashing

1. Flash MicroPython for ESP32 (v1.21 or newer, which has the `espnow` module): `esptool.py --chip esp32 erase_flash`, then `esptool.py --chip esp32 write_flash -z 0x1000 ESP32_GENERIC-<version>.bin`.
2. Copy the files: `mpremote cp nbgw.py main.py config.t :`, then `mpremote reset`.
3. Wire to the Pi: GPIO17 (TX) → Pi RX (GPIO15), GPIO16 (RX) ← Pi TX (GPIO14), common ground. Both 3.3 V.
4. On the Pi, read line by line, for example `python3 -m serial.tools.miniterm /dev/serial0 921600`.
5. Set the gateway's time (sensors and gateway have no clock): the Pi sends `NB-gw(set;time;-+{"now":"YYYYMMDDhhmmssmmm"})`. Until then the mark looks like `boot+<ms>`.

Tests on the host: `python3 test_nbgw.py` (Python 3, standard library only; uses examples from `../synth-esp32/gw_sim.py` and the `.t.md` files of `journal/` in the working folder, or of the root in the public repository; the number of checks depends on the number of files).

## Configuration (tail of `config.t`)

| Key | Default | What |
| --- | --- | --- |
| `id` | `NB-gw` | Id of the gateway's own atoms (LOG, stat, control) |
| `q` | 64 | queue, packets (at boot only) |
| `ch` | 1 | Wi-Fi channel for ESP-NOW |
| `uart`, `baud`, `tx`, `rx` | 2, 921600, 17, 16 | wire to the Pi |
| `chk` | `packet` | `packet`: check `T.chk` if present; `off`: pass through |
| `src` | false | add the sensor's MAC to the tail (`src`) |
| `max` | 250 | packet size limit, B (ESP-NOW v1) |
| `stat_s` | 60 | stat atom period, s; 0 = off |
| `rxbuf` | 16640 | ESP-NOW driver buffer, B (~64 packets) |

The Pi can change the configuration on the fly with a line `NB-gw(…+{key: value})`: the tail is merged into the configuration (except `q`), `now` sets the clock, `ch` changes the channel. Unknown keys are kept.

## T.chk

The agreed recipe for `.t.md` (as in `00-READ-ME-FIRST` and `PACK.t.md`): `sha256:` + the first 16 hex digits (upper case) of SHA-256 over the compact JSON `{"id","title","tags","content","links"}` **in exactly this key order**, keys not sorted, the list `links` sorted (from 3 Dec 2026, as the core and `docs/spec/SPEC-T-FORMATS-v0.t.md` in branch `main`; from 25.11 to 3.12 the links were taken as given: the older dialect `fmt: 1`), UTF-8, non-ASCII kept.

Until 24.11.2026 the project signed with the keys sorted (its own older dialect); `T.prev` of the first version after the switch still holds a sum in that dialect (see `tools/tmd.py`).

‡ For a packet the formula is not given in the sources. The gateway applies the same formula through the table in `ATOM.t.md`: `Id→id`, `a(d1)→content`, `b(d2)→links`, `c(d3)→tags`, `T.title→title` (empty if absent); a list of links is sorted, a string `b` is taken as it is. This is a machine proposal; it lives in one function, `chk_packet`.

## What is tested (on the host, CPython 3.13): 31/31 in this branch (38/38 while the folder sat inside `main`, where more `.t.md` files were found)

- Its own JSON serializer matches `json.dumps(sort_keys, compact, ensure_ascii=False)` on 3000 random values.
- `chk_tmd` reproduces `T.chk` of every `.t.md` file in the repository with the core recipe.
- 2000 packets from the `gw_sim.py` model parse; the gateway adds only `ts`.
- Tail from the end: `+{`, `})`, nested objects, Chinese characters inside the tail.
- 12 kinds of wrong packets → `•` LOG with the original packet; nothing is forwarded.
- Correct `chk` → forwarded; wrong → `•` LOG; `chk:off` → no check.
- Queue of 64: order kept, the 65th and later dropped and counted.
- Configuration from the tail of `config.t`, control from the Pi, a foreign Id is rejected.

## What is NOT tested

- Running on an ESP32 and under MicroPython at all (MicroPython could not be built on the host in this environment). `main.py` is checked for syntax only.
- Whether MicroPython's `json`, `hashlib`, `binascii` behave like CPython in the tests (expected, not confirmed).
- The `espnow.irecv`, `config(rxbuf=…)`, `RTC.datetime` APIs follow the MicroPython documentation; they were not called on a board.
- Speed: how many packets per second the gateway holds, and whether 921600 baud is enough for 20–30 sensors.
- No Ethernet uplink (UART only). The script does not set an ESP-NOW rate above 1 Mbit/s.
- No protection: the gateway accepts packets from any sensor, without ESP-NOW encryption (see `sec_check.py` and `../ZIGBEE.t.md`).
<!--{"d2": ["ATOM", "ZIGBEE", "NB-esp32"], "d3": ["readme", "nb-esp32", "script"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "NB-gateway: the ESP32 gateway script", "ver": 7, "mod": "20261203215038000", "prev": "sha256:AF6AEFAE686F0BBC", "src": "HY", "chk": "sha256:AF6AEFAE686F0BBC", "edited_by": "SLM"}}-->
