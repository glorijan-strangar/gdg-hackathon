extends "res://scenes/ui/menu_motion.gd"

signal fight_started

const HOLD_TIME := 1.0

@onready var title: Label = $TitleSlot/Title
@onready var wall_slap: AudioStreamPlayer = $WallSlap

var arena_camera: Camera2D


func play(camera: Camera2D) -> void:
	arena_camera = camera
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await _slam_title_from_camera(title, 0.0).finished
	wall_slap.play()
	await get_tree().create_timer(HOLD_TIME).timeout
	if not is_inside_tree():
		return
	fight_started.emit()
	var exit_sides: Dictionary[Control, float] = {title: -1.0}
	await _menu_exit(null, exit_sides).finished
	hide()
	if wall_slap.playing:
		await wall_slap.finished
	get_parent().queue_free()


func _on_title_impact() -> void:
	_shake_canvas(arena_camera, "offset", STRONG_TITLE_IMPACT)
