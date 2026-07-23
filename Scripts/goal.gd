extends Node2D

# @onready var ball = get_node("/root/Main/Ball")
@onready var sfx_player = $AudioStreamPlayer2D
@export var side : String

signal goal_scored(side)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

var ball_position

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("ball"):
		print("GOAL SCORED")
		ball_position = body.global_position
		goal_scored.emit(side)


func _on_goal_scored(side: Variant) -> void:
	sfx_player.play()
	var new_effect = preload("res://Scenes/goal_effects.tscn").instantiate()
	var effects_node = get_tree().get_first_node_in_group("effects")

	effects_node.add_child(new_effect)
	new_effect.global_position = global_position

	var particles: GPUParticles2D = new_effect.get_node("Particles")
	var mat: ParticleProcessMaterial = particles.process_material.duplicate()
	particles.process_material = mat
	particles.global_position = ball_position
	if side == "left":
		mat.color = Color(0.0, 3.441, 18.892, 1.0)
	elif side == "right":
		mat.color = Color(3.0, 0.15, 0.1)

	particles.emitting = true
	push_marbles()

func push_marbles():
	var goal_position = global_position
	for marble in get_tree().get_nodes_in_group("marbles"):
		var marble_position = marble.global_position
		var min_force = 0
		var max_force = 1000
		var distance = goal_position.distance_to(marble_position)
		var max_distance = 1300
		var min_distance = 0
		var scaled_force = remap(distance, min_distance, max_distance, max_force, min_force)
		var direction: Vector2 = (marble_position - goal_position).normalized()
		marble.apply_central_impulse(direction * scaled_force)
