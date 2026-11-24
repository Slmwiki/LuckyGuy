# Синтетический тест шлюза ESP32 (симуляция)

‡ Это симуляция, не замер на железе и не эмуляция. Espressif QEMU для ESP32 эмулирует Ethernet (OpenCores), а радио Wi-Fi не эмулирует, поэтому эфир и шлюз смоделированы дискретно-событийно.

- `gw_sim.py` — модель: датчики → ESP-NOW (общий канал, DCF, коллизии, до 7 попыток) → RX-буферы Wi-Fi → Wi-Fi task → очередь шлюза → задача шлюза (проверка `Id(a;b;c+t)`, метка `ts` в хвост, пачка) → TX-очередь → аплинк на Pi (Wi-Fi в том же эфире или Ethernet).
- `run_tests.py` — набор сценариев E1–E4, по 5 сидов на конфигурацию; пишет `results.json` и `results.md`.

Запуск: `python3 run_tests.py` (Python 3, только стандартная библиотека, ~30 с). Один прогон: `python3 gw_sim.py --sensors 50 --rate_hz 5 --app_q 64 --uplink_phy eth100`.

Откуда числа (поле `SPEC` в `gw_sim.py`):
- ESP32 Series Datasheet v5.3: 2× Xtensa LX6 до 240 МГц, 520 КБ SRAM, Wi-Fi 802.11 b/g/n до 150 Мбит/с, Ethernet MAC.
- ESP-IDF v5.4.2: ESP-NOW по умолчанию 1 Мбит/с, тело ≤250 Б (v1) / ≤1470 Б (v2), кадр +43 Б (esp_now.rst, esp_now.h); SoftAP ESP32 ≤15 станций, по умолчанию 10 (esp_wifi.h, wifi.rst); RX/TX dynamic buffers 32, UDP recvmbox 6 (Kconfig); очередь 6 в примере examples/wifi/espnow.
- IEEE 802.11: тайминги DSSS 1 Мбит/с и ERP-OFDM (слот, SIFS, преамбула, ACK, CW).
- Допущения (в паспорте нет): стоимость обработки пакета на CPU, профили `fast`/`slow` в `CPU`; все станции слышат друг друга, нет помех, соседних сетей и маяков.
<!--{"d2": ["ATOM", "NB-esp32"], "d3": ["readme", "nb-esp32", "synth-esp32"], "T": {"owner": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 1, "lang": "ru", "title": "Синтетический тест шлюза ESP32", "ver": 2, "mod": "20261125002107000", "chk": "sha256:B0EE22C3F307382D", "prev": "sha256:B6E25DB414FFE013"}}-->
