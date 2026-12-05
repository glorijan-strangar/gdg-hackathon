extends RigidBody2D

const POP_SOUND := preload("res://assets/sounds/dragon-studio-pop-402324.mp3")
const SHIELD_IMPACT_SOUND := preload("res://assets/sounds/impactGlass_heavy_004.ogg")

var size_factor := 1.0

func _ready() -> void:
	var skin := Looks.current("bubbles")
	$Sprite2D.texture = skin.preview
	$Sprite2D.self_modulate = skin.tint
	add_to_group("balls")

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
	var burst := CPUParticles2D.new()
	burst.name = "BallSplitPop"
	burst.position = position
	burst.z_index = 2
	burst.emitting = false
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 12
	burst.lifetime = 0.24
	burst.spread = 180.0
	burst.gravity = Vector2(0, 110)
	burst.initial_velocity_min = 145.0
	burst.initial_velocity_max = 245.0
	burst.scale_amount_min = 3.0
	burst.scale_amount_max = 6.0
	burst.color_ramp = Gradient.new()
	burst.color_ramp.colors = PackedColorArray([Color("#ffd3cc"), Color("#ff574900")])
	burst.finished.connect(burst.queue_free)

	var ring := Line2D.new()
	ring.width = 3.0
	ring.default_color = Color("#ffc2ab")
	ring.antialiased = true
	ring.closed = true
	for point in range(24):
		ring.add_point(Vector2.from_angle(TAU * point / 24.0) * 24.0)
	burst.add_child(ring)
	get_parent().add_child(burst)
	burst.emitting = true

	var tween := ring.create_tween().set_parallel()
	tween.tween_property(ring, "scale", Vector2(2, 2), 0.17)
	tween.tween_property(ring, "modulate:a", 0.0, 0.17)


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
	var flash_points := PackedVector2Array()
	for point in range(8):
		var tip_length := ball_shape.radius * (0.7 if point % 2 == 0 else 0.2)
		flash_points.append(Vector2.from_angle(TAU * point / 8.0) * tip_length)
	flash.polygon = flash_points
	pop.add_child(flash)

	var tween := pop.create_tween().set_parallel()
	tween.tween_property(flash, "scale", Vector2(1.4, 1.4), 0.09)
	tween.tween_property(flash, "modulate:a", 0.0, 0.09)

	var scrap_colors := [Color("#f05a58"), Color("#ff8580"), Color("#b52e40")]
	for index in range(6):
		var angle := TAU * index / 6.0
		var direction := Vector2.from_angle(angle)
		var scrap := Polygon2D.new()
		scrap.polygon = PackedVector2Array([Vector2(-5, -3), Vector2(6, -2), Vector2(2, 1), Vector2(5, 5), Vector2(-3, 3)])
		scrap.color = scrap_colors[index % scrap_colors.size()]
		scrap.position = direction * ball_shape.radius * 0.36
		scrap.rotation = angle
		pop.add_child(scrap)

		var target := direction * (ball_shape.radius + 18.0) + Vector2(0, 11)
		tween.tween_property(scrap, "position", target, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(scrap, "rotation", angle + 1.2, 0.22)
		tween.tween_property(scrap, "modulate:a", 0.0, 0.14).set_delay(0.08)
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
				_show_hit_damage.call_deferred(body, damage)
				_play_balloon_pop.call_deferred(false)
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


func _show_hit_damage(player: Node, damage: int) -> void:
	if not is_instance_valid(player):
		return

	var damage_label := Label.new()
	damage_label.text = "-%d" % damage
	damage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	damage_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	damage_label.position = Vector2(-40, -105)
	damage_label.size.x = 80
	damage_label.z_index = 2
	damage_label.add_theme_color_override("font_color", Color("#ff4d55"))
	damage_label.add_theme_color_override("font_outline_color", Color("#291117"))
	damage_label.add_theme_constant_override("outline_size", 5)
	damage_label.add_theme_font_size_override("font_size", 34)
	player.add_child(damage_label)

	var tween := damage_label.create_tween().set_parallel()
	tween.tween_property(damage_label, "position:y", -145.0, 0.85)
	tween.tween_property(damage_label, "modulate:a", 0.0, 0.35).set_delay(0.5)
	tween.chain().tween_callback(damage_label.queue_free)
