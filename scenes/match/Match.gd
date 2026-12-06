extends Control

const INK := Color("14100c")
const PAPER := Color("fffaf0")
const BG := Color("2a1a12")

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)

	var game: Dictionary = GameState.picked_game
	var title := Label.new()
	title.text = tr("Match: %s") % (game.get("name", "?"))
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", PAPER)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)

	var note := Label.new()
	note.text = "This mini-game's gameplay is still being built in Godot.\nFor now, only the HTML prototype was playable."
	note.add_theme_color_override("font_color", PAPER)
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)

	var back_btn := Button.new()
	back_btn.text = "‹ Back to Menu"
	back_btn.custom_minimum_size = Vector2(0, 52)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/menu/Menu.tscn"))
	box.add_child(back_btn)

	center.add_child(box)
	back_btn.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://scenes/menu/Menu.tscn")
		get_viewport().set_input_as_handled()
