extends Button

var hover_tween: Tween
@onready var resting_scale := scale

func _ready() -> void:
	mouse_entered.connect(_animate_hover.bind(true))
	mouse_exited.connect(_animate_hover.bind(false))

	var normal := get_theme_stylebox("normal").duplicate() as StyleBoxFlat
	normal.bg_color = GlobalUI.BUTTON_COLOR
	normal.border_color = GlobalUI.BUTTON_HIGHLIGHT_COLOR
	add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = GlobalUI.BUTTON_HOVER_COLOR
	add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = GlobalUI.BUTTON_HOVER_COLOR
	pressed.shadow_size = 2
	pressed.shadow_offset = Vector2(1, 2)
	add_theme_stylebox_override("pressed", pressed)
	add_theme_stylebox_override("hover_pressed", pressed)

	add_theme_color_override("font_color", GlobalUI.TEXT_COLOR)
	add_theme_color_override("font_hover_color", GlobalUI.SECONDARY_COLOR)
	add_theme_color_override("font_pressed_color", GlobalUI.TEXT_COLOR)
	add_theme_color_override("font_hover_pressed_color", GlobalUI.SECONDARY_COLOR)

func _animate_hover(is_hovered_now: bool) -> void:
	if hover_tween and hover_tween.is_running():
		hover_tween.kill()

	pivot_offset = size * 0.5
	hover_tween = create_tween()
	if is_hovered_now:
		hover_tween.tween_property(self, "scale", resting_scale * 1.05, 0.30) \
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	else:
		hover_tween.tween_property(self, "scale", resting_scale, 0.18) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
