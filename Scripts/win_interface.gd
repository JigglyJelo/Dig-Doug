extends CanvasLayer

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		_on_close_button_pressed()

func _on_close_button_pressed() -> void:
	Global.player.player_controllable = true
	Global.player.gold += 100000000
	queue_free()
