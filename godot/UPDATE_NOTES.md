SlmWiki Hub — обновление до Core β1 pure (fmt: 2)
Этот пакет обновляет проект Godot 4 в папке slmwiki-hub-final под актуальный релиз SlmWiki vL1.9.7 · vD2.9.7 · Core β1 pure · fmt: 2 (база SHERPA173, core pin 16264777732E8C94).
Что обновлено в slmwiki-hub-final
data/template.html

Установлен актуальный шаблон SlmWiki vL1.9.7 · vD2.9.7 · Core β1 pure · fmt: 2 (побайтовая копия SHERPA173/empty-notebook.html, 312 303 Б, pinned core sum 16264777732E8C94).
Предыдущий шаблон vL1.9.5 · vD2.9.3 сохранён рядом как data/template_old_vD2.9.3.html и в PRJ-004-slmwiki-hub-godot/artifacts/template_vD2.9.3_backup.html.

.gitignore

Добавлен корневой .gitignore, исключающий кеши редактора Godot 4 (.godot/), артефакты сборки (build/, *.apk, *.aab) и временные дубликаты (*.tmp, gd/*.txt).

Совместимость GDScript (scripts/slm_core.gd, scripts/notebook_patcher.gd)

Поддержка формата пакетов fmt: 2 ("fmt": 2 в дневниках J-YYYY-MM-DD и J-YYYY-MM-DD-HHMMSS).
Точечная замена строк в блоке /*DATA_START*/.../*DATA_END*/ (initialTiddlers, initialLog, DATA_Z, SNAPSHOT_AT), сохраняющая CORE_PIN_FILE = "16264777732E8C94" и новые переменные ядра Core β1 pure.
Версия Android/Quest-сборки в export_presets.cfg: version/code=3, version/name="2.1.0".
Чек-лист проверки после сборки в Godot 4 / GitHub Actions
Создайте новую книжку кнопкой + Новая книжка — убедитесь, что открывается vL1.9.7 · vD2.9.7 · Core β1 pure.
Надиктуйте тестовую заметку через Диктовать в J-YYYY-MM-DD и проверьте:
в хвосте записи указано "fmt": 2;
проверка подписи chk внутри SlmWiki показывает matches (без знака °);
в _archiv/ появилась копия старого .html и свежая строка в _archiv/index.txt.
Сделайте тестовую заметку с маркером ♡ или § — проверьте, что создался отдельный пакет J-YYYY-MM-DD-HHMMSS с "public": false и "fmt": 2.

25.12.2026: исправлена запись в DATA_START/DATA_END — поиск слотов по полной строке, JSON-разбор, проверка CORE_PIN и контрольное чтение перед сохранением. Оригинальный журнал сохраняется. При расхождении, непроверенном ядре или ошибке атомарной замены исходная книжка остаётся нетронутой. Добавлена отдельная неизменяемая Sherpa 1.7e3 и выдача актуального empty через локальный сервер. Тесты в Godot 4.8 и Node проверяют фактические данные; Android/Quest требуется отдельный прогон.
