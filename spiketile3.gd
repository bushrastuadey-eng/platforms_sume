extends Area2D

# الدالة التي تعمل عند دخول أي جسم (body) في منطقة المكعب
func _on_body_entered(body: Node2D) -> void:
	# التأكد من أن الجسم الذي لمس المكعب هو "player3"
	# أو التأكد أن الجسم لديه دالة "take_damage"
	if body.name == "player3" or body.has_method("take_damage"):
		print("🚨 اللاعب player3 لمس مكعب الخطر!")
		
		# استدعاء دالة الضرر الموجودة في سكريبت اللاعب
		body.take_damage()
