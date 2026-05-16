extends Interface
const HEALING_COSTS_PER_LAYER: Array[int] = [30,80,125,125,125]
var cost: int = 0  # Saved calculated price

func _ready() -> void:
	super._ready()
	var stamina_missing: int = Global.player.max_stamina - Global.player.stamina
	cost = _calculate_stamina_cost(stamina_missing)
	
	if $PriceLabel:
		$PriceLabel.text = "Price: " + str(cost) + "G"

func _on_yes_button_pressed() -> void:
	if Global.player.gold >= cost:
		Global.player.stamina = Global.player.max_stamina
		Global.player.player_controllable = true
		Global.player.gold -= cost
		queue_free()
	elif Global.player.gold > 0:
		var full_heal_cost: float = float(Global.player.max_stamina) * (1.0 + Global.player.pickaxe_strength) * HEALING_COSTS_PER_LAYER[Global.player.pickaxe_strength]
		var gold_ratio: float = float(Global.player.gold) / full_heal_cost
		var restored_stamina: int = int(Global.player.max_stamina * gold_ratio)
		
		Global.player.stamina = restored_stamina
		Global.player.player_controllable = true
		Global.player.gold = 0
		queue_free()

func _calculate_stamina_cost(stamina_missing: int) -> int:
	if Global.player.max_stamina == 0:
		return 0
	var base_cost: float = (float(stamina_missing) / Global.player.max_stamina) * HEALING_COSTS_PER_LAYER[Global.player.pickaxe_strength]
	return int(base_cost * (1.0 + Global.player.pickaxe_strength))
