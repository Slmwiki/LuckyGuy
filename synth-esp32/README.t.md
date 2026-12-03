# Synthetic test of the ESP32 gateway (simulation)

‡ This is a simulation, not a measurement on hardware and not an emulation. Espressif QEMU for the ESP32 emulates Ethernet (OpenCores) but not the Wi-Fi radio, so the air and the gateway are modelled as discrete events.

- `gw_sim.py`: the model: sensors → ESP-NOW (shared channel, DCF, collisions, up to 7 attempts) → Wi-Fi RX buffers → Wi-Fi task → gateway queue → gateway task (check of `Id(a;b;c+t)`, time mark `ts` into the tail, batch) → TX queue → uplink to the Pi (Wi-Fi in the same air, or Ethernet).
- `run_tests.py`: the scenario set E1–E4, 5 seeds per configuration; writes `results.json` and `results.md`.

Run: `python3 run_tests.py` (Python 3, standard library only, about 30 s). One run: `python3 gw_sim.py --sensors 50 --rate_hz 5 --app_q 64 --uplink_phy eth100`.

Where the numbers come from (field `SPEC` in `gw_sim.py`):
- ESP32 Series Datasheet v5.3: 2× Xtensa LX6 up to 240 MHz, 520 KB SRAM, Wi-Fi 802.11 b/g/n up to 150 Mbit/s, Ethernet MAC.
- ESP-IDF v5.4.2: ESP-NOW 1 Mbit/s by default, body ≤ 250 B (v1) / ≤ 1470 B (v2), frame +43 B (esp_now.rst, esp_now.h); ESP32 SoftAP ≤ 15 stations, 10 by default (esp_wifi.h, wifi.rst); RX/TX dynamic buffers 32, UDP recvmbox 6 (Kconfig); queue 6 in the example examples/wifi/espnow.
- IEEE 802.11: DSSS 1 Mbit/s and ERP-OFDM timings (slot, SIFS, preamble, ACK, CW).
- Assumptions (not in the datasheet): CPU cost of processing a packet, profiles `fast`/`slow` in `CPU`; all stations hear each other, no interference, no neighbouring networks and no beacons.
<!--{"d2": ["ATOM", "NB-esp32"], "d3": ["readme", "nb-esp32", "synth-esp32"], "T": {"owner": "AL", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 2, "lang": "en", "title": "Synthetic test of the ESP32 gateway", "ver": 5, "mod": "20261203215038000", "prev": "sha256:217DA6568DA76924", "src": "HY", "chk": "sha256:217DA6568DA76924", "edited_by": "SLM"}}-->
