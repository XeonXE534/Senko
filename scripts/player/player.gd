extends CharacterBody2D

@onready var _camera: Camera2D = $Camera2D
@onready var _hud: CanvasLayer = $MainHUD
@onready var _start_race: bool = false

func _ready() -> void:
	max_slides = 16
	wall_min_slide_angle = 0.0

	_hud.CountDownElapsed.connect(_startRace)
	print_debug("Player Ready")

func _physics_process(delta: float) -> void:
	_handleMovement(delta)
	_handleCamera(delta)

	var _pre_velocity := velocity
	
	move_and_slide()
	_handleWallCollisions(_pre_velocity, delta)

# Spagetti code, LES GOOOOOOOO!!!!!!!
func _startRace(yes: bool):
	if yes:
		_start_race = true

func Checkpoint():
	print("CUDCHUHUHUFHUHIFIFHIFHHSIFHFISF")

func _handleCamera(delta: float) -> void:
	var speed := velocity.length()
	var target_zoom := clampf(2.0 / (1.0 + speed / 800.0), 0.25, 2.0)
	_camera.zoom = _camera.zoom.lerp(Vector2.ONE * target_zoom, 12.0 * delta)

	_camera.offset = _camera.offset.lerp(velocity * 0.15, 4.0 * delta)


func _handleMovement(delta: float) -> void:
	if _start_race:
		var _throttle := Input.get_axis("south", "north")
		var _direction := Input.get_axis("west", "east")

		var _forward := Vector2.UP.rotated(rotation)
		var _accel = Globals.Player["Acceleration"]
		var _aligned := _forward * velocity.dot(_forward)

		rotation += _direction * Globals.Player["RotationSpeed"] * delta
		velocity = velocity.lerp(_aligned, 1.0 - exp(-Globals.Player["Grip"] * delta))

		if _throttle > 0:
			if velocity.dot(_forward) < 0.0:
				_accel = Globals.Player["ReverseAcceleration"]

			velocity += _forward * _throttle * _accel * delta

		elif _throttle < 0:
			velocity = velocity.move_toward(Vector2.ZERO, Globals.Player["ReverseAcceleration"] * delta)

		else:
			velocity = velocity.move_toward(Vector2.ZERO, Globals.Player["Drag"] * delta)	

func Boost():
	velocity += velocity.normalized() * Globals.Player["Booster"]

# A steaming pile of fucking shit slop code. works for now. will be rewritten later.
var _hug_side := 0.0
func _handleWallCollisions(_pre_velocity: Vector2, delta: float) -> void:
	if get_slide_collision_count() == 0:
		_hug_side = 0.0
		return
	
	for i in get_slide_collision_count():
		var _speed := _pre_velocity.length()
		if _speed < 1.0:
			return
		
		var _n := get_slide_collision(i).get_normal()
		var _impact := maxf(0.0, -_pre_velocity.dot(_n))
		
		var _head_on := _impact/_speed
		var _forward := Vector2.UP.rotated(rotation)
		var _t := _n.rotated(PI/2.0)
		var lean := _forward.dot(_t)

		var _tangent: Vector2
		if absf(lean) > Globals.Player["HeadOnLean"]:
			_tangent = _t if lean > 0.0 else -_t
			_hug_side = signf(_forward.cross(_tangent))
		
		else:
			if _hug_side == 0.0:
				var _steer := Input.get_axis("west", "east")
				_hug_side = signf(_steer) if _steer != 0.0 else 1.0
			_tangent = _t if signf(_forward.cross(_t)) == _hug_side else -_t 
		
		var _rate: float = Globals.Player["HugSteer"] * (0.3 + _head_on)
		var target := Vector2.UP.angle_to(_tangent)
		rotation = lerp_angle(rotation, target, 1.0 - exp(-_rate * delta))

		var _keep := maxf(sqrt(1.0 - _head_on * _head_on), Globals.Player["MinSpeedKeep"])
		velocity = _tangent * _speed * _keep

func GetSpeed() -> float:
	return velocity.length()

func GetReal() -> float:
	return get_real_velocity().length()

func GetDirection() -> float:
	return rotation


func Finish():
	print("FINISHED")
	velocity = lerp(velocity, Vector2.ZERO, 0.9)
	_start_race = false
	_hud.Finished()