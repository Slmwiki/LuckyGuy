# NB-esp32

Материалы к отдельной заявке NLnet: нижний уровень атомарной структуры `Id(a;b;c+t)` — `ESP32(SCRIPT; PROTOKOL; FORMAT + TAIL)`. В Prototype Fund ESP32 лишь упоминается в Карте 1.

## Что здесь лежит

- `ATOM.t.md` — атомарный пакет: структура, словарь, блок копирайта (копия из `atom/`).
- `ZIGBEE.t.md` — сравнение атома с Zigbee (кратко Matter/Thread/MQTT), домохозяйства в Германии (Bitkom), раздел для безопасников: журнал шлюза, угрозы, что даёт `T.chk`, что добавить.
- `copyright-atom.schema.json` — схема блока COPYRIGHT.
- `synth-esp32/` — синтетический тест шлюза ESP32:
  - `README.md` — описание модели и источников чисел;
  - `gw_sim.py` — модель шлюза;
  - `run_tests.py` — сценарии E1–E4;
  - `results.json`, `results.md` — результаты.
- `script/` — ‡ скрипт шлюза NB-gw (MicroPython), автор Claude (Anthropic AI model), author_type AI, SCRIPT Apache-2.0:
  - `README.md` — сборка, прошивка, конфиг, что проверено и что нет;
  - `nbgw.py` — ядро: разбор `Id(a;b;c+t)`, хвост с конца, `T.chk`, метка времени, очередь 64, LOG `•`;
  - `main.py` — ESP-NOW → UART → Raspberry Pi;
  - `config.t` — конфиг скрипта в хвосте атома;
  - `test_nbgw.py`, `test_result.txt` — тесты на хосте (39/39);
  - `sec_check.py`, `sec_check.txt` — ‡ проверка угроз: что шлюз сейчас не блокирует (повтор, поддельный `chk`, подмена, управление по UART, забивка очереди).

## Статус

‡ ESP32 подтверждена только симуляцией (дискретно-событийная модель на хосте), не железом. Скрипт шлюза написан, логика проверена тестами на хосте; на ESP32 не запускался.

## Копирайт

Атомарный копирайт по частям: SCRIPT — Apache-2.0, PROTOCOL — MIT, FORMAT — CC-BY-4.0, TDM — EXPLICIT_ATTRIBUTION. Полные тексты лицензий — в `LICENSES/`. Машинный индекс файлов с хешами — `INDEX.t.json`.

Copyright (c) 2026 A. Lunev.

| Слой | Лицензия |
| --- | --- |
| SCRIPT | Apache-2.0 |
| PROTOCOL | MIT |
| FORMAT | CC-BY-4.0 |

## Открыто

- Защита шлюза: подпись `T.sig` с ключом на устройство, счётчик `T.n` против повтора, лимит на отправителя (см. `ZIGBEE.t.md`).
- T.origin: `SOLOMON` или `金标准·✶`.
