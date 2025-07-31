class_name World
extends Node

# Replace with actual values from your TileSet
const TILE_SOURCE_ID := 1
const ATLAS_COORDS := Vector2i(2, 1)
const ALT_TILE := 0  # usually 0 unless you use alternative tiles

const Y_START := 0
const Y_END := 16 * 4
const COLUMN_X := -10

var tile_map : TileMapDual

func _ready() -> void:
	tile_map = get_node("TileMapDual")
	for i in range(100):
		generate_column(COLUMN_X + i, Y_START, Y_END)

func generate_column(x: int, y_start: int, y_end: int) -> void:
	for y in range(y_start, y_end + 1):
		var coords := Vector2i(x, y)
		tile_map.set_cell(coords, TILE_SOURCE_ID, ATLAS_COORDS, ALT_TILE)
