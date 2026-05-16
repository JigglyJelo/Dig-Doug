extends Control

@onready var menu : Control = get_parent()

func _on_back_button_pressed() -> void:
	menu.switch_menu(menu.menu_id.MAIN_MENU)
