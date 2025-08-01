extends Interactable
@export var pickaxe_shards_needed_to_upgrade : int = 5

func _ready() -> void:
	super._ready()
	call_deferred("set_unbreakable_ground_below_me")

func interact() -> void:
	if Global.player.pickaxe_shards >= pickaxe_shards_needed_to_upgrade:
		Global.player.pickaxe_shards -= pickaxe_shards_needed_to_upgrade
		print("Player has upgraded their pickaxe!")
		Global.player.pickaxe_strength += 1
