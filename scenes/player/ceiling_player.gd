extends CharacterBody2D

const ARENA_HEALTH_HUD := preload("res://scenes/player/arena_health_hud.gd")
const CEILING_HEAL_PICKUP := preload("res://scenes/power_up/ceiling_heal_pickup.gd")
const TRIM_RIDING_LINE_Y := -12.0
const UNICYCLE_WHEEL_BOTTOM_Y := 194.5

var still_dir = true
var sweep_angle = 1
var was_moving := false
var stationary_angle := 0.0

@onready var arena_right_wall := get_node_or_null("../rightWall") as Node2D
@onready var arena_top_trim := get_node_or_null("../Okvir_gore") as Sprite2D

@onready var player_sprite: AnimatedSprite2D = $AnimatedSprite2D

var sweep_phase := 0.0
var aim_direction := Vector2.DOWN
var shot_cooldown_remaining := 0.0
@onready var blue_shot_cooldown_remaining := GlobalGame.blue_ball_shot_cooldown
var shot_interval_remaining := 0.0
var preparing_blue_shot := false
var air_blow_sound := AudioStreamPlayer.new()

func _ready() -> void:
	#player_sprite.sprite_frames = Looks.current("devils").ceiling
	player_sprite.frame_changed.connect(_on_sprite_frame_changed)
	player_sprite.play(&"default")
	air_blow_sound.name = "AirBlowSound"
	air_blow_sound.bus = &"SFX"
	air_blow_sound.volume_db = -8.0
	air_blow_sound.stream = preload("res://assets/sounds/player2_air_blow.wav")
	add_child(air_blow_sound)
	var hud_layer := CanvasLayer.new()
	hud_layer.name = "ArenaHealth"
	add_child(hud_layer)
	var hud := ARENA_HEALTH_HUD.new()
	hud.dash_timer = get_node_or_null("../Player/DashTimer") as Timer
	hud.cooldown_scale_reference = self
	hud_layer.add_child(hud)
	if is_instance_valid(arena_top_trim):
		var heal_pickup := CEILING_HEAL_PICKUP.new()
		heal_pickup.name = "CeilingHealPickup"
		heal_pickup.rider = self
		heal_pickup.position.y = TRIM_RIDING_LINE_Y
		arena_top_trim.add_child.call_deferred(heal_pickup)


func _physics_process(delta: float) -> void:
	var speed := GlobalGame.ceiling_player_move_speed
	var movement := Input.get_axis("move_left2", "move_right2")
	#if movement: still_dir = true
	velocity.x = movement * speed
	#velocity.y = -speed
	move_and_slide()
	if is_instance_valid(arena_top_trim):
		var riding_line := to_local(arena_top_trim.to_global(Vector2(0, TRIM_RIDING_LINE_Y)))
		#player_sprite.position.y = riding_line.y - UNICYCLE_WHEEL_BOTTOM_Y * player_sprite.scale.y

	shot_cooldown_remaining = move_toward(shot_cooldown_remaining, 0.0, delta)
	blue_shot_cooldown_remaining = move_toward(blue_shot_cooldown_remaining, 0.0, delta)
	shot_interval_remaining = move_toward(shot_interval_remaining, 0.0, delta)
	var shooting := player_sprite.animation == &"shooting" and player_sprite.is_playing()
	if not shooting:
		if not is_zero_approx(movement):
			#var move_angle := deg_to_rad(30.0) * movement
			#aim_direction = Vector2.DOWN.rotated(move_angle)
			player_sprite.flip_h = movement < 0.0
			player_sprite.play(&"walking_right")
		else:
			player_sprite.play(&"default")
			if was_moving:
				var rand_sign := -1.0 if randi_range(0, 1) == 0 else 1.0
				stationary_angle = deg_to_rad(3.0) * rand_sign
			aim_direction = Vector2.DOWN.rotated(stationary_angle)

	#sweep_phase = fposmod(sweep_phase + delta * TAU / GlobalGame.ball_aim_sweep_period, TAU)
	sweep_phase = deg_to_rad(30)
	#var sweep_angle := deg_to_rad(GlobalGame.ball_aim_sweep_angle_degrees)
	if movement:
		sweep_angle = movement * deg_to_rad(30)
	#if still_dir:
	if (Input.is_action_just_released("move_left2") and not Input.is_action_pressed("move_right2")) or (Input.is_action_just_released("move_right2") and not Input.is_action_pressed("move_left2")):
		var rand = randi_range(0, 1)
		if rand == 0: rand = -1
		sweep_angle = deg_to_rad(3) * rand
		still_dir = false
	#aim_direction = Vector2.DOWN.rotated(-sin(deg_to_rad(30) * movement) * sweep_angle)
	aim_direction = Vector2.DOWN.rotated(-sweep_angle)
	queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.is_action_pressed(&"shoot2"):
		return
	if not is_zero_approx(shot_interval_remaining) or (player_sprite.animation == &"shooting" and player_sprite.is_playing()):
		return

	var wants_blue := (event as InputEventKey).physical_keycode == KEY_UP
	var remaining := blue_shot_cooldown_remaining if wants_blue else shot_cooldown_remaining
	if not is_zero_approx(remaining):
		return

	preparing_blue_shot = wants_blue
	player_sprite.flip_h = aim_direction.x < 0.0
	player_sprite.play(&"shooting")
	air_blow_sound.play()


func _on_sprite_frame_changed() -> void:
	if player_sprite.animation != &"shooting":
		return

	var release_frame := player_sprite.sprite_frames.get_frame_count(&"shooting") - 1
	if player_sprite.frame == release_frame:
		player_sprite.flip_h = aim_direction.x < 0.0
		var spawn_position := global_position + aim_direction * GlobalGame.ball_spawn_distance
		shot_interval_remaining = GlobalGame.ceiling_shot_min_interval
		if preparing_blue_shot:
			blue_shot_cooldown_remaining = GlobalGame.blue_ball_shot_cooldown
			Signals.blue_ball_fired.emit(spawn_position, aim_direction)
		else:
			shot_cooldown_remaining = GlobalGame.ball_shot_cooldown
			Signals.ball_fired.emit(spawn_position, aim_direction)


func _draw() -> void:
	if not player_sprite.visible:
		return
	draw_set_transform(player_sprite.position)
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
	var center := Vector2(94, 0)
	if is_instance_valid(arena_right_wall) and to_local(arena_right_wall.global_position).x < 125.0:
		center.x = -center.x
	_draw_shot_cooldown(center, shot_cooldown_remaining, GlobalGame.ball_shot_cooldown, Color("#ffcb68"), Color("#5be691"))
	_draw_shot_cooldown(center + Vector2(0, -58), blue_shot_cooldown_remaining, GlobalGame.blue_ball_shot_cooldown, Color("#54a8ff"), Color("#83edff"))


func _draw_shot_cooldown(center: Vector2, remaining: float, cooldown: float, fill: Color, ready: Color) -> void:
	var progress := 1.0
	if cooldown > 0.0:
		progress = clampf(1.0 - remaining / cooldown, 0.0, 1.0)

	draw_circle(center, ARENA_HEALTH_HUD.COOLDOWN_RADIUS, Color("#171c25"), true, -1.0, true)
	draw_arc(center, 19.0, 0.0, TAU, 40, Color("#515d6c"), 5.0, true)
	if is_equal_approx(progress, 1.0):
		draw_circle(center, 16.0, ready, true, -1.0, true)
	elif progress > 0.0:
		draw_arc(center, 24.0, -PI / 2.0, -PI / 2.0 + TAU * progress, 40, fill, 5.0, true)
