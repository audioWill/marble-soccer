extends PanelContainer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func drop_out():
	var tween = create_tween()

	tween.set_trans(Tween.TRANS_CUBIC)

	tween.tween_property(self, "offset_transform_position:y", -10, 0.1)

	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(self, "offset_transform_position:y", 200, 0.5)

	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.5)

	tween.tween_callback(hide)
