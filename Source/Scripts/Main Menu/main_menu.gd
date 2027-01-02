extends Control
@onready var menu : Control = get_parent()

func _ready() -> void:
	$VersionLabel.text = "v" + ProjectSettings.get_setting("application/config/version")

func _on_play_button_pressed():
	menu.master.switch_worlds(menu.master.world_id.GAME)

func _on_controls_pressed():
	menu.switch_menu(menu.menu_id.CONTROLS)

func _on_settings_pressed() -> void:
	menu.switch_menu(menu.menu_id.SETTINGS)

func _on_credits_pressed():
	menu.switch_menu(menu.menu_id.CREDITS)
