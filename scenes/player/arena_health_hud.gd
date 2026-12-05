extends Node2D

const HIT_DURATION := 0.45
const BAR_SIZE := Vector2(384, 48)
const EDGE_PADDING := Vector2(28, 24)
const SEGMENT_COUNT := 10
const COOLDOWN_RADIUS := 25.0
const BUBBLE_PORTRAIT := preload("res://assets/player2_unicycle_red_balloon.png")
const BUBBLE_HEAD_REGION := Rect2(356, 76, 266, 220)

var dash_timer: Timer
var cooldown_scale_reference: Node2D
var last_health := Vector2i.ZERO
var health_before_hit := Vector2i.ZERO
var hit_remaining := Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	last_health = Vector2i(GlobalGame.player1_health, GlobalGame.player2_health)


func _process(delta: float) -> void:
	var health := Vector2i(GlobalGame.player1_health, GlobalGame.player2_health)
	for index in range(2):
		hit_remaining[index] = move_toward(hit_remaining[index], 0.0, delta)
		if health[index] < last_health[index]:
			hit_remaining[index] = HIT_DURATION
			health_before_hit[index] = last_health[index]
	last_health = health
	queue_redraw()


func _draw() -> void:
	_draw_health_bar(1, EDGE_PADDING)
	_draw_health_bar(0, get_viewport_rect().size - BAR_SIZE - EDGE_PADDING)
	if is_instance_valid(dash_timer):
		_draw_dash_cooldown()


func _draw_dash_cooldown() -> void:
	var player := dash_timer.get_parent() as Node2D
	var center := player.get_global_transform_with_canvas().origin + Vector2(46, -11)
	var indicator_scale := cooldown_scale_reference.get_global_transform_with_canvas().get_scale().abs()
	if center.x + (COOLDOWN_RADIUS + 2.0) * indicator_scale.x > get_viewport_rect().size.x:
		center.x -= 92.0
	draw_set_transform(center, 0.0, indicator_scale)

	var ready := dash_timer.is_stopped()
	var progress := clampf(1.0 - dash_timer.time_left / dash_timer.wait_time, 0.0, 1.0)
	var color := Color("#7cf0aa") if ready else Color("#ffbc68")
	draw_circle(Vector2.ZERO, COOLDOWN_RADIUS, Color("#171c25"), true, -1.0, true)
	draw_arc(Vector2.ZERO, 19.0, 0.0, TAU, 40, Color("#515d6c"), 5.0, true)
	if progress > 0.0:
		var ring_radius := 19.0 if ready else 24.0
		draw_arc(Vector2.ZERO, ring_radius, -PI / 2.0, -PI / 2.0 + TAU * progress, 40, color, 5.0, true)
	var bolt := PackedVector2Array([
		Vector2(3, -13), Vector2(-7, 1), Vector2(-1, 1),
		Vector2(-3, 12), Vector2(8, -3), Vector2(1, -3)
	])
	draw_colored_polygon(bolt, color if ready else Color("#a9907b"))


func _draw_health_bar(index: int, origin: Vector2) -> void:
	var hit := hit_remaining[index] / HIT_DURATION
	var elapsed := HIT_DURATION - hit_remaining[index]
	origin += Vector2(cos(elapsed * 58.0) * 17.0, sin(elapsed * 74.0) * 5.0) * hit

	var palette := [Color("#f25254"), Color("#ff9345"), Color("#ffd35a"), Color("#68d88b")]
	var max_health := maxi(GlobalGame.max_health, 1)
	var health_ratio := clampf(float(last_health[index]) / max_health, 0.0, 1.0)
	var fill_color: Color = palette[maxi(0, ceili(health_ratio * palette.size()) - 1)]
	var player_color := Color("#6ee0a2") if index == 1 else Color("#ff827c")
	var frame_color := Color("#bd996b").lerp(Color("#ff4c57"), hit)
	var panel := Rect2(origin, BAR_SIZE)
	draw_style_box(_panel_style(Color("#151923"), frame_color), panel)

	var badge := Rect2(origin + Vector2(8, 7), Vector2(35, 34))
	draw_style_box(_panel_style(Color("#2b3342"), player_color), badge)
	_draw_head_portrait(index, badge.grow(-3))
	var font := ThemeDB.fallback_font
	var hp := "%d / %d" % [last_health[index], max_health]
	draw_string(font, origin + Vector2(51, 18), hp, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f6f1e5"))

	var track := Rect2(origin + Vector2(51, 23), Vector2(324, 17))
	var segment_width := track.size.x / SEGMENT_COUNT
	var previous_segments := float(health_before_hit[index]) / max_health * SEGMENT_COUNT
	for segment_index in range(SEGMENT_COUNT):
		var segment := Rect2(track.position + Vector2(segment_index * segment_width, 0), Vector2(segment_width - 3, track.size.y))
		draw_rect(segment, Color("#353947"))
		if hit > 0.0 and previous_segments > segment_index:
			var loss_glow := Color("#ff4c57")
			loss_glow.a = hit * 0.82
			draw_rect(segment, loss_glow)
		segment.size.x *= clampf(health_ratio * SEGMENT_COUNT - segment_index, 0.0, 1.0)
		if segment.size.x > 0.0:
			draw_rect(segment, fill_color.lerp(Color("#fff2db"), hit * 0.65))
			draw_rect(Rect2(segment.position, Vector2(segment.size.x, 3)), fill_color.lightened(0.35))


func _draw_head_portrait(index: int, slot: Rect2) -> void:
	var texture: Texture2D = BUBBLE_PORTRAIT
	var region := BUBBLE_HEAD_REGION
	if index == 0:
		var skin := Looks.current("devils")
		var classic: Dictionary = Looks.CATALOG["devils"]["classic"]
		texture = skin.get("preview", classic.preview)
		region = skin.get("head_region", classic.head_region)

	var factor := minf(slot.size.x / region.size.x, slot.size.y / region.size.y)
	var size := region.size * factor
	var target := Rect2(slot.get_center() - size * 0.5, size)
	draw_texture_rect_region(texture, target, region)


func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	style.shadow_color = Color("#101219b0")
	style.shadow_size = 3
	style.shadow_offset = Vector2(0, 3)
	return style
