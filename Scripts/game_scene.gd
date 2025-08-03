extends Node

const SURFACE: float = -128.0

func _ready() -> void:
	Global.world = $World
	Global.player = load("res://Scenes/player.tscn").instantiate()
	Global.game_scene = self
	add_child(Global.player)
