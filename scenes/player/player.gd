extends CharacterBody2D

@onready var shoot_timer = $ShootTimer
@onready var dash_timer = $DashTimer
@onready var attack_stun = $AttackStun
@onready var shield_before_blinking = $ShieldBeforeBlinking

var has_shield = false

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var x
var y
var dash_multiplier = 1
var can_dash = true
var is_invincible = false
var can_move = true

var can_shoot = true

func _ready() -> void:
	$clown.hide()
	$AnimatedSprite2D.hide()
	if GlobalGame.inventory["current_devil_skin"]:
		if GlobalGame.inventory["current_devil_skin"] == "clown":
			$clown.show()
		else:
			$AnimatedSprite2D.show()
	else:
		$AnimatedSprite2D.show()
	$Shield.hide()
	$AnimatedSprite2D.sprite_frames = Looks.current("devils").floor
	add_to_group("player1")
	Signals.projectile_despawned.connect(func(pos):
		can_shoot = true
	)
	dash_timer.wait_time = GlobalGame.dash_cooldown
	dash_timer.timeout.connect(func():
		can_dash = true
	)
	attack_stun.timeout.connect(func():
		can_move = true
	)
	shield_before_blinking.timeout.connect(func():
		$ShieldAnimation.play("shield_blink")
	)
	$ShieldAnimation.animation_finished.connect(func(anim):
		remove_shield()
	)
	#shoot_timer.wait_time = GlobalGame.shoot_timer_time
	#shoot_timer.timeout.connect(func():
		#can_shoot = true
	#)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("move_left1", "move_right1")
	if direction and can_move:
		velocity.x = direction * SPEED * dash_multiplier
		if is_on_floor():
			var body_shape := $CollisionShape2D.shape as CircleShape2D
			var feet_half_width := body_shape.radius * absf(global_scale.x) * 0.5
			var ice_contact_distance := GlobalGame.blue_ball_ice_width * 0.5 + feet_half_width
			for ice_patch in get_tree().get_nodes_in_group("blue_ball_ice"):
				if absf(global_position.x - ice_patch.global_position.x) <= ice_contact_distance:
					velocity.x *= 1.0 - GlobalGame.blue_ball_ice_slowdown
					break
		if direction == 1:
			if dash_multiplier <= 1:
				$AnimatedSprite2D.play("walking_right")
			$AnimatedSprite2D.flip_h = false
		elif direction == -1:
			$AnimatedSprite2D.flip_h = true
			if dash_multiplier <= 1:
				$AnimatedSprite2D.play("walking_right")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		#if not $AnimatedSprite2D.is_playing():
		if not can_move:
			$AnimatedSprite2D.play("shooting")
		elif dash_multiplier <= 1:
			$AnimatedSprite2D.play("default")
	
	if dash_multiplier > 1:
		dash_multiplier -= GlobalGame.dash_time
		dash_multiplier = clamp(dash_multiplier, 1, 3)
	elif is_invincible == true:
		set_invincibility(false)
	
	if Input.is_action_just_pressed("shoot1") and can_shoot:
		$AudioStreamPlayer2.play()
		can_move = false
		attack_stun.start()
		Signals.spawn_projectile.emit(global_position)
		can_shoot = false
		shoot_timer.start()
		$AnimatedSprite2D.play("shooting")
	
	if Input.is_action_just_pressed("dash1") and can_dash:
		set_invincibility(true)
		$AnimatedSprite2D.play("dash")
		dash_multiplier = 3
		can_dash = false
		dash_timer.start()

	move_and_slide()

func set_invincibility(status):
	if status:
		modulate.a = 0.5
		is_invincible = true
		set_collision_layer_value(1, false)
		$AnimatedSprite2D.play("dash")
	else:
		modulate.a = 1
		is_invincible = false
		set_collision_layer_value(1, true)
		$AnimatedSprite2D.play("default")

func spawn_shield():
	has_shield = true
	$Shield.show()
	shield_before_blinking.start()

func remove_shield():
	has_shield = false
	$Shield.hide()
	shield_before_blinking.stop()
	$ShieldAnimation.stop()
