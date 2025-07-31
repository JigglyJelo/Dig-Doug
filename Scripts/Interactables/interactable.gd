extends Node2D
class_name Interactable

var interaction_icon: Node2D

func _ready() -> void:
	interaction_icon = $InteractableIcon
	interaction_icon.self_modulate = Color(1,1,1,0)
	set_physics_process(false)

func _physics_process(delta: float) -> void:
	if(Input.is_action_just_pressed("Up")):
		interact()

func interact() -> void:
	push_error("interact() must be implemented in a subclass of interactable!")

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		get_tree().create_tween().tween_property(interaction_icon, "self_modulate:a", 1.0, 0.2)
		set_physics_process(true)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		get_tree().create_tween().tween_property(interaction_icon, "self_modulate:a", 0.0, 0.2)
		set_physics_process(false)
