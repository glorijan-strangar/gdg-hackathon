extends RigidBody2D

var floor_bounces := 0
var size_factor := 1.0

func _ready() -> void:
	add_to_group("balls")

	# Napravi poseban oblik sudara za ovu loptu.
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

		get_parent().add_child(new_ball)
		new_ball.global_position = global_position + Vector2(
		direction.x * GlobalGame.ball_base_radius * size_factor,0)

	queue_free()



func _on_body_entered(body: Node) -> void:
	if body.is_in_group("ball_target"):
		queue_free()
		return

	if not body.is_in_group("floor"):
		return

	floor_bounces += 1
	if floor_bounces >= GlobalGame.ball_max_floor_bounces:
		queue_free()
		return

	var horizontal_limit := GlobalGame.ball_max_bounce_horizontal_speed
	var horizontal_speed := clampf(linear_velocity.x, -horizontal_limit, horizontal_limit)
	var bounce_speed := sqrt(2.0 * get_gravity().y * GlobalGame.ball_floor_bounce_height)
	set_deferred("linear_velocity", Vector2(horizontal_speed, -bounce_speed))
