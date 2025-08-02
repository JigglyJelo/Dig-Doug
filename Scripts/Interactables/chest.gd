extends Interactable
class_name Chest
const CHEST_VALUE: int = 100
const PICKAXE_SHARDS_TO_ADD = 1
var is_open: bool = false: set = set_open
var ghost: Node2D = null
var layer: int = 1

func set_open(new_open: bool):
	is_open = new_open  # <--- Move this to the top

	if is_open:
		$ChestTop.texture = load("res://Sprites/Chest/ChestTopOpen.png")
		$ChestTop.position.y = -16
		if Global.player.pickaxe_strength == layer:
			Global.player.pickaxe_shards += PICKAXE_SHARDS_TO_ADD
		else:
			Global.player.add_gold(CHEST_VALUE)

		# Only create ghost if not already present
		if ghost == null:
			ghost = load("res://Scenes/ghost.tscn").instantiate()
			ghost.global_position = Vector2(global_position.x, global_position.y - 32)
			Global.game_scene.add_child(ghost)
	else:
		$ChestTop.texture = load("res://Sprites/Chest/ChestTop.png")
		$ChestTop.position.y = -7
		if ghost != null:
			ghost.queue_free()
			ghost = null
			print("Deleting ghost")

func interact() -> void:
	if not is_open:
		is_open = true
