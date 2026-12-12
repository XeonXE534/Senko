extends Node2D

func _checkpointReached(body: CharacterBody2D) -> void:
   body._checkpoint()