extends CanvasLayer

@onready var timer: RichTextLabel = $Control/HBoxContainer/VBoxContainer/Time
@onready var player = $"../"
@onready var speed: RichTextLabel = $Control/HBoxContainer/Speed
@onready var anim: AnimationPlayer = $AnimationPlayer

var elapsed_time: float = 0.0
var countdown_elapsed: bool = false
var not_finished: bool = true

signal CountDownElapsed(yes: bool)

func _ready() -> void:
	_countdownClock()
	
func _process(delta: float) -> void:
	if countdown_elapsed and not_finished:
		elapsed_time += delta
		var time = _formatTime(elapsed_time)
		timer.text = time

		if player:
			speed.text = "Speed: %0d" % roundf(player.GetSpeed())

func Finished():
	not_finished = false

func _countdownClock():
	anim.play("wait")
	await  anim.animation_finished
	
	anim.play("ready")
	await  anim.animation_finished
	
	anim.play("go")
	await  anim.animation_finished
	
	countdown_elapsed = true
	CountDownElapsed.emit(true)

	anim.play("RESET")
	
func _formatTime(time: float) -> String:
	var minutes := int(time / 60.0)
	var seconds := int(time) % 60
	var millis := int(fmod(time, 1.0) * 1000.0)
	return "%02d:%02d:%03d" % [minutes, seconds, millis]