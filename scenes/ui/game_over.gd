extends Control

func _ready() -> void:
	match GlobalGame.winning_player:
		1:
			%Winner.text = "TROUBLE WINS"
			$TroublePose.texture = preload("res://assets/player_2x/trouble_win.png")
			$BubblePose.texture = preload("res://assets/player_2x/bubble_loss.png")
		2:
			%Winner.text = "BUBBLE WINS"
			$TroublePose.texture = preload("res://assets/player_2x/trouble_loss.png")
			$BubblePose.texture = preload("res://assets/player_2x/bubble_win.png")

	var seconds := GlobalGame.match_duration_seconds
	var minutes := floori(seconds / 60.0)
	%MatchDuration.text = "DURATION %02d:%02d" % [minutes, seconds % 60]

func _on_back_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
