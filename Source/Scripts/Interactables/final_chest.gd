extends Chest

func set_open(new_open: bool):
	is_open = new_open

	if is_open:
		$ChestTop.texture = load("res://Assets/Sprites/Chest/ChestTopOpen.png")
		$ChestTop.position.y = -16
		if Global.player.pickaxe_strength == layer:
			Global.player.pickaxe_shards += PICKAXE_SHARDS_TO_ADD
			# Only create ghost if not already present
			if ghost == null:
				Global.music.play_song(Music.MusicEnum.Chase)
				ghost = load("res://Source/Scenes/super_ghost.tscn").instantiate()
				ghost.global_position = Vector2(global_position.x, global_position.y - 32)
				ghost.tile_breaker = true
				Global.game_scene.add_child(ghost)
	else:
		$ChestTop.texture = load("res://Assets/Sprites/Chest/ChestTop.png")
		$ChestTop.position.y = -7
		if ghost != null:
			ghost.queue_free()
			ghost = null
			print("Deleting ghost")
