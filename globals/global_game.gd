extends Node

signal player_damaged(player_number: int, health_lost: int)
signal match_finished(winner: int)

var save_data_path = "user://bubble_vs_trouble.json"

var inventory = {
	"devil_skins": [],
	"ball_skins": [],
	"current_devil_skin": null
}

var power_ups = ["heal", "shield"]
var power_up_chance = 10   # should be 20 or 10

var health_power_up_gain = 2

# Health and damage
const STARTING_HEALTH := 10

var max_health = STARTING_HEALTH
var player1_health := STARTING_HEALTH:
	set(value):
		var lost := mini(player1_health, max_health) - maxi(value, 0)
		player1_health = value
		if lost > 0:
			player_damaged.emit(1, lost)
		_finish_match_if_needed()
var player2_health := STARTING_HEALTH:
	set(value):
		var lost := mini(player2_health, max_health) - maxi(value, 0)
		player2_health = value
		if lost > 0:
			player_damaged.emit(2, lost)
		_finish_match_if_needed()
var ball_damage := 1
var ball_large_damage := 2
var projectil_damage := 2

var winning_player := 0
var match_duration_seconds := 0
var _match_started_at_msec := -1
var _paused_at_msec := -1

# Players and harpoon
var floor_player_move_speed := 300.0
var ceiling_player_move_speed := 300.0

# Ceiling aim
var ball_aim_sweep_period := 4.0
var ball_aim_sweep_angle_degrees := 65.0
var ball_aim_arrow_length := 160.0

# Ball
var ball_launch_speed := 760.0
var ball_spawn_distance := 76.0
var ball_shot_cooldown := 4.0
var ball_medium_shot_chance := 0.7
var blue_ball_shot_cooldown := 10.0
var ceiling_shot_min_interval := 0.5
var blue_ball_damage := 1
var blue_ball_ice_duration := 4.0
var blue_ball_ice_width := 280.0
var blue_ball_ice_slowdown := 0.3
var ball_large_launch_shake_strength := 28.0
# Bounce targets measured from the floor to the top of the ball.
var ball_large_floor_bounce_height := 675.0
var ball_medium_floor_bounce_height := 567.0
var ball_small_floor_bounce_height := 460.6875
var ball_max_bounce_horizontal_speed := 240.0
var ball_large_size_multiplier := 1.06
var ball_medium_size_multiplier := 1.68168
var ball_small_size_multiplier := 2.812

var ball_split_scale := 0.5
var ball_min_size := 0.25
var ball_base_radius := 50
var ball_base_sprite_scale := Vector2(0.6, 0.6)


var projectile_speed = 25
var shoot_timer_time = 2
var dash_time = 0.05
var dash_cooldown = 3

func _ready() -> void:
	load_data()


func start_match() -> void:
	_match_started_at_msec = -1
	_paused_at_msec = -1
	player1_health = max_health
	player2_health = max_health
	winning_player = 0
	match_duration_seconds = 0
	_match_started_at_msec = Time.get_ticks_msec()


func set_match_paused(value: bool) -> void:
	if value and _paused_at_msec < 0:
		_paused_at_msec = Time.get_ticks_msec()
	elif not value and _paused_at_msec >= 0:
		if _match_started_at_msec >= 0:
			_match_started_at_msec += Time.get_ticks_msec() - _paused_at_msec
		_paused_at_msec = -1
	get_tree().paused = value


func _finish_match_if_needed() -> void:
	if _match_started_at_msec < 0 or (player1_health > 0 and player2_health > 0):
		return

	winning_player = 2 if player1_health <= 0 else 1
	match_duration_seconds = floori((Time.get_ticks_msec() - _match_started_at_msec) / 1000.0)
	_match_started_at_msec = -1
	match_finished.emit(winning_player)

func save_data():
	var file = FileAccess.open(save_data_path, FileAccess.WRITE)
	file.store_string(str(inventory))
	print("Saving data...")
	file.close()

func load_data():
	var file = FileAccess.open(save_data_path, FileAccess.READ)
	if not file:
		save_data()
		return
	
	var txt = file.get_as_text()
	var dict = JSON.parse_string(txt)
	inventory = dict
