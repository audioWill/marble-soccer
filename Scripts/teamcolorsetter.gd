extends Node

@export var ball_color : Color
@export var current_team: teams

enum teams {
	LEFT,
	RIGHT
}

func apply_colors():
	for marble in get_children():
		marble.set_team_color(current_team, ball_color)

func _ready():
	apply_colors()
