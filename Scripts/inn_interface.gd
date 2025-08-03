extends CanvasLayer

func _ready() -> void:
	var stamina_missing: int = Global.player.max_stamina - Global.player.stamina
	var base_cost: float = (float(stamina_missing) / Global.player.max_stamina) * 100.0
	var cost: int = int(base_cost * (1.0 + Global.player.pickaxe_strength))
	$PriceLabel.text = "Price: " + str(cost) + "G"

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		_on_no_button_pressed()

func _on_yes_button_pressed() -> void:
	var stamina_missing: int = Global.player.max_stamina - Global.player.stamina
	var base_cost: float = (float(stamina_missing) / Global.player.max_stamina) * 100.0
	var cost: int = int(base_cost * (1.0 + Global.player.pickaxe_strength))

	if Global.player.gold >= cost:
		Global.player.reset_stamina_at_surface(100)
		Global.player.player_controllable = true
		Global.player.gold -= cost
		queue_free()
	elif Global.player.gold > 0:
		var affordable_fraction: float = float(Global.player.gold) / (100.0 * (1.0 + Global.player.pickaxe_strength))
		var restored_stamina: int = int(Global.player.max_stamina * affordable_fraction)
		Global.player.reset_stamina_at_surface(restored_stamina)
		Global.player.player_controllable = true
		Global.player.gold = 0
		queue_free()

func _on_no_button_pressed() -> void:
	Global.player.player_controllable = true
	queue_free()
