extends Node2D

var Player = {
	"Booster": 1000, 
	"Acceleration": 300.0,
	"Drag": 570.0,
	"ReverseAcceleration": 1500.0,  #How fast the acceleration is when moving in the opposite direction
	"RotationSpeed": 6.0,  # How fast the player rotates
	"Grip" : 0.5, # 0-20. beyond 20 shits like a train
	"HeadOnLean" : 0.3, # how fast the nose swings along the wall
	"MinSpeedKeep" : 0.4, # speed kept on a dead-on hit (0 = stop, 1 = no loss)
	"HugSteer" : 10.0, # |forward·tangent| below this counts as "head-on
}

func _ready() -> void:
	print_debug("Globals Ready")
	# HEHEHEHEHEHEHEHEHEHEHEHEHHHHHEHEHEHEHEHEEHEHEHHEHEHEHEHEHHEH
	var texture_path = "res://resources/sprites/tests/cat.png"
	var cat_texture = load(texture_path)
	assert(cat_texture != null, "Cat not found")
