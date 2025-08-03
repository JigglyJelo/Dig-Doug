extends Sprite2D
class_name Ghost
var player: Player
var tile_layer: TileMapLayer

var start_delay: float = 1.0
var step_delay: float = 0.1
var step_timer: float = 0.0
var start_delay_timer: float = 0.0
var damage: int = 34*(Global.player.pickaxe_strength+1)

var tile_breaker : bool = false
func _ready() -> void:
	modulate = Color(randf_range(0,1), randf_range(0,1), randf_range(0,1), 1)

func _physics_process(delta: float) -> void:
	
	if start_delay_timer < start_delay:
		start_delay_timer += delta
		return
	var distance: float = global_position.distance_to(Global.player.global_position)
	var bonus_speed: float
	if distance >= 500:
		bonus_speed = 600
	if distance >= 400:
		bonus_speed = 300
	elif distance >= 200:
		bonus_speed = 100
	elif distance >= 100:
		bonus_speed = 50
	
	var movement_vector
	if Global.player.global_position.y <= -128 and Global.player.pickaxe_shards >= Global.player.pickaxe_shards_needed_to_upgrade:
		queue_free()
		Global.music.play_song(Music.MusicEnum.Spawn)
		return
	else:
		movement_vector = (Global.player.global_position - global_position).normalized()
		global_position += movement_vector * (50.0+bonus_speed) * delta

	if tile_breaker:
		#print(Global.world.tile_map.get_cell_tile_data())
		var cell = Global.world.tile_map.local_to_map(Global.world.tile_map.to_local(global_position))
		Global.world.tile_map.erase_cell(cell)

	if global_position.y <= 0:
		call_deferred("queue_free")

	flip_h = true if movement_vector.x < 0 else false
			

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and start_delay_timer >= start_delay:
		Global.player.stamina -= damage
		start_delay_timer = randf()
		


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.get_parent() is Ghost:
		start_delay_timer = randf()
		pass
