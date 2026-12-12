class_name TanahJoystick
extends Control
## Joystick virtual layar sentuh (FR-03). Area sentuh besar di kiri bawah,
## knob mengikuti jari dalam radius, nilai -1..1 dengan deadzone.
## Mouse juga diterima agar bisa diuji di desktop (emulate_touch_from_mouse).

signal joystick_changed(value: Vector2)

const RADIUS := 90.0
const KNOB_RADIUS := 38.0
const DEADZONE := 0.15

var value := Vector2.ZERO

var _touch_index := -1
var _knob_offset := Vector2.ZERO


func _ready() -> void:
	custom_minimum_size = Vector2(RADIUS * 2.0, RADIUS * 2.0)
	mouse_filter = MOUSE_FILTER_STOP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			_update_from_position(event.position)
			accept_event()
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_reset()
			accept_event()
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_update_from_position(event.position)
		accept_event()


func _update_from_position(local_pos: Vector2) -> void:
	var center := size * 0.5
	_knob_offset = (local_pos - center).limit_length(RADIUS - KNOB_RADIUS * 0.4)
	var raw := _knob_offset / (RADIUS - KNOB_RADIUS * 0.4)
	value = raw if raw.length() > DEADZONE else Vector2.ZERO
	joystick_changed.emit(value)
	queue_redraw()


func _reset() -> void:
	_knob_offset = Vector2.ZERO
	value = Vector2.ZERO
	joystick_changed.emit(value)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, RADIUS, Color(1, 1, 1, 0.10))
	draw_arc(center, RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
	draw_circle(center + _knob_offset, KNOB_RADIUS, Color(1, 1, 1, 0.35))
	draw_arc(center + _knob_offset, KNOB_RADIUS, 0.0, TAU, 40, Color(1, 1, 1, 0.6), 2.0)
