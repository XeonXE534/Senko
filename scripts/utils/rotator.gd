# Makes the parent rotate lol
@tool
class_name Rotator
extends Node

enum Direction {LEFT, RIGHT, UP, DOWN}
const Angles := {
    Direction.LEFT: 90.0,
    Direction.RIGHT: -90.0,
    Direction.UP: 180,
    Direction.DOWN: 0.0,
}

@export_storage var direction: Direction = Direction.LEFT:
	set(value):
		direction = value
		_apply()

func _process(delta: float) -> void:
	_apply()

func _apply() -> void:
	var parent := get_parent()
	if parent:
		parent.rotation_degrees = Angles[direction]