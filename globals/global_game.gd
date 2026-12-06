extends Node

signal player_damaged(player_number: int, health_lost: int)
signal match_finished(winner: int)

var save_data_path = "user://bubble_vs_trouble.json"

var inventory = {
	"devil_skins": ["classic"],
	"ball_skins": [],
	"current_devil_skin": null
}

var power_ups = ["heal", "shield"]
var power_up_chance = 10   # should be 20 or 10

var health_power_up_gain = 2
var ceiling_heal_spawn_interval := 25.0
var ceiling_heal_lifetime := 6.0
var ceiling_heal_blink_duration := 2.0

# Health and damage
const STARTING_HEALTH := 10
const PLAYER1_HIT_SOUND := preload("res://assets/sounds/getting_hit_player1.mp3")
const PLAYER2_HIT_SOUND := preload("res://assets/sounds/getting_hit_player2.mp3")

var max_health = STARTING_HEALTH
var player1_health := STARTING_HEALTH:
	set(value):
		var lost := mini(player1_health, max_health) - maxi(value, 0)
		player1_health = value
		if lost > 0:

			if _match_started_at_msec >= 0:
				play_match_sound.call_deferred(PLAYER1_HIT_SOUND)


			player_damaged.emit(1, lost)
		_finish_match_if_needed()
var player2_health := STARTING_HEALTH:
	set(value):
		var lost := mini(player2_health, max_health) - maxi(value, 0)
		player2_health = value
		if lost > 0:

			if _match_started_at_msec >= 0:
				play_match_sound.call_deferred(PLAYER2_HIT_SOUND)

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
#var ball_large_size_multiplier := 1.06
#var ball_medium_size_multiplier := 1.68168
#var ball_small_size_multiplier := 2.812

#var ball_large_size_multiplier := 2
#var ball_medium_size_multiplier := 2.80
#var ball_small_size_multiplier := 3

var ball_large_size_multiplier := 2
var ball_medium_size_multiplier := 3
var ball_small_size_multiplier := 4

var ball_split_scale := 0.5
var ball_min_size := 0.25
var ball_base_radius := 50
var ball_base_sprite_scale := Vector2(0.6, 0.6)


var projectile_speed = 25
var shoot_timer_time = 2
var dash_time = 0.05
var dash_cooldown = 3


@onready var match_sound_player := AudioStreamPlayer.new()


func _ready() -> void:
	load_data()
	match_sound_player.process_mode = Node.PROCESS_MODE_ALWAYS
	match_sound_player.bus = &"SFX"
	match_sound_player.volume_db = -8.0
	add_child(match_sound_player)
	var menu_sounds := preload("res://scenes/ui/menu_sounds.gd").new()
	menu_sounds.name = "MenuSounds"
	menu_sounds.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_sounds)


func play_match_sound(sound: AudioStream) -> void:
	match_sound_player.stream = sound
	match_sound_player.play()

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

	if file == null:
		return


	file.store_string(JSON.stringify(inventory))
	print("Saving data...")
	file.close()

func load_data():
	var file = FileAccess.open(save_data_path, FileAccess.READ)
	if not file:
		save_data()
		return


	var txt = file.get_as_text()
	# Older saves used Godot's <null> spelling for an unequipped skin.
	var saved: Variant = JSON.parse_string(txt.replace("<null>", "null"))
	if saved is Dictionary:
		inventory.merge(saved, true)

	var equipped_skin = inventory.get("current_devil_skin")
	if equipped_skin is String and Looks.CATALOG["devils"].has(equipped_skin):
		Looks.select("devils", equipped_skin)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("fullscreen"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED	)
