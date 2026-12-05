extends Node

const MENU := preload("res://assets/sounds/music/menu.ogg")
const ARENA := preload("res://assets/sounds/music/arena.ogg")
const RESULTS := preload("res://assets/sounds/music/results.ogg")
const BUBBLE_WINS := preload("res://assets/sounds/music/bubble_wins.ogg")
const TROUBLE_WINS := preload("res://assets/sounds/music/trouble_wins.ogg")
const MAIN_MENU_SCENE := "res://scenes/ui/main_menu.tscn"

const LOOP_VOLUME_DB := -9.0
const PAUSED_VOLUME_DB := -18.0
const FADE_TIME := 0.22

var backing: AudioStreamPlayer
var backing_fade: Tween
var accent: AudioStreamPlayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	accent = _new_player()
	accent.volume_db = -7.0
	get_tree().scene_changed.connect(_on_scene_changed)


func _new_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = &"Music"
	add_child(player)
	return player


func _on_scene_changed() -> void:
	var path := get_tree().current_scene.scene_file_path
	if path == "res://scenes/world/world.tscn":
		_play_backing(ARENA, true)
	elif path == "res://scenes/ui/game_over.tscn":
		_play_backing(RESULTS)
	elif path == MAIN_MENU_SCENE:
		if backing and backing.stream != MENU:
			stop_backing()
	elif path.begins_with("res://scenes/ui/"):
		play_menu()
	else:
		stop_backing()


func play_menu() -> void:
	_play_backing(MENU)


func _play_backing(track: AudioStream, restart := false) -> void:
	if backing and backing.stream == track and not restart:
		return
	stop_backing()
	backing = _new_player()
	backing.stream = track
	backing.volume_linear = 0.0
	backing.play()
	_fade_backing_to(LOOP_VOLUME_DB)


func _fade_backing_to(db: float) -> void:
	if backing_fade:
		backing_fade.kill()
	backing_fade = backing.create_tween()
	backing_fade.tween_property(backing, "volume_linear", db_to_linear(db), FADE_TIME)


func stop_backing() -> void:
	if not backing:
		return
	if backing_fade:
		backing_fade.kill()
	var fade_out := backing.create_tween()
	fade_out.tween_property(backing, "volume_linear", 0.0, FADE_TIME)
	fade_out.tween_callback(backing.queue_free)
	backing = null


func set_arena_paused(paused: bool) -> void:
	if backing and backing.stream == ARENA:
		_fade_backing_to(PAUSED_VOLUME_DB if paused else LOOP_VOLUME_DB)


func play_winner(winner: int) -> void:
	accent.stream = TROUBLE_WINS if winner == 1 else BUBBLE_WINS
	accent.play()
