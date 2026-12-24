extends Interface

func _on_yes_button_pressed() -> void:
	Global.player.stamina = Global.player.max_stamina
	Global.player.player_controllable = true
	queue_free()
