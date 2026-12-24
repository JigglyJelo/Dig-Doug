extends Interactable

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")

func interact() -> void:
	Global.player.player_controllable = false
	add_child(load("res://Source/Scenes/Interfaces/blacksmith_interface.tscn").instantiate())
