class_name LocalWebDAVServer
extends RefCounted

## Multi-threaded local HTTP/1.1 + WebDAV server for SlmWiki self-overwriting.
## Runs on a background Thread so Quest 3S / Android focus changes or UI pauses never stall sockets.
## Supports: OPTIONS, GET, HEAD, MKCOL, COPY (with Overwrite: F), PUT, MOVE (atomic overwrite), DELETE.

var _tcp_server: TCPServer = null
var _thread: Thread = null
var _mutex: Mutex = Mutex.new()
var _running: bool = false

var _root_dir: String = ""
var _bind_addr: String = "127.0.0.1"
var _port: int = 8787
var _log_queue: Array[String] = []
var _dirty_notebooks: bool = false

const MAX_HEADER_BYTES := 65536
const MAX_BODY_BYTES := 64 * 1024 * 1024  # 64 MB safety cap
const READ_TIMEOUT_MS := 15000

func start_server(root_dir: String, port: int = 8787, bind_addr: String = "127.0.0.1") -> Dictionary:
	stop_server()
	var clean_root := _normalize_dir(root_dir)
	if clean_root.is_empty():
		return {"ok": false, "error": "Empty workspace directory"}
	DirAccess.make_dir_recursive_absolute(clean_root)
	if not DirAccess.dir_exists_absolute(clean_root):
		return {"ok": false, "error": "Cannot access directory: " + clean_root}

	var srv := TCPServer.new()
	var err := srv.listen(port, bind_addr)
	if err != OK:
		return {"ok": false, "error": "Cannot listen on %s:%d (err %d)" % [bind_addr, port, err]}

	_mutex.lock()
	_root_dir = clean_root
	_bind_addr = bind_addr
	_port = port
	_tcp_server = srv
	_running = true
	_mutex.unlock()

	_thread = Thread.new()
	var terr := _thread.start(_server_loop)
	if terr != OK:
		srv.stop()
		_mutex.lock()
		_running = false
		_tcp_server = null
		_mutex.unlock()
		return {"ok": false, "error": "Failed to start server thread (err %d)" % terr}

	_push_log("● WebDAV started on http://%s:%d/  →  %s" % [bind_addr, port, clean_root])
	return {"ok": true, "url": "http://%s:%d/" % [bind_addr, port]}

func stop_server() -> void:
	_mutex.lock()
	var was_running := _running
	_running = false
	var srv := _tcp_server
	_tcp_server = null
	_mutex.unlock()

	if srv != null:
		srv.stop()
	if _thread != null:
		if _thread.is_started():
			_thread.wait_to_finish()
		_thread = null
	if was_running:
		_push_log("○ WebDAV server stopped.")

func is_running() -> bool:
	_mutex.lock()
	var r := _running
	_mutex.unlock()
	return r

func get_port() -> int:
	return _port

func get_bind_addr() -> String:
	return _bind_addr

func get_root_dir() -> String:
	_mutex.lock()
	var d := _root_dir
	_mutex.unlock()
	return d

func drain_logs() -> PackedStringArray:
	_mutex.lock()
	var out := PackedStringArray()
	for s in _log_queue:
		out.append(s)
	_log_queue.clear()
	_mutex.unlock()
	return out

func consume_dirty_flag() -> bool:
	_mutex.lock()
	var d := _dirty_notebooks
	_dirty_notebooks = false
	_mutex.unlock()
	return d

func _push_log(msg: String) -> void:
	var dt := Time.get_datetime_dict_from_system(false)
	var stamp := "%02d:%02d:%02d" % [dt["hour"], dt["minute"], dt["second"]]
	_mutex.lock()
	_log_queue.append("[%s] %s" % [stamp, msg])
	if _log_queue.size() > 200:
		_log_queue.pop_front()
	_mutex.unlock()

func _mark_dirty() -> void:
	_mutex.lock()
	_dirty_notebooks = true
	_mutex.unlock()

func _server_loop() -> void:
	while true:
		_mutex.lock()
		var keep := _running
		var srv := _tcp_server
		var root := _root_dir
		_mutex.unlock()
		if not keep or srv == null:
			break
		if srv.is_connection_available():
			var peer := srv.take_connection()
			if peer != null:
				peer.set_no_delay(true)
				_handle_client(peer, root)
				peer.disconnect_from_host()
		else:
			OS.delay_msec(10)

func _handle_client(peer: StreamPeerTCP, root: String) -> void:
	var start_ms := Time.get_ticks_msec()
	var buf := PackedByteArray()
	var header_end := -1

	# 1. Read HTTP request headers
	while header_end < 0:
		peer.poll()
		var st := peer.get_status()
		var avail := peer.get_available_bytes()
		if avail > 0:
			var to_read := mini(avail, 16384)
			var rd := peer.get_partial_data(to_read)
			var chunk: PackedByteArray = rd[1]
			if chunk.size() > 0:
				buf.append_array(chunk)
				header_end = _find_crlf2(buf)
				if buf.size() > MAX_HEADER_BYTES and header_end < 0:
					_send_response(peer, 431, "Request Header Fields Too Large", {}, PackedByteArray())
					return
		else:
			if st != StreamPeerTCP.STATUS_CONNECTED:
				return
			if Time.get_ticks_msec() - start_ms > READ_TIMEOUT_MS:
				return
			OS.delay_msec(2)

	var header_text := buf.slice(0, header_end).get_string_from_utf8()
	var body := buf.slice(header_end + 4, buf.size())
	var lines := header_text.split("\r\n")
	if lines.is_empty():
		return

	var req_parts := lines[0].split(" ", false)
	if req_parts.size() < 2:
		_send_response(peer, 400, "Bad Request", {}, PackedByteArray())
		return

	var method := req_parts[0].to_upper()
	var raw_target := req_parts[1]
	var headers: Dictionary = {}
	for i in range(1, lines.size()):
		var c := lines[i].find(":")
		if c > 0:
			var hk := lines[i].substr(0, c).strip_edges().to_lower()
			var hv := lines[i].substr(c + 1).strip_edges()
			headers[hk] = hv

	# Honor Expect: 100-continue
	if str(headers.get("expect", "")).to_lower().find("100-continue") >= 0:
		peer.put_data("HTTP/1.1 100 Continue\r\n\r\n".to_utf8_buffer())

	# 2. Read remaining request body if Content-Length is present
	var content_len := int(str(headers.get("content-length", "0")))
	if content_len > MAX_BODY_BYTES:
		_send_response(peer, 413, "Payload Too Large", {}, PackedByteArray())
		return
	var is_chunked := str(headers.get("transfer-encoding", "")).to_lower().find("chunked") >= 0
	if content_len > 0:
		while body.size() < content_len:
			peer.poll()
			var avail := peer.get_available_bytes()
			if avail > 0:
				var need := mini(avail, content_len - body.size())
				var rd := peer.get_partial_data(need)
				var chunk: PackedByteArray = rd[1]
				if chunk.size() > 0:
					body.append_array(chunk)
				elif rd[0] != OK:
					break
			else:
				if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
					break
				if Time.get_ticks_msec() - start_ms > READ_TIMEOUT_MS:
					break
				OS.delay_msec(2)
		if body.size() > content_len:
			body = body.slice(0, content_len)
	elif is_chunked:
		# Read chunked body until 0\r\n\r\n
		while not _chunked_complete(body):
			peer.poll()
			var avail := peer.get_available_bytes()
			if avail > 0:
				var rd := peer.get_partial_data(mini(avail, 32768))
				var chunk: PackedByteArray = rd[1]
				if chunk.size() > 0:
					body.append_array(chunk)
				elif rd[0] != OK:
					break
			else:
				if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
					break
				if Time.get_ticks_msec() - start_ms > READ_TIMEOUT_MS:
					break
				OS.delay_msec(2)
		body = _decode_chunked(body)

	# 3. Dispatch HTTP / WebDAV method
	var rel_path := _sanitize_rel_path(raw_target)
	if rel_path == "__INVALID__":
		_send_response(peer, 403, "Forbidden", {}, "Forbidden path".to_utf8_buffer())
		return

	# Packaged host resources are not writable files in the WebDAV workspace.
	if _is_sherpa_resource(rel_path):
		_handle_sherpa_resource(peer, method, rel_path)
		return
	var full_path := root if rel_path.is_empty() else (root + "/" + rel_path)

	match method:
		"OPTIONS":
			_send_response(peer, 200, "OK", {
				"DAV": "1, 2",
				"MS-Author-Via": "DAV",
				"Allow": "OPTIONS, GET, HEAD, PUT, MKCOL, COPY, MOVE, DELETE",
			}, PackedByteArray())
		"GET", "HEAD":
			_handle_get_head(peer, method, rel_path, full_path)
		"MKCOL":
			_handle_mkcol(peer, rel_path, full_path)
		"PUT":
			_handle_put(peer, rel_path, full_path, body)
		"COPY":
			_handle_copy(peer, root, rel_path, full_path, headers)
		"MOVE":
			_handle_move(peer, root, rel_path, full_path, headers)
		"DELETE":
			_handle_delete(peer, rel_path, full_path)
		_:
			_send_response(peer, 405, "Method Not Allowed", {"Allow": "OPTIONS, GET, HEAD, PUT, MKCOL, COPY, MOVE, DELETE"}, PackedByteArray())

const SHERPA_URL_PATH := "/__sherpa__/sherpa1.7e3.html"
const SHERPA_EMPTY_URL_PATH := "/__sherpa__/empty-notebook.html"

static func _is_sherpa_resource(path: String) -> bool:
	return path == "__sherpa__" or path.begins_with("__sherpa__/")

func _handle_sherpa_resource(peer: StreamPeerTCP, method: String, path: String) -> void:
	if method != "GET" and method != "HEAD":
		_send_response(peer, 405, "Method Not Allowed", {"Allow": "GET, HEAD"}, PackedByteArray())
		return
	var asset := ""
	match "/" + path:
		SHERPA_URL_PATH:
			asset = "res://data/sherpa1.7e3.html"
		SHERPA_EMPTY_URL_PATH:
			asset = "res://data/template.html"
		_:
			_send_response(peer, 404, "Not Found", {}, PackedByteArray())
			return
	var f := FileAccess.open(asset, FileAccess.READ)
	if f == null:
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())
		return
	var body := f.get_buffer(f.get_length())
	f.close()
	var asset_headers := {"Content-Type": "text/html; charset=utf-8", "Cache-Control": "no-store"}
	if "/" + path == SHERPA_EMPTY_URL_PATH:
		asset_headers["Content-Disposition"] = 'attachment; filename="empty-notebook.html"'
	_send_response(peer, 200, "OK", asset_headers, PackedByteArray() if method == "HEAD" else body, body.size())

func _handle_get_head(peer: StreamPeerTCP, method: String, rel_path: String, full_path: String) -> void:
	if DirAccess.dir_exists_absolute(full_path):
		var html_idx := _render_dir_index(rel_path, full_path)
		var b := html_idx.to_utf8_buffer()
		_send_response(peer, 200, "OK", {
			"Content-Type": "text/html; charset=utf-8",
			"Cache-Control": "no-store, no-cache, must-revalidate",
		}, PackedByteArray() if method == "HEAD" else b, b.size())
		return

	if not FileAccess.file_exists(full_path):
		_send_response(peer, 404, "Not Found", {"Content-Type": "text/plain; charset=utf-8"}, PackedByteArray() if method == "HEAD" else "Not found".to_utf8_buffer())
		return

	var f := FileAccess.open(full_path, FileAccess.READ)
	if f == null:
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())
		return
	var file_len := f.get_length()
	var data := PackedByteArray() if method == "HEAD" else f.get_buffer(file_len)
	f.close()

	_send_response(peer, 200, "OK", {
		"Content-Type": _mime_for(full_path),
		"Cache-Control": "no-store, no-cache, must-revalidate",
	}, data, file_len)
	if method == "GET" and full_path.ends_with(".html"):
		_push_log("GET /%s (%d KB)" % [rel_path, file_len / 1024])

func _handle_mkcol(peer: StreamPeerTCP, rel_path: String, full_path: String) -> void:
	if DirAccess.dir_exists_absolute(full_path):
		_send_response(peer, 200, "OK", {}, PackedByteArray())
		return
	var err := DirAccess.make_dir_recursive_absolute(full_path)
	if err == OK:
		_push_log("MKCOL /%s" % rel_path)
		_send_response(peer, 201, "Created", {}, PackedByteArray())
	else:
		_push_log("✗ MKCOL /%s failed (err %d)" % [rel_path, err])
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())

func _handle_put(peer: StreamPeerTCP, rel_path: String, full_path: String, body: PackedByteArray) -> void:
	var parent := full_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var existed := FileAccess.file_exists(full_path)
	var f := FileAccess.open(full_path, FileAccess.WRITE)
	if f == null:
		_push_log("✗ PUT /%s failed (cannot open for write)" % rel_path)
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())
		return
	f.store_buffer(body)
	f.close()
	_push_log("PUT /%s (%d KB)" % [rel_path, body.size() / 1024])
	_mark_dirty()
	if existed:
		_send_response(peer, 204, "No Content", {}, PackedByteArray())
	else:
		_send_response(peer, 201, "Created", {}, PackedByteArray())

func _handle_copy(peer: StreamPeerTCP, root: String, rel_path: String, src_full: String, headers: Dictionary) -> void:
	if not FileAccess.file_exists(src_full):
		_send_response(peer, 404, "Not Found", {}, PackedByteArray())
		return
	var dest_rel := _parse_destination_header(str(headers.get("destination", "")))
	if dest_rel == "__INVALID__" or dest_rel.is_empty():
		_send_response(peer, 400, "Bad Request", {}, "Invalid Destination header".to_utf8_buffer())
		return
	if _is_sherpa_resource(dest_rel):
		_send_response(peer, 403, "Forbidden", {}, PackedByteArray())
		return
	var dst_full := root + "/" + dest_rel
	var overwrite := str(headers.get("overwrite", "T")).to_upper()
	var existed := FileAccess.file_exists(dst_full)
	if overwrite == "F" and existed:
		_push_log("✗ COPY blocked (Overwrite: F): /%s exists" % dest_rel)
		_send_response(peer, 412, "Precondition Failed", {}, PackedByteArray())
		return

	var parent := dst_full.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)

	var fs := FileAccess.open(src_full, FileAccess.READ)
	if fs == null:
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())
		return
	var bytes := fs.get_buffer(fs.get_length())
	fs.close()

	var fd := FileAccess.open(dst_full, FileAccess.WRITE)
	if fd == null:
		_push_log("✗ COPY /%s → /%s failed (write)" % [rel_path, dest_rel])
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())
		return
	fd.store_buffer(bytes)
	fd.close()

	_push_log("★ ARCHIVE COPY /%s → /%s" % [rel_path, dest_rel])
	_mark_dirty()
	if existed:
		_send_response(peer, 204, "No Content", {}, PackedByteArray())
	else:
		_send_response(peer, 201, "Created", {}, PackedByteArray())

func _handle_move(peer: StreamPeerTCP, root: String, rel_path: String, src_full: String, headers: Dictionary) -> void:
	if not FileAccess.file_exists(src_full):
		_send_response(peer, 404, "Not Found", {}, PackedByteArray())
		return
	var dest_rel := _parse_destination_header(str(headers.get("destination", "")))
	if dest_rel == "__INVALID__" or dest_rel.is_empty():
		_send_response(peer, 400, "Bad Request", {}, "Invalid Destination header".to_utf8_buffer())
		return
	if _is_sherpa_resource(dest_rel):
		_send_response(peer, 403, "Forbidden", {}, PackedByteArray())
		return
	var dst_full := root + "/" + dest_rel
	var overwrite := str(headers.get("overwrite", "T")).to_upper()
	var existed := FileAccess.file_exists(dst_full)
	if overwrite == "F" and existed:
		_send_response(peer, 412, "Precondition Failed", {}, PackedByteArray())
		return

	var parent := dst_full.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)

	var err := DirAccess.rename_absolute(src_full, dst_full)
	if err != OK and existed:
		# Windows/FAT fallback when destination exists: remove old (already archived!) and rename
		DirAccess.remove_absolute(dst_full)
		err = DirAccess.rename_absolute(src_full, dst_full)
	if err != OK:
		# Final fallback: copy bytes then remove .tmp
		var fs := FileAccess.open(src_full, FileAccess.READ)
		if fs != null:
			var b := fs.get_buffer(fs.get_length())
			fs.close()
			var fd := FileAccess.open(dst_full, FileAccess.WRITE)
			if fd != null:
				fd.store_buffer(b)
				fd.close()
				DirAccess.remove_absolute(src_full)
				err = OK

	if err != OK:
		_push_log("✗ MOVE /%s → /%s failed (err %d)" % [rel_path, dest_rel, err])
		_send_response(peer, 500, "Internal Server Error", {}, PackedByteArray())
		return

	_push_log("★ OVERWRITE MOVE /%s → /%s" % [rel_path, dest_rel])
	_mark_dirty()
	_send_response(peer, 204 if existed else 201, "No Content" if existed else "Created", {}, PackedByteArray())

func _handle_delete(peer: StreamPeerTCP, rel_path: String, full_path: String) -> void:
	if rel_path.find("_archiv") >= 0:
		_send_response(peer, 403, "Forbidden", {}, "Archive deletion disabled".to_utf8_buffer())
		return
	if FileAccess.file_exists(full_path):
		var err := DirAccess.remove_absolute(full_path)
		if err == OK:
			_push_log("DELETE /%s" % rel_path)
			_mark_dirty()
			_send_response(peer, 204, "No Content", {}, PackedByteArray())
			return
	_send_response(peer, 404, "Not Found", {}, PackedByteArray())

func _send_response(peer: StreamPeerTCP, code: int, reason: String, headers: Dictionary, body: PackedByteArray, content_len_override: int = -1) -> void:
	var clen := content_len_override if content_len_override >= 0 else body.size()
	var lines := PackedStringArray([
		"HTTP/1.1 %d %s" % [code, reason],
		"Server: SlmWiki-Hub-Godot/1.0",
		"Access-Control-Allow-Origin: *",
		"Access-Control-Allow-Methods: OPTIONS, GET, HEAD, PUT, MKCOL, COPY, MOVE, DELETE",
		"Access-Control-Allow-Headers: Content-Type, Authorization, Destination, Overwrite, Depth",
		"Content-Length: %d" % clen,
		"Connection: close",
	])
	for hk in headers.keys():
		lines.append("%s: %s" % [str(hk), str(headers[hk])])
	var head := ("\r\n".join(lines) + "\r\n\r\n").to_utf8_buffer()
	_put_all(peer, head)
	if body.size() > 0:
		_put_all(peer, body)

func _put_all(peer: StreamPeerTCP, data: PackedByteArray) -> void:
	var sent := 0
	var total := data.size()
	var start_ms := Time.get_ticks_msec()
	while sent < total:
		peer.poll()
		if peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			return
		var end_i := mini(sent + 32768, total)
		var wr := peer.put_partial_data(data.slice(sent, end_i))
		var err: int = wr[0]
		var n: int = wr[1]
		if err != OK:
			return
		sent += n
		if n == 0:
			if Time.get_ticks_msec() - start_ms > READ_TIMEOUT_MS:
				return
			OS.delay_msec(1)

func _render_dir_index(rel_path: String, full_path: String) -> String:
	var d := DirAccess.open(full_path)
	var items := PackedStringArray()
	if d != null:
		d.list_dir_begin()
		var fname := d.get_next()
		while not fname.is_empty():
			if not fname.begins_with("."):
				var is_d := d.current_is_dir()
				var display := fname + ("/" if is_d else "")
				var href := "/" + ((rel_path + "/") if not rel_path.is_empty() else "") + fname.uri_encode() + ("/" if is_d else "")
				items.append("<li><a href=\"%s\">%s</a></li>" % [href, display.xml_escape()])
			fname = d.get_next()
		d.list_dir_end()
	items.sort()
	return "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><meta name=\"viewport\" content=\"width=device-width,initial-scale=1\"><title>SlmWiki Hub /%s</title><style>body{font:18px/1.6 system-ui,sans-serif;background:#111;color:#f4f4f4;padding:24px;}a{color:#9ae6b4;text-decoration:none;}li{margin:8px 0;}</style></head><body><h2>✶ SlmWiki Hub — /%s</h2><ul>%s</ul></body></html>" % [
		rel_path.xml_escape(),
		rel_path.xml_escape(),
		"\n".join(items),
	]

static func _normalize_dir(p: String) -> String:
	var s := p.strip_edges().replace("\\", "/")
	while s.length() > 1 and s.ends_with("/"):
		s = s.substr(0, s.length() - 1)
	return s

static func _sanitize_rel_path(raw_target: String) -> String:
	var s := raw_target.strip_edges()
	var q := s.find("?")
	if q >= 0:
		s = s.substr(0, q)
	var h := s.find("#")
	if h >= 0:
		s = s.substr(0, h)
	s = s.uri_decode().replace("\\", "/")
	var parts := PackedStringArray()
	for seg in s.split("/"):
		if seg.is_empty() or seg == ".":
			continue
		if seg == "..":
			return "__INVALID__"
		parts.append(seg)
	return "/".join(parts)

static func _parse_destination_header(dest: String) -> String:
	var s := dest.strip_edges()
	if s.is_empty():
		return "__INVALID__"
	if s.begins_with("http://") or s.begins_with("https://"):
		var idx := s.find("://")
		var slash := s.find("/", idx + 3)
		if slash < 0:
			return ""
		s = s.substr(slash)
	return _sanitize_rel_path(s)

static func _mime_for(path: String) -> String:
	var lo := path.to_lower()
	if lo.ends_with(".html") or lo.ends_with(".htm"):
		return "text/html; charset=utf-8"
	if lo.ends_with(".json"):
		return "application/json; charset=utf-8"
	if lo.ends_with(".txt") or lo.ends_with(".md") or lo.ends_with(".log"):
		return "text/plain; charset=utf-8"
	if lo.ends_with(".css"):
		return "text/css; charset=utf-8"
	if lo.ends_with(".js"):
		return "application/javascript; charset=utf-8"
	if lo.ends_with(".svg"):
		return "image/svg+xml"
	if lo.ends_with(".zip"):
		return "application/zip"
	return "application/octet-stream"

static func _find_crlf2(buf: PackedByteArray) -> int:
	var n := buf.size()
	for i in range(0, n - 3):
		if buf[i] == 13 and buf[i + 1] == 10 and buf[i + 2] == 13 and buf[i + 3] == 10:
			return i
	return -1

static func _chunked_complete(buf: PackedByteArray) -> bool:
	var n := buf.size()
	if n < 5:
		return false
	var tail := buf.slice(maxi(0, n - 10), n).get_string_from_ascii()
	return tail.find("0\r\n\r\n") >= 0

static func _decode_chunked(raw: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	var pos := 0
	var n := raw.size()
	while pos < n:
		var line_end := -1
		for i in range(pos, n - 1):
			if raw[i] == 13 and raw[i + 1] == 10:
				line_end = i
				break
		if line_end < 0:
			break
		var hex_line := raw.slice(pos, line_end).get_string_from_ascii().strip_edges()
		var semi := hex_line.find(";")
		if semi >= 0:
			hex_line = hex_line.substr(0, semi).strip_edges()
		var sz := hex_line.hex_to_int()
		pos = line_end + 2
		if sz <= 0:
			break
		if pos + sz > n:
			out.append_array(raw.slice(pos, n))
			break
		out.append_array(raw.slice(pos, pos + sz))
		pos += sz + 2
	return out
