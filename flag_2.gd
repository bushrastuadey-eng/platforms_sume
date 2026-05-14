extends Area2D

# تحديد مسار المشهد الثاني بدقة
var next_level = "res://platform_3.tscn" 

func _on_body_entered(body):
	# التأكد أن العلم "ظاهر" وأن الذي لمسه هو "اللاعب"
	if self.visible and body.name == "player2":
		print("تم الانتقال للمرحلة الثانية!")
		get_tree().change_scene_to_file(next_level)
