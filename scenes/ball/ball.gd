extends RigidBody2D

const FLOOR_BOUNCE_SPEED := 665.0
const MAX_BOUNCE_HORIZONTAL_SPEED := 240.0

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

	var horizontal_speed := clampf(
		linear_velocity.x, -MAX_BOUNCE_HORIZONTAL_SPEED, MAX_BOUNCE_HORIZONTAL_SPEED
	)
	set_deferred("linear_velocity", Vector2(horizontal_speed, -FLOOR_BOUNCE_SPEED))
