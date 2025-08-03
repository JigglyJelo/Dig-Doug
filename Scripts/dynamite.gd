extends CharacterBody2D

const EXPLOSION_RADIUS = 156

func _ready() -> void:
	$AnimationPlayer.play("exploding")


func explode() -> void:
	# Access the TileMap and Ores directly through the Global singleton
	# Note: If your 'tile_map' and 'ores' in Global are actually TileMapLayer,
	# then the type hint 'TileMapLayer' is correct. Otherwise, it should be 'TileMap'.
	# For common Godot TileMaps, the class is usually 'TileMap'.
	var world_tile_map: TileMapLayer = Global.world.tile_map 
	var world_ores: TileMapLayer = Global.world.ores # Assuming 'ores' is also a TileMap

	if not is_instance_valid(world_tile_map):
		push_error("Global.world.tile_map not found or not valid! Check your Global script and scene setup.")
		return
	if not is_instance_valid(world_ores):
		push_error("Global.world.ores not found or not valid! Check your Global script and scene setup.")
		return



	# Get the global position of the explosion
	var explosion_center_global = global_position

	# --- Erasing from TileMap (e.g., ground tiles) ---
	var explosion_center_map_coords = world_tile_map.local_to_map(world_tile_map.to_local(explosion_center_global))
	
	# Use the actual tile_size for radius calculation for accuracy
	# You had `ceil(EXPLOSION_RADIUS / 32.0)` but it's better to use the TileMap's actual tile_size
	var tile_map_tile_size_vec2 = Vector2(world_tile_map.tile_set.tile_size)
	var tile_radius_calc_for_loop = ceil(EXPLOSION_RADIUS / tile_map_tile_size_vec2.x) 


	for y in range(-tile_radius_calc_for_loop, tile_radius_calc_for_loop + 1):
		for x in range(-tile_radius_calc_for_loop, tile_radius_calc_for_loop + 1):
			var current_tile_coords = explosion_center_map_coords + Vector2i(x, y)
			
			# FIX: Convert tile_set.tile_size to Vector2 for addition
			var tile_local_pos_top_left = world_tile_map.map_to_local(current_tile_coords)
			var tile_center_offset = tile_map_tile_size_vec2 / 2.0 # Use the converted Vector2 and float division
			
			var tile_center_local = tile_local_pos_top_left + tile_center_offset
			var tile_center_global = world_tile_map.to_global(tile_center_local)

			if explosion_center_global.distance_to(tile_center_global) <= EXPLOSION_RADIUS:
				if world_tile_map.get_cell_source_id(current_tile_coords) != -1 and Global.player.pickaxe_strength >= world_tile_map.get_cell_source_id(current_tile_coords):
					world_tile_map.erase_cell(current_tile_coords)
				if world_ores.get_cell_source_id(current_tile_coords) != -1 and Global.player.pickaxe_strength >= world_ores.get_cell_source_id(current_tile_coords):
					world_ores.erase_cell(current_tile_coords)

	var player_global_position = Global.player.global_position
	if explosion_center_global.distance_to(player_global_position) <= EXPLOSION_RADIUS:
		print("Player just ate a dynamite!")
		Global.player.stamina -= 100 # 100 damage
	
	var ladders_to_remove = []
	# Iterate over a copy of the array or collect items to remove first for safe deletion
	for ladder in Global.player.ladders_array:
		if is_instance_valid(ladder): # Ensure the node is still valid
			if explosion_center_global.distance_to(ladder.global_position) <= EXPLOSION_RADIUS:
				ladders_to_remove.append(ladder)
	
	# Now remove the collected ladders
	for ladder in ladders_to_remove:
		var index = Global.player.ladders_array.find(ladder)
		if index != -1: # Ensure it's still in the array before attempting to remove
			Global.player.ladders_array.remove_at(index)
		ladder.queue_free() # Mark the ladder node for deletion
		print("Exploded a ladder at: ", ladder.global_position)


	var platforms_to_remove = []
	# Iterate over a copy of the array or collect items to remove first for safe deletion
	for platform in Global.player.platforms_array: # Assuming platforms_array is also on Global.player
		if is_instance_valid(platform): # Ensure the node is still valid
			if explosion_center_global.distance_to(platform.global_position) <= EXPLOSION_RADIUS:
				platforms_to_remove.append(platform)
	
	# Now remove the collected platforms
	for platform in platforms_to_remove:
		var index = Global.player.platforms_array.find(platform)
		if index != -1: # Ensure it's still in the array before attempting to remove
			Global.player.platforms_array.remove_at(index)
		platform.queue_free() # Mark the platform node for deletion
		print("Exploded a platform at: ", platform.global_position)


	print("Explosion occurred! Tiles erased from world_tile_map and world_ores within radius: ", EXPLOSION_RADIUS)
	call_deferred("queue_free")
	# Add visual/audio effects for the explosion here
