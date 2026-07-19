extends Node

@export var ball_color : Color

func apply_colors():
	for marble in get_children():
		marble.modulate = ball_color

func _ready():
	apply_colors()
