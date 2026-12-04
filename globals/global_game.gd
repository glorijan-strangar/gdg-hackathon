extends Node

var power_ups = ["heal"]
var power_up_chance = 100   # should be 20

var health_power_up_gain = 5

# Health and damage
var max_health = 10
var player1_health := 10:
	set(value):
		player1_health = value
		_quit_if_match_over()
var player2_health := 10:
	set(value):
		player2_health = value
		_quit_if_match_over()
var ball_damage := 1
var projectil_damage := 2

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
var ball_shot_cooldown := 5.0
var ball_medium_shot_chance := 0.7
var ball_large_launch_shake_strength := 28.0
# Bounce targets measured from the floor to the top of the ball.
var ball_large_floor_bounce_height := 500.0
var ball_medium_floor_bounce_height := 400.0
var ball_small_floor_bounce_height := 325.0
var ball_max_bounce_horizontal_speed := 240.0
var ball_large_size_multiplier := 1.06
var ball_medium_size_multiplier := 1.6016
var ball_small_size_multiplier := 2.812

var ball_split_scale := 0.5
var ball_min_size := 0.25
var ball_base_radius := 50
var ball_base_sprite_scale := Vector2(0.6, 0.6)


var projectile_speed = 8
var shoot_timer_time = 2
var dash_time = 0.05
var dash_cooldown = 3


func _ready() -> void:
	_quit_if_match_over()


func _quit_if_match_over() -> void:
	if is_inside_tree() and (player1_health <= 0 or player2_health <= 0):
		get_tree().quit()
