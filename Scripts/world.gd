class_name World
extends Node

# Tile source IDs from your TileSet for dirt, stone, and core only
const DIRT_TILE_SOURCE_ID := 0
const STONE_TILE_SOURCE_ID := 1
const CORE_TILE_SOURCE_ID := 2  # assuming IDs are 0,1,2 for 3 layers
const ATLAS_COORDS := Vector2i(0, 0)
const ALT_TILE := 0  # usually 0 unless you use alternative tiles

const CHEST        = preload("res://Scenes/chest.tscn")
const FALLING_ROCK = preload("res://Scenes/falling_rock.tscn")

const Y_START := 0
const Y_END := 16 * 4
const COLUMN_X := 0
const X_END := 82

var tile_map : TileMapLayer
var ores     : TileMapLayer
var chest_positions : Array[Vector2i] = []
var spawned_chests : Array[Chest] = []

@export var chest_counter : int = 5
@export var min_chest_distance : float = 50

@export var gold_counter : int = 100
@export var falling_rock_counter : int = 20
@export var layer_one_patterns : int = 10
@export var layer_two_patterns : int = 10
@export var layer_three_patterns : int = 10
@export var soft_rock_patterns   : int = 10
@export var hard_rock_patterns   : int = 10
@export var molten_rock_patterns : int = 10
func _ready() -> void:
	tile_map = get_node("TileMapLayer")
	ores     = get_node("Ores")

	#for i in range(X_END):
		#generate_dirt_column(COLUMN_X + i, Y_START, Y_END)
		#generate_stone_column(COLUMN_X + i, Y_START, Y_END)
		#generate_core_column(COLUMN_X + i, Y_START, Y_END)

	generate_falling_rock()
	generate_layer_one_patterns()
	generate_layer_two_patterns()
	generate_layer_three_patterns()
	generate_soft_rock()
	generate_hard_rock()
	generate_molten_rock()
	generate_chests()
	generate_gold()

func generate_dirt_column(x: int, y_start: int, y_end: int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y)
		tile_map.set_cell(coords, DIRT_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

func generate_stone_column(x : int, y_start: int, y_end:int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y + 64) # offset stone layer down
		tile_map.set_cell(coords, STONE_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

func generate_core_column(x: int, y_start: int, y_end: int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y + 128) # offset core layer down further
		tile_map.set_cell(coords, CORE_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

func generate_chests() -> void:
	spawned_chests.clear()
	chest_positions.clear()

	if chest_counter <= 0:
		return

	var base_y_offsets := [0, 64, 128] # only 3 layers now
	var total_layers := 3

	for i in range(total_layers):
		var y_offset = base_y_offsets[i]
		var count := chest_counter + i

		var local_positions: Array[Vector2i] = []
		var relaxed_min_dist: float = max(min_chest_distance / 2.0, 8.0)
		var relaxed_min_dist_sq: float = relaxed_min_dist * relaxed_min_dist
		var spawn_area := Rect2i(COLUMN_X + 1, Y_START, X_END - 1, Y_END - Y_START)
		var max_attempts := count * 50
		var attempts := 0

		# 🧠 Layer-specific Y limit
		var y_max := Y_END * 0.75
		if i == 0:
			y_max= Y_END * 0.75
		if i == 1:
			y_max = Y_END * 0.85
		elif i == 2:
			y_max = Y_END

		while local_positions.size() < count and attempts < max_attempts:
			var x := randi_range(spawn_area.position.x, spawn_area.end.x - 1)
			var y := randi_range(spawn_area.position.y, y_max - 1)
			var candidate := Vector2i(x, y + y_offset)

			# Safety check: skip if spawning on stronger tile
			if tile_map.get_cell_source_id(Vector2i(candidate.x, candidate.y + 32)) > i and tile_map.get_cell_tile_data(Vector2i(candidate.x, candidate.y + 32)) != null:
				continue
			
			if ores.get_cell_source_id(Vector2i(candidate.x, candidate.y + 32)) > 0 and ores.get_cell_tile_data(Vector2i(candidate.x, candidate.y + 32)) != null:
				continue

			var too_close := false
			for existing in local_positions:
				if candidate.distance_squared_to(existing) < relaxed_min_dist_sq:
					too_close = true
					break

			if not too_close:
				local_positions.append(candidate)

			attempts += 1

		# fallback positions (with same y_max limit)
		while local_positions.size() < count:
			var x := randi_range(spawn_area.position.x, spawn_area.end.x - 1)
			var y := randi_range(spawn_area.position.y, y_max - 1)
			local_positions.append(Vector2i(x, y + y_offset))

		for pos in local_positions:
			var new_chest := CHEST.instantiate()
			new_chest.global_position = tile_map.to_global(tile_map.map_to_local(pos))
			new_chest.layer = i
			match i:
				1:
					new_chest.modulate = Color(0,1,1)
				2:
					new_chest.modulate = Color(1,0,0)
			spawned_chests.append(new_chest)
			chest_positions.append(pos)
			add_child(new_chest)
	var layer_ones = 0
	var layer_twos = 0
	var layer_threes = 0
	for chest: Chest in spawned_chests:
		match chest.layer:
			0:
				layer_ones += 1
			1:
				layer_twos += 1
			2:
				layer_threes += 1
	if layer_ones < 3 or layer_twos < 4 or layer_threes < 5:
		print("NOT ENOUGH CHESTS")
		Global.game_scene.get_parent().switch_worlds(Global.game_scene.get_parent().world_id.MAIN_MENU)
		return
	var super_chest: Chest = load("res://Scenes/final_chest.tscn").instantiate()
	super_chest.layer = 3
	super_chest.global_position = Vector2(1760,8800)
	spawned_chests.append(super_chest)
	add_child(super_chest)

func generate_soft_rock() -> void:
	for i in range(soft_rock_patterns):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), randi_range(Y_START, Y_END))
		var pattern : TileMapPattern = ores.tile_set.get_pattern(randi_range(4,9))
		for cell in pattern.get_used_cells():
			cell += coords
			if tile_map.get_cell_tile_data(cell) != null:
				tile_map.erase_cell(cell)
				ores.erase_cell(cell)
		ores.set_pattern(coords, pattern)

func generate_hard_rock() -> void:
	for i in range(hard_rock_patterns):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), 64 + randi_range(Y_START, Y_END))
		var pattern : TileMapPattern = ores.tile_set.get_pattern(randi_range(10,15))
		for cell in pattern.get_used_cells():
			cell += coords
			if tile_map.get_cell_tile_data(cell) != null:
				tile_map.erase_cell(cell)
				ores.erase_cell(cell)
		ores.set_pattern(coords, pattern)

func generate_molten_rock() -> void:
	for i in range(molten_rock_patterns):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), 129 + randi_range(Y_START, Y_END))
		var pattern : TileMapPattern = ores.tile_set.get_pattern(randi_range(16,24))
		for cell in pattern.get_used_cells():
			cell += coords
			if tile_map.get_cell_tile_data(cell) != null:
				tile_map.erase_cell(cell)
				ores.erase_cell(cell)
		ores.set_pattern(coords, pattern)


func generate_gold() -> void:
	for i in range(gold_counter):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), randi_range(Y_START, Y_END))
		var pattern: TileMapPattern = ores.tile_set.get_pattern(randi_range(0, 3))
		var adjusted_cells: Array[Vector2i] = []

		# Ensure all cells beneath gold are solid
		for cell in pattern.get_used_cells():
			var target := coords + cell
			adjusted_cells.append(target)
			if tile_map.get_cell_tile_data(target) == null:
				tile_map.set_cell(target, DIRT_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

		ores.set_pattern(coords, pattern)

func generate_layer_one_patterns() -> void:
	for i in range(layer_one_patterns):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), randi_range(Y_START, Y_END))
		var pattern : TileMapPattern = tile_map.tile_set.get_pattern(randi_range(0,9))
		tile_map.set_pattern(coords, pattern)
		for cell in pattern.get_used_cells():
			cell += coords
			tile_map.erase_cell(cell)
			ores.erase_cell(cell)

func generate_layer_two_patterns() -> void:
	for i in range(layer_two_patterns):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), 64 + randi_range(Y_START, Y_END))
		var pattern : TileMapPattern = tile_map.tile_set.get_pattern(randi_range(10,19))
		tile_map.set_pattern(coords, pattern)
		for cell in pattern.get_used_cells():
			cell += coords
			tile_map.erase_cell(cell)
			ores.erase_cell(cell)

func generate_layer_three_patterns() -> void:
	for i in range(layer_three_patterns):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), 128 + randi_range(Y_START, Y_END))
		var pattern : TileMapPattern = tile_map.tile_set.get_pattern(randi_range(20,29))
		tile_map.set_pattern(coords, pattern)
		for cell in pattern.get_used_cells():
			cell += coords
			tile_map.erase_cell(cell)
			ores.erase_cell(cell)


func generate_falling_rock() -> void:
	for i in range(falling_rock_counter):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), randi_range(Y_START, Y_END))
		if tile_map.get_cell_tile_data(coords) == null:
			continue
		tile_map.erase_cell(coords)
		ores.erase_cell(coords)
		var new_rock = FALLING_ROCK.instantiate()
		new_rock.global_position = tile_map.to_global(tile_map.map_to_local(coords))
		add_child(new_rock)

func reset_chests() -> void:
	Global.player.pickaxe_shards = 0
	for chest: Chest in spawned_chests:
		if chest.layer == Global.player.pickaxe_strength:
			chest.is_open = false

# Helper functions from original (optional)
func _is_valid_candidate(candidate: Vector2i, grid: Dictionary, cell_size: float, min_dist_sq: float) -> bool:
	var candidate_grid_pos := _world_to_grid(candidate, cell_size)
	for y_offset in range(-2, 3):
		for x_offset in range(-2, 3):
			var neighbor_grid_pos := candidate_grid_pos + Vector2i(x_offset, y_offset)
			if grid.has(neighbor_grid_pos):
				var neighbor_point: Vector2i = grid[neighbor_grid_pos]
				if candidate.distance_squared_to(neighbor_point) < min_dist_sq:
					return false
	return true

func _world_to_grid(world_pos: Vector2i, cell_size: float) -> Vector2i:
	return Vector2i(floor(world_pos.x / cell_size), floor(world_pos.y / cell_size))
