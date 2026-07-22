extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func fade_out():
	var tween = create_tween()
	tween.EASE_OUT
	tween.tween_property(self, "modulate:a", 0.0,0.5)
	await tween.finished
	hide()
	modulate.a = 1
