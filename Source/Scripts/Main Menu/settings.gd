extends Control

const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(640, 360),
	Vector2i(1280, 720),
	Vector2i(1920, 1080),
	Vector2i(2560, 1440),
	Vector2i(3840, 2160),
]

@onready var menu : Control = get_parent()
@onready var resolution_option : OptionButton = %ResolutionOption
@onready var fullscreen_check : CheckButton = %FullscreenCheck
@onready var sound_slider : HSlider = %SoundSlider

var _loading : bool = false


func _ready() -> void:
	for res in RESOLUTIONS:
		resolution_option.add_item("%dx%d" % [res.x, res.y])

	_loading = true
	sound_slider.value = PersistentFileManager.settings["volume"]
	fullscreen_check.button_pressed = PersistentFileManager.settings["fullscreen"]
	resolution_option.select(_find_resolution_index(PersistentFileManager.settings["resolution"]))
	_loading = false


func _find_resolution_index(size: Vector2i) -> int:
	for i in RESOLUTIONS.size():
		if RESOLUTIONS[i] == size:
			return i
	return 0


func _on_resolution_option_item_selected(index: int) -> void:
	if _loading:
		return
	PersistentFileManager.settings["resolution"] = RESOLUTIONS[index]
	PersistentFileManager.apply_display(fullscreen_check.button_pressed, RESOLUTIONS[index])
	PersistentFileManager.save_settings()


func _on_fullscreen_check_toggled(toggled_on: bool) -> void:
	if _loading:
		return
	PersistentFileManager.settings["fullscreen"] = toggled_on
	PersistentFileManager.apply_display(toggled_on, RESOLUTIONS[resolution_option.selected])
	PersistentFileManager.save_settings()


func _on_sound_slider_value_changed(value: float) -> void:
	PersistentFileManager.settings["volume"] = value
	PersistentFileManager.apply_volume(value)
	if not _loading:
		PersistentFileManager.save_settings()


func _on_back_button_pressed() -> void:
	PersistentFileManager.save_settings()
	menu.switch_menu(menu.menu_id.MAIN_MENU)
