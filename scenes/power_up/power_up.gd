extends Area2D

@export var img: ImageTexture = null
@export var type = null
@onready var stay_timer = $StayTimer

var stop = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	stay_timer.timeout.connect(func():
		queue_free()
	)
	
	if img:
		$Sprite2D.texture = img
	body_entered.connect(func(body):
		if body.is_in_group("floor"):
			stop = true
			stay_timer.start()
			return
		elif body.is_in_group("player1"):
			# power ups
			if type == "heal":
				GlobalGame.player1_health += GlobalGame.health_power_up_gain
				GlobalGame.player1_health = clamp(GlobalGame.player1_health, 0, GlobalGame.max_health)
				GlobalGame.play_match_sound.call_deferred(preload("res://assets/sounds/heal_pickup.mp3"))
			elif type == "shield":
				body.spawn_shield()
				_play_shield_sound.call_deferred()
			queue_free()
			return
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _play_shield_sound() -> void:
	var sound := AudioStreamPlayer.new()
	sound.name = "ShieldPickupSound"
	sound.stream = preload("res://assets/sounds/shield_sound.mp3")
	sound.bus = &"SFX"
	sound.volume_db = -8.0
	sound.finished.connect(sound.queue_free)
	get_parent().add_child(sound)
	sound.play()


func _process(delta: float) -> void:
	if stop == false:
		position.y += 5

func set_type(new_type):
	type = new_type
	if type == "shield":
		$Sprite2D.scale = Vector2(0.5, 0.5)
	$Sprite2D.texture = Scenes.power_up_images[type]
