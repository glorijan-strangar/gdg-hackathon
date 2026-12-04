extends CharacterBody2D

@onready var starting_health := maxi(GlobalGame.player2_health, 1)

@onready var shoot_timer = $ShootTimer

var sweep_phase := 0.0
var aim_direction := Vector2.DOWN
var shot_cooldown_remaining := 0.0

func _ready() -> void:
	pass
	#shoot_timer.timeout.connect(func():
		#
	#)


func _physics_process(delta: float) -> void:
	var speed := GlobalGame.ceiling_player_move_speed
	velocity.x = Input.get_axis("move_left2", "move_right2") * speed
	velocity.y = -speed
	move_and_slide()

	shot_cooldown_remaining = move_toward(shot_cooldown_remaining, 0.0, delta)
	if is_zero_approx(shot_cooldown_remaining) and Input.is_action_just_pressed("shoot2"):
		shot_cooldown_remaining = GlobalGame.ball_shot_cooldown
		var spawn_position := global_position + aim_direction * GlobalGame.ball_spawn_distance
		Signals.ball_fired.emit(spawn_position, aim_direction)

	sweep_phase = fposmod(sweep_phase + delta * TAU / GlobalGame.ball_aim_sweep_period, TAU)
	var sweep_angle := deg_to_rad(GlobalGame.ball_aim_sweep_angle_degrees)
	aim_direction = Vector2.DOWN.rotated(-sin(sweep_phase) * sweep_angle)
	queue_redraw()


func _draw() -> void:
	var tip := aim_direction * GlobalGame.ball_aim_arrow_length
	var arrow_base := tip - aim_direction * 20.0
	var half_width := aim_direction.orthogonal() * 11.0
	var arrow_color := Color("#ffe477")
	draw_line(Vector2.ZERO, arrow_base, arrow_color, 5.0, true)
	draw_colored_polygon(
		PackedVector2Array([tip, arrow_base + half_width, arrow_base - half_width]),
		arrow_color
	)
	_draw_health_bar()


func _draw_health_bar() -> void:
	var health_ratio := clampf(float(GlobalGame.player2_health) / starting_health, 0.0, 1.0)
	var bar := Rect2(-44, -84, 88, 12)
	draw_rect(bar, Color("#22242b"))

	var colors := [Color("#e74c3c"), Color("#f39c12"), Color("#f1d648"), Color("#41c76a")]
	var color_index := maxi(ceili(health_ratio * colors.size()) - 1, 0)
	var fill := bar.grow(-2)
	fill.size.x *= health_ratio
	if fill.size.x > 0.0:
		draw_rect(fill, colors[color_index])
