extends Interface

func _ready() -> void:
	super._ready()
	var stamina_missing: int = Global.player.max_stamina - Global.player.stamina

func _on_yes_button_pressed() -> void:
	Global.player.stamina = Global.player.max_stamina
	Global.player.player_controllable = true
	queue_free()
