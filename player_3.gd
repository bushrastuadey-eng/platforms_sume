extends CharacterBody2D

# متغيرات الواجهة
var coins_label: Label
var lives_label: Label

# --- ربط عُقد الأصوات ---
@onready var jump_sound = $Jump
@onready var lose_sound = $Lose

var start_position : Vector2
const speed = 138
const acc = 50
const friction = 70
const jump_force = -1400
const gravity = 100
const max_jumps = 2

var current_jumps = 1
var coins = 0

# الـ static يحفظ عدد القلوب حتى بعد الـ reload
static var lives = 3 

func _ready():
	start_position = global_position
	
	# تحديث الربط مع العناصر (العملات والقلوب)
	_refresh_ui_references()
	
	# إخفاء العلم في بداية المرحلة
	var flag = get_tree().current_scene.find_child("flag3", true, false)
	if flag:
		flag.visible = false

func _refresh_ui_references():
	# البحث عن النصوص في واجهة المستخدم
	coins_label = get_tree().current_scene.find_child("CoinsLabel3", true, false) as Label
	lives_label = get_tree().current_scene.find_child("LivesLabel3", true, false) as Label
	
	# ضبط موقع العناصر برمجياً لضمان ظهورها في الزاوية
	if lives_label:
		lives_label.position = Vector2(20, 20)
	if coins_label:
		coins_label.position = Vector2(150, 20)
		
	update_lives_ui()
	update_coins_ui()

func _physics_process(_delta):
	var input_dire : Vector2 = input()
	if input_dire != Vector2.ZERO:
		velocity = velocity.move_toward(speed * input_dire, acc)
		if $AnimatedSprite2D.animation != "run":
			$AnimatedSprite2D.play("run")
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction)
		if $AnimatedSprite2D.animation != "idle":
			$AnimatedSprite2D.play("idle")

	Jump()
	move_and_slide()
	check_flag_proximity()
	flip_sprite(input_dire)

# --- الدالة المسؤولة عن إيقاف الوقت والانتقال ---
func check_flag_proximity():
	var flag = get_tree().current_scene.find_child("flag3", true, false)
	
	if flag and flag.visible:
		var distance = global_position.distance_to(flag.global_position)
		
		if distance < 60:
			# 1. إيقاف العداد العالمي فوراً
			if get_tree().root.has_node("GlobalTime"):
				GlobalTime.is_running = false
				print("تم إيقاف الوقت بنجاح!")

			# 2. تصفير القلوب للمرحلة القادمة
			lives = 3 
			
			# 3. الانتقال للمشهد الرابع (عرض النتيجة)
			get_tree().change_scene_to_file("res://platform_4.tscn")

func flip_sprite(frame):
	if frame.x > 0: $AnimatedSprite2D.flip_h = true
	elif frame.x < 0: $AnimatedSprite2D.flip_h = false

func input() -> Vector2:
	var input_dir = Vector2.ZERO
	input_dir.x = Input.get_axis("ui_left","ui_right")
	return input_dir.normalized()

func Jump():
	if Input.is_action_just_pressed("ui_up"):
		if current_jumps < max_jumps:
			velocity.y = jump_force
			current_jumps += 1
			# تشغيل صوت القفز
			if jump_sound:
				jump_sound.play()
	else:
		velocity.y += gravity
	if is_on_floor():
		current_jumps = 1

func add_coin():
	coins += 1
	update_coins_ui()
	if coins >= 6:
		if coins_label:
			coins_label.text = "اذهب للعلم!"
			coins_label.modulate = Color.GREEN
		var flag = get_tree().current_scene.find_child("flag3", true, false)
		if flag: flag.visible = true

func update_coins_ui():
	if not coins_label:
		coins_label = get_tree().current_scene.find_child("CoinsLabel3", true, false) as Label
	if coins_label:
		coins_label.text = "Coins: " + str(coins) + "/6"

func update_lives_ui():
	if not lives_label:
		lives_label = get_tree().current_scene.find_child("LivesLabel3", true, false) as Label
	if lives_label:
		var hearts_text = ""
		for i in range(lives):
			hearts_text += "❤️"
		lives_label.text = hearts_text

func take_damage():
	lives -= 1
	update_lives_ui()
	
	# تشغيل صوت الخسارة
	if lose_sound:
		lose_sound.play()
		
	if lives <= 0:
		lives = 3 
		call_deferred("game_over")
	else:
		call_deferred("restart_current_stage")

func restart_current_stage():
	get_tree().reload_current_scene()

func game_over():
	# عند الخسارة تماماً، نوقف الوقت ونصفره
	if get_tree().root.has_node("GlobalTime"):
		GlobalTime.is_running = false
		GlobalTime.time_elapsed = 0.0
		
	get_tree().change_scene_to_file("res://platform.tscn")
