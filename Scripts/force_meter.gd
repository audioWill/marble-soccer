extends ProgressBar


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	show()
	value = 0
	mouse_filter = MOUSE_FILTER_IGNORE


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
