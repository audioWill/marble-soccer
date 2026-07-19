extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func drop_down():
	show()

	var tween = create_tween()

	# Falling down
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(self, "position:y", 200, 0.5)

	# Bounce
	#tween.set_trans(Tween.TRANS_BOUNCE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(self, "position:y", 140, 0.15)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(self, "position:y", 200, 0.2)

	tween.tween_interval(2)

	# Leave
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN)

	tween.tween_property(self, "position:y", -200, 0.5)

	tween.tween_callback(hide)
