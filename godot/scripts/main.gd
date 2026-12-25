extends Control

## SlmWiki Hub — Final (Meta Quest 3S / Android / Desktop)
## - Multi-threaded local WebDAV Server (ARCHIVE COPY -> _archiv/ + atomic MOVE overwrite)
## - Workspace folder picker + isolated .html notebooks launcher
## - Quest 3S VR-friendly Voice Dictation (AudioStreamMicrophone -> Whisper API / LAN whisper.cpp -> direct archived save into .html)

var mgr: NotebookManager = NotebookManager.new()
var server: LocalWebDAVServer = LocalWebDAVServer.new()
var voice: VoiceRecorder
var dir_dialog: FileDialog
var cached_items: Array = []
var whisper_key_mem: String = ""

var bg_rect: ColorRect
var status_lbl: Label
var toggle_srv_btn: Button
var port_in: LineEdit
var lan_chk: CheckBox
var theme_btn: Button
var folder_lbl: Label
var books_vbox: VBoxContainer
var log_view: TextEdit
var toast_lbl: Label

# New notebook overlay
var new_overlay: PanelContainer
var new_title_in: LineEdit
var new_err_lbl: Label

# Voice dictation overlay (Quest 3S friendly)
var voice_overlay: PanelContainer
var voice_book_opt: OptionButton
var voice_mark_opt: OptionButton
var voice_rec_btn: Button
var voice_status_lbl: Label
var voice_text_in: TextEdit
var voice_save_btn: Button
var voice_wav_btn: Button
var voice_cfg_box: VBoxContainer
var voice_url_in: LineEdit
var voice_model_in: LineEdit
var voice_lang_in: LineEdit
var voice_author_in: LineEdit
var voice_key_in: LineEdit
var voice_keep_key_chk: CheckBox

func _ready() -> void:
	mgr.load_config()
	whisper_key_mem = mgr.whisper_key_saved
	mgr.ensure_starter_notebook()

	voice = VoiceRecorder.new()
	add_child(voice)
	voice.state_changed.connect(_on_voice_state)
	voice.transcription_done.connect(_on_voice_transcribed)

	_build_ui()
	_apply_theme()
	_start_or_restart_server()
	_refresh_notebooks()

func _process(_delta: float) -> void:
	var logs := server.drain_logs()
	if not logs.is_empty():
		for line in logs:
			_append_log(line)
	if server.consume_dirty_flag():
		_refresh_notebooks()
	if voice.is_recording():
		var sec := int(voice.get_elapsed_sec())
		voice_rec_btn.text = "■ СТОП И РАСШИФРОВАТЬ  (%02d:%02d)" % [sec / 60, sec % 60]

func _exit_tree() -> void:
	server.stop_server()

func _append_log(line: String) -> void:
	log_view.text += line + "\n"
	log_view.scroll_vertical = log_view.get_line_count()

func _palette() -> Dictionary:
	if mgr.dark_mode:
		return {
			"bg": Color("#121316"),
			"panel": Color("#1C1E24"),
			"soft": Color("#262932"),
			"line": Color("#3C414E"),
			"ink": Color("#F4F6F8"),
			"muted": Color("#9BA3B0"),
			"acc": Color("#5EEAD4"),
			"acc_ink": Color("#0F171A"),
			"ok": Color("#4ADE80"),
			"warn": Color("#FBBF24"),
			"rec": Color("#EF4444"),
		}
	return {
		"bg": Color("#F3F4F6"),
		"panel": Color("#FFFFFF"),
		"soft": Color("#E5E7EB"),
		"line": Color("#CBD5E1"),
		"ink": Color("#111827"),
		"muted": Color("#4B5563"),
		"acc": Color("#111827"),
		"acc_ink": Color("#FFFFFF"),
		"ok": Color("#15803D"),
		"warn": Color("#B45309"),
		"rec": Color("#DC2626"),
	}

func _box(bg: Color, border: Color, rad: int = 12, bw: int = 1, ph: int = 14, pv: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = ph
	sb.content_margin_right = ph
	sb.content_margin_top = pv
	sb.content_margin_bottom = pv
	return sb

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	bg_rect = ColorRect.new()
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg_rect)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root_vb := VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 12)
	margin.add_child(root_vb)

	# --- Top Bar ---
	var top_panel := PanelContainer.new()
	root_vb.add_child(top_panel)

	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 10)
	top_panel.add_child(top_hb)

	var title_lbl := Label.new()
	title_lbl.text = "✶ SlmWiki Hub"
	title_lbl.add_theme_font_size_override("font_size", 24)
	top_hb.add_child(title_lbl)

	status_lbl = Label.new()
	status_lbl.text = "○ Stopped"
	status_lbl.add_theme_font_size_override("font_size", 16)
	status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top_hb.add_child(status_lbl)

	var top_voice_btn := Button.new()
	top_voice_btn.text = "🎤 Диктовать"
	top_voice_btn.custom_minimum_size = Vector2(160, 50)
	top_voice_btn.add_theme_font_size_override("font_size", 18)
	top_voice_btn.pressed.connect(func(): _open_voice_overlay(""))
	top_hb.add_child(top_voice_btn)

	toggle_srv_btn = Button.new()
	toggle_srv_btn.text = "■ Стоп"
	toggle_srv_btn.custom_minimum_size = Vector2(106, 50)
	toggle_srv_btn.add_theme_font_size_override("font_size", 17)
	toggle_srv_btn.pressed.connect(_on_toggle_server)
	top_hb.add_child(toggle_srv_btn)

	theme_btn = Button.new()
	theme_btn.text = "◐"
	theme_btn.custom_minimum_size = Vector2(50, 50)
	theme_btn.add_theme_font_size_override("font_size", 20)
	theme_btn.pressed.connect(_on_toggle_theme)
	top_hb.add_child(theme_btn)

	# --- Workspace Folder Bar ---
	var ws_hb := HBoxContainer.new()
	ws_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(ws_hb)

	folder_lbl = Label.new()
	folder_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	folder_lbl.add_theme_font_size_override("font_size", 15)
	folder_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ws_hb.add_child(folder_lbl)

	var pick_btn := Button.new()
	pick_btn.text = "📂 Папка…"
	pick_btn.custom_minimum_size = Vector2(126, 46)
	pick_btn.add_theme_font_size_override("font_size", 16)
	pick_btn.pressed.connect(_open_dir_picker)
	ws_hb.add_child(pick_btn)

	var preset_app_btn := Button.new()
	preset_app_btn.text = "App Dir"
	preset_app_btn.custom_minimum_size = Vector2(96, 46)
	preset_app_btn.add_theme_font_size_override("font_size", 15)
	preset_app_btn.pressed.connect(func(): _set_workspace(NotebookManager.default_app_dir()))
	ws_hb.add_child(preset_app_btn)

	if OS.get_name() == "Android":
		var preset_doc_btn := Button.new()
		preset_doc_btn.text = "Documents"
		preset_doc_btn.custom_minimum_size = Vector2(114, 46)
		preset_doc_btn.add_theme_font_size_override("font_size", 15)
		preset_doc_btn.pressed.connect(func(): _set_workspace("/sdcard/Documents/SlmWiki"))
		ws_hb.add_child(preset_doc_btn)

	# Sherpa is a separate, read-only packaged resource; it mounts ROS itself.
	var sherpa_hb := HBoxContainer.new()
	sherpa_hb.add_theme_constant_override("separation", 8)
	root_vb.add_child(sherpa_hb)
	var sherpa_btn := Button.new()
	sherpa_btn.text = "Sherpa 1.7e3"
	sherpa_btn.custom_minimum_size = Vector2(138, 46)
	sherpa_btn.pressed.connect(_open_sherpa)
	sherpa_hb.add_child(sherpa_btn)
	var empty_btn := Button.new()
	empty_btn.text = "Скачать empty для ROS"
	empty_btn.custom_minimum_size = Vector2(160, 46)
	empty_btn.pressed.connect(_download_sherpa_empty)
	sherpa_hb.add_child(empty_btn)
	var sherpa_hint := Label.new()
	sherpa_hint.text = "Sherpa сама запрашивает доступ к ROS."
	sherpa_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sherpa_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sherpa_hb.add_child(sherpa_hint)

	# --- Main Split ---
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	root_vb.add_child(split)

	# Left Column: Notebooks
	var left_vb := VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.size_flags_stretch_ratio = 1.25
	left_vb.add_theme_constant_override("separation", 10)
	split.add_child(left_vb)

	var nb_hdr := HBoxContainer.new()
	nb_hdr.add_theme_constant_override("separation", 8)
	left_vb.add_child(nb_hdr)

	var nb_title := Label.new()
	nb_title.text = "Записные книжки (.html)"
	nb_title.add_theme_font_size_override("font_size", 19)
	nb_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nb_hdr.add_child(nb_title)

	var rescan_btn := Button.new()
	rescan_btn.text = "⟳"
	rescan_btn.custom_minimum_size = Vector2(48, 46)
	rescan_btn.add_theme_font_size_override("font_size", 20)
	rescan_btn.pressed.connect(_refresh_notebooks)
	nb_hdr.add_child(rescan_btn)

	var add_nb_btn := Button.new()
	add_nb_btn.text = "+ Новая книжка"
	add_nb_btn.custom_minimum_size = Vector2(170, 46)
	add_nb_btn.add_theme_font_size_override("font_size", 16)
	add_nb_btn.pressed.connect(_open_new_overlay)
	nb_hdr.add_child(add_nb_btn)

	var books_scroll := ScrollContainer.new()
	books_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	books_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_vb.add_child(books_scroll)

	books_vbox = VBoxContainer.new()
	books_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	books_vbox.add_theme_constant_override("separation", 10)
	books_scroll.add_child(books_vbox)

	# Right Column: Server Config + Live Log
	var right_vb := VBoxContainer.new()
	right_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_vb.size_flags_stretch_ratio = 0.9
	right_vb.add_theme_constant_override("separation", 10)
	split.add_child(right_vb)

	var srv_cfg_hb := HBoxContainer.new()
	srv_cfg_hb.add_theme_constant_override("separation", 8)
	right_vb.add_child(srv_cfg_hb)

	var port_lbl := Label.new()
	port_lbl.text = "Порт:"
	port_lbl.add_theme_font_size_override("font_size", 16)
	srv_cfg_hb.add_child(port_lbl)

	port_in = LineEdit.new()
	port_in.text = str(mgr.port)
	port_in.custom_minimum_size = Vector2(84, 44)
	port_in.add_theme_font_size_override("font_size", 16)
	srv_cfg_hb.add_child(port_in)

	lan_chk = CheckBox.new()
	lan_chk.text = "Wi-Fi"
	lan_chk.button_pressed = mgr.lan_access
	lan_chk.add_theme_font_size_override("font_size", 15)
	srv_cfg_hb.add_child(lan_chk)

	var apply_srv_btn := Button.new()
	apply_srv_btn.text = "Применить"
	apply_srv_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	apply_srv_btn.custom_minimum_size = Vector2(0, 44)
	apply_srv_btn.add_theme_font_size_override("font_size", 15)
	apply_srv_btn.pressed.connect(_on_apply_server_settings)
	srv_cfg_hb.add_child(apply_srv_btn)

	var log_hdr := HBoxContainer.new()
	right_vb.add_child(log_hdr)

	var log_lbl := Label.new()
	log_lbl.text = "Лог WebDAV и голосовых записей"
	log_lbl.add_theme_font_size_override("font_size", 16)
	log_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	log_hdr.add_child(log_lbl)

	var clr_log_btn := Button.new()
	clr_log_btn.text = "Очистить"
	clr_log_btn.custom_minimum_size = Vector2(96, 36)
	clr_log_btn.pressed.connect(func(): log_view.text = "")
	log_hdr.add_child(clr_log_btn)

	log_view = TextEdit.new()
	log_view.editable = false
	log_view.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	log_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_view.add_theme_font_size_override("font_size", 14)
	log_view.placeholder_text = "Здесь в реальном времени видны COPY → _archiv/, MOVE → перезапись и голосовые заметки…"
	right_vb.add_child(log_view)

	toast_lbl = Label.new()
	toast_lbl.text = "Quest 3S: откройте книжку в Meta Quest Browser рядом с этим окном или диктуйте заметки через 🎤."
	toast_lbl.add_theme_font_size_override("font_size", 14)
	toast_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root_vb.add_child(toast_lbl)

	dir_dialog = FileDialog.new()
	dir_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
	dir_dialog.access = FileDialog.ACCESS_FILESYSTEM
	dir_dialog.use_native_dialog = false
	dir_dialog.title = "Выберите рабочую папку для книжек SlmWiki"
	dir_dialog.dir_selected.connect(_set_workspace)
	add_child(dir_dialog)

	_build_new_overlay()
	_build_voice_overlay()

func _build_new_overlay() -> void:
	new_overlay = PanelContainer.new()
	new_overlay.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	new_overlay.custom_minimum_size = Vector2(540, 260)
	new_overlay.visible = false
	add_child(new_overlay)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	new_overlay.add_child(vb)

	var lbl := Label.new()
	lbl.text = "+ Создать новую записную книжку"
	lbl.add_theme_font_size_override("font_size", 20)
	vb.add_child(lbl)

	var hint := Label.new()
	hint.text = "Будет создана отдельная подпапка со своим _archiv/ и файлом <slug>_data.html из шаблона SlmWiki."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 14)
	vb.add_child(hint)

	new_title_in = LineEdit.new()
	new_title_in.placeholder_text = "Название (например: Work, Ideas, VR Journal)"
	new_title_in.custom_minimum_size = Vector2(0, 48)
	new_title_in.add_theme_font_size_override("font_size", 18)
	vb.add_child(new_title_in)

	new_err_lbl = Label.new()
	new_err_lbl.add_theme_font_size_override("font_size", 14)
	vb.add_child(new_err_lbl)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)

	var cancel_b := Button.new()
	cancel_b.text = "✘ Отмена"
	cancel_b.custom_minimum_size = Vector2(140, 48)
	cancel_b.add_theme_font_size_override("font_size", 16)
	cancel_b.pressed.connect(func(): new_overlay.visible = false)
	hb.add_child(cancel_b)

	var ok_b := Button.new()
	ok_b.text = "✓ Создать"
	ok_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok_b.custom_minimum_size = Vector2(0, 48)
	ok_b.add_theme_font_size_override("font_size", 17)
	ok_b.pressed.connect(_on_confirm_new_notebook)
	hb.add_child(ok_b)

func _build_voice_overlay() -> void:
	voice_overlay = PanelContainer.new()
	voice_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voice_overlay.visible = false
	add_child(voice_overlay)

	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 20)
	m.add_theme_constant_override("margin_right", 20)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 16)
	voice_overlay.add_child(m)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	m.add_child(vb)

	# Header
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	vb.add_child(top)

	var title := Label.new()
	title.text = "🎤 Голосовая заметка (Quest 3S / Whisper)"
	title.add_theme_font_size_override("font_size", 22)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)

	var cfg_toggle := Button.new()
	cfg_toggle.text = "⛭ Настройки Whisper"
	cfg_toggle.custom_minimum_size = Vector2(190, 46)
	cfg_toggle.add_theme_font_size_override("font_size", 15)
	cfg_toggle.pressed.connect(func(): voice_cfg_box.visible = not voice_cfg_box.visible)
	top.add_child(cfg_toggle)

	var close_b := Button.new()
	close_b.text = "×"
	close_b.custom_minimum_size = Vector2(50, 46)
	close_b.add_theme_font_size_override("font_size", 22)
	close_b.pressed.connect(_close_voice_overlay)
	top.add_child(close_b)

	# Target book + Marker row
	var tgt_hb := HBoxContainer.new()
	tgt_hb.add_theme_constant_override("separation", 10)
	vb.add_child(tgt_hb)

	voice_book_opt = OptionButton.new()
	voice_book_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	voice_book_opt.custom_minimum_size = Vector2(0, 48)
	voice_book_opt.add_theme_font_size_override("font_size", 16)
	tgt_hb.add_child(voice_book_opt)

	voice_mark_opt = OptionButton.new()
	voice_mark_opt.custom_minimum_size = Vector2(180, 48)
	voice_mark_opt.add_theme_font_size_override("font_size", 16)
	for item in SlmCore.QUICK_MARKS:
		var cap: String = (str(item[0]) + " " + str(item[1])) if not str(item[0]).is_empty() else "Без маркера"
		voice_mark_opt.add_item(cap)
	tgt_hb.add_child(voice_mark_opt)

	# Collapsible Whisper Config
	voice_cfg_box = VBoxContainer.new()
	voice_cfg_box.add_theme_constant_override("separation", 6)
	voice_cfg_box.visible = false
	vb.add_child(voice_cfg_box)

	var pre_hb := HBoxContainer.new()
	pre_hb.add_theme_constant_override("separation", 8)
	voice_cfg_box.add_child(pre_hb)

	var p_groq := Button.new()
	p_groq.text = "Пресет: Groq Whisper"
	p_groq.custom_minimum_size = Vector2(0, 40)
	p_groq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_groq.pressed.connect(func():
		voice_url_in.text = "https://api.groq.com/openai/v1/audio/transcriptions"
		voice_model_in.text = "whisper-large-v3-turbo"
		_save_voice_cfg()
	)
	pre_hb.add_child(p_groq)

	var p_oai := Button.new()
	p_oai.text = "Пресет: OpenAI"
	p_oai.custom_minimum_size = Vector2(0, 40)
	p_oai.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_oai.pressed.connect(func():
		voice_url_in.text = "https://api.openai.com/openai/v1/audio/transcriptions"
		voice_model_in.text = "whisper-1"
		_save_voice_cfg()
	)
	pre_hb.add_child(p_oai)

	var p_lan := Button.new()
	p_lan.text = "Пресет: LAN whisper.cpp"
	p_lan.custom_minimum_size = Vector2(0, 40)
	p_lan.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p_lan.pressed.connect(func():
		voice_url_in.text = "http://192.168.1.100:8080/inference"
		voice_model_in.text = ""
		_save_voice_cfg()
	)
	pre_hb.add_child(p_lan)

	voice_url_in = LineEdit.new()
	voice_url_in.placeholder_text = "Whisper Endpoint URL"
	voice_url_in.custom_minimum_size = Vector2(0, 42)
	voice_cfg_box.add_child(voice_url_in)

	var row_m := HBoxContainer.new()
	row_m.add_theme_constant_override("separation", 8)
	voice_cfg_box.add_child(row_m)

	voice_model_in = LineEdit.new()
	voice_model_in.placeholder_text = "Model (напр. whisper-large-v3-turbo)"
	voice_model_in.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	voice_model_in.custom_minimum_size = Vector2(0, 42)
	row_m.add_child(voice_model_in)

	voice_lang_in = LineEdit.new()
	voice_lang_in.placeholder_text = "Язык (ru)"
	voice_lang_in.custom_minimum_size = Vector2(96, 42)
	row_m.add_child(voice_lang_in)

	voice_author_in = LineEdit.new()
	voice_author_in.placeholder_text = "Иниц. (HM)"
	voice_author_in.max_length = 2
	voice_author_in.custom_minimum_size = Vector2(96, 42)
	row_m.add_child(voice_author_in)

	var row_k := HBoxContainer.new()
	row_k.add_theme_constant_override("separation", 8)
	voice_cfg_box.add_child(row_k)

	voice_key_in = LineEdit.new()
	voice_key_in.placeholder_text = "API Key (не нужен для локального whisper.cpp)"
	voice_key_in.secret = true
	voice_key_in.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	voice_key_in.custom_minimum_size = Vector2(0, 42)
	row_k.add_child(voice_key_in)

	voice_keep_key_chk = CheckBox.new()
	voice_keep_key_chk.text = "Запомнить ключ"
	row_k.add_child(voice_keep_key_chk)

	# Giant VR-friendly Record Button
	voice_rec_btn = Button.new()
	voice_rec_btn.text = "● НАЧАТЬ ЗАПИСЬ ГОЛОСА"
	voice_rec_btn.custom_minimum_size = Vector2(0, 68)
	voice_rec_btn.add_theme_font_size_override("font_size", 22)
	voice_rec_btn.pressed.connect(_on_voice_record_toggle)
	vb.add_child(voice_rec_btn)

	voice_status_lbl = Label.new()
	voice_status_lbl.text = "Нажмите запись или продиктуйте текст через микрофон виртуальной клавиатуры Quest прямо в поле ниже."
	voice_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	voice_status_lbl.add_theme_font_size_override("font_size", 14)
	vb.add_child(voice_status_lbl)

	voice_text_in = TextEdit.new()
	voice_text_in.placeholder_text = "Здесь появится расшифрованный текст (можно править вручную или голосовой клавиатурой Quest)…"
	voice_text_in.size_flags_vertical = Control.SIZE_EXPAND_FILL
	voice_text_in.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	voice_text_in.add_theme_font_size_override("font_size", 18)
	vb.add_child(voice_text_in)

	# Bottom Actions
	var bot := HBoxContainer.new()
	bot.add_theme_constant_override("separation", 10)
	vb.add_child(bot)

	voice_wav_btn = Button.new()
	voice_wav_btn.text = "💾 Сохранить .wav"
	voice_wav_btn.custom_minimum_size = Vector2(180, 54)
	voice_wav_btn.add_theme_font_size_override("font_size", 16)
	voice_wav_btn.disabled = true
	voice_wav_btn.pressed.connect(_on_save_wav_only)
	bot.add_child(voice_wav_btn)

	var copy_txt_b := Button.new()
	copy_txt_b.text = "📋 Копировать"
	copy_txt_b.custom_minimum_size = Vector2(150, 54)
	copy_txt_b.add_theme_font_size_override("font_size", 16)
	copy_txt_b.pressed.connect(func():
		DisplayServer.clipboard_set(voice_text_in.text)
		voice_status_lbl.text = "✓ Текст скопирован в буфер обмена."
	)
	bot.add_child(copy_txt_b)

	voice_save_btn = Button.new()
	voice_save_btn.text = "✓ Записать в дневник книжки (с архивом)"
	voice_save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	voice_save_btn.custom_minimum_size = Vector2(0, 54)
	voice_save_btn.add_theme_font_size_override("font_size", 18)
	voice_save_btn.pressed.connect(_on_commit_voice_note)
	bot.add_child(voice_save_btn)

func _apply_theme() -> void:
	var p := _palette()
	bg_rect.color = p["bg"]
	new_overlay.add_theme_stylebox_override("panel", _box(p["panel"], p["acc"], 14, 2, 20, 18))
	voice_overlay.add_theme_stylebox_override("panel", _box(p["bg"], p["acc"], 0, 0, 0, 0))

	var t := Theme.new()
	t.set_color("font_color", "Label", p["ink"])
	t.set_color("font_color", "CheckBox", p["ink"])
	t.set_color("font_color", "Button", p["ink"])
	t.set_color("font_hover_color", "Button", p["ink"])
	t.set_color("font_pressed_color", "Button", p["acc_ink"])
	t.set_stylebox("normal", "Button", _box(p["panel"], p["line"], 10, 1, 12, 8))
	t.set_stylebox("hover", "Button", _box(p["soft"], p["acc"], 10, 2, 12, 8))
	t.set_stylebox("pressed", "Button", _box(p["acc"], p["acc"], 10, 2, 12, 8))
	t.set_stylebox("panel", "PanelContainer", _box(p["panel"], p["line"], 12, 1, 12, 10))

	t.set_color("font_color", "LineEdit", p["ink"])
	t.set_color("font_placeholder_color", "LineEdit", p["muted"])
	t.set_stylebox("normal", "LineEdit", _box(p["panel"], p["line"], 10, 1, 10, 8))
	t.set_stylebox("focus", "LineEdit", _box(p["panel"], p["acc"], 10, 2, 10, 8))

	t.set_color("font_color", "TextEdit", p["ink"])
	t.set_color("font_placeholder_color", "TextEdit", p["muted"])
	t.set_stylebox("normal", "TextEdit", _box(p["panel"], p["line"], 10, 1, 10, 8))
	t.set_stylebox("read_only", "TextEdit", _box(p["panel"], p["line"], 10, 1, 10, 8))

	theme = t
	toast_lbl.add_theme_color_override("font_color", p["muted"])
	folder_lbl.add_theme_color_override("font_color", p["muted"])
	_update_status_ui()

func _on_toggle_theme() -> void:
	mgr.dark_mode = not mgr.dark_mode
	mgr.save_config()
	_apply_theme()
	_refresh_notebooks()

func _start_or_restart_server() -> void:
	var bind := "0.0.0.0" if mgr.lan_access else "127.0.0.1"
	var res := server.start_server(mgr.workspace_dir, mgr.port, bind)
	if not res["ok"]:
		toast_lbl.text = "✗ Ошибка запуска сервера: " + str(res["error"])
	_update_status_ui()

func _on_toggle_server() -> void:
	if server.is_running():
		server.stop_server()
	else:
		_start_or_restart_server()
	_update_status_ui()

func _on_apply_server_settings() -> void:
	var p_str := port_in.text.strip_edges()
	if p_str.is_valid_int():
		mgr.port = clampi(int(p_str), 1024, 65535)
	port_in.text = str(mgr.port)
	mgr.lan_access = lan_chk.button_pressed
	mgr.save_config()
	_start_or_restart_server()
	_refresh_notebooks()

func _update_status_ui() -> void:
	var p := _palette()
	folder_lbl.text = "Папка: " + mgr.workspace_dir
	if server.is_running():
		var host_display := NotebookManager.get_lan_ip() if mgr.lan_access else "127.0.0.1"
		status_lbl.text = "● http://%s:%d/" % [host_display, mgr.port]
		status_lbl.add_theme_color_override("font_color", p["ok"])
		toggle_srv_btn.text = "■ Стоп"
	else:
		status_lbl.text = "○ Сервер остановлен"
		status_lbl.add_theme_color_override("font_color", p["warn"])
		toggle_srv_btn.text = "▶ Старт"

func _open_sherpa() -> void:
	if not server.is_running():
		_start_or_restart_server()
	if not server.is_running():
		return
	var url := "http://127.0.0.1:%d%s" % [mgr.port, LocalWebDAVServer.SHERPA_URL_PATH]
	var err := OS.shell_open(url)
	if err != OK:
		toast_lbl.text = "✗ Не удалось открыть Sherpa: " + url
	else:
		toast_lbl.text = "✓ Sherpa 1.7e3: выберите ROS в браузере."

func _download_sherpa_empty() -> void:
	if not server.is_running():
		_start_or_restart_server()
	if not server.is_running():
		return
	var url := "http://127.0.0.1:%d%s" % [mgr.port, LocalWebDAVServer.SHERPA_EMPTY_URL_PATH]
	if OS.shell_open(url) != OK:
		toast_lbl.text = "✗ Не удалось открыть шаблон: " + url
	else:
		toast_lbl.text = "✓ Сохраните empty-notebook.html в корень ROS, не заменяя свою книжку."

func _open_dir_picker() -> void:
	if DirAccess.dir_exists_absolute(mgr.workspace_dir):
		dir_dialog.current_dir = mgr.workspace_dir
	dir_dialog.popup_centered_ratio(0.85)

func _set_workspace(path: String) -> void:
	var clean := path.strip_edges().replace("\\", "/")
	if clean.is_empty():
		return
	DirAccess.make_dir_recursive_absolute(clean)
	if not DirAccess.dir_exists_absolute(clean):
		toast_lbl.text = "✗ Нет доступа к папке: " + clean + " (проверьте разрешение доступа к файлам)"
		return
	mgr.workspace_dir = clean
	mgr.save_config()
	_start_or_restart_server()
	_refresh_notebooks()
	toast_lbl.text = "✓ Рабочая папка: " + clean

func _refresh_notebooks() -> void:
	for c in books_vbox.get_children():
		c.queue_free()
	cached_items = mgr.scan_notebooks()
	var p := _palette()

	if cached_items.is_empty():
		var empty := Label.new()
		empty.text = "В этой папке пока нет .html-книжек. Нажмите «+ Новая книжка»."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty.add_theme_font_size_override("font_size", 16)
		empty.add_theme_color_override("font_color", p["muted"])
		books_vbox.add_child(empty)
		return

	var base_url := "http://127.0.0.1:%d/" % mgr.port
	for item in cached_items:
		var card := PanelContainer.new()
		var sb := _box(p["panel"], p["line"], 12, 1, 14, 12)
		sb.border_width_left = 5
		sb.border_color = p["acc"]
		card.add_theme_stylebox_override("panel", sb)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		card.add_child(vb)

		var title_l := Label.new()
		title_l.text = "✶ " + str(item["title"])
		title_l.add_theme_font_size_override("font_size", 20)
		title_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		vb.add_child(title_l)

		var rel_display := (str(item["subdir"]) + "/" if not str(item["subdir"]).is_empty() else "") + str(item["filename"])
		var meta_l := Label.new()
		meta_l.text = "%s · %d КБ · в архиве (_archiv/): %d" % [rel_display, int(item["size_kb"]), int(item["archives"])]
		meta_l.add_theme_font_size_override("font_size", 14)
		meta_l.add_theme_color_override("font_color", p["muted"])
		vb.add_child(meta_l)

		var btn_hb := HBoxContainer.new()
		btn_hb.add_theme_constant_override("separation", 8)
		vb.add_child(btn_hb)

		var open_url := base_url + str(item["rel_url_path"])
		var dav_url := base_url + str(item["dav_folder_rel"])
		var file_abs := str(item["file_abs"])

		var open_b := Button.new()
		open_b.text = "🌐 Открыть"
		open_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		open_b.custom_minimum_size = Vector2(0, 48)
		open_b.add_theme_font_size_override("font_size", 16)
		open_b.pressed.connect(func():
			OS.shell_open(open_url)
			toast_lbl.text = "Открыто: " + open_url
		)
		btn_hb.add_child(open_b)

		var copy_dav_b := Button.new()
		copy_dav_b.text = "☘︎ WebDAV URL"
		copy_dav_b.custom_minimum_size = Vector2(148, 48)
		copy_dav_b.add_theme_font_size_override("font_size", 15)
		copy_dav_b.pressed.connect(func():
			DisplayServer.clipboard_set(dav_url)
			toast_lbl.text = "✓ Скопировано для SlmWiki → Network: " + dav_url
		)
		btn_hb.add_child(copy_dav_b)

		var mic_b := Button.new()
		mic_b.text = "🎤"
		mic_b.tooltip_text = "Продиктовать заметку в эту книжку"
		mic_b.custom_minimum_size = Vector2(54, 48)
		mic_b.add_theme_font_size_override("font_size", 20)
		mic_b.pressed.connect(func(): _open_voice_overlay(file_abs))
		btn_hb.add_child(mic_b)

		books_vbox.add_child(card)

# ---------- New Notebook ----------
func _open_new_overlay() -> void:
	new_title_in.text = ""
	new_err_lbl.text = ""
	new_overlay.visible = true
	new_title_in.grab_focus()

func _on_confirm_new_notebook() -> void:
	var res := mgr.create_notebook(new_title_in.text)
	if not res["ok"]:
		new_err_lbl.text = "✗ " + str(res["error"])
		return
	new_overlay.visible = false
	_refresh_notebooks()
	toast_lbl.text = "✓ Создана книжка: %s/%s" % [str(res["subdir"]), str(res["filename"])]

# ---------- Voice Dictation (Quest 3S / Android / PC) ----------
func _open_voice_overlay(preselect_file_abs: String) -> void:
	voice_book_opt.clear()
	var sel_idx := 0
	for i in range(cached_items.size()):
		var it: Dictionary = cached_items[i]
		var rel := (str(it["subdir"]) + "/" if not str(it["subdir"]).is_empty() else "") + str(it["filename"])
		voice_book_opt.add_item("✶ %s (%s)" % [str(it["title"]), rel])
		voice_book_opt.set_item_metadata(i, str(it["file_abs"]))
		if not preselect_file_abs.is_empty() and str(it["file_abs"]) == preselect_file_abs:
			sel_idx = i
	if voice_book_opt.item_count > 0:
		voice_book_opt.select(sel_idx)

	voice_url_in.text = mgr.whisper_url
	voice_model_in.text = mgr.whisper_model
	voice_lang_in.text = mgr.whisper_lang
	voice_author_in.text = mgr.author_ini
	voice_key_in.text = whisper_key_mem
	voice_keep_key_chk.button_pressed = mgr.save_whisper_key
	voice_wav_btn.disabled = voice.last_wav_bytes.is_empty()
	voice_overlay.visible = true

func _close_voice_overlay() -> void:
	if voice.is_recording():
		voice.stop_recording()
	_save_voice_cfg()
	voice_overlay.visible = false

func _save_voice_cfg() -> void:
	mgr.whisper_url = voice_url_in.text.strip_edges()
	mgr.whisper_model = voice_model_in.text.strip_edges()
	mgr.whisper_lang = voice_lang_in.text.strip_edges()
	var ini := voice_author_in.text.strip_edges().to_upper().substr(0, 2)
	if not ini.is_empty():
		mgr.author_ini = ini
	whisper_key_mem = voice_key_in.text.strip_edges()
	mgr.save_whisper_key = voice_keep_key_chk.button_pressed
	mgr.whisper_key_saved = whisper_key_mem if mgr.save_whisper_key else ""
	mgr.save_config()

func _on_voice_record_toggle() -> void:
	_save_voice_cfg()
	if not voice.is_recording():
		var res := voice.start_recording()
		if res["ok"]:
			var p := _palette()
			voice_rec_btn.add_theme_stylebox_override("normal", _box(p["rec"], p["rec"], 12, 2, 14, 10))
			voice_rec_btn.text = "■ СТОП И РАСШИФРОВАТЬ  (00:00)"
		else:
			voice_status_lbl.text = "⚠ " + str(res.get("error", "Ошибка микрофона"))
	else:
		voice_rec_btn.remove_theme_stylebox_override("normal")
		voice_rec_btn.text = "● НАЧАТЬ ЗАПИСЬ ГОЛОСА"
		var res := voice.stop_recording()
		if not res["ok"]:
			voice_status_lbl.text = "✗ " + str(res.get("error", ""))
			return
		voice_wav_btn.disabled = false
		var url := mgr.whisper_url
		var is_cloud := url.find("api.groq.com") >= 0 or url.find("api.openai.com") >= 0
		if is_cloud and whisper_key_mem.is_empty():
			voice_cfg_box.visible = true
			voice_status_lbl.text = "⚠ Аудио записано (%d КБ). Введите API Key выше (или выберите локальный LAN whisper.cpp) и сохраните .wav или запишите снова." % int(res["kb"])
			return
		var tr := voice.transcribe_wav(res["bytes"], url, whisper_key_mem, mgr.whisper_model, mgr.whisper_lang)
		if not tr["ok"]:
			voice_status_lbl.text = "✗ " + str(tr.get("error", ""))

func _on_voice_state(_st: String, detail: String) -> void:
	voice_status_lbl.text = detail

func _on_voice_transcribed(ok: bool, text: String, error_msg: String) -> void:
	if ok:
		if not voice_text_in.text.strip_edges().is_empty():
			voice_text_in.text += "\n" + text
		else:
			voice_text_in.text = text
		voice_status_lbl.text = "✓ Готово! Проверьте текст и нажмите «Записать в дневник книжки»."
	else:
		voice_status_lbl.text = "✗ " + error_msg + " (Вы можете сохранить .wav локально)"

func _on_save_wav_only() -> void:
	if voice_book_opt.item_count == 0:
		return
	var file_abs := str(voice_book_opt.get_item_metadata(voice_book_opt.selected))
	var saved_path := voice.save_last_wav(file_abs.get_base_dir())
	if saved_path.is_empty():
		voice_status_lbl.text = "✗ Не удалось сохранить .wav"
	else:
		voice_status_lbl.text = "✓ Аудио сохранено: " + saved_path
		_append_log("🎤 WAV saved → " + saved_path.get_file())

func _on_commit_voice_note() -> void:
	_save_voice_cfg()
	if voice_book_opt.item_count == 0:
		voice_status_lbl.text = "✗ Нет выбранной книжки."
		return
	var txt := voice_text_in.text.strip_edges()
	if txt.is_empty():
		voice_status_lbl.text = "✗ Поле заметки пустое."
		return
	var file_abs := str(voice_book_opt.get_item_metadata(voice_book_opt.selected))
	var m_idx := voice_mark_opt.selected
	var mark: String = str(SlmCore.QUICK_MARKS[m_idx][0]) if m_idx >= 0 and m_idx < SlmCore.QUICK_MARKS.size() else ""

	var res := NotebookPatcher.append_voice_note(file_abs, txt, mark, mgr.author_ini)
	if not res["ok"]:
		voice_status_lbl.text = "✗ " + str(res.get("error", ""))
		return

	voice_text_in.text = ""
	voice_overlay.visible = false
	_append_log("🎤 VOICE SAVED → %s (%s) · архив: %s" % [str(res["file"]), str(res["note_id"]), str(res["archived"])])
	toast_lbl.text = "✓ Заметка записана в %s (старая версия → %s). Обновите вкладку браузера!" % [str(res["file"]), str(res["archived"])]
	_refresh_notebooks()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if voice_overlay.visible:
			_close_voice_overlay()
		elif new_overlay.visible:
			new_overlay.visible = false
		else:
			get_tree().quit()
