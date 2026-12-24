extends Node
class_name GhostManager

var ghost_nodes: Array[Ghost]
var ghost_index: int = 0

func _ready() -> void:
	Global.ghost_manager = self
	for ghost: Ghost in get_children():
		ghost_nodes.append(ghost)
		
func _physics_process(_delta: float) -> void:
	if Global.player.global_position.y <= -64 and Global.music.current_song == Music.MusicEnum.Chase:
		Global.music.play_song(Music.MusicEnum.Spawn)
		reset_ghosts()

func spawn_ghost() -> Ghost:
	var ghost: Ghost = ghost_nodes[ghost_index]
	ghost.spawned = true
	ghost.set_physics_process(true)
	ghost.damage = 34*(Global.player.pickaxe_strength+1)
	ghost.collsion_shape.set_deferred("disabled", false)
	ghost_index += 1
	if ghost_index >= ghost_nodes.size():
		ghost_index = 0
	return ghost
	
func reset_ghosts() -> void:
	ghost_index = 0
	for ghost: Ghost in ghost_nodes:
		ghost.reset()
