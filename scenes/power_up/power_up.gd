extends Area2D

@export var img: ImageTexture = null
@export var type = null

var stop = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if img:
		$Sprite2D.texture = img
	body_entered.connect(func(body):
		if body.is_in_group("floor"):
			stop = true
			queue_free()
			return
		elif body.is_in_group("player1"):
			# power ups
			if type == "heal":
				GlobalGame.player1_health += GlobalGame.health_power_up_gain
				GlobalGame.player1_health = clamp(GlobalGame.player1_health, 0, GlobalGame.max_health)
			elif type == "shield":
				body.spawn_shield()
			queue_free()
			return
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if stop == false:
		position.y += 5

func set_type(new_type):
	type = new_type
	if type == "shield":
		$Sprite2D.scale = Vector2(0.5, 0.5)
	$Sprite2D.texture = Scenes.power_up_images[type]
