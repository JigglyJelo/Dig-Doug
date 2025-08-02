extends CanvasLayer

func _ready() -> void:
	var stamina_missing : int = Global.player.max_stamina - Global.player.stamina
	$PriceLabel.text = "Price: " + str(stamina_missing) + "G"

func _on_yes_button_pressed() -> void:
	Global.player.reset_stamina_at_surface(100)
	Global.player.player_controllable = true
	queue_free()

func _on_no_button_pressed() -> void:
	Global.player.player_controllable = true
	queue_free()
