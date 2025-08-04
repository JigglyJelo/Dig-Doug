extends Interface

func close_screen() -> void:
	Global.player.player_controllable = true
	Global.player.gold += 100000000
	queue_free()
