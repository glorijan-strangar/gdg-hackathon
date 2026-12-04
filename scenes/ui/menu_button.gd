extends Button

func _ready() -> void:
	var normal := get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	normal.bg_color = GlobalUI.BUTTON_COLOR
	add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = GlobalUI.BUTTON_HOVER_COLOR
	add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = GlobalUI.BUTTON_HOVER_COLOR
	add_theme_stylebox_override("pressed", pressed)
	add_theme_stylebox_override("hover_pressed", pressed)

	add_theme_color_override("font_color", GlobalUI.TEXT_COLOR)
	add_theme_color_override("font_hover_color", GlobalUI.SECONDARY_COLOR)
	add_theme_color_override("font_pressed_color", GlobalUI.TEXT_COLOR)
	add_theme_color_override("font_hover_pressed_color", GlobalUI.SECONDARY_COLOR)
