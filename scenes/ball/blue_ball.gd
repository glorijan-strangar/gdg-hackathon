extends "res://scenes/ball/ball.gd"

@export var blue_skin: Texture2D


func _ready() -> void:
	size_factor = GlobalGame.ball_min_size
	super._ready()
	var ceiling := get_node_or_null("../floor2") as PhysicsBody2D
	if is_instance_valid(ceiling):
		add_collision_exception_with(ceiling)
	var sprite := $Sprite2D as Sprite2D
	sprite.visible = blue_skin != null
	if sprite.visible:
		sprite.texture = blue_skin
		sprite.self_modulate = Color.WHITE


func _draw() -> void:
	if blue_skin != null:
		return
	var shape := $CollisionShape2D.shape as CircleShape2D
	draw_circle(Vector2.ZERO, shape.radius, Color("#183a68"), true, -1.0, true)
	draw_circle(Vector2.ZERO, shape.radius - 3.0, Color("#42aaff"), true, -1.0, true)
	draw_circle(Vector2(-0.28, -0.32) * shape.radius, shape.radius * 0.22, Color("#c3faff"), true, -1.0, true)


func _on_body_entered(body: Node) -> void:
	if is_queued_for_deletion():
		return
	if body == get_node_or_null("../Player"):
		if body.has_shield:
			body.remove_shield()
			_play_ball_sound.call_deferred(SHIELD_IMPACT_SOUND, "ShieldImpactSound")
		elif not body.is_invincible:
			var damage := GlobalGame.blue_ball_damage
			GlobalGame.player1_health = maxi(0, GlobalGame.player1_health - damage)
			_show_hit_damage.call_deferred(body, damage)
		queue_free()
	elif body == get_node_or_null("../floor"):
		_leave_ice.call_deferred(body.position.y)
		queue_free()


func _leave_ice(floor_y: float) -> void:
	var patch := Polygon2D.new()
	patch.name = "IcePatch"
	patch.add_to_group("blue_ball_ice")
	patch.position = Vector2(position.x, floor_y)
	patch.scale.x = GlobalGame.blue_ball_ice_width / 280.0
	patch.z_index = 1
	patch.color = Color("#76d9f1")
	patch.polygon = PackedVector2Array([
		Vector2(-140, 0), Vector2(-116, -10), Vector2(-74, -8), Vector2(-46, -16),
		Vector2(2, -12), Vector2(49, -17), Vector2(96, -8), Vector2(132, -8),
		Vector2(140, 1), Vector2(103, 12), Vector2(53, 10), Vector2(9, 16),
		Vector2(-56, 9), Vector2(-102, 11)
	])

	var snow := Polygon2D.new()
	snow.color = Color("#ddfbff")
	snow.polygon = PackedVector2Array([
		Vector2(-130, -1), Vector2(-106, -9), Vector2(-74, -8), Vector2(-46, -16),
		Vector2(2, -12), Vector2(49, -17), Vector2(96, -8), Vector2(132, -8),
		Vector2(91, -2), Vector2(52, -6), Vector2(20, 0), Vector2(-28, -6), Vector2(-71, 3)
	])
	patch.add_child(snow)

	for points in [
		[Vector2(-88, 4), Vector2(-55, -3), Vector2(-28, 4)],
		[Vector2(9, 9), Vector2(38, 1), Vector2(72, 5)],
		[Vector2(80, -3), Vector2(100, 2), Vector2(119, -1)]
	]:
		var crack := Line2D.new()
		crack.points = PackedVector2Array(points)
		crack.width = 2.5
		crack.default_color = Color("#3b9ec9")
		patch.add_child(crack)
	get_parent().add_child(patch)

	var lifetime := patch.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	var fade_duration := minf(GlobalGame.blue_ball_ice_duration, 0.4)
	lifetime.tween_interval(GlobalGame.blue_ball_ice_duration - fade_duration)
	lifetime.tween_property(patch, "modulate:a", 0.0, fade_duration)
	lifetime.tween_callback(patch.queue_free)
