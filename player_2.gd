extends CharacterBody2D

# ربط الواجهة (UI)
@onready var coins_label = $"../CanvasLayer2/CoinsLabel2"
@onready var lives_label = $"../CanvasLayer2/LivesLabel2"

# --- ربط عقد الأصوات ---
@onready var jump_sound = $Jump
@onready var lose_sound = $Lose

var start_position : Vector2
var is_invincible = false # متغير لفترة الحماية بعد الإصابة

# متغيرات الحركة
const speed = 138
const acc = 50
const friction = 70
const jump_force = -1400
const gravity = 100
const max_jumps = 2
const death_y_level = 1200 # حد السقوط للموت

var current_jumps = 1
var coins = 0
var lives = 3

func _ready():
	start_position = global_position
	update_lives_ui()
	update_coins_ui()
	
	var flag = get_tree().current_scene.find_child("Flag2", true, false)
	if flag:
		flag.visible = false

func _physics_process(_delta):
	var input_dire : Vector2 = input()

	if input_dire != Vector2.ZERO:
		velocity = velocity.move_toward(speed * input_dire, acc)
		$AnimatedSprite2D.play("run")
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction)
		$AnimatedSprite2D.play("idle")

	Jump()
	move_and_slide()
	
	# فحص إذا سقط اللاعب في الهاوية
	if global_position.y > death_y_level:
		take_damage()
	
	check_flag_proximity()
	flip_sprite(input_dire)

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
	if coins >= 14:
		if coins_label:
			coins_label.text = "انتهت المرحلة! اذهب إلى العلم"
			coins_label.modulate = Color.GREEN
		var flag = get_tree().current_scene.find_child("Flag2", true, false)
		if flag:
			flag.visible = true

func update_coins_ui():
	if coins_label:
		if coins < 14:
			coins_label.text = "Coins: " + str(coins) + "/14"

func check_flag_proximity():
	var flag = get_tree().current_scene.find_child("Flag2", true, false)
	if flag and flag.visible:
		var distance = global_position.distance_to(flag.global_position)
		if distance < 60:
			get_tree().change_scene_to_file("res://platform_3.tscn")

func update_lives_ui():
	var hearts = ""
	for i in range(lives): hearts += "❤️"
	if lives_label: lives_label.text = hearts

# دالة تلقي الضرر المعدلة
func take_damage():
	if is_invincible: return # إذا كان في فترة حماية لا ينقص دمه
	
	lives -= 1
	update_lives_ui()
	
	# تشغيل صوت الخسارة
	if lose_sound:
		lose_sound.play()
	
	if lives <= 0: 
		get_tree().reload_current_scene()
	else: 
		start_invincibility()
		call_deferred("respawn")

# نظام الحماية المؤقتة لتجنب الموت المتكرر
func start_invincibility():
	is_invincible = true
	# جعل اللاعب يومض (شفافية بسيطة)
	modulate.a = 0.5 
	await get_tree().create_timer(1.0).timeout
	is_invincible = false
	modulate.a = 1.0

func respawn():
	global_position = start_position
	velocity = Vector2.ZERO
