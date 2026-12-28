extends Node

const SETTINGS_PATH := "user://settings.cfg"

const DEFAULT_SETTINGS := {
	"volume": 0.5,
	"fullscreen": false,
	"resolution": Vector2i(640, 360),
}

var settings : Dictionary = DEFAULT_SETTINGS.duplicate()


func _ready() -> void:
	load_settings()
	apply_settings()


func load_settings() -> void:
	var cfg := ConfigFile.new()
	settings = DEFAULT_SETTINGS.duplicate()
	if cfg.load(SETTINGS_PATH) == OK:
		settings["volume"] = cfg.get_value("audio", "volume", DEFAULT_SETTINGS["volume"])
		settings["fullscreen"] = cfg.get_value("display", "fullscreen", DEFAULT_SETTINGS["fullscreen"])
		settings["resolution"] = cfg.get_value("display", "resolution", DEFAULT_SETTINGS["resolution"])


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", settings["volume"])
	cfg.set_value("display", "fullscreen", settings["fullscreen"])
	cfg.set_value("display", "resolution", settings["resolution"])
	cfg.save(SETTINGS_PATH)


func apply_settings(center : bool = true) -> void:
	apply_volume(settings["volume"])
	apply_display(settings["fullscreen"], settings["resolution"], center)


func apply_volume(linear_value : float) -> void:
	var bus_idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_idx, linear_value <= 0.0001)
	if linear_value > 0.0001:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear_value))


func apply_display(fullscreen : bool, resolution : Vector2i, center : bool = true) -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(resolution)
		if center:
			var screen := DisplayServer.window_get_current_screen()
			var pos := DisplayServer.screen_get_position(screen)
			var size := DisplayServer.screen_get_size(screen)
			DisplayServer.window_set_position(pos + (size - resolution) / 2)
