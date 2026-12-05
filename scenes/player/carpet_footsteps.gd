extends AudioStreamPlayer

const STEP_INTERVAL := 0.28

@onready var player := get_parent() as CharacterBody2D
@onready var sprite := player.get_node("AnimatedSprite2D") as AnimatedSprite2D

var time_until_step := 0.0


func _ready() -> void:
	stream = preload("res://assets/sounds/footstep_carpet_000.ogg")
	bus = &"SFX"
	volume_db = -10.0


func _physics_process(delta: float) -> void:
	var walking := player.is_on_floor() and sprite.animation == &"walking_right"
	if not walking or is_zero_approx(player.get_real_velocity().x):
		time_until_step = 0.0
		if playing:
			stop()
		return

	time_until_step -= delta
	if time_until_step <= 0.0:
		play()
		time_until_step = STEP_INTERVAL
