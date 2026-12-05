@tool
extends Control

const TITLE_ENTRY_SCALE := Vector2(1.22, 1.22)
const OFFSCREEN_MARGIN := 32.0
const SHAKE_PADDING := 12.0
const STRONG_TITLE_IMPACT := 1.9


func _menu_entrance(title: Control, entry_sides: Dictionary[Control, float], slide_time: float, title_delay: float) -> void:
	await _stage_menu_entrance(title, entry_sides)
	if not is_inside_tree():
		return
	var last_slide: Tween
	for item in entry_sides:
		last_slide = _slide_in(item, -entry_sides[item] * 26.0, slide_time)
	await _drop_title(title, title_delay).finished
	if last_slide and last_slide.is_running():
		await last_slide.finished


func _stage_menu_entrance(title: Control, entry_sides: Dictionary[Control, float]) -> void:
	title.hide()
	for item in entry_sides:
		item.hide()

	await get_tree().process_frame
	if not is_inside_tree():
		return
	for item in entry_sides:
		item.position.x = _offscreen_x(item, entry_sides[item])
		item.show()

	await get_tree().process_frame


func _offscreen_x(item: Control, side: float) -> float:
	var edge := get_viewport_rect().end.x + OFFSCREEN_MARGIN if side > 0.0 else -item.size.x - OFFSCREEN_MARGIN
	return edge - (item.global_position.x - item.position.x)


func _offscreen_top(item: Control) -> float:
	return -(item.global_position.y - item.position.y) - item.size.y - OFFSCREEN_MARGIN


func _set_button_input(button: BaseButton, enabled: bool) -> void:
	button.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE
	button.focus_mode = Control.FOCUS_ALL if enabled else Control.FOCUS_NONE


func _slide_in(item: Control, overshoot: float, entry_time: float, delay := 0.0, bounce_time := 0.11) -> Tween:
	var slide := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	slide.tween_interval(delay)
	slide.tween_property(item, "position:x", overshoot, entry_time).set_trans(Tween.TRANS_CUBIC)
	slide.tween_property(item, "position:x", overshoot * -0.27, bounce_time)
	slide.tween_property(item, "position:x", 0.0, bounce_time)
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
	_add_title_landing(drop, title)
	return drop


func _slam_title_from_camera(title: Control, delay: float) -> Tween:
	title.pivot_offset = title.size * 0.5
	title.position = _title_camera_position(title)
	title.scale = _title_camera_scale(title)
	var resting_z := title.z_index
	title.z_index = 5

	var slam := create_tween()
	slam.tween_interval(delay)
	slam.tween_callback(title.show)
	slam.tween_interval(0.025)
	slam.tween_property(title, "scale", Vector2.ONE * 1.58, 0.095).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slam.parallel().tween_property(title, "position", title.position * 0.24, 0.095).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slam.tween_property(title, "scale", Vector2(1.13, 0.86), 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	slam.parallel().tween_property(title, "position", Vector2.ZERO, 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_add_title_landing(slam, title)
	slam.tween_callback(title.set_z_index.bind(resting_z))
	return slam


func _title_camera_position(title: Control) -> Vector2:
	var slot := title.get_parent() as Control
	return get_viewport_rect().get_center() - slot.global_position - title.pivot_offset


func _title_camera_scale(title: Control) -> Vector2:
	var viewport_ratio := get_viewport_rect().size / title.size
	return Vector2.ONE * maxf(viewport_ratio.x, viewport_ratio.y) * 1.5


func _add_title_landing(motion: Tween, title: Control) -> void:
	motion.tween_callback(_on_title_impact)
	motion.tween_property(title, "scale", Vector2(0.98, 1.04), 0.09).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	motion.tween_property(title, "scale", Vector2.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


func _menu_exit(title: Control, exit_sides: Dictionary[Control, float]) -> Tween:
	var motion := create_tween().set_parallel()
	for item in exit_sides:
		motion.tween_property(item, "position:x", -exit_sides[item] * 28.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	motion.chain()
	if title:
		motion.tween_property(title, "position:y", _offscreen_top(title), 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		motion.tween_property(title, "scale", TITLE_ENTRY_SCALE, 0.38)
	for item in exit_sides:
		motion.tween_property(item, "position:x", _offscreen_x(item, exit_sides[item]), 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	return motion


func _on_title_impact() -> void:
	_shake_menu(1.0)


func _shake_menu(strength: float) -> void:
	var wall: TextureRect = $BubblePile/WallBackground
	_pad_wall(wall, SHAKE_PADDING * strength)
	_shake_canvas(self, "position", strength).tween_callback(_pad_wall.bind(wall, 0.0))


func _shake_canvas(target: Node, property: String, strength: float) -> Tween:
	var rest: Vector2 = target.get(property)
	var shake := create_tween()
	shake.tween_property(target, property, rest + Vector2(9, 7) * strength, 0.03)
	shake.tween_property(target, property, rest + Vector2(-7, -4) * strength, 0.04)
	shake.tween_property(target, property, rest + Vector2(4, 3) * strength, 0.04)
	shake.tween_property(target, property, rest + Vector2(-2, -1) * strength, 0.04)
	shake.tween_property(target, property, rest, 0.05)
	return shake


func _pad_wall(wall: TextureRect, padding: float) -> void:
	wall.offset_left = -padding
	wall.offset_top = -padding
	wall.offset_right = padding
	wall.offset_bottom = padding
