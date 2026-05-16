extends Node2D
class_name InventorySlot

var selected: bool = false: set = set_selection
@onready
var background: Polygon2D = $Background
@onready
var counter: Label = $Background/Count

func set_selection(is_selected_now) -> void:
	selected = is_selected_now
	if selected:
		background.color = Color(1,1,1,0.5)
	else:
		background.color = Color(0,0,0,0.5)
