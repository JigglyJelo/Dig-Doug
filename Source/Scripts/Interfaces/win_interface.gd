extends Interface

func _ready() -> void:
	super._ready()
	World.beat_game = true

func close_screen() -> void:
	Global.player.player_controllable = true
	Global.player.gold += 100000000
	queue_free()
