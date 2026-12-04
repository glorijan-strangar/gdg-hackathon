extends Area2D

var x = 0
var y = 0
var can_move = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	can_move = true
	#x = global_position.x
	#y = global_position.y
	global_position.x = x
	global_position.y = y


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if can_move:
		position.y -= GlobalGame.projectile_speed

func set_xy(new_x, new_y):
	x = new_x
	y = new_y
