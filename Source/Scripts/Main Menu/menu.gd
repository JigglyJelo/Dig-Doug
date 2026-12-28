extends Control
var menu : Control
@onready var master : Node = get_parent()
enum menu_id {
	MAIN_MENU = 0,
	CONTROLS = 1,
	CREDITS = 2,
	EXTRAS = 3,
	SETTINGS = 4,
}

func _ready() -> void:
	menu = load("res://Source/Scenes/Main Menu/main_menu.tscn").instantiate()
	add_child(menu)
	
# Deletes the old menu and creates a new menu
func switch_menu(new_menu : menu_id) -> void:
	menu.queue_free()
	match new_menu:
		menu_id.MAIN_MENU:
			menu = load("res://Source/Scenes/Main Menu/main_menu.tscn").instantiate()
		menu_id.CONTROLS:
			menu = load("res://Source/Scenes/Main Menu/controls.tscn").instantiate()
		menu_id.CREDITS:
			menu = load("res://Source/Scenes/Main Menu/credits.tscn").instantiate()
		menu_id.EXTRAS:
			pass
		menu_id.SETTINGS:
			menu = load("res://Source/Scenes/Main Menu/settings.tscn").instantiate()
	call_deferred("add_child", menu)
