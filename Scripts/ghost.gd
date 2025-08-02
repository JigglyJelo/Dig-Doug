extends Sprite2D

var player: Player
var tile_layer: TileMapLayer

var start_delay: float = 1.0
var step_delay: float = 0.1
var step_timer: float = 0.0
var start_delay_timer: float = 0.0
const DAMAGE: int = 10

func _physics_process(delta: float) -> void:
	if start_delay_timer < start_delay:
		start_delay_timer += delta
		return
	if(Global.player.global_position.y <= 0 and Global.player.pickaxe_shards == Global.player.pickaxe_shards_needed_to_upgrade):
		queue_free()
	else:
		global_position += (Global.player.global_position - global_position).normalized() * 50.0 * delta

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		Global.player.stamina -= DAMAGE
