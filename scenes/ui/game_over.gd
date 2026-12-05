@tool
extends "res://scenes/ui/menu_motion.gd"

enum Winner { TROUBLE = 1, BUBBLE }
const BUTTON_SLIDE_TIME := 0.59
const DETAIL_SLIDE_TIME := 0.17
const DETAIL_BOUNCE_TIME := 0.05

@export var preview_winner: Winner = Winner.TROUBLE:
	set(value):
		preview_winner = value
		if Engine.is_editor_hint() and is_node_ready():
			_show_result(preview_winner)

@onready var title: Label = %Title
@onready var slide_sides: Dictionary[Control, float] = {
	%Winner: -1.0,
	%MatchDuration: 1.0,
	%Rematch: 1.0,
	%BackToMenu: -1.0,
}

var entering := true
var next_scene := ""

func _ready() -> void:
	var title_slot := title.get_parent() as Control
	title_slot.custom_minimum_size = title_slot.custom_minimum_size.max(title.get_combined_minimum_size())
	if Engine.is_editor_hint():
		_show_result(preview_winner)
		return

	_show_result(GlobalGame.winning_player)
	var devil := Looks.current("devils")
	if GlobalGame.winning_player == 0:
		var menu_pose: Texture2D = devil.get("menu_pose")
		if menu_pose:
			$TroubleWinPose.clown_bounds = Rect2(200, 20, 599, 960)
			$TroubleWinPose.show_skin(menu_pose)
		else:
			$TroubleWinPose.texture = preload("res://assets/player_2x/menu_pose.png")
		$BubbleLossPose.texture = preload("res://assets/player_2x/player2_menu_pose.png")
	else:
		$TroubleWinPose.show_skin(devil.get("win_pose"))
		$TroubleLossPose.show_skin(devil.get("loss_pose"))

	var seconds := GlobalGame.match_duration_seconds
	var minutes := floori(seconds / 60.0)
	%MatchDuration.text = "DURATION %02d:%02d" % [minutes, seconds % 60]

	_set_action_input(false)
	await _stage_menu_entrance(title, slide_sides)
	if not is_inside_tree():
		return
	_slam_title_from_camera(title, 0.0)
	_slide_in(%Rematch, -26.0, BUTTON_SLIDE_TIME, 0.25)
	var back_slide := _slide_in(%BackToMenu, 26.0, BUTTON_SLIDE_TIME, 0.35)
	_slide_in(%Winner, 14.0, DETAIL_SLIDE_TIME, 0.40, DETAIL_BOUNCE_TIME)
	_slide_in(%MatchDuration, -14.0, DETAIL_SLIDE_TIME, 0.43, DETAIL_BOUNCE_TIME)
	await back_slide.finished
	if not is_inside_tree():
		return
	entering = false
	if next_scene.is_empty():
		_set_action_input(true)
	else:
		_leave_results()


func _on_title_impact() -> void:
	_shake_menu(STRONG_TITLE_IMPACT)


func _show_result(winner: int) -> void:
	var bubble_won := winner == Winner.BUBBLE
	$TroubleWinPose.visible = not bubble_won
	$TroubleLossPose.visible = bubble_won
	$BubbleWinPose.visible = bubble_won
	$BubbleLossPose.visible = not bubble_won

	match winner:
		Winner.TROUBLE:
			%Winner.text = "TROUBLE WINS"
		Winner.BUBBLE:
			%Winner.text = "BUBBLE WINS"
		_:
			%Winner.text = "PLAYER X WINS"


func _on_back_to_menu_pressed() -> void:
	_request_exit("res://scenes/ui/main_menu.tscn")


func _on_rematch_pressed() -> void:
	_request_exit("res://scenes/world/world.tscn")


func _set_action_input(enabled: bool) -> void:
	_set_button_input(%Rematch, enabled)
	_set_button_input(%BackToMenu, enabled)


func _request_exit(destination: String) -> void:
	if not next_scene.is_empty():
		return
	next_scene = destination
	if not entering:
		_leave_results()


func _leave_results() -> void:
	_set_action_input(false)
	await _menu_exit(title, slide_sides).finished
	get_tree().change_scene_to_file(next_scene)
