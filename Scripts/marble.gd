extends RigidBody2D

@onready var aim_line = $AimLine
@onready var clink_sfx_player = $ClinkSFX
@onready var whoosh_sfx_player = $WhooshSFX

@export var max_force := 300.0
@export var max_aim_length := 300

var sfx_clink_1 = preload("res://SFX/clink_1.ogg")
var sfx_clink_2 = preload("res://SFX/clink_2.ogg")
var sfx_clink_3 = preload("res://SFX/clink_3.ogg")
var sfx_woosh = preload("res://SFX/woosh.ogg")

var is_being_dragged := false
var drag_start := Vector2.ZERO
var default_position
var formation_position = default_position

var current_state = GameConstants.GameState.FORMATION

func _ready() -> void:
	sleeping = false
	aim_line.add_point(Vector2(0,0))
	default_position = global_position
	formation_position = default_position

func _input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		is_being_dragged = true
		drag_start = global_position


func _physics_process(delta: float) -> void:
	if is_being_dragged:
		if current_state == GameConstants.GameState.PLAYING:
			aim_line.show()
			aim_line.set_point_position(1, get_aim_vector())
			if Input.is_action_just_released("shoot"):
				var force = get_force()
				var clamped_force = clamp_force(force)
					
				apply_central_impulse(clamped_force * 5)
				is_being_dragged = false
				aim_line.hide()
				whoosh_sfx_player.pitch_scale = remap(clamped_force.length(), 0, 300, 0.98, 1.2)
				whoosh_sfx_player.volume_db = remap(clamped_force.length(), 0, 300, -9, -6)
				whoosh_sfx_player.play()
			if Input.is_action_just_pressed("cancel_shot"):
				if is_being_dragged:
					is_being_dragged = false   #CANCELS THE SHOT WHEN PRESSING RIGHT CLICK
					aim_line.hide()
		if current_state == GameConstants.GameState.FORMATION:
			if Input.is_action_pressed("shoot"):
				position = get_global_mouse_position()
			if Input.is_action_just_released("shoot"):
				is_being_dragged = false
				formation_position = position


func get_force() -> Vector2:
	var mouse_position = get_viewport().get_mouse_position()
	return drag_start - mouse_position


func get_force_magnitude(force: Vector2) -> float:
	return force.length()

func clamp_force(force: Vector2) -> Vector2:
	var magnitude = get_force_magnitude(force)

	if magnitude > max_force:
		return force.normalized() * max_force
	
	return force

func get_force_percentage(force: Vector2) -> float:
	return force.length() / max_force

func get_current_force_percentage() -> float:
	var force = clamp_force(get_force())
	return get_force_percentage(force)

func get_aim_vector() -> Vector2:
	var force_percentage = get_force_percentage(clamp_force(get_force()))
	var initial_vector = get_local_mouse_position() * -1
	var direction = initial_vector.normalized()
	var length = force_percentage * max_aim_length
	return direction * length
	

func old_reset_position():
	var parent = get_parent()
	var saved_position = formation_position

	var new_marble = preload("res://Scenes/marble.tscn").instantiate()

	new_marble.global_position = saved_position
	new_marble.formation_position = saved_position
	new_marble.default_position = default_position
	new_marble.add_to_group("marbles")

	parent.call_deferred("add_child", new_marble)
	call_deferred("queue_free")



func reset_position():
	#print(name, " resetting")
	sleeping = true
	#global_position = starting_position
	linear_velocity = Vector2.ZERO
	angular_velocity = 0
	is_being_dragged = false
	sleeping = false

func disable_collision():
	collision_mask = 0

func enable_collision():
	collision_mask = 1

func set_game_state(new_state):
	current_state = new_state

func set_team_color(team, color):
	var mat = $MeshInstance2D.material as ShaderMaterial
	$AimLine.modulate = color
	if team == 0: #LEFT (BLUE)
		mat.set_shader_parameter("is_red_team", false)
	elif team == 1: #RIGHT (RED)
		mat.set_shader_parameter("is_red_team", true)
	


func _on_body_entered(body: Node) -> void:
	clink_sfx_player.volume_db = remap_based_on_speed(-10,1)
	clink_sfx_player.play()
	print("playing: ", clink_sfx_player.playing)
	print("position: ", global_position)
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
