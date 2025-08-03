extends CanvasLayer

func _ready() -> void:
	var stamina_missing : int = Global.player.max_stamina - Global.player.stamina
	$PriceLabel.text = "Price: " + str(stamina_missing) + "G"

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		_on_no_button_pressed()

func _on_yes_button_pressed() -> void:
	if Global.player.gold >= Global.player.max_stamina - Global.player.stamina:
		Global.player.reset_stamina_at_surface(100)
		Global.player.player_controllable = true
		Global.player.gold -= Global.player.max_stamina - Global.player.stamina
		queue_free()
	elif Global.player.gold > 0:
		Global.player.reset_stamina_at_surface(Global.player.gold)
		Global.player.player_controllable = true
		Global.player.gold = 0
		queue_free()

func _on_no_button_pressed() -> void:
	Global.player.player_controllable = true
	queue_free()
