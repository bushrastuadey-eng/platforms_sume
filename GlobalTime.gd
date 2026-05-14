extends Node

var time_elapsed : float = 0.0
var is_running : bool = false
var time_label : Label

func _ready():
	# إنشاء طبقة الرسم لعرض الوقت فوق كل المشاهد
	var canvas = CanvasLayer.new()
	add_child(canvas)
	
	time_label = Label.new()
	canvas.add_child(time_label)
	
	# ضبط مكان النص (أعلى الشاشة في المنتصف)
	time_label.position = Vector2(15, 10) 
	time_label.add_theme_font_size_override("font_size", 28)
	time_label.modulate = Color.BLACK # لون اسود

func _process(delta):
	if is_running:
		time_elapsed += delta
		var minutes = int(time_elapsed) / 60
		var seconds = int(time_elapsed) % 60
		time_label.text = "Time: %02d:%02d" % [minutes, seconds]

func get_time_formatted() -> String:
	var minutes = int(time_elapsed) / 60
	var seconds = int(time_elapsed) % 60
	return "%02d:%02d" % [minutes, seconds]
	
	# دالة ترجع التقييم بناءً على الوقت (بالثواني)
func get_performance_rating() -> Dictionary:
	var rating = {"text": "", "stars": "", "color": Color.WHITE}
	
	if time_elapsed <= 60: # أقل من دقيقة
		rating.text = "أداء ممتاز! رائع جداً"
		rating.stars = "⭐⭐⭐"
		rating.color = Color.GOLD
	elif time_elapsed <= 120: # بين دقيقة ودقيقتين
		rating.text = "أداء متوسط.. أحسنت"
		rating.stars = "⭐⭐"
		rating.color = Color.SILVER
	else: # أكثر من دقيقتين
		rating.text = "أداء عادي.. حاول التحسن"
		rating.stars = "⭐"
		rating.color = Color.BROWN
		
	return rating
	
