extends Node
var current_world 

enum world_id {
	MAIN_MENU = 0,
	GAME = 1
}

func _ready() -> void:
	PersistentFileManager.load_settings()
	current_world = load("res://Source/Scenes/Main Menu/menu.tscn").instantiate()
	add_child(current_world)

func switch_worlds(new_world : world_id) -> void:
	current_world.queue_free()
	match new_world:
		world_id.MAIN_MENU:
			current_world = load("res://Source/Scenes/Main Menu/menu.tscn").instantiate()
		world_id.GAME:
			current_world = load("res://Source/Scenes/game_scene.tscn").instantiate()
	call_deferred("add_child", current_world)
