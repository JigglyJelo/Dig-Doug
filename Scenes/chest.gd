extends Sprite2D


func attacked():
    print("Chest has been attacked!")



func _on_area_2d_body_entered(body:Node2D) -> void:
    if body.is_in_group("player"):
        attacked()
