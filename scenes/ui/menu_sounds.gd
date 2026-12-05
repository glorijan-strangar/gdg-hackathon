extends AudioStreamPlayer

const HOVER_SOUND := preload("res://assets/sounds/ui_hover.wav")
const CLICK_SOUND := preload("res://assets/sounds/ui_click.wav")
const MENU_ENTRY_SOUND := preload("res://assets/sounds/wall_slap.mp3")

var menu_entry := AudioStreamPlayer.new()


func _ready() -> void:
	bus = &"SFX"
	volume_db = -8.0
	menu_entry.name = "MainMenuEntrySound"
	menu_entry.stream = MENU_ENTRY_SOUND
	menu_entry.bus = &"SFX"
	add_child(menu_entry)
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node.scene_file_path == "res://scenes/ui/main_menu.tscn":
		menu_entry.play.call_deferred()

	var button := node as BaseButton
	if button == null or button.mouse_entered.is_connected(_play_hover.bind(button)):
		return
	button.mouse_entered.connect(_play_hover.bind(button))
	button.focus_entered.connect(func():
		if not button.is_hovered():
			_play_hover(button)
	)
	button.pressed.connect(func():
		stream = CLICK_SOUND
		play()
	)


func _play_hover(button: BaseButton) -> void:
	if button.disabled or (playing and stream == CLICK_SOUND):
		return
	stream = HOVER_SOUND
	play()
