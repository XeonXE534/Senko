extends CharacterBody2D

@onready var camera: Camera2D = $Camera2D
@onready var hud: CanvasLayer = $MainHUD
@onready var anim: AnimatedSprite2D = $Animation

@onready var start_race: bool = false

func _ready() -> void:
	max_slides = 16
	wall_min_slide_angle = 0.0

	hud.CountDownElapsed.connect(_startRace)
	print_debug("Player Ready")

func _process(_delta: float) -> void:
	RespawnToCheckpoint()

func _physics_process(delta: float) -> void:
	_handleMovement(delta)
	_handleCamera(delta)

	var pre_velocity := velocity
	
	move_and_slide()
	_handleWallCollisions(pre_velocity, delta)

# Spagetti code, LES GOOOOOOOO!!!!!!!
func _startRace(yes: bool):
	if yes:
		start_race = true

func RespawnToCheckpoint() -> void:
	if Input.is_action_just_pressed("respawn"):
		CheckpointManager.LoadCheckpoint(self)

func _handleCamera(delta: float) -> void:
	var speed := velocity.length()
	var target_zoom := clampf(2.0 / (1.0 + speed / 800.0), 0.25, 2.0)
	camera.zoom = camera.zoom.lerp(Vector2.ONE * target_zoom, 12.0 * delta)

	camera.offset = camera.offset.lerp(velocity * 0.15, 4.0 * delta)

func _handleMovement(delta: float) -> void:
	if start_race:
		var throttle := Input.get_axis("south", "north")
		var direction := Input.get_axis("west", "east")

		var forward := Vector2.UP.rotated(rotation)
		var accel = Globals.Player["Acceleration"]
		var aligned := forward * velocity.dot(forward)

		rotation += direction * Globals.Player["RotationSpeed"] * delta
		velocity = velocity.lerp(aligned, 1.0 - exp(-Globals.Player["Grip"] * delta))

		if throttle > 0:
			if velocity.dot(forward) < 0.0:
				accel = Globals.Player["ReverseAcceleration"]

			velocity += forward * throttle * accel * delta
		elif throttle < 0:
			velocity = velocity.move_toward(Vector2.ZERO, Globals.Player["ReverseAcceleration"] * delta)

		else:
			velocity = velocity.move_toward(Vector2.ZERO, Globals.Player["Drag"] * delta)	

# A steaming pile of fucking shit slop code. works for now. will be rewritten later.
var hug_side := 0.0
func _handleWallCollisions(pre_velocity: Vector2, delta: float) -> void:
	if get_slide_collision_count() == 0:
		hug_side = 0.0
		return

	var speed := pre_velocity.length()
	if speed < 1.0:
		return

	var best_collision: KinematicCollision2D
	var best_impact := 0.0
	for i in get_slide_collision_count():
		var n := get_slide_collision(i).get_normal()
		var impact := maxf(0.0, -pre_velocity.dot(n))
		
		if impact > best_impact:
			best_impact = impact
			best_collision = get_slide_collision(i)

		if best_collision == null:
			return

		n = best_collision.get_normal()

		var head_on := impact/speed
		var forward := Vector2.UP.rotated(rotation)
		var t := n.rotated(PI/2.0)
		var lean := forward.dot(t)

		var tangent: Vector2
		if absf(lean) > Globals.Player["HeadOnLean"]:
			tangent = t if lean > 0.0 else -t
			hug_side = signf(forward.cross(tangent))
		
		else:
			if hug_side == 0.0:
				var steer := Input.get_axis("west", "east")
				hug_side = signf(steer) if steer != 0.0 else 1.0
			tangent = t if signf(forward.cross(t)) == hug_side else -t 
		
		var rate: float = Globals.Player["HugSteer"] * (0.3 + head_on)
		var target := Vector2.UP.angle_to(tangent)
		rotation = lerp_angle(rotation, target, 1.0 - exp(-rate * delta))

		var keep := maxf(sqrt(1.0 - head_on * head_on), Globals.Player["MinSpeedKeep"])
		velocity = tangent * speed * keep

func Boost():
	velocity += velocity.normalized() * Globals.Player["Booster"]
	anim.play("boosting")

func StopBoostAnim():
	$BoostTimer.start(0.5)

func _boosterTimerTimeout() -> void:
	anim.stop()
	anim.play("default")

func AntiBoost():
	velocity -= velocity.normalized() * (Globals.Player["Booster"])/2

func GetSpeed() -> float:
	return velocity.length()

func GetReal() -> float:
	return get_real_velocity().length()

func GetDirection() -> float:
	return rotation

func Finish():
	print("FINISHED")
	velocity = lerp(velocity, Vector2.ZERO, 0.9)
	start_race = false
	hud.Finished()
