extends CanvasLayer
## HUD minimal Prototype 0.1 (PRD 10.5): joystick, tombol lari & interaksi,
## indikator objektif, FPS untuk pemantauan performa. UI tidak menutupi lingkungan.

var _player: Player
var _fps_label: Label
var _toast_label: Label
var _toast_timer := 0.0
var _prompt_label: Label
var _nearest: Interactable
var _objective_label: Label
var _journal_panel: PanelContainer
var _journal_label: Label
var _dialogue_panel: PanelContainer
var _dialogue_speaker: Label
var _dialogue_text: Label
var _dialogue_choices: VBoxContainer
var _runner: DialogueRunner
var _dialogue_path := ""


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player

	_objective_label = _make_label("", 20)
	_objective_label.position = Vector2(24, 18)
	_objective_label.size = Vector2(760, 70)
	_objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_objective_label)
	_refresh_objective(GameState.current_objective())
	GameState.objective_updated.connect(_refresh_objective)
	GameState.toast_requested.connect(func(t: String) -> void: show_toast(t, 4.0))
	_build_top_buttons()
	_build_journal()
	_build_dialogue()

	_fps_label = _make_label("", 18)
	_fps_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_fps_label.position = Vector2(-140, 18)
	add_child(_fps_label)

	_toast_label = _make_label("", 22)
	_toast_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast_label.position = Vector2(-420, -260)
	_toast_label.size = Vector2(840, 110)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_toast_label)

	_prompt_label = _make_label("", 24)
	_prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt_label.position = Vector2(-300, -150)
	_prompt_label.size = Vector2(600, 40)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_prompt_label)

	var joystick := TanahJoystick.new()
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.position = Vector2(36, -216)
	joystick.joystick_changed.connect(_on_joystick_joystick_changed)
	add_child(joystick)

	var run_button := _make_button("LARI", Vector2(-252, -150))
	run_button.button_down.connect(func() -> void:
		if _player: _player.touch_running = true)
	run_button.button_up.connect(func() -> void:
		if _player: _player.touch_running = false)
	add_child(run_button)

	var interact_button := _make_button("PERIKSA", Vector2(-140, -250))
	interact_button.pressed.connect(_on_interact_pressed)
	add_child(interact_button)


func _process(delta: float) -> void:
	_fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	_update_interaction_prompt()
	if Input.is_action_just_pressed("interact"):
		_on_interact_pressed()
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_label.text = ""


func show_toast(text: String, duration := 2.5) -> void:
	_toast_label.text = text
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_timer = duration


func _on_joystick_joystick_changed(value: Vector2) -> void:
	if _player:
		_player.joystick_vector = value


## Cari objek interaktif terdekat dan tampilkan prompt-nya (FR-04).
func _update_interaction_prompt() -> void:
	_nearest = null
	if _player:
		var best := INF
		for node in get_tree().get_nodes_in_group("interactables"):
			var item := node as Interactable
			var dist := _player.global_position.distance_to(item.global_position)
			if dist <= item.interaction_radius and dist < best:
				best = dist
				_nearest = item
	_prompt_label.text = _nearest.prompt_text if _nearest else ""


func _on_interact_pressed() -> void:
	if _dialogue_panel.visible:
		return
	if _nearest:
		_nearest.interact()
		if _nearest.dialogue_path != "":
			_open_dialogue(_nearest.dialogue_path)
			return
		if _nearest.evidence_id != "":
			GameState.collect_evidence(_nearest.evidence_id, _nearest.evidence_title, _nearest.message, "Wanasetra")
		if _nearest.item_id != "":
			GameState.add_item(_nearest.item_id, _nearest.item_name, "")
		if _nearest.message != "":
			show_toast(_nearest.message, 6.0)
	else:
		show_toast("Belum ada yang bisa diperiksa di sini.")


func _refresh_objective(text: String) -> void:
	_objective_label.text = "TANAH TERKUTUK — Wanasetra\nObjektif: " + text


func _build_top_buttons() -> void:
	var specs := [["JURNAL", 24], ["SIMPAN", 150], ["MUAT", 276]]
	for spec in specs:
		var b := Button.new()
		b.text = spec[0]
		b.position = Vector2(spec[1], 96)
		b.custom_minimum_size = Vector2(116, 44)
		b.add_theme_font_size_override("font_size", 18)
		add_child(b)
		if spec[0] == "JURNAL":
			b.pressed.connect(_toggle_journal)
		elif spec[0] == "SIMPAN":
			b.pressed.connect(func() -> void:
				var pos := _player.global_position if _player else Vector3.ZERO
				show_toast("Progres tersimpan." if GameState.save_game(pos) else "Gagal menyimpan."))
		else:
			b.pressed.connect(_load_game)


func _load_game() -> void:
	var state := GameState.load_game()
	if state.is_empty():
		show_toast("Belum ada simpanan.")
		return
	var pos: Array = state.get("player_pos", [])
	if _player and pos.size() == 3:
		_player.global_position = Vector3(float(pos[0]), float(pos[1]) + 0.2, float(pos[2]))
	show_toast("Progres dimuat. Bukti: %d/10" % GameState.evidence.count())


func _build_journal() -> void:
	_journal_panel = PanelContainer.new()
	_journal_panel.set_anchors_preset(Control.PRESET_CENTER)
	_journal_panel.position = Vector2(-340, -240)
	_journal_panel.size = Vector2(680, 480)
	_journal_panel.visible = false
	_journal_label = _make_label("", 20)
	_journal_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_journal_label.mouse_filter = Control.MOUSE_FILTER_STOP
	_journal_panel.add_child(_journal_label)
	add_child(_journal_panel)


func _toggle_journal() -> void:
	_journal_panel.visible = not _journal_panel.visible
	if not _journal_panel.visible:
		return
	var lines := ["JURNAL INVESTIGASI — Hilangnya Penduduk Wanasetra", ""]
	lines.append("Bukti (%d/10):" % GameState.evidence.count())
	if GameState.evidence.count() == 0:
		lines.append("- Belum ada bukti. Periksa koper Kakek.")
	for e in GameState.evidence.get_all():
		lines.append("- " + String(e.get("title", "")))
	lines.append("")
	lines.append("Inventory:")
	var items := GameState.inventory.get_all()
	if items.is_empty():
		lines.append("- Kosong")
	for i in items:
		lines.append("- " + String(i.get("name", "")))
	lines.append("")
	lines.append("Objektif: " + GameState.current_objective())
	lines.append("(Ketuk JURNAL lagi untuk menutup)")
	_journal_label.text = "\n".join(lines)


func _build_dialogue() -> void:
	_dialogue_panel = PanelContainer.new()
	_dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_dialogue_panel.position = Vector2(-430, -330)
	_dialogue_panel.size = Vector2(860, 300)
	_dialogue_panel.visible = false
	var vbox := VBoxContainer.new()
	_dialogue_speaker = _make_label("", 22)
	_dialogue_text = _make_label("", 21)
	_dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_text.custom_minimum_size = Vector2(820, 110)
	_dialogue_choices = VBoxContainer.new()
	vbox.add_child(_dialogue_speaker)
	vbox.add_child(_dialogue_text)
	vbox.add_child(_dialogue_choices)
	_dialogue_panel.add_child(vbox)
	add_child(_dialogue_panel)


func _open_dialogue(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		show_toast("Dialog tidak ditemukan.")
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	if not (data is Dictionary):
		return
	_dialogue_path = path
	_runner = DialogueRunner.new()
	_runner.load_dialogue(data)
	_dialogue_panel.visible = true
	_show_dialogue_node()


func _show_dialogue_node() -> void:
	if _runner == null or _runner.is_finished():
		_dialogue_panel.visible = false
		GameState.on_dialogue_finished(_dialogue_path)
		return
	var node := _runner.current()
	_dialogue_speaker.text = String(node.get("speaker", ""))
	_dialogue_text.text = String(node.get("text", ""))
	for child in _dialogue_choices.get_children():
		child.queue_free()
	var choices: Array = node.get("choices", [])
	if choices.is_empty():
		var b := Button.new()
		b.text = "Tutup"
		b.add_theme_font_size_override("font_size", 20)
		b.pressed.connect(func() -> void:
			_runner.choose(0)
			_show_dialogue_node())
		_dialogue_choices.add_child(b)
	for idx in choices.size():
		var b := Button.new()
		b.text = String((choices[idx] as Dictionary).get("text", "..."))
		b.add_theme_font_size_override("font_size", 20)
		var chosen := idx
		b.pressed.connect(func() -> void:
			_runner.choose(chosen)
			_show_dialogue_node())
		_dialogue_choices.add_child(b)


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_button(text: String, offset_from_bottom_right: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(104, 104)
	button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	button.position = offset_from_bottom_right
	button.add_theme_font_size_override("font_size", 20)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.35)
	style.border_color = Color(1, 1, 1, 0.5)
	style.set_border_width_all(2)
	style.set_corner_radius_all(52)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(1, 1, 1, 0.30)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.add_theme_stylebox_override("hover", style)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button
