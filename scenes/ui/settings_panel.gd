extends Control

@onready var virtual_pad_check: CheckButton = $Panel/VBox/VirtualPadCheck
@onready var close_button: Button = $Panel/VBox/CloseButton


func _ready() -> void:
	visible = false
	virtual_pad_check.button_pressed = Settings.virtual_pad_enabled
	virtual_pad_check.toggled.connect(_on_virtual_pad_toggled)
	close_button.pressed.connect(close)


func open() -> void:
	virtual_pad_check.button_pressed = Settings.virtual_pad_enabled
	visible = true


func close() -> void:
	visible = false


func _on_virtual_pad_toggled(enabled: bool) -> void:
	Settings.set_virtual_pad_enabled(enabled)
