@tool
extends Control

const BALL := preload("res://assets/ball.png")
# The colored ball occupies this part of the transparent sprite.
const BALL_REGION := Rect2(28, 30, 187, 187)

# Each point marks a peak or saddle (fraction of screen width, fraction of ridge height).
const FAR_RIDGE: Array[Vector2] = [
	Vector2(0.0, 0.50), Vector2(0.08, 0.85), Vector2(0.115, 0.72),
	Vector2(0.18, 1.0), Vector2(0.27, 0.49), Vector2(0.31, 0.56),
	Vector2(0.46, 0.11), Vector2(0.54, 0.10), Vector2(0.64, 0.42),
	Vector2(0.72, 0.81), Vector2(0.79, 0.57), Vector2(0.90, 0.98),
	Vector2(0.96, 0.70), Vector2(1.0, 0.78),
]
const NEAR_RIDGE: Array[Vector2] = [
	Vector2(0.0, 0.84), Vector2(0.055, 0.60), Vector2(0.115, 0.94),
	Vector2(0.22, 0.45), Vector2(0.27, 0.69), Vector2(0.44, 0.11),
	Vector2(0.55, 0.09), Vector2(0.61, 0.34), Vector2(0.67, 0.24),
	Vector2(0.77, 0.85), Vector2(0.84, 0.48), Vector2(0.94, 1.0),
	Vector2(1.0, 0.71),
]

var wall_shadow := GradientTexture2D.new()

func _ready() -> void:
	var falloff := Gradient.new()
	falloff.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	falloff.colors = PackedColorArray([
		Color(0.24, 0.12, 0.15, 0.5),
		Color(0.24, 0.12, 0.15, 0.28),
		Color(0.24, 0.12, 0.15, 0.0),
	])
	wall_shadow.gradient = falloff
	wall_shadow.fill = GradientTexture2D.FILL_RADIAL
	wall_shadow.fill_from = Vector2(0.5, 0.5)
	wall_shadow.fill_to = Vector2(1.0, 0.5)
	resized.connect(queue_redraw)

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return

	var diameter := clampf(minf(size.x / 24.0, size.y / 15.0), 18.0, 58.0)
	_draw_ridge(FAR_RIDGE, size.y * 0.34, diameter * 0.55, Color(0.94, 0.76, 0.76), 813, 0.22)
	_draw_ridge(NEAR_RIDGE, size.y * 0.21, diameter * 0.86, Color.WHITE, 2471)

func _draw_ridge(profile: Array[Vector2], ridge_height: float, diameter: float, color: Color,
		layout_seed: int, left_radius_boost: float = 0.0) -> void:
	var column_spacing := diameter * 0.79
	var row_spacing := diameter * 0.66
	var columns := ceili(size.x / column_spacing) + 2
	var rows := ceili(ridge_height / row_spacing) + 1
	var random := RandomNumberGenerator.new()
	random.seed = layout_seed
	var bubble_bounds: Array[Rect2] = []
	var bubble_tints := PackedColorArray()

	for row in rows:
		for column in columns:
			var stagger := 0.5 * (row % 2)
			var x := (column - 0.5 + stagger + random.randf_range(-0.09, 0.09)) * column_spacing
			var across := clampf(x / size.x, 0.0, 1.0)
			var height := ridge_height * _sample_ridge(profile, across)
			var radius := diameter * random.randf_range(0.46, 0.62)
			# Increase overlap on the back-left slope, tapering into the valley.
			radius *= 1.0 + left_radius_boost * (1.0 - smoothstep(0.38, 0.50, across))
			var y := size.y - height + diameter * 0.5 + row * row_spacing
			y += random.randf_range(-0.10, 0.10) * diameter
			var tint := color.darkened(random.randf_range(0.04, 0.22))
			if y - radius < size.y:
				var bounds := Rect2(Vector2(x - radius, y - radius), Vector2.ONE * radius * 2.0)
				bubble_bounds.append(bounds)
				bubble_tints.append(tint)
				# Cast down and right, away from the highlight painted on the ball.
				var shadow_bounds := bounds.grow(radius * 0.36)
				shadow_bounds.position += Vector2(0.24, 0.34) * radius
				draw_texture_rect(wall_shadow, shadow_bounds, false)

	for i in bubble_bounds.size():
		draw_texture_rect_region(BALL, bubble_bounds[i], BALL_REGION, bubble_tints[i])

func _sample_ridge(profile: Array[Vector2], across: float) -> float:
	for i in range(1, profile.size()):
		var right := profile[i]
		if across <= right.x:
			var left := profile[i - 1]
			return remap(across, left.x, right.x, left.y, right.y)
	return profile[-1].y
