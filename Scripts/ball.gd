# Called when the node enters the scene tree for the first time.
extends RigidBody2D

var starting_position := Vector2(580, 325)

func _ready() -> void:
	global_position = starting_position
	$MeshInstance2D.modulate = Color.WHITE

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
