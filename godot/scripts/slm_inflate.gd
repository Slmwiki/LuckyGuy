class_name SlmInflate
extends RefCounted

## Pure GDScript RFC 1951 (deflate-raw) decompressor & verified compressor.
## Compatible with browser CompressionStream/DecompressionStream('deflate-raw') used by SlmWiki DATA_Z.

const LEN_BASE: Array[int] = [3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258]
const LEN_EXTRA: Array[int] = [0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0]
const DIST_BASE: Array[int] = [1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577]
const DIST_EXTRA: Array[int] = [0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13]
const CL_ORDER: Array[int] = [16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15]

var _data: PackedByteArray
var _pos: int = 0
var _bit_buf: int = 0
var _bit_cnt: int = 0
var _err: String = ""

static func _build_huff(lengths: Array[int]) -> Dictionary:
	var max_bits := 0
	for l in lengths:
		if l > max_bits:
			max_bits = l
	if max_bits == 0:
		return {"max_bits": 0, "table": {}}
	var bl_count: Array[int] = []
	bl_count.resize(max_bits + 1)
	bl_count.fill(0)
	for l in lengths:
		if l > 0:
			bl_count[l] += 1
	var next_code: Array[int] = []
	next_code.resize(max_bits + 1)
	next_code.fill(0)
	var code := 0
	for bits in range(1, max_bits + 1):
		code = (code + bl_count[bits - 1]) << 1
		next_code[bits] = code
	var table: Dictionary = {}
	for sym in range(lengths.size()):
		var l := lengths[sym]
		if l > 0:
			var c := next_code[l]
			next_code[l] += 1
			table[(l << 16) | c] = sym
	return {"max_bits": max_bits, "table": table}

func _read_bits(n: int) -> int:
	while _bit_cnt < n:
		if _pos >= _data.size():
			_err = "Unexpected EOF in deflate stream"
			return 0
		_bit_buf |= int(_data[_pos]) << _bit_cnt
		_pos += 1
		_bit_cnt += 8
	var val := _bit_buf & ((1 << n) - 1)
	_bit_buf >>= n
	_bit_cnt -= n
	return val

func _decode_sym(huff: Dictionary) -> int:
	var table: Dictionary = huff["table"]
	var max_b: int = huff["max_bits"]
	var code := 0
	for l in range(1, max_b + 1):
		code = (code << 1) | _read_bits(1)
		if not _err.is_empty():
			return -1
		var key := (l << 16) | code
		if table.has(key):
			return int(table[key])
	_err = "Invalid Huffman code"
	return -1

func _run_inflate(raw: PackedByteArray) -> Dictionary:
	_data = raw
	_pos = 0
	_bit_buf = 0
	_bit_cnt = 0
	_err = ""

	var out := PackedByteArray()
	var fixed_lit_lens: Array[int] = []
	for i in range(144): fixed_lit_lens.append(8)
	for i in range(112): fixed_lit_lens.append(9)
	for i in range(24): fixed_lit_lens.append(7)
	for i in range(8): fixed_lit_lens.append(8)
	var fixed_dist_lens: Array[int] = []
	for i in range(32): fixed_dist_lens.append(5)
	var fixed_lit := _build_huff(fixed_lit_lens)
	var fixed_dist := _build_huff(fixed_dist_lens)

	while _err.is_empty():
		var bfinal := _read_bits(1)
		var btype := _read_bits(2)
		if not _err.is_empty():
			break
		if btype == 0:
			_bit_buf = 0
			_bit_cnt = 0
			if _pos + 4 > _data.size():
				_err = "Truncated stored block"
				break
			var ln := int(_data[_pos]) | (int(_data[_pos + 1]) << 8)
			var nln := int(_data[_pos + 2]) | (int(_data[_pos + 3]) << 8)
			_pos += 4
			if (ln ^ 0xFFFF) != nln or _pos + ln > _data.size():
				_err = "Bad stored block length"
				break
			out.append_array(_data.slice(_pos, _pos + ln))
			_pos += ln
		elif btype == 1 or btype == 2:
			var lit_huff: Dictionary
			var dist_huff: Dictionary
			if btype == 1:
				lit_huff = fixed_lit
				dist_huff = fixed_dist
			else:
				var hlit := _read_bits(5) + 257
				var hdist := _read_bits(5) + 1
				var hclen := _read_bits(4) + 4
				var cl_lens: Array[int] = []
				cl_lens.resize(19)
				cl_lens.fill(0)
				for i in range(hclen):
					cl_lens[CL_ORDER[i]] = _read_bits(3)
				var cl_huff := _build_huff(cl_lens)
				var total := hlit + hdist
				var lens: Array[int] = []
				while lens.size() < total and _err.is_empty():
					var sym := _decode_sym(cl_huff)
					if sym < 0:
						break
					if sym < 16:
						lens.append(sym)
					elif sym == 16:
						var rep := _read_bits(2) + 3
						var prev := lens[lens.size() - 1]
						for _k in range(rep): lens.append(prev)
					elif sym == 17:
						var rep := _read_bits(3) + 3
						for _k in range(rep): lens.append(0)
					elif sym == 18:
						var rep := _read_bits(7) + 11
						for _k in range(rep): lens.append(0)
				if not _err.is_empty():
					break
				var l_part: Array[int] = []
				for i in range(hlit): l_part.append(lens[i])
				var d_part: Array[int] = []
				for i in range(hlit, total): d_part.append(lens[i])
				lit_huff = _build_huff(l_part)
				dist_huff = _build_huff(d_part)

			while _err.is_empty():
				var sym := _decode_sym(lit_huff)
				if sym < 0:
					break
				if sym < 256:
					out.append(sym)
				elif sym == 256:
					break
				else:
					var lidx := sym - 257
					if lidx < 0 or lidx >= LEN_BASE.size():
						_err = "Bad length symbol"
						break
					var extra_l := LEN_EXTRA[lidx]
					var length := LEN_BASE[lidx] + (_read_bits(extra_l) if extra_l > 0 else 0)
					var didx := _decode_sym(dist_huff)
					if didx < 0 or didx >= DIST_BASE.size():
						_err = "Bad distance symbol"
						break
					var extra_d := DIST_EXTRA[didx]
					var dist := DIST_BASE[didx] + (_read_bits(extra_d) if extra_d > 0 else 0)
					if dist <= 0 or dist > out.size():
						_err = "Distance out of bounds"
						break
					for _k in range(length):
						out.append(out[out.size() - dist])
		else:
			_err = "Invalid deflate block type"
			break
		if bfinal == 1:
			break

	return {"ok": _err.is_empty(), "data": out, "error": _err}

static func inflate_raw(raw: PackedByteArray) -> Dictionary:
	var inst := SlmInflate.new()
	return inst._run_inflate(raw)

static func pack_z(obj: Dictionary) -> String:
	var json_str := JSON.stringify(obj)
	var src := json_str.to_utf8_buffer()
	var z := src.compress(FileAccess.COMPRESSION_DEFLATE)
	# Godot COMPRESSION_DEFLATE produces standard zlib (2-byte header + raw deflate + 4-byte Adler32)
	if z.size() <= 6:
		return ""
	var raw_deflate := z.slice(2, z.size() - 4)
	# Self-verify roundtrip before returning so we never corrupt a notebook
	var check := inflate_raw(raw_deflate)
	if not check["ok"] or check["data"] != src:
		return ""
	return Marshalls.raw_to_base64(raw_deflate)

static func unpack_z(b64: String) -> Dictionary:
	var raw := Marshalls.base64_to_raw(b64)
	if raw.is_empty():
		return {"ok": false, "error": "empty base64"}
	var res := inflate_raw(raw)
	if not res["ok"]:
		return {"ok": false, "error": res["error"]}
	var txt: String = res["data"].get_string_from_utf8()
	var parsed = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"ok": false, "error": "decompressed payload is not JSON object"}
	return {"ok": true, "obj": parsed}
