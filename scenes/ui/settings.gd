extends "res://scenes/ui/menu_motion.gd"

const SPEAKER_OFF := preload("res://assets/icons/speaker_off.png")
const MUSIC_OFF := preload("res://assets/icons/music_off.png")
const PANEL_SLIDE_TIME := 0.59
const TITLE_DELAY := 0.18

@onready var title: Label = %Title
@onready var audio_panel: PanelContainer = %AudioPanel

var entering := true
var close_requested := false

func _ready() -> void:
	_setup_mute_button(%SoundEffectsButton, %SoundEffectsIcon, &"SFX", SPEAKER_OFF)
	_setup_mute_button(%MusicButton, %MusicIcon, &"Music", MUSIC_OFF)
	_set_audio_input(false)

	var entry_sides: Dictionary[Control, float] = {audio_panel: 1.0}
	await _menu_entrance(title, entry_sides, PANEL_SLIDE_TIME, TITLE_DELAY)
	if not is_inside_tree():
		return
	entering = false
	if close_requested:
		_close_settings()
	else:
		_set_audio_input(true)


func _set_audio_input(enabled: bool) -> void:
	_set_button_input(%SoundEffectsButton, enabled)
	_set_button_input(%MusicButton, enabled)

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
	if close_requested:
		return
	close_requested = true
	if not entering:
		_close_settings()


func _close_settings() -> void:
	_set_audio_input(false)
	var exit_sides: Dictionary[Control, float] = {audio_panel: -1.0}
	await _menu_exit(title, exit_sides).finished
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
