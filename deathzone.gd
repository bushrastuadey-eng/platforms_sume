extends Area2D

func _on_body_entered(body):

	if body.name == "Player":

		body.coins += 1

		print("Coins:", body.coins)

		queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
