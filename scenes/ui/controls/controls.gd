extends "res://scenes/ui/menu_motion.gd"

@onready var title: Label = %Title
@onready var tips_panel: PanelContainer = %TipsPanel

var entering := true
var close_requested := false


func _ready() -> void:
	var entry_sides: Dictionary[Control, float] = {tips_panel: 1.0}
	await _menu_entrance(title, entry_sides, 0.59, 0.18)
	if not is_inside_tree():
		return
	entering = false
	if close_requested:
		_close_controls()


func _on_back_pressed() -> void:
	if close_requested:
		return
	close_requested = true
	if not entering:
		_close_controls()


func _close_controls() -> void:
	_set_button_input($CloseButton, false)
	var exit_sides: Dictionary[Control, float] = {tips_panel: -1.0}
	await _menu_exit(title, exit_sides).finished
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
