extends Control

const TITLE_ENTRY_SCALE := Vector2(1.22, 1.22)
const OFFSCREEN_MARGIN := 32.0
const SHAKE_PADDING := 12.0


func _offscreen_x(item: Control, side: float) -> float:
	var edge := get_viewport_rect().end.x + OFFSCREEN_MARGIN if side > 0.0 else -item.size.x - OFFSCREEN_MARGIN
	return edge - (item.global_position.x - item.position.x)


func _offscreen_top(item: Control) -> float:
	return -(item.global_position.y - item.position.y) - item.size.y - OFFSCREEN_MARGIN


func _set_button_input(button: BaseButton, enabled: bool) -> void:
	button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
	button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func _slide_in(item: Control, overshoot: float, entry_time: float) -> Tween:
	var slide := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	slide.tween_property(item, "position:x", overshoot, entry_time).set_trans(Tween.TRANS_CUBIC)
	slide.tween_property(item, "position:x", overshoot * -0.27, 0.11)
	slide.tween_property(item, "position:x", 0.0, 0.11)
	return slide


func _drop_title(title: Control, delay: float) -> Tween:
	title.pivot_offset = title.size * 0.5
	title.position.y = _offscreen_top(title)
	title.scale = TITLE_ENTRY_SCALE
	var drop := create_tween()
	drop.tween_interval(delay)
	drop.tween_callback(title.show)
	drop.tween_property(title, "position:y", 0.0, 0.18).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	drop.parallel().tween_property(title, "scale", Vector2(1.13, 0.86), 0.18)
	drop.tween_callback(_on_title_impact)
	drop.tween_property(title, "scale", Vector2(0.98, 1.04), 0.09).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	drop.tween_property(title, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	return drop


func _on_title_impact() -> void:
	var wall: TextureRect = $BubblePile/WallBackground
	_pad_wall(wall, SHAKE_PADDING)
	var shake := create_tween()
	shake.tween_property(self, "position", Vector2(9, 7), 0.03)
	shake.tween_property(self, "position", Vector2(-7, -4), 0.04)
	shake.tween_property(self, "position", Vector2(4, 3), 0.04)
	shake.tween_property(self, "position", Vector2(-2, -1), 0.04)
	shake.tween_property(self, "position", Vector2.ZERO, 0.05)
	shake.tween_callback(_pad_wall.bind(wall, 0.0))


func _pad_wall(wall: TextureRect, padding: float) -> void:
	wall.offset_left = -padding
	wall.offset_top = -padding
	wall.offset_right = padding
	wall.offset_bottom = padding
