extends Control
@onready var menu : Control = get_parent()
@onready var master_bus_index : int = AudioServer.get_bus_index("Master")
@onready var music_bus_index  : int = AudioServer.get_bus_index("Music")
@onready var sound_bus_index  : int = AudioServer.get_bus_index("Sound")

func _on_play_button_pressed():
    menu.master.switch_worlds(menu.master.world_id.GAME)

func _on_controls_pressed():
    menu.switch_menu(menu.menu_id.CONTROLS)

func _on_credits_pressed():
    menu.switch_menu(menu.menu_id.CREDITS)

func _on_music_slider_value_changed(value : float) -> void:
    AudioServer.set_bus_volume_db(music_bus_index, linear_to_db(value))

func _on_sound_slider_value_changed(value : float) -> void:
    AudioServer.set_bus_volume_db(master_bus_index, linear_to_db(value))