extends RigidBody2D

var size_factor := 1.0

func _ready() -> void:
	add_to_group("balls")

	var shape_copy := $CollisionShape2D.shape.duplicate() as CircleShape2D
	shape_copy.radius = GlobalGame.ball_base_radius * size_factor
	$CollisionShape2D.shape = shape_copy

	$Sprite2D.scale = GlobalGame.ball_base_sprite_scale * size_factor


func set_size_factor(new_size: float) -> void:
	size_factor = new_size

func split() -> void:
	if size_factor <= GlobalGame.ball_min_size:
		queue_free()
		return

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
		GlobalGame.player1_health = maxi(0, GlobalGame.player1_health - GlobalGame.ball_damage)
		_show_hit_damage.call_deferred(body)
		queue_free()
		return

	if body != get_node_or_null("../floor"):
		return

	var horizontal_limit := GlobalGame.ball_max_bounce_horizontal_speed
	var horizontal_speed := clampf(linear_velocity.x, -horizontal_limit, horizontal_limit)
	var bounce_speed := sqrt(2.0 * get_gravity().y * GlobalGame.ball_floor_bounce_height)
	set_deferred("linear_velocity", Vector2(horizontal_speed, -bounce_speed))


func _show_hit_damage(player: Node) -> void:
	if not is_instance_valid(player):
		return

	var damage_label := Label.new()
	damage_label.text = "-%d" % GlobalGame.ball_damage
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
