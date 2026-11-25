# Атомарный пакет

## Who owns what

Your notes are yours: the content of a notebook (NBW) belongs to the person who writes it, together with the notebook file itself – to keep, copy, move or delete. The log (LOG) is written by the system and stays inside the same file. The system – core, format, protocol and scripts – is the project's work and is open source (FOSS): anyone may use, study, change and share it under the licences already decided: SCRIPT Apache-2.0, PROTOCOL MIT, FORMAT CC-BY-4.0. The licence of the notebook application itself is an open question until the check of its TiddlyWiki (BSD-3-Clause) origin. Copyright on the project's work stays with the author (A. Lunev), copyright on a user's notes stays with that user.

Всё в SlmWiki раскладывается в один атомарный пакет, вплоть до ведения проекта:

```
Id(a;b;c+t)
```

- **Id** — ключ (хобот): название, к которому привязывается пакет.
- **a; b; c** — три значения тела.
- **t** — хвост: описывает содержание и несёт конфиг — конфиг скрипта или расширение формата (например, соглашение о маркерах).

## Самый нижний уровень

```
ESP32(SCRIPT; PROTOKOL; FORMAT + TAIL)
```

- **SCRIPT** — минимальный обработчик, который позволяет работать с форматом по протоколу.
- **PROTOKOL** — согласованные поля, проверка формата и рекомендация скрипту читать с конца, где сосредоточено самое важное для машины.
- **FORMAT** — три поля с ключом.
- **TAIL** — конфиг скрипта или расширение формата.

Атомарный пакет — минимальная структура, меньше дробить его нельзя. Дальше он не сжимается: убрать можно только HTML-обрамление хвоста и пробелы. Делимость у атома есть, но она раскрывается через конфиги в хвосте.

Даже минимальный скрипт имеет поле конфигурации в хвосте, поэтому один скрипт настраивается под разные задачи. Датчики времени не знают: метку ставит шлюз ESP32 и передаёт пакет дальше. Выше, на Raspberry Pi, пакеты обрабатываются, и вокруг них слоями наслаиваются документы.

## Та же структура в записях ядра

| Часть | FORMAT | Пример ESP32 |
| --- | --- | --- |
| Id | a | ESP32 |
| a | d1 | SCRIPT |
| b | d2 | PROTOKOL |
| c | d3 | FORMAT |
| t | T | TAIL |

Документ хранит тот же пакет: тело в markdown, хвост в последней строке — `<!--{"d2":[…],"d3":[…],"T":{…}}-->`. Хвост копируется вместе с текстом, поэтому свойства объекта не теряются при переносе. Контрольная сумма `T.chk` проверяет, что объект пришёл целым (целостность, не подпись автора; см. `ZIGBEE.t.md`). Хвост этого файла — пример.

## Назначение и место применения

Атомарный пакет даёт один язык всем уровням: от датчика и шлюза ESP32 до записной книжки. Пример применения — умный дом: много IoT-устройств работают по одному формату и одному протоколу, и подключение происходит естественно, потому что все говорят на одном языке.

‡ Экспертная оценка. Вывод верен при условии, что все устройства реализуют этот формат и протокол. Тогда уходит главная часть трений подключения — синтаксическая совместимость. Любое устройство разбирает и проверяет пакет любого другого без конвертеров, а незнакомые ключи хвоста не теряются. Общий формат сам по себе не решает:

- смысл полей — что означает значение и в каких единицах (нужен общий словарь, в ядре эту роль играет VOCABULARY);
- доверие при сопряжении — аутентификацию и права устройства;
- обнаружение устройств в сети;
- совместимость с действующими стандартами (Matter, MQTT, Zigbee) — тут нужен шлюз-адаптер.

Формулировка для заявки: если все устройства реализуют один формат и протокол, подключение идёт естественно на уровне синтаксиса. Единый пакет убирает синтаксический барьер между устройствами и даёт основу, на которой словарь и протокол решают остальное.

**Преимущества для машин при подъёме от ESP32 к Raspberry Pi**

- Чтение с конца, сначала индексная грань: отбор по ключу, связям и тегам без разбора содержания (PROTOCOL, FORMAT).
- Минимальная структура: пакет дальше не сжимается и не дробится, делимость раскрывается через конфиги (‡ примеры в этом файле занимают 66–121 байт).
- Один скрипт для разных задач: поведение задаётся конфигом в хвосте, а не новой прошивкой.
- Незнакомые ключи сохраняются: ни один уровень не обязан понимать ключи другого, и ничего не теряется (FORMAT).
- Диалекты при одних берегах: текстовая форма на ESP32, JSON и .t.md на Pi, четыре поля общие (FORMAT).
- Метка времени на шлюзе: датчику не нужны часы, а ключи событий сортируются по времени (FORMAT).
- Только дописывание и слияние по времени: пакеты, пришедшие поздно, встают на своё место, ничего не перезаписывается (PROTOCOL).
- Версии и развилки: новая версия ссылается на предыдущую, развилку машина видит сама (FORMAT).
- Контрольная сумма: Pi проверяет, что объект пришёл целым (карточка 1; ‡ суммы файлов журнала сходятся при пересчёте).
- Строгий импорт и журнал событий: неверный пакет помечается • и попадает в LOG, молча ничего не исправляется (PROTOCOL).
- Права по слоям: устройство и модель пишут только в NBW, ядро меняется через предложение, ♡ машине не отдаётся (PROTOCOL).
- Слои как луковица: на Pi атом оборачивается в .t.md, затем в пакет .t.json с источниками и их sha256, а сам атом не меняется (карточка 4).
- Срезы для роли: Pi передаёт другой машине срез с временем сборки и версиями источников (PROTOCOL).
- Один формат для человека и машины: документ читается глазами, хвост проверяется парсером (карточка 4).
- Устойчивость шлюза: 20–30 датчиков одновременно без перегрузки в синтетических тестах.

В материалах проекта не нашлось, нужно подтверждение владельца: что именно реализовано на Raspberry Pi; цифры тестов шлюза.

## Синтетический тест

‡ Симуляция, не измерение на железе. Физической ESP32 нет, а эмулятор Espressif QEMU не эмулирует радио Wi-Fi, поэтому шлюз и эфир смоделированы дискретно-событийно. Скрипты и полные таблицы: `synth-esp32/` (запуск `python3 run_tests.py`, 5 прогонов на каждую конфигурацию).

Модель средней ESP32 взята из паспорта (ESP32 Series Datasheet v5.3, ESP-IDF v5.4.2): 2 ядра LX6 до 240 МГц, 520 КБ SRAM, Wi-Fi 802.11 b/g/n. Датчики шлют на шлюз по ESP-NOW (по умолчанию 1 Мбит/с, тело до 250 Б). Через SoftAP 50 датчиков не подключить: у ESP32 предел 15 станций, по умолчанию 10. Очередь шлюза 6 пакетов (как в примере ESP-IDF), буферы Wi-Fi по 32. Стоимость обработки на CPU в паспорте не указана, она взята допущением в двух профилях, быстром и медленном.

Сценарий: 50 датчиков стартуют в окне 2 мс, каждый сразу шлёт 10 пакетов `Id(a;b;c+t)` по 66–121 Б, затем по 1–20 пакетов в секунду. Шлюз проверяет формат, ставит метку времени в хвост и пересылает на Raspberry Pi.

‡ Результаты симуляции:

- Ёмкость эфира (оценка по таймингам 802.11): на 1 Мбит/с канал пропускает около 510 пакетов в секунду, то есть потолок — 50 датчиков по 10 пакетов в секунду. На 6 и 24 Мбит/с — около 2700 и 4700.
- Одновременный старт: 500 пакетов проходят эфир примерно за 1,25 с на 1 Мбит/с и за 0,13 с на 24 Мбит/с. Если шлюз пересылает на Pi по проводу (Ethernet), потери не больше 1,2 % и только от повторов в эфире, а в очереди шлюза одновременно лежит 1 пакет.
- Если шлюз пересылает по Wi-Fi в тот же эфир, он делит канал с 50 датчиками поровну и получает около 1/51 эфира. Очередь из 6 пакетов переполняется, теряется 77–82 % пакетов стартового всплеска.
- Память при фиксированном канале: очередь 6 → 1024 пакетов (1,5 → 256 КБ) снижает потери с 43 % до 0,2 % при 1 пакете в секунду, но медианная задержка растёт до 1 с. При 10 пакетах в секунду эфир перегружен, и потери остаются 75 % при любой очереди.
- CPU: быстрый и медленный профиль дают одинаковые потери, процессор узким местом не является.
- Пакеты около 1 КБ, 20–30 датчиков, 1 пакет в секунду: при пересылке по проводу потери не больше 0,1 %, это согласуется с устойчивостью шлюза на 20–30 датчиках. При пересылке в тот же эфир — 18–45 %.

Вывод: предел ставит пропускная способность эфира, а не память шлюза. Память только сглаживает стартовый всплеск ценой задержки, а при устойчивой перегрузке не помогает.

‡ Что это даёт шлюзу: поднять скорость ESP-NOW с 1 до 6–24 Мбит/с; вывести пересылку на Pi из общего эфира (Ethernet или UART), а если это Wi-Fi, слать пачками (потери 36 → 13 % при 5 пакетах в секунду); очередь шлюза 64 пакета (16 КБ); случайная задержка старта на датчике.

‡ Модель оптимистична к эфиру: все устройства слышат друг друга, нет помех, соседних сетей и маяков. Цифры нужно подтвердить замером на железе.

## Словарь

| Понятие | Что это |
| --- | --- |
| Пакет (атомарный пакет) | `Id(a;b;c+t)`: ключ и три значения, последнее с хвостом. Минимальная структура, дальше не дробится и не сжимается. |
| Гексагон | Развёртка документа. Гексагон на экране, поставленный на вершину, — жёсткая конструкция из четырёх треугольников: верхний треугольник, прямоугольник, разделённый диагональю на два, и нижний треугольник. |
| Хобот | Верхняя вершина гексагона. Привязка, ключ Id: ID, время или автор. |
| Тело | Прямоугольник в середине гексагона. У него четыре опоры — это пакет с четырьмя значениями. |
| Хвост | Нижняя вершина и нижний треугольник, куда обычно уходит хвост. Описывает содержание документа, к которому прикреплён, и несёт конфиг. В копирайте хвост — авторство. |
| Диагональ | 1) Диагональ экрана. 2) Рабочая диагональ под пальцем рабочей руки. 3) В гексагоне — линия, которая делит средний прямоугольник на два треугольника. |
| Тетраэдр | Уровень, когда в объёме работали с тетраэдрами, растягивая их на проекцию, на плоский экран. Квадрат, разбитый на 4 части, — тот же тетраэдр на плоскости. |
| 金符人·✶ (jīn fú rén) | Автор, aka Salamon, ник «Везунчик»: «тот, кто приносит золотой стандарт». Origin: SOLOMON. Источник: сводная таблица svod.html (SlmWiki · 12.04.2024). |
| 金标准·✶ (jīn biāozhǔn) | Историческое имя автора: псевдоним, который дали автору языковые модели (китайские LLM). Буквально «золотой стандарт». В формулу копирайта не входит; origin — SOLOMON. Источник: svod.html. |
| SCRIPT, PROTOCOL, FORMAT, TAIL | См. раздел «Самый нижний уровень». |

‡ Какую из двух диагоналей прямоугольника проводить (из какого угла), в описании не указано.

## Атомарный копирайт

Атомарный копирайт состоит из трёх частей — SCRIPT, PROTOCOL, FORMAT — плюс хвост. В хвосте стоит авторство. Лицензии открытые на всё.

| Часть | Лицензия | Что это |
| --- | --- | --- |
| SCRIPT | Apache-2.0 | Исполняемый код: парсеры, валидаторы, движки |
| PROTOCOL | MIT | Правила обмена данными и архитектура взаимодействия |
| FORMAT | CC-BY-4.0 | Атомарные структуры, семантические модели, текстовые и визуальные материалы; творческая часть |
| T (хвост) | — | Авторство: origin, author_type (HU, AI, HY), inheritance EXPLICIT; TDM — EXPLICIT_ATTRIBUTION |

Copyright (c) 2026 A. Lunev (‡ год 2026 поставлен машиной).

Эталонный блок:

```json
{
  "COPYRIGHT": {
    "SCRIPT": "Apache-2.0",
    "PROTOCOL": "MIT",
    "FORMAT": "CC-BY-4.0",
    "TDM": "EXPLICIT_ATTRIBUTION",
    "T": {
      "origin": "SOLOMON",
      "author_type": "HU",
      "inheritance": "EXPLICIT"
    }
  }
}
```

‡ T.origin = SOLOMON (решение автора 24.11.2026). 金标准·✶ — историческое имя, в блок не входит.

Single-origin universe; generalisation deferred. В схеме `T.origin` — константа SOLOMON: каждый производный атом несёт тот же origin, цепочку потомков схема пока не выражает. Шаг для спецификации Second Stage: `origin` становится шаблоном (свой у каждого производного атома), а корень хранится в новом поле `root_origin` с константой SOLOMON.

Пакет использует HTTP, MD, JSON и другие форматы и протоколы, поэтому блок копирайта сразу увязан с ними и разбирается машиной по законам Европы.

### How It Works: Rules for Humans and Machines
The SlmWiki atomic copyright model separates licensing terms by functional layers while anchoring an immutable origin (SOLOMON).

```
©(
  SCRIPT   = Apache-2.0;
  PROTOCOL = MIT;
  FORMAT   = CC-BY-4.0
)
```


#### 1. For Humans (Authors, Readers, Developers)

- Layer-Based Rights Separation: You may freely use, extend, and integrate individual components of the project under their respective licenses:
    - SCRIPT (Apache-2.0): executable code, parsers, validators, and engines.
    - PROTOCOL (MIT): data exchange rules and interaction architecture.
    - FORMAT (CC-BY-4.0): atomic structures, semantic models, and textual or visual assets (including the creative core).
- Preserving the Origin: When forking, adapting, translating, or creating derivative works, retain attribution to the canonical origin (SOLOMON).
- Honest Contribution Tagging: When authoring a new atom yourself, use the HU tag; if the content is generated by a model without human editing, use AI; if it is a collaborative human-AI refinement, use HY.

#### 2. For Machines (Parsers, Validators, LLM Agents, EU Pipelines)

Any software agent or script processing SlmWiki atoms must enforce four invariants:
- Structural Validation: Validate incoming and outgoing objects against copyright-atom.schema.json. Atoms missing required keys (SCRIPT, PROTOCOL, FORMAT, TDM, T) are rejected.
- Immutability of T.origin: The COPYRIGHT.T.origin field ("SOLOMON") is write-protected. Single-origin universe; generalisation deferred: a `root_origin` field is planned for the Second Stage specification. During transformations, context compression, translation, or child-atom generation, agents must preserve T.origin unchanged.
- Knowledge Provenance Classification (T.author_type):
    - "HU" — pure human origin (authentic human knowledge suitable as a clean reference without model-collapse risk);
    - "HY" — semi-synthetic origin (human + model);
    - "AI" — pure synthetic generation (subject to training pipeline filtering and transparency labeling under the EU AI Act).
- Compliance with TDM Policy:
    - "EXPLICIT_ATTRIBUTION" — parsing, indexing, and training are permitted only when preserving the COPYRIGHT block and attributing the canonical origin;
    - "OPT_OUT" — machine-readable reservation of rights against text and data mining under Art. 4 DSM Directive (EU) 2019/790, in the machine-readable form required by Art. 4(3); research by research organisations under Art. 3 is not affected;
    - "ALLOW" — unrestricted TDM within the scope of the base layer licenses.

### Схема блока COPYRIGHT

Схема также лежит отдельным файлом `copyright-atom.schema.json`.

```json
{
  "$schema": "https://json-schema.org/draft/2020-12/schema",
  "$id": "https://slmwiki.org/schemas/copyright-atom.schema.json",
  "title": "SlmWiki Atomic Copyright Block",
  "description": "Strict validation schema for the COPYRIGHT block in SlmWiki atoms, enforcing layer licenses (Apache-2.0, MIT, CC-BY-4.0), EU TDM policy, two-letter authorship tags (HU, AI, HY), and immutable T.origin.",
  "type": "object",
  "required": [
    "COPYRIGHT"
  ],
  "additionalProperties": false,
  "properties": {
    "COPYRIGHT": {
      "type": "object",
      "required": [
        "SCRIPT",
        "PROTOCOL",
        "FORMAT",
        "TDM",
        "T"
      ],
      "additionalProperties": false,
      "properties": {
        "SCRIPT": {
          "type": "string",
          "minLength": 1,
          "description": "License identifier for executable scripts or engine code (default: Apache-2.0)."
        },
        "PROTOCOL": {
          "type": "string",
          "minLength": 1,
          "description": "License identifier for protocol specification (default: MIT)."
        },
        "FORMAT": {
          "type": "string",
          "minLength": 1,
          "description": "License identifier for atomic structures and creative/semantic format (default: CC-BY-4.0)."
        },
        "TDM": {
          "type": "string",
          "enum": [
            "EXPLICIT_ATTRIBUTION",
            "OPT_OUT",
            "ALLOW"
          ],
          "description": "Machine-readable EU Text and Data Mining (TDM) and AI pipeline policy."
        },
        "T": {
          "type": "object",
          "required": [
            "origin",
            "author_type",
            "inheritance"
          ],
          "additionalProperties": false,
          "properties": {
            "origin": {
              "type": "string",
              "const": "SOLOMON",
              "description": "Immutable canonical origin identifier. Must remain SOLOMON across derived atoms. Single-origin universe; generalisation deferred (Second Stage: origin as a pattern plus root_origin with const)."
            },
            "author_type": {
              "type": "string",
              "enum": [
                "HU",
                "AI",
                "HY"
              ],
              "description": "Origin authorship classification: HU (Human), AI (Artificial Intelligence), HY (Hybrid)."
            },
            "inheritance": {
              "type": "string",
              "enum": [
                "EXPLICIT"
              ],
              "description": "Requires explicit preservation of attribution and copyright metadata upon derivation."
            }
          }
        }
      }
    }
  }
}
```

### Что лицензия не покрывает

Справка, не юридическая консультация.

- Лицензии на код и тексты не дают прав на названия и знаки: SlmWiki, Notizbuch, Knopf, NB-. Apache-2.0 прямо исключает права на товарные знаки.
- Персональные данные регулируются отдельно (GDPR). В пакетах и примерах их быть не должно.
<!--{"d2": ["FORMAT", "PROTOCOL", "VOCABULARY"], "d3": ["format", "core-note", "◆"], "T": {"ver": 21, "mod": "20261125111941000", "owner": "HUMAN", "edited_by": "SLM", "nb": "grant", "prev": "sha256:5B6D09824912D06E", "machine_mark": "‡", "chk": "sha256:A708D0AFA655616D", "fmt": 1, "title": "Атомарный пакет"}}-->
