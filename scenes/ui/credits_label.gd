extends Button

var hovered := false

func _ready() -> void:
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))

func _set_hovered(value: bool) -> void:
	hovered = value
	if hovered:
		add_theme_color_override("font_color", GlobalUI.SECONDARY_COLOR)
	else:
		remove_theme_color_override("font_color")
	queue_redraw()

func _draw() -> void:
	if hovered:
		var underline_y := size.y - 1.0
		draw_line(Vector2(0.0, underline_y), Vector2(size.x, underline_y),
			GlobalUI.SECONDARY_COLOR, 2.0)
