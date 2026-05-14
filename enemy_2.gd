extends Area2D

@export var move_distance = 100 # المسافة التي سيتحركها
@export var speed = 50          # سرعة الوحش

var start_pos : Vector2
var target_pos : Vector2
var moving_to_target = true

func _ready():
	start_pos = global_position
	target_pos = start_pos + Vector2(move_distance, 0) 
	
	# تأكد برمجياً من ربط الإشارة إذا نسيت ربطها من الواجهة
	body_entered.connect(_on_body_entered)

func _process(delta):
	# منطق الحركة
	if moving_to_target:
		global_position = global_position.move_toward(target_pos, speed * delta)
		if global_position.distance_to(target_pos) < 1:
			moving_to_target = false
			$AnimatedSprite2D.flip_h = true 
	else:
		global_position = global_position.move_toward(start_pos, speed * delta)
		if global_position.distance_to(start_pos) < 1:
			moving_to_target = true
			$AnimatedSprite2D.flip_h = false

# الدالة المسؤولة عن ضرب اللاعب
func _on_body_entered(body):
	# طباعة للتأكد في نافذة الـ Output أن التصادم حدث
	print("الوحش لمس: ", body.name)
	
	# الطريقة الأضمن: إذا كان الجسم لديه دالة take_damage نفذها فوراً
	if body.has_method("take_damage"):
		body.take_damage()
	elif body.name == "player2": 
		# كخيار احتياطي إذا كان الاسم هو Player
		body.take_damage()
