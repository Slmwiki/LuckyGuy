# Notizbuch — открытые материалы

Публичная папка проекта Notizbuch / SlmWiki: журнал подготовки заявки, заметки и нижний уровень атомарной структуры (NB-esp32). Та же папка лежит на Koofr (https://k00.fr/zmw8wn7q) и в репозитории на Codeberg: https://codeberg.org/LuckyGuy/NotizBuch.

Для машин: начинайте с `INDEX.t.json` — там каждый файл с путём, размером, sha256, версией и контрольной суммой `chk` из хвоста. Человеческая копия индекса — `INDEX.t.md`. sha256 считается от файла целиком, как он лежит в репозитории (сырые байты, hex строчными буквами). Проверить все файлы разом: `sha256sum -c SHA256SUMS`. Файлы брать сырыми (git clone или ссылка «Raw»), а не как показанный текст: отображение меняет байты.

## Что здесь лежит

| Путь | Что это |
| --- | --- |
| `JRN-GRANT.t.md` | Журнал заявки на гранты, образец отчётности: датированные записи, версии с `chk`, машинные записи помечены ‡ |
| `PARADOX.t.md`, `PARADOX-EN.t.md` | Заметка «Парадокс представления данных» (ru, en) |
| `README.t.md`, `README-RU.t.md` | Это описание на английском и на русском |
| `NB-esp32/` | Атомарный пакет `Id(a;b;c+t)`, синтетический тест шлюза ESP32, скрипт шлюза, сравнение с Zigbee, отчёт о происхождении кода |
| `INDEX.t.json`, `INDEX.t.md` | ‡ Индекс папки |
| `history/Notebook_OnePearl_v0.1.html` | Первый прототип дизайна с минимальной логикой; исторический документ, не правится |
| `SO_avatar_1024.jpg` | Аватар проекта (подпись ниже) |

## Формат файлов

`.t.md` — Markdown с хвостом `<!--{"d2":[…],"d3":[…],"T":{…}}-->` в конце: d2 — связи, d3 — метки, T — версия, время, владелец, `chk`. Файл читается в любом редакторе и браузере без сервера.

`chk` = первые 16 hex (верхний регистр) от sha256 над JSON `{id, title, tags, content, links}`: id — имя файла без `.t.md`, title — `T.title`, tags — d3, content — текст до перевода строки перед хвостом, links — d2; ключи отсортированы, без пробелов, UTF-8.

## Avatar

![Avatar](SO_avatar_1024.jpg)

Visualisierung nach dem mathematischen Modell „Compound of 3 Tetrahedra“ (UC23), University of Toronto Scientific Instruments Collection, Inv.-Nr. 2016.mat.11, Coxeter Collection; Hersteller unbekannt. Visualisierung: A. Lunev, CC-BY-4.0. Quelle: https://utsic.utoronto.ca/wpm_instrument/mathematical-model-compound-of-3-tetrahedra/

## Копирайт

Атомарный копирайт по частям: SCRIPT — Apache-2.0, PROTOCOL — MIT, FORMAT — CC-BY-4.0, TDM — EXPLICIT_ATTRIBUTION. Схема блока — `NB-esp32/copyright-atom.schema.json`, полные тексты лицензий — `NB-esp32/LICENSES/`.

Copyright (c) 2026 A. Lunev. Записи и код, помеченные ‡, сделаны машиной (Claude, author_type AI) по заказу автора.
<!--{"d2": ["README", "NB-KOOFR-INDEX", "PARADOX", "ATOM", "JRN-GRANT"], "d3": ["readme", "ru"], "T": {"owner": "SLM", "nb": "grant", "public": true, "machine_mark": "‡", "fmt": 1, "lang": "ru", "title": "Notizbuch — открытые материалы", "ver": 3, "mod": "20261125002427000", "chk": "sha256:579927BE318C6A16", "prev": "sha256:A90F6D796E4DD75C"}}-->
