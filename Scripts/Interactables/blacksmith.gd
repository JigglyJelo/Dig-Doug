extends Interactable
@export var pickaxe_shards_needed_to_upgrade : int = 5

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")

func interact() -> void:
	Global.player.player_controllable = false
	add_child(load("res://Scenes/blacksmith_interface.tscn").instantiate())
