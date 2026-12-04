extends CharacterBody2D

@onready var player1_starting_health := maxi(GlobalGame.player1_health, 1)
@onready var player2_starting_health := maxi(GlobalGame.player2_health, 1)
@onready var arena_ceiling := get_node_or_null("../floor2") as Node2D
@onready var arena_floor := get_node_or_null("../floor") as Node2D
@onready var arena_right_wall := get_node_or_null("../rightWall") as Node2D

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
	var arrow_base := tip - aim_direction * 28.0
	var half_width := aim_direction.orthogonal() * 16.0
	var arrow_color := Color("#ffe477")
	var outline_color := Color("#241b14")
	var arrow_head := PackedVector2Array([tip, arrow_base + half_width, arrow_base - half_width])
	draw_polyline(PackedVector2Array([arrow_head[0], arrow_head[1], arrow_head[2], arrow_head[0]]), outline_color, 6.0, true)
	draw_line(Vector2.ZERO, arrow_base, outline_color, 15.0, true)
	draw_line(Vector2.ZERO, arrow_base, arrow_color, 9.0, true)
	draw_colored_polygon(arrow_head, arrow_color)
	_draw_shot_cooldown()
	if is_instance_valid(arena_ceiling):
		var top_origin := to_local(arena_ceiling.global_position) + Vector2(-210, -46)
		_draw_health_bar(top_origin, GlobalGame.player2_health, player2_starting_health)
	if is_instance_valid(arena_floor):
		var bottom_origin := to_local(arena_floor.global_position) + Vector2(-210, 26)
		_draw_health_bar(bottom_origin, GlobalGame.player1_health, player1_starting_health)


func _draw_shot_cooldown() -> void:
	var center := Vector2(84, 0)
	if is_instance_valid(arena_right_wall) and to_local(arena_right_wall.global_position).x < 104.0:
		center.x = -center.x

	var cooldown := GlobalGame.ball_shot_cooldown
	var progress := 1.0
	if cooldown > 0.0:
		progress = clampf(1.0 - shot_cooldown_remaining / cooldown, 0.0, 1.0)

	draw_circle(center, 15.0, Color("#171c25"), true, -1.0, true)
	draw_arc(center, 12.0, 0.0, TAU, 40, Color("#515d6c"), 3.0, true)
	if is_equal_approx(progress, 1.0):
		draw_circle(center, 8.0, Color("#5be691"), true, -1.0, true)
	elif progress > 0.0:
		draw_arc(center, 12.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 40, Color("#ffcb68"), 3.0, true)


func _draw_health_bar(bar_origin: Vector2, health: int, starting_health: int) -> void:
	var health_ratio := clampf(float(health) / starting_health, 0.0, 1.0)
	var colors := [Color("#e74c3c"), Color("#f39c12"), Color("#f1d648"), Color("#41c76a")]
	var color_index := maxi(ceili(health_ratio * colors.size()) - 1, 0)
	var segment_count := 10
	var filled_segments := health_ratio * segment_count
	var bar := Rect2(bar_origin, Vector2(420, 20))
	draw_rect(bar.grow(1), Color("#596472"))
	draw_rect(bar, Color("#161922"))

	for index in range(segment_count):
		var segment := Rect2(bar_origin + Vector2(5 + index * 41, 4), Vector2(37, 12))
		draw_rect(segment, Color("#303645"))
		var fill_ratio := clampf(filled_segments - index, 0.0, 1.0)
		if fill_ratio > 0.0:
			segment.size.x *= fill_ratio
			draw_rect(segment, colors[color_index])
