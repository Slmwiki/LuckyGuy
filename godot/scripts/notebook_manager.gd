class_name NotebookManager
extends RefCounted

## Manages workspace directory settings, scans for SlmWiki .html notebooks (in root and 1-level subfolders),
## and creates new isolated notebooks from res://data/template.html.

const CONFIG_PATH := "user://hub_config.json"
const TEMPLATE_PATH := "res://data/template.html"

var workspace_dir: String = ""
var port: int = 8787
var lan_access: bool = false
var dark_mode: bool = true
var author_ini: String = "HM"
var whisper_url: String = "https://api.groq.com/openai/v1/audio/transcriptions"
var whisper_model: String = "whisper-large-v3-turbo"
var whisper_lang: String = "ru"
var whisper_key_saved: String = ""
var save_whisper_key: bool = false

func load_config() -> void:
	workspace_dir = default_app_dir()
	if FileAccess.file_exists(CONFIG_PATH):
		var f := FileAccess.open(CONFIG_PATH, FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				var wd := str(parsed.get("workspace_dir", "")).strip_edges()
				if not wd.is_empty():
					workspace_dir = wd
				port = clampi(int(parsed.get("port", 8787)), 1024, 65535)
				lan_access = bool(parsed.get("lan_access", false))
				dark_mode = bool(parsed.get("dark_mode", true))
				author_ini = str(parsed.get("author_ini", "HM")).strip_edges().to_upper().substr(0, 2)
				whisper_url = str(parsed.get("whisper_url", whisper_url))
				whisper_model = str(parsed.get("whisper_model", whisper_model))
				whisper_lang = str(parsed.get("whisper_lang", whisper_lang))
				save_whisper_key = bool(parsed.get("save_whisper_key", false))
				whisper_key_saved = str(parsed.get("whisper_key_saved", "")) if save_whisper_key else ""
	DirAccess.make_dir_recursive_absolute(workspace_dir)

func save_config() -> void:
	var f := FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({
			"workspace_dir": workspace_dir,
			"port": port,
			"lan_access": lan_access,
			"dark_mode": dark_mode,
			"author_ini": author_ini,
			"whisper_url": whisper_url,
			"whisper_model": whisper_model,
			"whisper_lang": whisper_lang,
			"save_whisper_key": save_whisper_key,
			"whisper_key_saved": whisper_key_saved if save_whisper_key else "",
		}, "  "))
		f.close()

static func default_app_dir() -> String:
	return ProjectSettings.globalize_path("user://notebooks")

static func slugify(title: String) -> String:
	var low := title.strip_edges().to_lower()
	var out := ""
	var prev_dash := false
	for i in range(low.length()):
		var ch := low[i]
		var code := ch.unicode_at(0)
		var is_alnum := (code >= 97 and code <= 122) or (code >= 48 and code <= 57)
		if is_alnum:
			out += ch
			prev_dash = false
		elif not prev_dash and not out.is_empty():
			out += "-"
			prev_dash = true
	out = out.trim_suffix("-")
	return out if not out.is_empty() else "slmwiki"

static func _timestamp_utc() -> String:
	var dt := Time.get_datetime_dict_from_system(true)
	var ms := Time.get_ticks_msec() % 1000
	return "%04d%02d%02d%02d%02d%02d%03d" % [
		dt["year"], dt["month"], dt["day"],
		dt["hour"], dt["minute"], dt["second"], ms
	]

static func _count_archives(folder_abs: String) -> int:
	var arch_dir := folder_abs + "/_archiv"
	if not DirAccess.dir_exists_absolute(arch_dir):
		return 0
	var d := DirAccess.open(arch_dir)
	if d == null:
		return 0
	var n := 0
	d.list_dir_begin()
	var fn := d.get_next()
	while not fn.is_empty():
		if not d.current_is_dir() and fn.to_lower().ends_with(".html"):
			n += 1
		fn = d.get_next()
	d.list_dir_end()
	return n

static func _peek_title(file_abs: String, fallback: String) -> String:
	var f := FileAccess.open(file_abs, FileAccess.READ)
	if f == null:
		return fallback
	var txt := f.get_buffer(mini(f.get_length(), 90000)).get_string_from_utf8()
	f.close()
	var rx := RegEx.new()
	rx.compile('const NOTEBOOK_TITLE = "([^"]+)";')
	var m := rx.search(txt)
	if m != null and not m.get_string(1).is_empty():
		return m.get_string(1)
	var rx2 := RegEx.new()
	rx2.compile("<title>([^<]+)</title>")
	var m2 := rx2.search(txt)
	if m2 != null and not m2.get_string(1).is_empty():
		return m2.get_string(1)
	return fallback

static func _is_notebook_candidate(name: String) -> bool:
	var lower := name.to_lower()
	if not lower.ends_with(".html") or lower.begins_with("."):
		return false
	var technical := RegEx.new()
	technical.compile("^(?:sherpa.*|leaf(?:-custom)?|empty(?:[0-9]+|-custom|-notebook)?)\\.html?$")
	return technical.search(lower) == null

func scan_notebooks() -> Array:
	var out: Array = []
	var root := workspace_dir.replace("\\", "/").trim_suffix("/")
	if not DirAccess.dir_exists_absolute(root):
		return out

	var d := DirAccess.open(root)
	if d == null:
		return out

	var subdirs: Array[String] = []
	d.list_dir_begin()
	var entry := d.get_next()
	while not entry.is_empty():
		if not entry.begins_with(".") and entry != "_archiv":
			var full := root + "/" + entry
			if d.current_is_dir():
				subdirs.append(entry)
			elif _is_notebook_candidate(entry):
				out.append(_build_item(root, "", entry, full))
		entry = d.get_next()
	d.list_dir_end()

	subdirs.sort()
	for sub in subdirs:
		var sub_abs := root + "/" + sub
		var sd := DirAccess.open(sub_abs)
		if sd == null:
			continue
		sd.list_dir_begin()
		var fn := sd.get_next()
		while not fn.is_empty():
			if not sd.current_is_dir() and _is_notebook_candidate(fn):
				out.append(_build_item(sub_abs, sub, fn, sub_abs + "/" + fn))
			fn = sd.get_next()
		sd.list_dir_end()

	out.sort_custom(func(a, b): return int(a["mtime"]) > int(b["mtime"]))
	return out

func _build_item(folder_abs: String, subdir: String, filename: String, file_abs: String) -> Dictionary:
	var f := FileAccess.open(file_abs, FileAccess.READ)
	var sz := f.get_length() if f != null else 0
	if f != null:
		f.close()
	var mtime := FileAccess.get_modified_time(file_abs)
	var rel_url_path := (subdir.uri_encode() + "/" if not subdir.is_empty() else "") + filename.uri_encode()
	var dav_folder_rel := (subdir.uri_encode() + "/") if not subdir.is_empty() else ""
	return {
		"title": _peek_title(file_abs, filename.get_basename()),
		"subdir": subdir,
		"filename": filename,
		"file_abs": file_abs,
		"rel_url_path": rel_url_path,
		"dav_folder_rel": dav_folder_rel,
		"size_kb": maxi(1, sz / 1024),
		"mtime": mtime,
		"archives": _count_archives(folder_abs),
	}

func create_notebook(title: String) -> Dictionary:
	var clean_title := title.strip_edges().substr(0, 60)
	if clean_title.is_empty():
		return {"ok": false, "error": "Введите название книжки."}
	var slug := slugify(clean_title)
	var root := workspace_dir.replace("\\", "/").trim_suffix("/")
	var folder := root + "/" + slug
	var n := 2
	while DirAccess.dir_exists_absolute(folder):
		folder = "%s/%s-%d" % [root, slug, n]
		n += 1
	var folder_name := folder.get_file()
	# Note: SlmWiki's workFileName() uses slug(NOTEBOOK_TITLE) + "_data.html"
	var work_file := slug + "_data.html"
	var target_abs := folder + "/" + work_file

	var err := DirAccess.make_dir_recursive_absolute(folder)
	if err != OK:
		return {"ok": false, "error": "Не удалось создать папку: " + folder}

	var tpl_f := FileAccess.open(TEMPLATE_PATH, FileAccess.READ)
	if tpl_f == null:
		return {"ok": false, "error": "Не найден встроенный шаблон template.html"}
	var html := tpl_f.get_as_text()
	tpl_f.close()

	# Patch NOTEBOOK_TITLE and fresh NB_ID inside /*DATA_START*/.../*DATA_END*/
	var new_nb_id := ("nb" + str(Time.get_ticks_usec()) + str(randi())).md5_text().substr(0, 9)
	var ts := _timestamp_utc()
	var safe_title := JSON.stringify(clean_title).replace("<", "\\u003c")

	var rx_title := RegEx.new()
	rx_title.compile('const NOTEBOOK_TITLE = "[^"]*";')
	html = rx_title.sub(html, 'const NOTEBOOK_TITLE = %s;' % safe_title)

	var rx_nbid := RegEx.new()
	rx_nbid.compile('let NB_ID = "[^"]*";')
	html = rx_nbid.sub(html, 'let NB_ID = "%s";' % new_nb_id)

	var rx_snap := RegEx.new()
	rx_snap.compile('const SNAPSHOT_AT = "[^"]*";')
	html = rx_snap.sub(html, 'const SNAPSHOT_AT = "%s";' % ts)

	var out_f := FileAccess.open(target_abs, FileAccess.WRITE)
	if out_f == null:
		return {"ok": false, "error": "Не удалось записать файл: " + target_abs}
	out_f.store_string(html)
	out_f.close()

	return {
		"ok": true,
		"subdir": folder_name,
		"filename": work_file,
		"path": target_abs,
	}

func ensure_starter_notebook() -> void:
	if scan_notebooks().is_empty():
		create_notebook("SlmWiki")

static func get_lan_ip() -> String:
	for ip in IP.get_local_addresses():
		if ip.begins_with("192.168.") or ip.begins_with("10.") or ip.begins_with("172."):
			return ip
	return "127.0.0.1"
