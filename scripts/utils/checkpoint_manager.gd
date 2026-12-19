extends Node

var checkpoints: Array[Dictionary] = []

func SaveCheckpoint(body: CharacterBody2D) -> void:
	checkpoints.push_back({
		"position": body.global_position,
		"velocity": body.velocity,
		"rotation": body.global_rotation
	})

func LoadCheckpoint(body: CharacterBody2D) -> void:
	if checkpoints.is_empty():
		return

	var checkpoint: Dictionary = checkpoints.back()

	body.global_position = checkpoint["position"]
	body.velocity = checkpoint["velocity"]
	body.global_rotation = checkpoint["rotation"]
