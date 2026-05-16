extends CanvasLayer
class_name Interface
var closeable: bool = true

func _ready() -> void:
	Global.player.player_controllable = false

func _input(event: InputEvent) -> void:
	if event.is_action_released("Escape"):
		close_screen()

func close_screen() -> void:
	if closeable:
		Global.player.player_controllable = true
		queue_free()
