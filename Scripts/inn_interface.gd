extends CanvasLayer

const FULL_HEAL_BASE_COST: int = 50
var cost: int = 0  # Saved calculated price

func _ready() -> void:
	var stamina_missing: int = Global.player.max_stamina - Global.player.stamina
	cost = _calculate_stamina_cost(stamina_missing)
	
	if $PriceLabel:
		$PriceLabel.text = "Price: " + str(cost) + "G"

func _input(event: InputEvent) -> void:
	if event.is_action_just_pressed("Escape"):
		_on_no_button_pressed()

func _on_yes_button_pressed() -> void:
	if Global.player.gold >= cost:
		Global.player.reset_stamina_at_surface(Global.player.max_stamina)
		Global.player.player_controllable = true
		Global.player.gold -= cost
		queue_free()
	elif Global.player.gold > 0:
		var full_heal_cost: float = float(Global.player.max_stamina) * (1.0 + Global.player.pickaxe_strength) * FULL_HEAL_BASE_COST
		var gold_ratio: float = float(Global.player.gold) / full_heal_cost
		var restored_stamina: int = int(Global.player.max_stamina * gold_ratio)
		
		Global.player.reset_stamina_at_surface(restored_stamina)
		Global.player.player_controllable = true
		Global.player.gold = 0
		queue_free()

func _on_no_button_pressed() -> void:
	Global.player.player_controllable = true
	queue_free()

func _calculate_stamina_cost(stamina_missing: int) -> int:
	if Global.player.max_stamina == 0:
		return 0
	var base_cost: float = (float(stamina_missing) / Global.player.max_stamina) * FULL_HEAL_BASE_COST
	return int(base_cost * (1.0 + Global.player.pickaxe_strength))
