extends Node2D

const HIT_DURATION := 0.45
const BAR_SIZE := Vector2(384, 48)
const SEGMENT_COUNT := 10

var arena_ceiling: Node2D
var arena_floor: Node2D
var last_health := Vector2i.ZERO
var health_before_hit := Vector2i.ZERO
var hit_remaining := Vector2.ZERO


func _ready() -> void:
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
	if is_instance_valid(arena_ceiling):
		_draw_health_bar(1, arena_ceiling)
	if is_instance_valid(arena_floor):
		_draw_health_bar(0, arena_floor)


func _draw_health_bar(index: int, boundary: Node2D) -> void:
	var viewport_size := get_viewport_rect().size
	var boundary_position := boundary.get_global_transform_with_canvas().origin
	var y := boundary_position.y - BAR_SIZE.y - 12.0 if index == 1 else boundary_position.y + 12.0
	var origin := Vector2(
		clampf(boundary_position.x - BAR_SIZE.x / 2.0, 22.0, maxf(22.0, viewport_size.x - BAR_SIZE.x - 22.0)),
		clampf(y, 14.0, maxf(14.0, viewport_size.y - BAR_SIZE.y - 14.0))
	)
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
	var font := ThemeDB.fallback_font
	draw_string(font, origin + Vector2(14, 30), "P%d" % (index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, player_color)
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
