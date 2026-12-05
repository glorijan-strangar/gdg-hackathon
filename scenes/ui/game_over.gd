@tool
extends Control

enum Winner { TROUBLE = 1, BUBBLE }

@export var preview_winner: Winner = Winner.TROUBLE:
	set(value):
		preview_winner = value
		if Engine.is_editor_hint() and is_node_ready():
			_show_result(preview_winner)


func _ready() -> void:
	if Engine.is_editor_hint():
		_show_result(preview_winner)
		return

	_show_result(GlobalGame.winning_player)
	if GlobalGame.winning_player == 0:
		$TroubleWinPose.texture = preload("res://assets/player_2x/menu_pose.png")
		$BubbleLossPose.texture = preload("res://assets/player_2x/player2_menu_pose.png")

	var seconds := GlobalGame.match_duration_seconds
	var minutes := floori(seconds / 60.0)
	%MatchDuration.text = "DURATION %02d:%02d" % [minutes, seconds % 60]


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
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
