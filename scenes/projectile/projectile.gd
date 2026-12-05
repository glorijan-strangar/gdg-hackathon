extends Area2D

var x = 0
var y = 0
var can_move = false
var spent := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	can_move = true
	#x = global_position.x
	#y = global_position.y
	global_position.x = x
	global_position.y = y
	$CollisionShape2D2.shape = RectangleShape2D.new()

	body_entered.connect(_on_body_entered)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if can_move:
		position.y -= GlobalGame.projectile_speed
		#$Line2D.get_point_position(1).y += 1
		#print($Line2D.get_point_position(1))
		$Line2D.set_point_position(1, Vector2($Line2D.get_point_position(1).x, $Line2D.get_point_position(1).y + GlobalGame.projectile_speed))
		$CollisionShape2D2.shape.size.y += GlobalGame.projectile_speed
		$CollisionShape2D2.position.y += GlobalGame.projectile_speed / 2

func set_xy(new_x, new_y):
	x = new_x
	y = new_y
	
	
func _on_body_entered(body: Node2D) -> void:
	if spent:
		return
	
	var hit_ceiling_player := body == get_node_or_null("../CeilingPlayer")
	if hit_ceiling_player or body.is_in_group("ceiling"):
		spent = true
		if hit_ceiling_player:
			GlobalGame.player2_health = maxi(0, GlobalGame.player2_health - GlobalGame.projectil_damage)
		Signals.projectile_despawned.emit(global_position)
		queue_free()
	elif body.is_in_group("ball"):
		spent = true
		$AudioStreamPlayer2D.play()
		Signals.projectile_despawned.emit(global_position)
		Signals.spawn_power_up.emit(global_position)
		body.split()
		queue_free()
