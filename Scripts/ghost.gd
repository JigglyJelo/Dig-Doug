extends Sprite2D
class_name Ghost

const START_DELAY: float = 1.0
const BASE_SPEED: float = 50.0
const BONUS_SPEED_50: float = 50.0
const BONUS_SPEED_100: float = 100.0
const BONUS_SPEED_300: float = 300.0
const BONUS_SPEED_600: float = 600.0

const DIST_100_SQ: float = 100 * 100
const DIST_200_SQ: float = 200 * 200
const DIST_400_SQ: float = 400 * 400
const DIST_500_SQ: float = 500 * 500

var start_delay_timer: float = 0.0
var damage: int
var spawned: bool = false
var tile_breaker: bool = false

@onready var collsion_shape = $Area2D/CollisionShape2D


func reset() -> void:
	set_physics_process(false)
	spawned = false
	start_delay_timer = 0.0
	collsion_shape.set_deferred("disabled", true)
	global_position = Vector2(randf_range(1000000,100000000),randf_range(1000000,100000000))

func _physics_process(delta: float) -> void:
	if not spawned:
		return
	
	if start_delay_timer < START_DELAY:
		start_delay_timer += delta
		return
	
	var player_pos: Vector2 = Global.player.global_position
	var diff: Vector2 = player_pos - global_position
	var distance_sq: float = diff.length_squared()
	
	var bonus_speed: float = 0.0
	if distance_sq >= DIST_500_SQ:
		bonus_speed = BONUS_SPEED_600
	elif distance_sq >= DIST_400_SQ:
		bonus_speed = BONUS_SPEED_300
	elif distance_sq >= DIST_200_SQ:
		bonus_speed = BONUS_SPEED_100
	elif distance_sq >= DIST_100_SQ:
		bonus_speed = BONUS_SPEED_50
	
	if distance_sq > 0.0:
		var movement_vector: Vector2 = diff.normalized()
		global_position += movement_vector * (BASE_SPEED + bonus_speed) * delta
		
		flip_h = movement_vector.x < 0
		
		if tile_breaker:
			var tile_map = Global.world.tile_map
			var cell: Vector2i = tile_map.local_to_map(tile_map.to_local(global_position))
			tile_map.erase_cell(cell)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and start_delay_timer >= START_DELAY:
		Global.player.stamina -= damage
		start_delay_timer = randf()
