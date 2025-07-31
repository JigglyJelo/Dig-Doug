extends Area2D
const MAX_STAMINA = 100

func _on_body_entered(body: Node2D):
	if body.is_in_group("player") and Global.player.obtained_chest:
		Global.player.reset_stamina_at_surface(MAX_STAMINA)
