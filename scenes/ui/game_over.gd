extends Control

func _ready() -> void:
	if GlobalGame.winning_player > 0:
		%Winner.text = "PLAYER %d WINS" % GlobalGame.winning_player

	var seconds := GlobalGame.match_duration_seconds
	var minutes := floori(seconds / 60.0)
	%MatchDuration.text = "DURATION %02d:%02d" % [minutes, seconds % 60]

func _on_back_to_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
