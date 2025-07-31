extends Node

const ghost = preload("res://Scenes/ghost.tscn")

func _ready() -> void:
    Global.world = load("res://Scenes/world.tscn").instantiate()
    Global.player = load("res://Scenes/player.tscn").instantiate()
    add_child(Global.world)
    add_child(Global.player)
    add_child(ghost.instantiate())