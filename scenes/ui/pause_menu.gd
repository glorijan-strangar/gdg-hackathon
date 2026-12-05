extends CanvasLayer

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed(&"ui_cancel") or GlobalGame.winning_player != 0:
		return
	get_viewport().set_input_as_handled()
	if visible:
		_resume()
	elif not get_tree().paused:
		GlobalGame.set_match_paused(true)
		Soundtrack.set_arena_paused(true)
		show()
		%Continue.grab_focus(true)


func _exit_tree() -> void:
	if visible:
		GlobalGame.set_match_paused(false)


func _resume() -> void:
	hide()
	GlobalGame.set_match_paused(false)
	Soundtrack.set_arena_paused(false)


func _rematch() -> void:
	_resume()
	get_tree().reload_current_scene()


func _back_to_menu() -> void:
	_resume()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
