extends Node

func _ready() -> void:
	Global.world = load("res://Scenes/world.tscn").instantiate()
	Global.player = load("res://Scenes/player.tscn").instantiate()
	Global.game_scene = self
	add_child(Global.world)
	add_child(Global.player)
