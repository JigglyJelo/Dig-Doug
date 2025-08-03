extends Interactable
class_name Chest
const CHEST_VALUE: int = 100
const PICKAXE_SHARDS_TO_ADD = 1
var is_open: bool = false: set = set_open
var ghost: Node2D = null
var layer: int = 3
const GHOST_SCENE = preload("res://Scenes/ghost.tscn")

func set_open(new_open: bool):
	is_open = new_open

	if is_open:
		$ChestTop.texture = load("res://Sprites/Chest/ChestTopOpen.png")
		$ChestTop.position.y = -16
		if Global.player.pickaxe_strength == layer:
			Global.player.pickaxe_shards += PICKAXE_SHARDS_TO_ADD
			# Only create ghost if not already present
			if ghost == null:
				Global.music.play_song(Music.MusicEnum.Chase)
				ghost = GHOST_SCENE.instantiate()
				ghost.global_position = Vector2(global_position.x, global_position.y - 32)
				if layer >= 1:
					ghost.tile_breaker = true
				Global.game_scene.add_child(ghost)
		else:
			match layer:
				0:
					Global.player.gold += 200
				1:
					Global.player.gold += 500
				2:
					Global.player.gold += 1000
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
