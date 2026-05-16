extends Interactable
var is_open: bool = false: set = set_open

func set_open(new_open: bool):
	is_open = new_open

	if is_open:
		Global.player.hat.scale += Vector2.ONE
		$ChestTop.texture = load("res://Assets/Sprites/Chest/ChestTopOpen.png")
		$ChestTop.position.y = -16
	else:
		$ChestTop.texture = load("res://Assets/Sprites/Chest/ChestTop.png")
		$ChestTop.position.y = -7

func interact() -> void:
	if not is_open:
		is_open = true
