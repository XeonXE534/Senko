extends Node2D

func _checkpointReached(body: Node2D) -> void:
	if body.is_in_group("Player"):
		CheckpointManager.SaveCheckpoint(body)
