extends Sprite2D

signal goal_scored(side)

func _ready():
	$LeftGoal.goal_scored.connect(emit_goal)
	$RightGoal.goal_scored.connect(emit_goal)
	
func emit_goal(side):
	goal_scored.emit(side)

func is_marble_in_left_zone(marble):
	var overlapping_bodies = $LeftFormationZone.get_overlapping_bodies()
	
	for body in overlapping_bodies:
		if body == marble:
			return true
	return false

func is_marble_in_right_zone(marble):
	var overlapping_bodies = $RightFormationZone.get_overlapping_bodies()
	
	for body in overlapping_bodies:
		if body == marble:
			return true
	return false
			
