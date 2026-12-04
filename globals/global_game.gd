extends Node

var power_ups = ["heal"]
var power_up_chance = 100   # should be 20

# Health and damage
const STARTING_HEALTH := 10

var player1_health := STARTING_HEALTH:
	set(value):
		player1_health = value
		_finish_match_if_needed()
var player2_health := STARTING_HEALTH:
	set(value):
		player2_health = value
		_finish_match_if_needed()
var ball_damage := 1
var projectil_damage := 2

var winning_player := 0
var match_duration_seconds := 0
var _match_started_at_msec := -1

# Players and harpoon
var floor_player_move_speed := 300.0
var ceiling_player_move_speed := 300.0

# Ceiling aim
var ball_aim_sweep_period := 4.0
var ball_aim_sweep_angle_degrees := 65.0
var ball_aim_arrow_length := 104.0

# Ball
var ball_launch_speed := 760.0
var ball_spawn_distance := 76.0
var ball_shot_cooldown := 3.0
var ball_floor_bounce_height := 300.0 # Vertical rise in pixels from the point of contact.
var ball_max_bounce_horizontal_speed := 240.0

var ball_split_scale := 0.5
var ball_min_size := 0.25
var ball_base_radius := 50
var ball_base_sprite_scale := Vector2(0.6, 0.6)


var projectile_speed = 8
var shoot_timer_time = 2
var dash_time = 0.05
var dash_cooldown = 3


func start_match() -> void:
	_match_started_at_msec = -1
	player1_health = STARTING_HEALTH
	player2_health = STARTING_HEALTH
	winning_player = 0
	match_duration_seconds = 0
	_match_started_at_msec = Time.get_ticks_msec()


func _finish_match_if_needed() -> void:
	if _match_started_at_msec < 0 or (player1_health > 0 and player2_health > 0):
		return

	winning_player = 2 if player1_health <= 0 else 1
	match_duration_seconds = floori((Time.get_ticks_msec() - _match_started_at_msec) / 1000.0)
	_match_started_at_msec = -1
	get_tree().change_scene_to_file.call_deferred("res://scenes/ui/game_over.tscn")
