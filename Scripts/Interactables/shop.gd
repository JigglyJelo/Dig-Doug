extends Interactable

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")



func interact() -> void:
	Global.player.player_controllable = false
	add_child(load("res://Scenes/shop_interface.tscn").instantiate())
	#Global.player.add_key()
