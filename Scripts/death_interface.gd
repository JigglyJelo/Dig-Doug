extends CanvasLayer

func _ready() -> void:
	Global.player.player_controllable = false
	var pos: Vector2 = Global.player.global_position
	Global.player.global_position = Vector2(99999999,999999999)
	Global.player.get_node("Camera2D").global_position = pos

func _on_respawn_button_pressed() -> void:
	Global.player.player_controllable = true
	Global.player.player_respawn()
	queue_free()
