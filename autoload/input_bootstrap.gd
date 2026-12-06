extends Node
## Registers keyboard + gamepad bindings for gameplay actions at startup.
##
## Godot normalizes Xbox / PlayStation / Steam Deck / generic controllers to
## the same JOY_BUTTON_* / JOY_AXIS_* constants internally, so binding those
## constants here covers every pad without per-brand handling.

const BINDINGS := {
	"move_left": {
		"keys": [KEY_A, KEY_LEFT],
		"joy_buttons": [JOY_BUTTON_DPAD_LEFT],
		"joy_axis": [[JOY_AXIS_LEFT_X, -1.0]],
	},
	"move_right": {
		"keys": [KEY_D, KEY_RIGHT],
		"joy_buttons": [JOY_BUTTON_DPAD_RIGHT],
		"joy_axis": [[JOY_AXIS_LEFT_X, 1.0]],
	},
	"move_up": {
		"keys": [KEY_W, KEY_UP],
		"joy_buttons": [JOY_BUTTON_DPAD_UP],
		"joy_axis": [[JOY_AXIS_LEFT_Y, -1.0]],
	},
	"move_down": {
		"keys": [KEY_S, KEY_DOWN],
		"joy_buttons": [JOY_BUTTON_DPAD_DOWN],
		"joy_axis": [[JOY_AXIS_LEFT_Y, 1.0]],
	},
	"action_primary": {
		"keys": [KEY_SPACE, KEY_Z],
		"joy_buttons": [JOY_BUTTON_A],
		"joy_axis": [],
	},
	"action_secondary": {
		"keys": [KEY_X],
		"joy_buttons": [JOY_BUTTON_B],
		"joy_axis": [],
	},
	"pause": {
		"keys": [KEY_ESCAPE],
		"joy_buttons": [JOY_BUTTON_START],
		"joy_axis": [],
	},
	# Right-stick look for 3D scenes. Keyboard+mouse players look via raw
	# mouse motion instead, so these have no key bindings.
	"look_left": {
		"keys": [],
		"joy_buttons": [],
		"joy_axis": [[JOY_AXIS_RIGHT_X, -1.0]],
	},
	"look_right": {
		"keys": [],
		"joy_buttons": [],
		"joy_axis": [[JOY_AXIS_RIGHT_X, 1.0]],
	},
	"look_up": {
		"keys": [],
		"joy_buttons": [],
		"joy_axis": [[JOY_AXIS_RIGHT_Y, -1.0]],
	},
	"look_down": {
		"keys": [],
		"joy_buttons": [],
		"joy_axis": [[JOY_AXIS_RIGHT_Y, 1.0]],
	},
}


func _ready() -> void:
	for action_name in BINDINGS:
		_ensure_action(action_name, BINDINGS[action_name])


func _ensure_action(action_name: StringName, config: Dictionary) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)

	for key in config.get("keys", []):
		var ev := InputEventKey.new()
		ev.physical_keycode = key
		_add_if_missing(action_name, ev)

	for button in config.get("joy_buttons", []):
		var ev := InputEventJoypadButton.new()
		ev.button_index = button
		_add_if_missing(action_name, ev)

	for axis_pair in config.get("joy_axis", []):
		var ev := InputEventJoypadMotion.new()
		ev.axis = axis_pair[0]
		ev.axis_value = axis_pair[1]
		_add_if_missing(action_name, ev)


func _add_if_missing(action_name: StringName, event: InputEvent) -> void:
	for existing in InputMap.action_get_events(action_name):
		if existing.get_class() != event.get_class():
			continue
		if existing is InputEventKey and existing.physical_keycode == event.physical_keycode:
			return
		if existing is InputEventJoypadButton and existing.button_index == event.button_index:
			return
		if existing is InputEventJoypadMotion and existing.axis == event.axis and existing.axis_value == event.axis_value:
			return
	InputMap.action_add_event(action_name, event)
