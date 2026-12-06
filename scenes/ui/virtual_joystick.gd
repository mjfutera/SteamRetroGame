extends Control
## On-screen analog stick. Feeds the same InputMap actions the keyboard/
## gamepad bindings use (via Input.action_press/release), so player scripts
## don't need to know this input source exists. Works with touch AND mouse
## drag, so it's testable on desktop too.

@export var radius := 40.0
@export var knob_radius := 18.0
@export var negative_x_action := &"move_left"
@export var positive_x_action := &"move_right"
@export var negative_y_action := &"move_up"
@export var positive_y_action := &"move_down"

var _active_index := -2  # -2 = none, -1 = mouse, >=0 = touch index
var _knob_offset := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, radius, Color(1, 1, 1, 0.15))
	draw_arc(center, radius, 0.0, TAU, 32, Color(1, 1, 1, 0.4), 2.0)
	draw_circle(center + _knob_offset, knob_radius, Color(1, 1, 1, 0.55))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_active_index = event.index
			_update_knob(event.position)
		elif event.index == _active_index:
			_active_index = -2
			_reset()
	elif event is InputEventScreenDrag and event.index == _active_index:
		_update_knob(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_active_index = -1
			_update_knob(event.position)
		elif _active_index == -1:
			_active_index = -2
			_reset()
	elif event is InputEventMouseMotion and _active_index == -1:
		_update_knob(event.position)


func _update_knob(local_pos: Vector2) -> void:
	var center := size / 2.0
	var delta := local_pos - center
	if delta.length() > radius:
		delta = delta.normalized() * radius
	_knob_offset = delta
	queue_redraw()
	_apply_actions(delta / radius)


func _reset() -> void:
	_knob_offset = Vector2.ZERO
	queue_redraw()
	_apply_actions(Vector2.ZERO)


func _apply_actions(vec: Vector2) -> void:
	_apply_axis(vec.x, negative_x_action, positive_x_action)
	_apply_axis(vec.y, negative_y_action, positive_y_action)


func _apply_axis(value: float, negative_action: StringName, positive_action: StringName) -> void:
	if value < -0.05:
		Input.action_release(positive_action)
		Input.action_press(negative_action, clampf(-value, 0.0, 1.0))
	elif value > 0.05:
		Input.action_release(negative_action)
		Input.action_press(positive_action, clampf(value, 0.0, 1.0))
	else:
		Input.action_release(negative_action)
		Input.action_release(positive_action)
