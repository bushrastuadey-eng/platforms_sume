extends Area2D

func _ready():
	# هذا السطر هو "الوصلة الذكية" التي تربط التصادم بالكود تلقائياً
	self.body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	# التأكد من اسم اللاعب (تأكد أن اسمه player في قائمة النودز)
	if body.name == "player2":
		# تشغيل دالة إضافة العملة الموجودة في كود اللاعب
		if body.has_method("add_coin"):
			body.add_coin()
		
		# حذف العملة
		queue_free()
