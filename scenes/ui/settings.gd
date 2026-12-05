extends Control

const SPEAKER_OFF := preload("res://assets/icons/speaker_off.png")
const MUSIC_OFF := preload("res://assets/icons/music_off.png")

func _ready() -> void:
	_setup_mute_button(%SoundEffectsButton, %SoundEffectsIcon, &"SFX", SPEAKER_OFF)
	_setup_mute_button(%MusicButton, %MusicIcon, &"Music", MUSIC_OFF)

func _setup_mute_button(button: Button, icon: TextureRect, bus_name: StringName, off_texture: Texture2D) -> void:
	var on_texture := icon.texture
	var bus_index := AudioServer.get_bus_index(bus_name)
	var muted := bus_index >= 0 and AudioServer.is_bus_mute(bus_index)
	button.set_pressed_no_signal(muted)
	_update_audio_icon(muted, button, icon, on_texture, off_texture)
	button.toggled.connect(func(is_muted: bool) -> void:
		if bus_index >= 0:
			AudioServer.set_bus_mute(bus_index, is_muted)
		_update_audio_icon(is_muted, button, icon, on_texture, off_texture)
	)

func _update_audio_icon(muted: bool, button: Button, icon: TextureRect, on_texture: Texture2D, off_texture: Texture2D) -> void:
	icon.texture = off_texture if muted else on_texture
	button.tooltip_text = "Off" if muted else "On"

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
