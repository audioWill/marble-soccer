# Called when the node enters the scene tree for the first time.
extends RigidBody2D

@onready var clink_sfx_player = $ClinkSFX
var sfx_clink_1 = preload("res://SFX/clink_1.ogg")
var sfx_clink_2 = preload("res://SFX/clink_2.ogg")
var sfx_clink_3 = preload("res://SFX/clink_3.ogg")

var starting_position := Vector2(580, 325)

func _ready() -> void:
	global_position = starting_position
	$MeshInstance2D.modulate = Color.WHITE

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("marbles"):
		pass
	else:
		clink_sfx_player.volume_db = remap_based_on_speed(-10,1)
		clink_sfx_player.play()
		var new_effect = preload("res://Scenes/marble_hit_effects.tscn").instantiate()
		var effects_node = get_tree().get_first_node_in_group("effects")
		effects_node.add_child(new_effect)
		new_effect.global_position = global_position
		var child = new_effect.get_node("Particles")
		var mat = child.process_material
		var speed = linear_velocity.length()
		var speed_scale_factor = 2
		var scaled_speed = speed / speed_scale_factor
		var variable_particle_amount = remap_based_on_speed(1,12)
		var variable_brightness = remap_based_on_speed(1,12)
		child.amount = roundi(variable_particle_amount)
		mat.initial_velocity_min = 1 * scaled_speed
		child.emitting = true

func remap_based_on_speed(value1, value2):
	var speed = linear_velocity.length()
	return remap(speed, 1.0, 800.0, value1, value2)
