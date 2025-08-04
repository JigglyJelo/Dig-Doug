extends Interface

func _ready() -> void:
	closeable = false

func _on_resume_button_pressed() -> void:
	get_tree().paused = false
	hide()
	get_parent().end_pause()

func _on_respawn_button_pressed() -> void:
	get_tree().paused = false
	Global.player.player_death()
	hide()
	get_parent().end_pause()

func _on_quit_button_pressed() -> void:
	get_tree().paused = false
	Global.game_scene.get_parent().switch_worlds(Global.game_scene.get_parent().world_id.MAIN_MENU)
