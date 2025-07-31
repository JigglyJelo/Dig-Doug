extends Node2D

func attacked():
	$ChestTop.texture = load("res://Sprites/Chest/ChestTopOpen.png")
	$ChestTop.position.y = -16.0
	$Area2D.queue_free()

func _on_area_2d_body_entered(body:Node2D) -> void:
	if body.is_in_group("player"):
		attacked()
