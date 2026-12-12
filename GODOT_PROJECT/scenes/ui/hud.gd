extends CanvasLayer
## HUD minimal Prototype 0.1 (PRD 10.5): joystick, tombol lari & interaksi,
## indikator objektif, FPS untuk pemantauan performa. UI tidak menutupi lingkungan.

var _player: Player
var _fps_label: Label
var _toast_label: Label
var _toast_timer := 0.0
var _prompt_label: Label
var _nearest: Interactable


func _ready() -> void:
	_player = get_tree().get_first_node_in_group("player") as Player

	var objective := _make_label("Prototype 0.1 — Wanasetra\nJelajahi desa. Geser sisi kanan layar untuk kamera.", 20)
	objective.position = Vector2(24, 18)
	add_child(objective)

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
	if _nearest:
		_nearest.interact()
		show_toast(_nearest.message, 6.0)
	else:
		show_toast("Belum ada yang bisa diperiksa di sini.")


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
