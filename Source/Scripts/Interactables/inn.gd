extends Interactable
@export var COST_TO_REST : int = 5

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")
	
func interact() -> void:
	Global.player.player_controllable = false
	add_child(load("res://Source/Scenes/Interfaces/inn_interface.tscn").instantiate())
