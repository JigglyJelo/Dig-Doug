class_name World
extends Node

# Replace with actual values from your TileSet
const DIRT_TILE_SOURCE_ID := 1
const STONE_TILE_SOURCE_ID := 2
const LAPIS_TILE_SOURCE_ID := 3
const CORE_TILE_SOURCE_ID := 4
const ATLAS_COORDS := Vector2i(2, 1)
const ALT_TILE := 0  # usually 0 unless you use alternative tiles
const CHEST        = preload("res://Scenes/chest.tscn")
const FALLING_ROCK = preload("res://Scenes/falling_rock.tscn")

const Y_START := 0
const Y_END := 16 * 4
const COLUMN_X := -10
const X_END = 100
const K_SAMPLES_BEFORE_REJECTION := 30

var tile_map : TileMapDual
var ores     : TileMapLayer
var chest_positions : Array[Vector2i]
var layer_one_chests : Array[Chest]
var layer_two_chests : Array[Chest]
var layer_three_chests : Array[Chest]
var layer_four_chests : Array[Chest]
@export var chest_counter : int = 5
@export var min_chest_distance : int = 50

var gold_positions : Array[Vector2i]
@export var gold_counter : int = 100

@export var falling_rock_counter : int = 20

func _ready() -> void:
	tile_map = get_node("TileMapDual")
	ores     = get_node("Ores")
	for i in range(X_END):
		generate_dirt_column(COLUMN_X + i, Y_START, Y_END)
		generate_stone_column(COLUMN_X + i, Y_START, Y_END)
		generate_lapis_column(COLUMN_X + i, Y_START, Y_END)
		generate_core_column(COLUMN_X + i, Y_START, Y_END)
	generate_chests()
	generate_gold()
	generate_falling_rock()
func generate_dirt_column(x: int, y_start: int, y_end: int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y)
		tile_map.set_cell(coords, DIRT_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

func generate_stone_column(x : int, y_start: int, y_end:int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y + 64)
		tile_map.set_cell(coords, STONE_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

func generate_lapis_column(x: int, y_start: int, y_end: int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y + 128)
		tile_map.set_cell(coords, LAPIS_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)

func generate_core_column(x: int, y_start: int, y_end: int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y + 192)
		tile_map.set_cell(coords, CORE_TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)
func generate_falling_rock() -> void:
	for i in range(falling_rock_counter):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), randi_range(Y_START, Y_END))
		tile_map.erase_cell(coords)
		ores.erase_cell(coords)
		var new_rock = FALLING_ROCK.instantiate()
		new_rock.global_position = tile_map.to_global(tile_map.map_to_local(coords))
		add_child(new_rock)
		
func reset_chests() -> void:
	Global.player.pickaxe_shards = 0
	match Global.player.pickaxe_strength:
		1:
			for chest: Chest in layer_one_chests:
				chest.is_open = false
		2:
			for chest: Chest in layer_two_chests:
				chest.is_open = false
		3:
			for chest: Chest in layer_three_chests:
				chest.is_open = false
		4:
			for chest: Chest in layer_four_chests:
				chest.is_open = false

func generate_chests() -> void:
	layer_one_chests.clear()
	chest_positions.clear()
	if chest_counter == 0:
		return
	
	# --- Step 0: Initialization ---
	# The grid is the key to this algorithm's performance.
	# Its cell size ensures we only have to check immediate neighbors.
	var cell_size := min_chest_distance / sqrt(2.0)
	var grid: Dictionary = {} # Key: grid coord (Vector2i), Value: chest pos (Vector2i)
	var active_list: Array[Vector2i] = []
	
	# Define the bounding box for generation
	var spawn_area := Rect2i(COLUMN_X, Y_START, X_END, Y_END - Y_START)
	var min_dist_sq := min_chest_distance * min_chest_distance

	# --- Step 1: Create the first point ---
	# It must be within the spawn area
	var first_point := Vector2i(
		randi_range(spawn_area.position.x, spawn_area.end.x),
		randi_range(spawn_area.position.y, spawn_area.end.y)
	)
	
	active_list.append(first_point)
	chest_positions.append(first_point)
	grid[_world_to_grid(first_point, cell_size)] = first_point

	# --- Step 2: Main processing loop ---
	# Keep going until we run out of places to spawn from OR we've placed enough chests.
	while not active_list.is_empty() and chest_positions.size() < chest_counter:
		var active_index := randi() % active_list.size()
		var current_point := active_list[active_index]
		var found_valid_sample_in_annulus := false

		# Try 'k' times to find a valid sample in the annulus around the current point
		for i in range(K_SAMPLES_BEFORE_REJECTION):
			# Generate a random candidate point in a ring shape
			var angle := randf() * 2.0 * PI
			var radius := randf_range(min_chest_distance, 2.0 * min_chest_distance)
			var offset := Vector2(cos(angle), sin(angle)) * radius
			var candidate := current_point + Vector2i(round(offset.x), round(offset.y))

			# Validate the candidate
			if spawn_area.has_point(candidate) and _is_valid_candidate(candidate, grid, cell_size, min_dist_sq):
				# Success! Add the point to our lists and grid.
				chest_positions.append(candidate)
				active_list.append(candidate)
				grid[_world_to_grid(candidate, cell_size)] = candidate
				found_valid_sample_in_annulus = true
				break # Exit the 'k' sample loop and process the next active point

		# If we couldn't find a valid point after 'k' tries, this active point is likely saturated.
		# Remove it to prevent checking it again.
		if not found_valid_sample_in_annulus:
			active_list.remove_at(active_index)
			
	# --- Step 3: Instancing ---
	# (Same as before)
	for pos in chest_positions:
		var new_chest = CHEST.instantiate()
		new_chest.global_position = tile_map.to_global(tile_map.map_to_local(pos))
		layer_one_chests.append(new_chest)
		add_child(new_chest)

func generate_gold() -> void:
	for i in range(gold_counter):
		var coords := Vector2i(randi_range(COLUMN_X, X_END), randi_range(Y_START, Y_END))
		#ores.set_cell(coords, 1, Vector2i(0,0), 0)
		var pattern : TileMapPattern = ores.tile_set.get_pattern(randi_range(0,1))
		ores.set_pattern(coords, pattern)

## --- Helper Functions for the Algorithm ---

# Checks for collisions using the fast grid search
func _is_valid_candidate(candidate: Vector2i, grid: Dictionary, cell_size: float, min_dist_sq: float) -> bool:
	var candidate_grid_pos := _world_to_grid(candidate, cell_size)
	
	# Check a 5x5 grid area around the candidate's cell for neighbors
	for y_offset in range(-2, 3):
		for x_offset in range(-2, 3):
			var neighbor_grid_pos := candidate_grid_pos + Vector2i(x_offset, y_offset)
			if grid.has(neighbor_grid_pos):
				var neighbor_point: Vector2i = grid[neighbor_grid_pos]
				if candidate.distance_squared_to(neighbor_point) < min_dist_sq:
					return false # Too close to a neighbor! Invalid.
	
	return true # No close neighbors found. Valid.

# Converts a world/tile coordinate to its corresponding grid cell coordinate
func _world_to_grid(world_pos: Vector2i, cell_size: float) -> Vector2i:
	return Vector2i(floor(world_pos.x / cell_size), floor(world_pos.y / cell_size))
