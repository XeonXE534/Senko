extends Node2D

func _boostingAreaEntered(body: CharacterBody2D) -> void:
	if body.is_in_group("Player"):
		body.StopBoostAnim()
		var direction = body.velocity.normalized()
		var boost_direction = Vector2.UP.rotated(global_rotation)
		var dot = direction.dot(boost_direction)

		if dot <= 0.0:
			body.Boost()
			
		else:
			body.AntiBoost()
	else:
		pass
