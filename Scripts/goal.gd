extends Node2D

# @onready var ball = get_node("/root/Main/Ball")
@export var side : String

signal goal_scored(side)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball"):
		print("GOAL SCORED")
		goal_scored.emit(side)
