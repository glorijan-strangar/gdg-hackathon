extends AudioStreamPlayer

const HOVER_SOUND := preload("res://assets/sounds/ui_hover.wav")
const CLICK_SOUND := preload("res://assets/sounds/ui_click.wav")


func _ready() -> void:
	bus = &"SFX"
	volume_db = -8.0
	get_tree().node_added.connect(_connect_button)


func _connect_button(node: Node) -> void:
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
