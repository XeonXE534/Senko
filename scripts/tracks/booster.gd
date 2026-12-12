extends Node2D

func _boostingAreaEntered(body: CharacterBody2D) -> void:
	body._boost()
