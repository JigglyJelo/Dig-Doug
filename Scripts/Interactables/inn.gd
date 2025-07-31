extends Interactable

func interact() -> void:
	print("Im sleeping all over the place")
	Global.player.reset_stamina_at_surface(100)
