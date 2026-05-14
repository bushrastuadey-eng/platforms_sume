extends Node2D

# ربط العناصر الموجودة في المشهد
@onready var final_label = $FinalScoreLabel
@onready var rating_label = $RatingLabel  
@onready var restart_button = $TextureButton

func _ready():
	# 1. إخفاء عداد الوقت الصغير العالمي
	if GlobalTime.time_label:
		GlobalTime.time_label.visible = false
	
	# 2. عرض الوقت النهائي المنسق
	final_label.text = "وقتك النهائي: " + GlobalTime.get_time_formatted()
	
	# 3. حساب وعرض التقييم بناءً على المعايير الجديدة
	show_performance_rating()
	
	# 4. ربط زر إعادة اللعب
	restart_button.pressed.connect(_on_restart_pressed)

func show_performance_rating():
	var time = GlobalTime.time_elapsed # الوقت بالثواني
	var rating_text = ""
	var stars = ""
	var result_color = Color.WHITE

	# معايير التقييم حسب طلبك:
	if time <= 120.0: 
		# محترف وممتاز: أقل من دقيقتين (120 ثانية)
		rating_text = "الأداء: محترف وممتاز!"
		stars = "⭐⭐⭐"
		result_color = Color(1.0, 0.84, 0.0) # ذهبي
	elif time <= 180.0: 
		# متوسط: أقل من 3 دقائق (180 ثانية)
		rating_text = "الأداء: متوسط"
		stars = "⭐⭐"
		result_color = Color(0.75, 0.75, 0.75) # فضي
	elif time <= 240.0:
		# عادي: حتى 4 دقائق
		rating_text = "الأداء: عادي"
		stars = "⭐"
		result_color = Color(0.8, 0.5, 0.2) # برونزي
	else:
		# أكثر من 4 دقائق
		rating_text = "الأداء: بطيء.. حاول التحسن"
		stars = "      " 
		result_color = Color(0.6, 0.6, 0.6) # رمادي

	# عرض النتيجة في الـ Label
	rating_label.text = rating_text + "\n" + stars
	rating_label.modulate = result_color 

func _on_restart_pressed():
	# تصفير الوقت للبدء من جديد
	GlobalTime.time_elapsed = 0.0
	GlobalTime.is_running = true
	if GlobalTime.time_label:
		GlobalTime.time_label.visible = true
	get_tree().change_scene_to_file("res://platform.tscn")
