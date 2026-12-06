extends Node
## Persisted player-facing settings. Currently just the virtual pad toggle.

signal virtual_pad_changed(enabled: bool)

const SAVE_PATH := "user://settings.cfg"

var virtual_pad_enabled := false


func _ready() -> void:
	virtual_pad_enabled = OS.has_feature("mobile")
	_load()


func set_virtual_pad_enabled(enabled: bool) -> void:
	virtual_pad_enabled = enabled
	virtual_pad_changed.emit(enabled)
	_save()


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "virtual_pad_enabled", virtual_pad_enabled)
	cfg.save(SAVE_PATH)


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		virtual_pad_enabled = cfg.get_value("controls", "virtual_pad_enabled", virtual_pad_enabled)
