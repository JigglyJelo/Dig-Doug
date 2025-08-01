extends Interactable

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")
	
func interact() -> void:
	print("Im sleeping all over the place")
	Global.player.reset_stamina_at_surface(100)
