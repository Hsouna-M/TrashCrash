class_name Profile
extends RefCounted
## Données persistantes du joueur : réglages, classement et partie en cours.

const SETTINGS_PATH := "user://settings.cfg"
const BOARD_PATH := "user://leaderboard.json"
const SAVE_PATH := "user://save.json"
const MAX_SCORES := 10
const DEFAULT_SCORES: Array = [
	{"name": "Amine", "score": 48250},
	{"name": "Sarah", "score": 41900},
	{"name": "Lucas", "score": 37640},
	{"name": "Yasmine", "score": 33120},
	{"name": "Hugo", "score": 29780},
	{"name": "Inès", "score": 26410},
]

static var volume: float = 0.8
static var sfx_on: bool = true
static var fullscreen: bool = false
static var controls: String = "manette"
static var scores: Array = []


static func load_all() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		volume = clampf(float(cfg.get_value("audio", "volume", 0.8)), 0.0, 1.0)
		sfx_on = bool(cfg.get_value("audio", "sfx", true))
		fullscreen = bool(cfg.get_value("display", "fullscreen", false))
		controls = str(cfg.get_value("input", "controls", "manette"))
		if controls != "clavier" and controls != "manette":
			controls = "manette"
	scores = _read_scores()
	apply_audio()
	apply_window()


static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", volume)
	cfg.set_value("audio", "sfx", sfx_on)
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("input", "controls", controls)
	cfg.save(SETTINGS_PATH)


static func apply_audio() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(0, volume <= 0.001)


static func apply_window() -> void:
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


static func top(n: int) -> Array:
	return scores.slice(0, n)


static func add_score(player: String, value: int) -> void:
	if value <= 0:
		return
	scores.append({"name": player, "score": value})
	scores.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.score) > int(b.score))
	scores = scores.slice(0, MAX_SCORES)
	var file := FileAccess.open(BOARD_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(scores))


static func _read_scores() -> Array:
	if FileAccess.file_exists(BOARD_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BOARD_PATH))
		if parsed is Array and not (parsed as Array).is_empty():
			return (parsed as Array).slice(0, MAX_SCORES)
	return DEFAULT_SCORES.duplicate(true)


static func save_game(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))


static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	return parsed if parsed is Dictionary else {}


static func has_game() -> bool:
	return not load_game().is_empty()


static func clear_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
