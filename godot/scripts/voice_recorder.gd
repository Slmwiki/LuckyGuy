class_name VoiceRecorder
extends Node

## Records microphone audio on Meta Quest 3S / Android / Desktop via AudioStreamMicrophone + AudioEffectRecord,
## encodes standard 16-bit RIFF/WAVE bytes in memory, and sends multipart/form-data to any Whisper-compatible API
## (Groq Whisper, OpenAI Whisper, or local whisper.cpp server over Wi-Fi).

signal state_changed(state: String, detail: String)
signal transcription_done(ok: bool, text: String, error_msg: String)

const BOUNDARY := "----SlmWikiHubBoundary9X4K2M"

var _mic_player: AudioStreamPlayer
var _http: HTTPRequest
var _record_bus_idx: int = -1
var _record_effect: AudioEffectRecord = null
var _is_recording: bool = false
var _record_start_ms: int = 0
var last_wav_bytes: PackedByteArray = PackedByteArray()

func _ready() -> void:
	_setup_audio_bus()
	_mic_player = AudioStreamPlayer.new()
	_mic_player.stream = AudioStreamMicrophone.new()
	_mic_player.bus = &"Record"
	add_child(_mic_player)

	_http = HTTPRequest.new()
	_http.timeout = 45.0
	_http.request_completed.connect(_on_http_completed)
	add_child(_http)

func _setup_audio_bus() -> void:
	_record_bus_idx = AudioServer.get_bus_index("Record")
	if _record_bus_idx < 0:
		# Dynamically create Silent (muted) + Record -> Silent if bus layout wasn't loaded
		var silent_idx := AudioServer.get_bus_index("Silent")
		if silent_idx < 0:
			AudioServer.add_bus()
			silent_idx = AudioServer.bus_count - 1
			AudioServer.set_bus_name(silent_idx, "Silent")
			AudioServer.set_bus_mute(silent_idx, true)
			AudioServer.set_bus_send(silent_idx, "Master")
		AudioServer.add_bus()
		_record_bus_idx = AudioServer.bus_count - 1
		AudioServer.set_bus_name(_record_bus_idx, "Record")
		AudioServer.set_bus_mute(_record_bus_idx, false)
		AudioServer.set_bus_send(_record_bus_idx, "Silent")

	# Find or attach AudioEffectRecord
	_record_effect = null
	for i in range(AudioServer.get_bus_effect_count(_record_bus_idx)):
		var fx := AudioServer.get_bus_effect(_record_bus_idx, i)
		if fx is AudioEffectRecord:
			_record_effect = fx
			break
	if _record_effect == null:
		_record_effect = AudioEffectRecord.new()
		AudioServer.add_bus_effect(_record_bus_idx, _record_effect)
	_record_effect.format = AudioStreamWAV.FORMAT_16_BITS

func is_recording() -> bool:
	return _is_recording

func get_elapsed_sec() -> float:
	if not _is_recording:
		return 0.0
	return float(Time.get_ticks_msec() - _record_start_ms) / 1000.0

func start_recording() -> Dictionary:
	if _is_recording:
		return {"ok": true}
	if OS.get_name() == "Android":
		var granted := OS.request_permission("android.permission.RECORD_AUDIO")
		if not granted:
			state_changed.emit("perm", "Разрешите доступ к микрофону в диалоге Quest / Android и нажмите снова.")
			return {"ok": false, "error": "Запрошено разрешение RECORD_AUDIO. Подтвердите его и нажмите запись снова."}
	_setup_audio_bus()
	if _record_effect == null:
		return {"ok": false, "error": "Не удалось инициализировать AudioEffectRecord."}

	_mic_player.play()
	_record_effect.set_recording_active(true)
	_is_recording = true
	_record_start_ms = Time.get_ticks_msec()
	last_wav_bytes = PackedByteArray()
	state_changed.emit("recording", "Идет запись с микрофона…")
	return {"ok": true}

func stop_recording() -> Dictionary:
	if not _is_recording:
		return {"ok": false, "error": "Запись не была запущена."}
	_is_recording = false
	var rec: AudioStreamWAV = null
	if _record_effect != null:
		_record_effect.set_recording_active(false)
		rec = _record_effect.get_recording()
	_mic_player.stop()

	if rec == null or rec.data.is_empty():
		state_changed.emit("idle", "Аудио пустое — проверьте микрофон.")
		return {"ok": false, "error": "Не удалось получить аудиоданные с микрофона."}

	last_wav_bytes = encode_wav(rec)
	state_changed.emit("recorded", "Записано %d КБ WAV" % (last_wav_bytes.size() / 1024))
	return {"ok": true, "bytes": last_wav_bytes, "kb": last_wav_bytes.size() / 1024}

static func encode_wav(stream: AudioStreamWAV) -> PackedByteArray:
	var pcm: PackedByteArray = stream.data
	var channels := 2 if stream.stereo else 1
	var bits_per_sample := 8 if stream.format == AudioStreamWAV.FORMAT_8_BITS else 16
	var sample_rate := stream.mix_rate if stream.mix_rate > 0 else 44100
	var block_align := channels * (bits_per_sample / 8)
	var byte_rate := sample_rate * block_align
	var data_size := pcm.size()

	var sp := StreamPeerBuffer.new()
	sp.big_endian = false
	sp.put_data("RIFF".to_ascii_buffer())
	sp.put_u32(36 + data_size)
	sp.put_data("WAVE".to_ascii_buffer())
	sp.put_data("fmt ".to_ascii_buffer())
	sp.put_u32(16)                 # PCM subchunk size
	sp.put_u16(1)                  # PCM audio format
	sp.put_u16(channels)
	sp.put_u32(sample_rate)
	sp.put_u32(byte_rate)
	sp.put_u16(block_align)
	sp.put_u16(bits_per_sample)
	sp.put_data("data".to_ascii_buffer())
	sp.put_u32(data_size)
	sp.put_data(pcm)
	return sp.data_array

func save_last_wav(folder_abs: String) -> String:
	if last_wav_bytes.is_empty():
		return ""
	var vdir := folder_abs + "/_voice"
	DirAccess.make_dir_recursive_absolute(vdir)
	var path := "%s/voice_%s.wav" % [vdir, SlmCore.get_timestamp()]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_buffer(last_wav_bytes)
	f.close()
	return path

func transcribe_wav(wav_bytes: PackedByteArray, endpoint_url: String, api_key: String, model: String, lang: String) -> Dictionary:
	var url := endpoint_url.strip_edges()
	if url.is_empty():
		return {"ok": false, "error": "Не указан URL сервера Whisper."}
	if wav_bytes.is_empty():
		return {"ok": false, "error": "Нет аудио для отправки."}

	var body := PackedByteArray()
	var add_field := func(name: String, value: String):
		var part := "--%s\r\nContent-Disposition: form-data; name=\"%s\"\r\n\r\n%s\r\n" % [BOUNDARY, name, value]
		body.append_array(part.to_utf8_buffer())

	if not model.strip_edges().is_empty():
		add_field.call("model", model.strip_edges())
	if not lang.strip_edges().is_empty():
		add_field.call("language", lang.strip_edges())
	add_field.call("response_format", "json")

	var file_hdr := "--%s\r\nContent-Disposition: form-data; name=\"file\"; filename=\"voice_note.wav\"\r\nContent-Type: audio/wav\r\n\r\n" % BOUNDARY
	body.append_array(file_hdr.to_utf8_buffer())
	body.append_array(wav_bytes)
	body.append_array(("\r\n--%s--\r\n" % BOUNDARY).to_utf8_buffer())

	var headers := PackedStringArray([
		"Content-Type: multipart/form-data; boundary=" + BOUNDARY,
	])
	var clean_key := api_key.strip_edges()
	if not clean_key.is_empty():
		headers.append("Authorization: Bearer " + clean_key)

	_http.cancel_request()
	var err := _http.request_raw(url, headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		return {"ok": false, "error": "Ошибка запуска HTTP-запроса (код %d)" % err}

	state_changed.emit("transcribing", "Отправка %d КБ аудио в Whisper…" % (wav_bytes.size() / 1024))
	return {"ok": true}

func _on_http_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		var msg := "Сетевая ошибка при обращении к Whisper (код %d)" % result
		state_changed.emit("error", msg)
		transcription_done.emit(false, "", msg)
		return
	var txt := body.get_string_from_utf8().strip_edges()
	if response_code < 200 or response_code >= 300:
		var msg := "Whisper вернул HTTP %d: %s" % [response_code, txt.substr(0, 180)]
		state_changed.emit("error", msg)
		transcription_done.emit(false, "", msg)
		return

	var parsed = JSON.parse_string(txt)
	if typeof(parsed) == TYPE_DICTIONARY and parsed.has("text"):
		var out_text := str(parsed["text"]).strip_edges()
		state_changed.emit("done", "✓ Распознано (%d симв.)" % out_text.length())
		transcription_done.emit(true, out_text, "")
		return

	# Fallback for plain-text Whisper servers
	state_changed.emit("done", "✓ Получен ответ")
	transcription_done.emit(true, txt, "")
