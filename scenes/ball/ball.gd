extends RigidBody2D

const POP_SOUND := preload("res://assets/sounds/dragon-studio-pop-402324.mp3")
const SHIELD_IMPACT_SOUND := preload("res://assets/sounds/impactGlass_heavy_004.ogg")

var size_factor := 1.0

func _ready() -> void:
	#var skin := Looks.current("bubbles")
	#$Sprite2D.texture = skin.preview
	#$Sprite2D.self_modulate = skin.tint
	#add_to_group("balls")

	var size_multiplier := GlobalGame.ball_large_size_multiplier
	if size_factor <= GlobalGame.ball_min_size:
		size_multiplier = GlobalGame.ball_small_size_multiplier
	elif size_factor <= GlobalGame.ball_split_scale:
		size_multiplier = GlobalGame.ball_medium_size_multiplier
	var physical_size_factor := size_factor * size_multiplier

	var shape_copy := $CollisionShape2D.shape.duplicate() as CircleShape2D
	shape_copy.radius = GlobalGame.ball_base_radius * physical_size_factor
	$CollisionShape2D.shape = shape_copy

	$Sprite2D.scale = GlobalGame.ball_base_sprite_scale * physical_size_factor


func set_size_factor(new_size: float) -> void:
	size_factor = new_size

func split() -> void:
	if size_factor <= GlobalGame.ball_min_size:
		if not is_queued_for_deletion():
			_play_balloon_pop.call_deferred()
		queue_free()
		return

	_play_split_pop.call_deferred()
	var new_size := size_factor * GlobalGame.ball_split_scale

	for direction in [Vector2(-1, -1), Vector2(1, -1)]:
		var new_ball := Scenes.ball.instantiate() as RigidBody2D
		new_ball.call("set_size_factor", new_size)

		new_ball.linear_velocity = direction.normalized() * GlobalGame.ball_launch_speed

		var ceiling_player := get_parent().get_node("CeilingPlayer") as PhysicsBody2D
		new_ball.add_collision_exception_with(ceiling_player)

		#get_parent().add_child(new_ball)
		get_parent().call_deferred("add_child", new_ball)
		new_ball.global_position = global_position + Vector2(
		direction.x * GlobalGame.ball_base_radius * size_factor,0)

	queue_free()


func _play_split_pop() -> void:
	_play_ball_sound(POP_SOUND, "BalloonPopSound")
	var radius := ($CollisionShape2D.shape as CircleShape2D).radius
	var burst := CPUParticles2D.new()
	burst.name = "BallSplitPop"
	burst.position = position
	burst.z_index = 2
	burst.emitting = false
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 26
	burst.lifetime = 0.38
	burst.spread = 180.0
	burst.gravity = Vector2(0, 110)
	burst.initial_velocity_min = 165.0
	burst.initial_velocity_max = 340.0
	burst.scale_amount_min = 4.0
	burst.scale_amount_max = 9.0
	burst.color_ramp = Gradient.new()
	burst.color_ramp.colors = PackedColorArray([Color("#fff4bd"), Color("#ff9948"), Color("#ff574900")])
	burst.finished.connect(burst.queue_free)

	var ring := Line2D.new()
	ring.width = 5.0
	ring.default_color = Color("#fff1a8")
	ring.antialiased = true
	ring.closed = true
	for point in range(24):
		ring.add_point(Vector2.from_angle(TAU * point / 24.0) * radius * 0.65)
	burst.add_child(ring)
	get_parent().add_child(burst)
	burst.emitting = true

	var tween := ring.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(ring, "scale", Vector2(2.4, 2.4), 0.27)
	tween.tween_property(ring, "modulate:a", 0.0, 0.27)

	for side in [-1.0, 1.0]:
		var direction := Vector2(side, -1.0).normalized()
		for index in range(3):
			var streak_direction := direction.rotated((index - 1) * 0.24)
			var streak := Line2D.new()
			streak.width = 4.0
			streak.antialiased = true
			streak.default_color = Color("#ffe39a") if index == 1 else Color("#ff9e57")
			streak.points = PackedVector2Array([
				streak_direction * radius * 0.15,
				streak_direction * radius * (0.82 if index == 1 else 0.58)
			])
			burst.add_child(streak)
			tween.tween_property(streak, "position", streak_direction * radius * 1.7, 0.24)
			tween.tween_property(streak, "modulate:a", 0.0, 0.18).set_delay(0.06)


func _play_balloon_pop(with_sound := true) -> void:
	if with_sound:
		_play_ball_sound(POP_SOUND, "BalloonPopSound")
	var pop := Node2D.new()
	pop.name = "BalloonPop"
	pop.position = position
	pop.z_index = 2
	get_parent().add_child(pop)

	var ball_shape := $CollisionShape2D.shape as CircleShape2D
	var flash := Polygon2D.new()
	flash.color = Color("#fff1dc")
	flash.antialiased = true
	var flash_points := PackedVector2Array()
	for point in range(12):
		var tip_length := ball_shape.radius * (0.96 if point % 2 == 0 else 0.23)
		flash_points.append(Vector2.from_angle(TAU * point / 12.0) * tip_length)
	flash.polygon = flash_points
	pop.add_child(flash)

	var tween := pop.create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector2(1.5, 1.5), 0.11)
	tween.tween_property(flash, "modulate:a", 0.0, 0.09).set_delay(0.02)

	var scrap_colors := [Color("#f05a58"), Color("#ff9e93"), Color("#b52e40"), Color("#ffe0b8")]
	for index in range(12):
		var angle := TAU * index / 12.0 + randf_range(-0.13, 0.13)
		var direction := Vector2.from_angle(angle)
		var scrap := Polygon2D.new()
		scrap.polygon = PackedVector2Array([Vector2(-5, -3), Vector2(6, -2), Vector2(2, 1), Vector2(5, 5), Vector2(-3, 3)])
		scrap.color = scrap_colors[index % scrap_colors.size()]
		scrap.antialiased = true
		scrap.scale = Vector2.ONE * randf_range(0.75, 1.45)
		scrap.position = direction * ball_shape.radius * 0.36
		scrap.rotation = angle
		pop.add_child(scrap)

		var target := direction * (ball_shape.radius * 1.2 + randf_range(20.0, 48.0)) + Vector2(0, 18)
		tween.tween_property(scrap, "position", target, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(scrap, "rotation", angle + randf_range(-2.5, 2.5), 0.34)
		tween.tween_property(scrap, "scale", Vector2.ZERO, 0.2).set_delay(0.14)
		tween.tween_property(scrap, "modulate:a", 0.0, 0.19).set_delay(0.15)
	tween.chain().tween_callback(pop.queue_free)


func _play_ball_sound(stream: AudioStream, sound_name: String) -> void:
	var sound := AudioStreamPlayer.new()
	sound.name = sound_name
	sound.stream = stream
	sound.bus = &"SFX"
	sound.volume_db = -8.0
	sound.finished.connect(sound.queue_free)
	get_parent().add_child(sound)
	sound.play()


func _enter_tree() -> void:
	can_sleep = false
	continuous_cd = CCD_MODE_CAST_SHAPE
	max_contacts_reported = 8
	contact_monitor = true
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if is_queued_for_deletion():
		return

	if body == get_node_or_null("../Player"):
		var damage := GlobalGame.ball_damage
		if size_factor > GlobalGame.ball_split_scale:
			damage = GlobalGame.ball_large_damage
		if "is_invincible" in body:
			if not body.is_invincible and not body.has_shield:
				GlobalGame.player1_health = maxi(0, GlobalGame.player1_health - damage)

				_play_balloon_pop.call_deferred(false)

				_play_balloon_pop.call_deferred()

				queue_free()
			if body.has_shield:
				body.remove_shield()
				_play_ball_sound.call_deferred(SHIELD_IMPACT_SOUND, "ShieldImpactSound")
				queue_free()
		return

	if body != get_node_or_null("../floor"):
		return

	var horizontal_limit := GlobalGame.ball_max_bounce_horizontal_speed
	var horizontal_speed := clampf(linear_velocity.x, -horizontal_limit, horizontal_limit)
	var bounce_height := GlobalGame.ball_large_floor_bounce_height
	if size_factor <= GlobalGame.ball_min_size:
		bounce_height = GlobalGame.ball_small_floor_bounce_height
	elif size_factor <= GlobalGame.ball_split_scale:
		bounce_height = GlobalGame.ball_medium_floor_bounce_height

	var ball_shape := $CollisionShape2D.shape as CircleShape2D
	var vertical_rise := maxf(0.0, bounce_height - 2.0 * ball_shape.radius)
	var bounce_speed := sqrt(2.0 * get_gravity().y * vertical_rise)
	set_deferred("linear_velocity", Vector2(horizontal_speed, -bounce_speed))
