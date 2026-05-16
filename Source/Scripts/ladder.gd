extends Area2D

func _on_body_entered(body):
	if body is Player:
		body.enter_ladder()

func _on_body_exited(body):
	if body is Player:
		body.exit_ladder()
