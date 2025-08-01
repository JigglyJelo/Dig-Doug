extends Interactable

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")



func interact() -> void:
	print("Im shopping all over the place")
	Global.player.add_key()
