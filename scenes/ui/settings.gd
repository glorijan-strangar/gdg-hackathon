extends Control

func _ready() -> void:
	_setup_mute_button(%SoundEffectsButton, "SFX", "SOUND EFFECTS")
	_setup_mute_button(%MusicButton, "Music", "MUSIC")

func _setup_mute_button(button: Button, bus_name: StringName, category: String) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	var muted := AudioServer.is_bus_mute(bus_index)
	button.set_pressed_no_signal(muted)
	_update_mute_button(muted, button, bus_index, category)
	button.toggled.connect(_update_mute_button.bind(button, bus_index, category))

func _update_mute_button(muted: bool, button: Button, bus_index: int, category: String) -> void:
	AudioServer.set_bus_mute(bus_index, muted)
	var action := "UNMUTE" if muted else "MUTE"
	button.text = "%s %s" % [action, category]

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
