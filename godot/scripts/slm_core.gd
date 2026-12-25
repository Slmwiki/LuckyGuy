class_name SlmCore
extends RefCounted

## Native fmt: 2 record helpers. Compatibility with the bundled Core β1 empty is regression-tested.
## Handles SHA-256 canon/checksums, packet wire format, markers, dialects, and core verification.

const CORE_IDS: Array[String] = ["CONSTITUTION", "FORMAT", "PROTOCOL", "MARKERS-AGREEMENT"]
const BASE_NB: String = "base"
const FMT_VERSION: int = 2

const MARKERS := {
	"core": "○",
	"kernel": "●",
	"work": "◇",
	"significant": "◆",
	"personal": "♡",
	"layer": "♤",
	"archiveDeep": "♧",
	"archiveFocus": "☆",
	"snow": "‡",
	"internal": "§",
	"attention": "°",
	"ok": "•",
	"repaired": "▪︎",
	"bud": "⁂",
	"sprout": "⚘",
	"project": "✾",
	"result": "✿",
	"commerce": "€",
	"yen": "¥",
	"cancel": "✘",
}

const DIALECT := {
	"¥": "€",
}

const NOT_RECOMMENDED: Array[String] = ["♣", "♥", "♠"]

const QUICK_MARKS := [
	["", "None"],
	["☆", "Focus"],
	["✾", "Project"],
	["⚘", "Sprout"],
	["⁂", "Bud"],
	["♡", "Human"],
	["§", "Internal"],
	["€", "Commerce"],
]

const MACHINE_SYMS := {
	"AI": "✧",
	"CS": "❉",
	"CL": "❉",
	"GM": "✦",
	"DS": "⊙",
	"GPT": "∴",
	"QW": "⨈",
	"MI": "≊",
	"PP": "∰",
	"GK": "⊤",
	"MM": "∞",
	"CP": "❖",
}

static func join_arr(arr: Array, sep: String) -> String:
	var psa := PackedStringArray()
	for x in arr:
		psa.append(str(x))
	return sep.join(psa)

static func get_timestamp() -> String:
	var dt := Time.get_datetime_dict_from_system(true)
	var ms := Time.get_ticks_msec() % 1000
	return "%04d%02d%02d%02d%02d%02d%03d" % [
		dt["year"], dt["month"], dt["day"],
		dt["hour"], dt["minute"], dt["second"], ms
	]

static func fmt_ts(ts: String) -> String:
	if ts.length() < 14:
		return ts if not ts.is_empty() else "—"
	return "%s-%s-%s %s:%s:%s" % [
		ts.substr(0, 4), ts.substr(4, 2), ts.substr(6, 2),
		ts.substr(8, 2), ts.substr(10, 2), ts.substr(12, 2)
	]

static func sha256_hex(s: String) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(s.to_utf8_buffer())
	return ctx.finish().hex_encode()

static func sum16(s: String) -> String:
	return sha256_hex(s).substr(0, 16).to_upper()

static func _json_str_array(arr: Array) -> String:
	var parts := PackedStringArray()
	for item in arr:
		parts.append(JSON.stringify(str(item)))
	return "[" + ",".join(parts) + "]"

static func canon(t: Dictionary) -> String:
	var parsed: Dictionary = t.get("parsed", {})
	var tags: Array = t.get("tags", [])
	var links: Array = parsed.get("links", []).duplicate()
	links.sort()
	return "{\"id\":%s,\"title\":%s,\"tags\":%s,\"content\":%s,\"links\":%s}" % [
		JSON.stringify(str(t.get("id", ""))),
		JSON.stringify(str(t.get("title", ""))),
		_json_str_array(tags),
		JSON.stringify(str(parsed.get("content", ""))),
		_json_str_array(links),
	]

static func make_chk(t: Dictionary) -> String:
	return "sha256:" + sum16(canon(t))

static func verify_chk(t: Dictionary) -> String:
	var tail: Dictionary = t.get("parsed", {}).get("tail", {})
	var c := str(tail.get("chk", ""))
	if c.is_empty():
		return "not signed"
	var h := c
	if h.begins_with("sha256:"):
		h = h.substr(7)
	elif h.begins_with("chk:"):
		h = h.substr(4)
	return "matches" if h.to_upper() == sum16(canon(t)) else "DOES NOT MATCH"

static func signs(tags: Array) -> Array:
	var out: Array = []
	for x in tags:
		var s := str(x)
		out.append(DIALECT.get(s, s))
	return out

static func is_base(t: Dictionary) -> bool:
	if t.is_empty():
		return false
	var nb := str(t.get("parsed", {}).get("tail", {}).get("notebook", ""))
	return nb == BASE_NB or CORE_IDS.has(str(t.get("id", "")))

static func validate_record(t: Dictionary) -> Dictionary:
	var why: Array[String] = []
	var att: Array[String] = []
	if t.is_empty():
		return {"ok": false, "mark": null, "why": ["not an object"], "attention": []}

	var id := str(t.get("id", ""))
	if id.is_empty():
		why.append("not a valid key")
	var title := str(t.get("title", ""))
	if title.is_empty():
		why.append("no title")
	if typeof(t.get("tags")) != TYPE_ARRAY:
		why.append("no tags")

	var p = t.get("parsed")
	if typeof(p) != TYPE_DICTIONARY or typeof(p.get("content")) != TYPE_STRING or typeof(p.get("links")) != TYPE_ARRAY:
		why.append("no body or links")
	else:
		var tl = p.get("tail")
		if typeof(tl) != TYPE_DICTIONARY or int(tl.get("ver", 0)) < 1:
			why.append("no tail")
		else:
			var mod_rx := RegEx.new()
			mod_rx.compile("^\\d{8,17}$")
			if mod_rx.search(str(tl.get("mod", ""))) == null:
				att.append("no valid time")
			if str(tl.get("owner", "")).is_empty():
				att.append("no author")
			if not str(tl.get("chk", "")).is_empty() and verify_chk(t) != "matches":
				att.append("sum does not match")

	var nr := PackedStringArray()
	for tg in t.get("tags", []):
		if NOT_RECOMMENDED.has(str(tg)):
			nr.append(str(tg))
	if not nr.is_empty():
		att.append("not recommended sign: " + "".join(nr))

	var ok := why.is_empty()
	var mark = (MARKERS["attention"] if not att.is_empty() else MARKERS["ok"]) if ok else null
	return {"ok": ok, "mark": mark, "why": why, "attention": att}

static func core_sum(coll: Dictionary) -> String:
	var present: Array[String] = []
	for k in CORE_IDS:
		if coll.has(k):
			present.append(k)
	present.sort()
	var lines := PackedStringArray()
	for k in present:
		lines.append("%s %s" % [k, sum16(canon(coll[k]))])
	return sum16("\n".join(lines))

static func verify_core(coll: Dictionary, expected_pin: String) -> Dictionary:
	var missing: Array[String] = []
	var tampered: Array[String] = []
	for k in CORE_IDS:
		if not coll.has(k):
			missing.append(k)
		elif verify_chk(coll[k]) != "matches":
			tampered.append(k)
	var s := core_sum(coll)
	var pinned := (s == expected_pin) if not expected_pin.is_empty() else true
	return {
		"ok": missing.is_empty() and tampered.is_empty() and pinned,
		"sum": s,
		"pinned": pinned,
		"missing": missing,
		"tampered": tampered,
	}

static func marker_values() -> Array:
	return MARKERS.values()

static func has_marker(t: Dictionary, mark: String) -> bool:
	var tags: Array = t.get("tags", [])
	return tags.has(mark) or signs(tags).has(DIALECT.get(mark, mark))

static func get_markers(t: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	var mv := marker_values()
	for tag in t.get("tags", []):
		if mv.has(tag):
			out.append(str(tag))
	return out

static func is_core(t: Dictionary) -> bool:
	return has_marker(t, MARKERS["core"]) or CORE_IDS.has(str(t.get("id", "")))

static func is_kernel(t: Dictionary) -> bool:
	return has_marker(t, MARKERS["kernel"])

static func is_log_day_id(id: String) -> bool:
	return id.begins_with("log-") and id.ends_with("-nb")

static func book_of(t: Dictionary) -> String:
	var nb := str(t.get("parsed", {}).get("tail", {}).get("notebook", ""))
	if not nb.is_empty():
		return nb
	var id := str(t.get("id", ""))
	if is_log_day_id(id):
		return "log"
	if is_core(t) or is_kernel(t):
		return "core"
	return "journal"

static func layer_of(t: Dictionary) -> String:
	var b := book_of(t)
	if b == "log":
		return "LOG"
	if is_core(t) or is_kernel(t) or b == "core":
		return "SYS"
	return "NBW"

static func escape_str(s: String) -> String:
	var r := s.replace("\\", "\\\\")
	r = r.replace("(", "\\(")
	r = r.replace(")", "\\)")
	r = r.replace("+", "\\+")
	r = r.replace("\n", "\\n")
	return r

static func escape_t(s: String) -> String:
	return escape_str(s).replace("|", "\\|")

static func unescape_str(s: String) -> String:
	var out := ""
	var i := 0
	var n := s.length()
	while i < n:
		if s[i] == "\\" and i + 1 < n:
			var nxt := s[i + 1]
			out += "\n" if nxt == "n" else nxt
			i += 2
		else:
			out += s[i]
			i += 1
	return out

static func split_unescaped(s: String, sep: String) -> Array[String]:
	var out: Array[String] = []
	var cur := ""
	var i := 0
	var n := s.length()
	while i < n:
		if s[i] == "\\" and i + 1 < n:
			cur += s[i] + s[i + 1]
			i += 2
		elif s[i] == sep:
			out.append(cur)
			cur = ""
			i += 1
		else:
			cur += s[i]
			i += 1
	out.append(cur)
	return out

static func build_packet(t: Dictionary) -> String:
	var parsed: Dictionary = t.get("parsed", {})
	var tl: Dictionary = parsed.get("tail", {}).duplicate(true)
	tl["title"] = str(t.get("title", t.get("id", "")))
	if not tl.has("fmt"):
		tl["fmt"] = FMT_VERSION
	var tail_json := JSON.stringify(tl).replace("<", "\\u003c").replace(">", "\\u003e")
	var links := PackedStringArray()
	for l in parsed.get("links", []):
		links.append(str(l))
	var tags := PackedStringArray()
	for tg in t.get("tags", []):
		tags.append(escape_t(str(tg)))
	return "[%s(%s)(%s)(%s+<!--%s-->)]" % [
		str(t.get("id", "")),
		escape_str(str(parsed.get("content", ""))),
		",".join(links),
		"|".join(tags),
		tail_json,
	]

static func parse_packet(text: String) -> Dictionary:
	var s := text.strip_edges()
	if not s.begins_with("["):
		return {"error": "not a packet"}
	var inner := s.substr(1, s.length() - 2) if s.ends_with("]") else s.substr(1)
	var ts := inner.rfind("<!--")
	if ts < 0:
		return {"error": "no json tail"}
	var te := inner.find("-->", ts)
	if te < 0:
		return {"error": "tail not closed"}
	var tail_str := inner.substr(ts + 4, te - ts - 4)
	var parsed_tail = JSON.parse_string(tail_str)
	if typeof(parsed_tail) != TYPE_DICTIONARY:
		return {"error": "tail is not JSON object"}
	inner = inner.substr(0, ts)
	if not inner.ends_with("+"):
		return {"error": "no + before tail"}
	inner = inner.substr(0, inner.length() - 1) + ")"
	var p0 := inner.find("(")
	if p0 <= 0:
		return {"error": "no key"}
	var groups: Array[String] = []
	var i := p0
	while i < inner.length():
		if inner[i] != "(":
			return {"error": "text between fields"}
		var depth := 0
		var j := i
		var val := ""
		while j < inner.length():
			var c := inner[j]
			if c == "\\" and j + 1 < inner.length():
				val += c + inner[j + 1]
				j += 2
				continue
			if c == "(":
				depth += 1
				if depth > 1:
					val += c
				j += 1
				continue
			if c == ")":
				depth -= 1
				if depth == 0:
					break
				val += c
				j += 1
				continue
			val += c
			j += 1
		if depth != 0:
			return {"error": "field not closed"}
		groups.append(val)
		i = j + 1
	if groups.size() != 3:
		return {"error": "expected four fields"}
	var links: Array = []
	for x in groups[1].split(","):
		var lx := x.strip_edges()
		if not lx.is_empty():
			links.append(lx)
	var tags: Array = []
	for x in split_unescaped(groups[2], "|"):
		var ux := unescape_str(x)
		if not ux.is_empty():
			tags.append(ux)
	return {
		"a": inner.substr(0, p0),
		"d1": unescape_str(groups[0]),
		"d2": links,
		"tags": tags,
		"T": parsed_tail,
	}
