extends Sprite2D

var player: Player
var tile_layer: TileMapLayer

var start_delay: float = 1.0
var step_delay: float = 0.1
var step_timer: float = 0.0
var start_delay_timer: float = 0.0

func _ready() -> void:
	player = get_parent().get_node("Player")
	tile_layer = get_parent().get_node("TileMapDual")

func _physics_process(delta: float) -> void:
	if start_delay_timer < start_delay:
		start_delay_timer += delta
		return

	step_timer += delta
	if step_timer >= step_delay and player.positions.size() > 0:
		step_timer = 0.0
		var tile_pos: Vector2i = player.positions.pop_front()
		global_position = tile_layer.to_global(tile_layer.map_to_local(tile_pos))
		# Aligned Values so ghost will not be on corner of the dual tile system
		global_position.x += 4 
		global_position.y += 8
