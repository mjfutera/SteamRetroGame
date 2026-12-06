extends Node

const SETTINGS_PATH := "user://settings.cfg"

const SETTINGS_DEFAULTS := {
	"music": 70,
	"sfx": 80,
	"lang": "en",
	"pranks": "on",
	"twos": "off",
	"rumble": "on",
}

var settings: Dictionary = SETTINGS_DEFAULTS.duplicate()

var picked_game: Dictionary = {}
var selection := {
	"mode": "",
	"char": "Rudy",
	"lvl": "Medium",
	"len": "Medium",
}

const MUSIC_TRACK := "res://assets/audio/menu_music_b.mp3"
var music_player: AudioStreamPlayer

func _ready() -> void:
	load_settings()
	_setup_music()

func load_settings() -> void:
	settings = SETTINGS_DEFAULTS.duplicate()
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for key in SETTINGS_DEFAULTS.keys():
			settings[key] = cfg.get_value("settings", key, SETTINGS_DEFAULTS[key])
	set_language(settings.lang, false)

func set_language(code: String, persist: bool = true) -> void:
	settings.lang = code
	TranslationServer.set_locale(code)
	if persist:
		save_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	for key in settings.keys():
		cfg.set_value("settings", key, settings[key])
	cfg.save(SETTINGS_PATH)

func reset_settings() -> void:
	settings = SETTINGS_DEFAULTS.duplicate()
	save_settings()
	apply_music_volume()

func _setup_music() -> void:
	music_player = AudioStreamPlayer.new()
	var stream: AudioStream = load(MUSIC_TRACK)
	if stream is AudioStreamMP3:
		stream.loop = true
	music_player.stream = stream
	add_child(music_player)
	apply_music_volume()
	music_player.play()

func apply_music_volume() -> void:
	if music_player == null:
		return
	var pct: float = float(settings.get("music", 70))
	music_player.volume_db = -80.0 if pct <= 0 else linear_to_db(pct / 100.0)
