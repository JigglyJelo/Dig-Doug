extends Interactable
const CHEST_VALUE: int = 100
const PICKAXE_SHARDS_TO_ADD = 20

func opened():
	$ChestTop.texture = load("res://Sprites/Chest/ChestTopOpen.png")
	$ChestTop.position.y = -16.0
	$Area2D.queue_free()
	Global.player.add_gold(CHEST_VALUE)
	Global.player.key_used()
	Global.player.pickaxe_shards += PICKAXE_SHARDS_TO_ADD
	var ghost: Node2D = load("res://Scenes/ghost.tscn").instantiate()
	ghost.global_position = Vector2(global_position.x,global_position.y - 32)
	Global.game_scene.add_child(ghost)

func interact() -> void:
	if Global.player.keys > 0:
		opened()
	else:
		#play sfx and display text saying no keys
		pass
