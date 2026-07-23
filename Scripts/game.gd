extends Node


const BALL_SCENE = preload("res://Scenes/ball.tscn")
const COLLISION_EFFECTS_SCENE = preload("res://Scenes/marble_hit_effects.tscn")

@onready var force_meter = $UI/ForceMeter
@onready var left_score_label = $UI/LeftScoreLabel
@onready var right_score_label = $UI/RightScoreLabel
@onready var goal_message = $UI/GoalMessage
@onready var pause_menu = $UI/PauseMenu


var left_score := 0
var right_score := 0

var current_state

var x = 0
var is_paused: bool = false

func _ready() -> void:
	$SoccerField.goal_scored.connect(_on_goal_scored)
	right_score_label.hide()
	left_score_label.hide()
	change_state(GameConstants.GameState.FORMATION)
	enter_formation()


func _process(delta: float) -> void:
	if current_state == GameConstants.GameState.FORMATION:
		if Input.is_action_just_pressed("ready"):
			print(x)
			if x == 1:
				if check_right_team() == false:
					print("TRY AGAIN!")
				else:
					print("RIGHT FORMATION VALID")
					show_team($LeftTeam)
					enable_collisions()
					change_state(GameConstants.GameState.PLAYING)
					print("Game started")
					right_score_label.show()
					left_score_label.show()
					$UI/FormationMessage.hide()
					$UI/ReadyPrompt.drop_out()
			if x == 0:
				if check_left_team() == false:
					print("TRY AGAIN!")
				else:
					print("LEFT FORMATION VALID")
					hide_team($LeftTeam)
					show_team($RightTeam)
					x+= 1
					#print("step 1 complete")
				

	if current_state == GameConstants.GameState.PLAYING:
		for marble in get_tree().get_nodes_in_group("marbles"):
			if marble.is_being_dragged:
				force_meter.show()
				force_meter.value = marble.get_current_force_percentage() * 100
			else:
				force_meter.value = move_toward(force_meter.value, 0, 50 * delta)



func change_state(new_state):
	current_state = new_state
	update_marble_states()



func _on_goal_scored(side: String) -> void:
	change_state(GameConstants.GameState.GOAL)
	var scoring_team = ""
	if side == "left":
		right_score += 1
		right_score_label.text = str(right_score)
		scoring_team = "red"

	elif side == "right":
		left_score += 1
		left_score_label.text = str(left_score)
		scoring_team = "blue"
		
	$Ball.hide()
	if left_score >= Globals.max_score or right_score >= Globals.max_score:
		await get_tree().create_timer(1.5).timeout
		change_state(GameConstants.GameState.GAME_OVER)
		handle_game_over(scoring_team)
	else:
		goal_message.show()
		await get_tree().create_timer(1.5).timeout
		goal_message.fade_out()
		setup_formation()
		$Ball.show()
		await get_tree().process_frame
		await get_tree().process_frame
		change_state(GameConstants.GameState.PLAYING)
		
	



func reset_marbles() -> void:
	for marble in get_tree().get_nodes_in_group("marbles"):
		marble.old_reset_position()


func reset_ball() -> void:
	var old_ball = get_node("Ball")
	var starting_position = old_ball.starting_position

	old_ball.free()

	var new_ball = BALL_SCENE.instantiate()
	new_ball.name = "Ball"
	new_ball.global_position = starting_position
	new_ball.add_to_group("ball")

	add_child(new_ball)


func setup_formation():
	reset_marbles()
	await get_tree().process_frame

	$LeftTeam.apply_colors()
	$RightTeam.apply_colors()

	reset_ball()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if is_paused == false:
			is_paused = true
			pause_menu.show()
			get_tree().paused = true
		elif is_paused == true:
			pause_menu.hide()
			get_tree().paused = false
			is_paused = false

func disable_collisions():
	for marble in get_tree().get_nodes_in_group("marbles"):
		marble.disable_collision()
		pass

func enable_collisions():
	for marble in get_tree().get_nodes_in_group("marbles"):
		marble.enable_collision()

func hide_team(team):
	for marble in team.get_children():
		marble.hide()


func show_team(team):
	for marble in team.get_children():
		marble.show()


func update_marble_states():
	for marble in get_tree().get_nodes_in_group("marbles"):
		marble.set_game_state(current_state)



func enter_formation():
	x = 0
	setup_formation()
	disable_collisions()
	await get_tree().process_frame
	#await get_tree().process_frame
	hide_team($RightTeam)


func check_left_team():
	var marbles = $LeftTeam.get_children()
	for marble in marbles:
		if !$SoccerField.is_marble_in_left_zone(marble):
			print("FORMATION INVALID")
			return false
		for other_marble in marbles:
			var radius1 = marble.get_node("CollisionShape2D").shape.radius
			var radius2 = other_marble.get_node("CollisionShape2D").shape.radius
			if marble == other_marble:
				continue
			elif marble.global_position.distance_to(other_marble.global_position) < radius1 + radius2:
				print("marble is colliding")
				return false
	return true
	

func check_right_team():
	var marbles = $RightTeam.get_children()
	for marble in marbles:
		if !$SoccerField.is_marble_in_right_zone(marble):
			print("FORMATION INVALID")
			return false
		for other_marble in marbles:
			var radius1 = marble.get_node("CollisionShape2D").shape.radius
			var radius2 = other_marble.get_node("CollisionShape2D").shape.radius
			if marble == other_marble:
				continue
			elif marble.global_position.distance_to(other_marble.global_position) < radius1 + radius2:
				print("marble is colliding")
				return false
	return true
	

func handle_game_over(team):
	$UI/GameOver/Label.text = team + " team wins!"
	$UI/GameOver.show()
