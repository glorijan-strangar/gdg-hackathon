extends RigidBody2D

var floor_bounces := 0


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
