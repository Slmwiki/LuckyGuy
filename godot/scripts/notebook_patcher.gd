class_name NotebookPatcher
extends RefCounted

## Directly appends a voice/text note into a target SlmWiki .html notebook on disk,
## preserving the verified SlmWiki Core β1 pure (fmt: 2) data block:
## 1. Unpacks DATA_Z (or initialTiddlers)
## 2. Appends to J-YYYY-MM-DD (or creates J-YYYY-MM-DD-HHMMSS for ♡ / §) with SHA-256 chk and fmt: 2
## 3. Patches DATA_START..DATA_END in-place without dropping new vD2.9.5+ metadata variables
## 4. Archives previous .html to <folder>/_archiv/<stem>_<ts>.html (never overwrites!)
## 5. Atomically writes <target>.tmp and renames over <target>
## 6. Appends metadata line to <folder>/_archiv/index.txt

static func _js_safe(val) -> String:
	return JSON.stringify(val).replace("<", "\\u003c").replace(">", "\\u003e")

# Each canonical data slot occupies exactly one line. Match through the final
# semicolon, not the first semicolon inside a JSON string. Fail closed if the
# layout is ambiguous instead of rebuilding or guessing a core pin.
static func _slot(block: String, name: String) -> RegExMatch:
	var rx := RegEx.new()
	if rx.compile("(?m)^[ \\t]*(?:const|let)[ \\t]+" + name + "[ \\t]*=[ \\t]*(.*);[ \\t]*\\r?$") != OK:
		return null
	var found := rx.search_all(block)
	return found[0] if found.size() == 1 else null

static func _patch_data_block(old_block: String, tiddlers: Dictionary, log_entries: Array, ts: String) -> Dictionary:
	var z := SlmInflate.pack_z({"t": tiddlers, "l": log_entries})
	var values := {
		"initialTiddlers": "{}" if not z.is_empty() else _js_safe(tiddlers),
		"initialLog": "[]" if not z.is_empty() else _js_safe(log_entries),
		"DATA_Z": _js_safe(z),
		"SNAPSHOT_AT": _js_safe(ts),
	}
	var patched := old_block
	for name in values:
		var m := _slot(patched, name)
		if m == null:
			return {"ok": false, "error": "Неоднозначный слот данных: " + name}
		patched = patched.substr(0, m.get_start(1)) + values[name] + patched.substr(m.get_end(1))
	var check := _extract_data(patched)
	if not check["ok"] or JSON.stringify(check["tiddlers"]) != JSON.stringify(JSON.parse_string(JSON.stringify(tiddlers))) or JSON.stringify(check["log"]) != JSON.stringify(JSON.parse_string(JSON.stringify(log_entries))):
		return {"ok": false, "error": "Контрольное чтение изменённого блока не совпало; файл не изменён."}
	return {"ok": true, "text": patched}

static func _extract_data(block: String) -> Dictionary:
	var parsed := {}
	for name in ["initialTiddlers", "initialLog", "DATA_Z", "SNAPSHOT_AT", "CORE_PIN_FILE"]:
		var m := _slot(block, name)
		if m == null:
			return {"ok": false, "error": "Не найден единственный слот " + name}
		var json := JSON.new()
		if json.parse(m.get_string(1)) != OK:
			return {"ok": false, "error": "Неверный JSON в слоте " + name}
		parsed[name] = json.data
	if typeof(parsed["initialTiddlers"]) != TYPE_DICTIONARY or typeof(parsed["initialLog"]) != TYPE_ARRAY or typeof(parsed["DATA_Z"]) != TYPE_STRING or typeof(parsed["SNAPSHOT_AT"]) != TYPE_STRING or typeof(parsed["CORE_PIN_FILE"]) != TYPE_STRING:
		return {"ok": false, "error": "Неверные типы данных SlmWiki."}
	var tiddlers: Dictionary = parsed["initialTiddlers"]
	var log_entries: Array = parsed["initialLog"]
	var z: String = parsed["DATA_Z"]
	if not z.is_empty():
		var u := SlmInflate.unpack_z(z)
		if not u["ok"]:
			return {"ok": false, "error": "Ошибка распаковки DATA_Z: " + str(u.get("error", ""))}
		var obj: Dictionary = u["obj"]
		if typeof(obj.get("t")) != TYPE_DICTIONARY or typeof(obj.get("l")) != TYPE_ARRAY:
			return {"ok": false, "error": "Неверный формат DATA_Z."}
		tiddlers = obj["t"]
		log_entries = obj["l"]
	var pin: String = parsed["CORE_PIN_FILE"]
	if pin.length() != 16 or not SlmCore.verify_core(tiddlers, pin)["ok"]:
		return {"ok": false, "error": "Проверка CORE_PIN / T.chk не пройдена; исходник не изменён."}
	return {"ok": true, "tiddlers": tiddlers, "log": log_entries, "pin": pin}

static func _make_snapshot(t: Dictionary) -> Dictionary:
	var p: Dictionary = t.get("parsed", {})
	var tl: Dictionary = p.get("tail", {})
	return {
		"ver": int(tl.get("ver", 1)),
		"mod": str(t.get("modified", "")),
		"owner": str(tl.get("owner", "")),
		"title": str(t.get("title", "")),
		"tags": t.get("tags", []).duplicate(),
		"content": str(p.get("content", "")),
		"links": p.get("links", []).duplicate(),
	}

static func append_voice_note(file_abs: String, text: String, mark: String, author_ini: String) -> Dictionary:
	var clean_text := text.strip_edges()
	if clean_text.is_empty():
		return {"ok": false, "error": "Пустой текст заметки."}
	if not FileAccess.file_exists(file_abs):
		return {"ok": false, "error": "Файл книжки не найден: " + file_abs}

	var f_in := FileAccess.open(file_abs, FileAccess.READ)
	if f_in == null:
		return {"ok": false, "error": "Не удалось открыть файл для чтения."}
	var old_html := f_in.get_as_text()
	f_in.close()

	var start_rx := RegEx.new()
	var end_rx := RegEx.new()
	start_rx.compile("(?m)^[ \\t]*/\\*DATA_START\\*/[ \\t]*\\r?$")
	end_rx.compile("(?m)^[ \\t]*/\\*DATA_END\\*/[ \\t]*\\r?$")
	var starts := start_rx.search_all(old_html)
	var ends := end_rx.search_all(old_html)
	if starts.size() != 1 or ends.size() != 1 or ends[0].get_start() <= starts[0].get_end():
		return {"ok": false, "error": "Не найден единственный блок /*DATA_START*/.../*DATA_END*/."}
	var i := starts[0].get_end()
	var k := ends[0].get_start()

	var old_block := old_html.substr(i, k - i)
	var ex := _extract_data(old_block)
	if not ex["ok"]:
		return ex

	var tiddlers: Dictionary = ex["tiddlers"]
	var log_entries: Array = ex["log"] if typeof(ex["log"]) == TYPE_ARRAY else []

	var owner := author_ini.strip_edges().to_upper().substr(0, 2)
	if owner.is_empty():
		owner = "HM"
	var norm_mark: String = str(SlmCore.DIALECT.get(mark, mark))
	var ts := SlmCore.get_timestamp()
	var day := "%s-%s-%s" % [ts.substr(0, 4), ts.substr(4, 2), ts.substr(6, 2)]
	var hm := "%s:%s" % [ts.substr(8, 2), ts.substr(10, 2)]

	var note_id := ""
	if norm_mark == SlmCore.MARKERS["personal"] or norm_mark == SlmCore.MARKERS["internal"]:
		note_id = "J-%s-%s" % [day, ts.substr(8, 6)]
		if tiddlers.has(note_id):
			return {"ok": false, "error": "Запись этой секунды уже существует; повторите через секунду."}
		var tags: Array = ["journal", "voice", norm_mark]
		var rec := {
			"id": note_id,
			"title": day + " " + hm,
			"tags": tags,
			"created": ts,
			"modified": ts,
			"history": [],
			"parsed": {
				"anchor": note_id,
				"content": clean_text,
				"links": [],
				"tail": {
					"ver": 1,
					"mod": ts,
					"chk": "",
					"fmt": SlmCore.FMT_VERSION,
					"owner": owner,
					"public": false,
					"notebook": "journal",
				},
			},
		}
		rec["parsed"]["tail"]["chk"] = SlmCore.make_chk(rec)
		tiddlers[note_id] = rec
		log_entries.append({"ts": ts, "op": "create", "id": note_id, "title": rec["title"], "owner": owner, "ver": 1})
	else:
		note_id = "J-" + day
		var prefix := (norm_mark + " ") if not norm_mark.is_empty() else ""
		var entry_line := "%s[%s] %s" % [prefix, hm, clean_text]
		if tiddlers.has(note_id):
			var rec: Dictionary = tiddlers[note_id]
			if not rec.has("history") or typeof(rec["history"]) != TYPE_ARRAY:
				rec["history"] = []
			if not rec.has("tags") or typeof(rec["tags"]) != TYPE_ARRAY:
				rec["tags"] = ["journal"]
			if not rec.has("parsed") or typeof(rec["parsed"]) != TYPE_DICTIONARY:
				rec["parsed"] = {"anchor": note_id, "content": "", "links": [], "tail": {}}
			if not rec["parsed"].has("links") or typeof(rec["parsed"]["links"]) != TYPE_ARRAY:
				rec["parsed"]["links"] = []
			if not rec["parsed"].has("tail") or typeof(rec["parsed"]["tail"]) != TYPE_DICTIONARY:
				rec["parsed"]["tail"] = {}
			rec["history"].append(_make_snapshot(rec))
			var prev_content := str(rec["parsed"].get("content", ""))
			rec["parsed"]["content"] = (prev_content + "\n\n" + entry_line) if not prev_content.is_empty() else entry_line
			if not norm_mark.is_empty() and not rec["tags"].has(norm_mark):
				rec["tags"].append(norm_mark)
			if not rec["tags"].has("voice"):
				rec["tags"].append("voice")
			rec["modified"] = ts
			var tl: Dictionary = rec["parsed"]["tail"]
			tl["mod"] = ts
			tl["ver"] = int(tl.get("ver", 1)) + 1
			tl["fmt"] = SlmCore.FMT_VERSION
			tl["owner"] = owner
			tl["public"] = not rec["tags"].has(SlmCore.MARKERS["personal"]) and not rec["tags"].has(SlmCore.MARKERS["internal"])
			if not tl.has("notebook") or str(tl["notebook"]).is_empty():
				tl["notebook"] = "journal"
			tl["chk"] = SlmCore.make_chk(rec)
			log_entries.append({"ts": ts, "op": "update", "id": note_id, "title": str(rec.get("title", day)), "owner": owner, "ver": tl["ver"]})
		else:
			var tags: Array = ["journal", "voice"]
			if not norm_mark.is_empty():
				tags.append(norm_mark)
			var rec := {
				"id": note_id,
				"title": day,
				"tags": tags,
				"created": ts,
				"modified": ts,
				"history": [],
				"parsed": {
					"anchor": note_id,
					"content": entry_line,
					"links": [],
					"tail": {
						"ver": 1,
						"mod": ts,
						"chk": "",
						"fmt": SlmCore.FMT_VERSION,
						"owner": owner,
						"public": true,
						"notebook": "journal",
					},
				},
			}
			rec["parsed"]["tail"]["chk"] = SlmCore.make_chk(rec)
			tiddlers[note_id] = rec
			log_entries.append({"ts": ts, "op": "create", "id": note_id, "title": day, "owner": owner, "ver": 1})

	# Patch DATA_START..DATA_END preserving all file metadata from existing DATA block
	var patch := _patch_data_block(old_block, tiddlers, log_entries, ts)
	if not patch["ok"]:
		return patch
	var new_html := old_html.substr(0, i) + str(patch["text"]) + old_html.substr(k)

	# Step 1: Archive old version to <folder>/_archiv/<stem>_<ts>.html
	var folder := file_abs.get_base_dir()
	var fname := file_abs.get_file()
	var stem := fname.trim_suffix(".html")
	var arch_dir := folder + "/_archiv"
	DirAccess.make_dir_recursive_absolute(arch_dir)
	var arch_path := "%s/%s_%s.html" % [arch_dir, stem, ts]
	var suffix := 1
	while FileAccess.file_exists(arch_path):
		arch_path = "%s/%s_%s_%d.html" % [arch_dir, stem, ts, suffix]
		suffix += 1

	var f_arch := FileAccess.open(arch_path, FileAccess.WRITE)
	if f_arch == null:
		return {"ok": false, "error": "Не удалось создать архивную копию: " + arch_path}
	f_arch.store_string(old_html)
	f_arch.close()
	if FileAccess.get_file_as_string(arch_path) != old_html:
		return {"ok": false, "error": "Контрольное чтение архива не совпало; исходник не изменён."}

	# Step 2: Write .tmp and atomically rename over target
	var tmp_path := file_abs + ".tmp"
	var tmp_suffix := 1
	while FileAccess.file_exists(tmp_path):
		tmp_path = file_abs + "." + str(tmp_suffix) + ".tmp"
		tmp_suffix += 1
	var f_tmp := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f_tmp == null:
		return {"ok": false, "error": "Не удалось записать временный файл: " + tmp_path}
	f_tmp.store_string(new_html)
	f_tmp.close()
	if FileAccess.get_file_as_string(tmp_path) != new_html:
		return {"ok": false, "error": "Контрольное чтение временной копии не совпало; исходник не изменён."}
	if FileAccess.get_file_as_string(file_abs) != old_html:
		return {"ok": false, "error": "Книжка изменена другим процессом; исходник и временная копия сохранены."}

	var rerr := DirAccess.rename_absolute(tmp_path, file_abs)
	if rerr != OK:
		# Never fall back to truncating the original file.
		return {"ok": false, "error": "Атомарная замена не удалась (code %d); исходник и временная копия сохранены." % rerr}

	# Step 3: Append metadata line to <folder>/_archiv/index.txt
	var idx_path := arch_dir + "/index.txt"
	var existing_idx := ""
	if FileAccess.file_exists(idx_path):
		var f_ir := FileAccess.open(idx_path, FileAccess.READ)
		if f_ir != null:
			existing_idx = f_ir.get_as_text()
			f_ir.close()
	var f_iw := FileAccess.open(idx_path, FileAccess.WRITE)
	if f_iw != null:
		if not existing_idx.is_empty() and not existing_idx.ends_with("\n"):
			existing_idx += "\n"
		var line := "%s\t%s\t%s\tvoice\t%s\tfmt:2\n" % [ts, arch_path.get_file(), note_id, owner]
		f_iw.store_string(existing_idx + line)
		f_iw.close()

	return {
		"ok": true,
		"id": note_id,
		"note_id": note_id,
		"archive": arch_path,
		"arch_file": arch_path.get_file(),
		"ts": ts,
	}
