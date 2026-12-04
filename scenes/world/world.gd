extends Node2D

const BALL_SCENE := preload("res://scenes/ball/ball.tscn")


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.projectile_despawned.connect(func(pos):
		var rand = randi_range(1, 100)
		
		if rand <= GlobalGame.power_up_chance:
			var type = GlobalGame.power_ups.pick_random()
			spawn_power_up(pos, type)
	)
	Signals.spawn_projectile.connect(func(pos):
		var p = Scenes.projectile.instantiate()
		p.set_xy(pos.x, pos.y)
		add_child(p)
	)
	
	Signals.ball_fired.connect(_on_ceiling_player_ball_fired)


func _on_ceiling_player_ball_fired(spawn_position: Vector2, direction: Vector2) -> void:
	var ball := BALL_SCENE.instantiate() as RigidBody2D
	ball.position = to_local(spawn_position)
	var ball_shape := ball.get_node("CollisionShape2D").shape as CircleShape2D
	var left_edge := to_local($leftWall/CollisionShape2D.global_position).x
	var right_edge := to_local($rightWall/CollisionShape2D.global_position).x
	ball.position.x = clampf(ball.position.x, left_edge + ball_shape.radius, right_edge - ball_shape.radius)
	ball.add_collision_exception_with($CeilingPlayer)
	ball.linear_velocity = direction * GlobalGame.ball_launch_speed
	add_child(ball)

func spawn_power_up(pos, power_up_type):
	var p = Scenes.power_up.instantiate()
	power_up_type.set_type(power_up_type)
