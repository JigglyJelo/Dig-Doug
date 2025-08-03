extends CharacterBody2D

func _physics_process(delta: float) -> void:
	#velocity.y += Global.player.GRAVITY * delta
	#move_and_slide()
	pass

func _on_area_2d_body_entered(body:Node2D) -> void:
	if body.is_in_group("player"):
		Global.player.player_death()
