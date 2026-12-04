extends CharacterBody2D

@onready var shoot_timer = $ShootTimer
@onready var dash_timer = $DashTimer

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

var x
var y
var dash_multiplier = 1
var can_dash = true
var is_invincible = false

var can_shoot = true

func _ready() -> void:
	add_to_group("player1")
	Signals.projectile_despawned.connect(func(pos):
		can_shoot = true
	)
	dash_timer.wait_time = GlobalGame.dash_cooldown
	dash_timer.timeout.connect(func():
		can_dash = true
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
	if direction:
		velocity.x = direction * SPEED * dash_multiplier
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	if dash_multiplier > 1:
		dash_multiplier -= GlobalGame.dash_time
		dash_multiplier = clamp(dash_multiplier, 1, 3)
	else:
		set_invincibility(false)
	
	if Input.is_action_just_pressed("shoot1") and can_shoot:
		Signals.spawn_projectile.emit(global_position)
		can_shoot = false
		shoot_timer.start()
	
	if Input.is_action_just_pressed("dash1") and can_dash:
		set_invincibility(true)
		dash_multiplier = 3
		can_dash = false
		dash_timer.start()

	move_and_slide()

func set_invincibility(status):
	if status:
		modulate.a = 0.5
		is_invincible = true
	else:
		modulate.a = 1
		is_invincible = false
