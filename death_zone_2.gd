extends Node2D

func _on_body_entered(body: Node2D) -> void:

	if body.name == "player2":

		body.take_damage()
