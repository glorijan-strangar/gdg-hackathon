extends Sprite2D

const HEAL_SOUND := preload("res://assets/sounds/heal_pickup.mp3")
const ICON_SIZE := 48.0
const PICKUP_DISTANCE := 72.0

var rider: CharacterBody2D
var time_remaining := 0.0


func _ready() -> void:
	texture = Scenes.power_up_images["heal"]
	scale = Vector2.ONE * (ICON_SIZE / maxf(texture.get_width(), texture.get_height()))
	z_index = 4
	hide()
	time_remaining = GlobalGame.ceiling_heal_spawn_interval


func _physics_process(delta: float) -> void:
	time_remaining = maxf(0.0, time_remaining - delta)
	if not visible:
		if is_zero_approx(time_remaining):
			var trim := get_parent() as Sprite2D
			var spawn_range := trim.get_rect().size.x * 0.34
			position.x = randf_range(-spawn_range, spawn_range)
			self_modulate.a = 1.0
			time_remaining = GlobalGame.ceiling_heal_lifetime
			show()
		return

	var collected := is_instance_valid(rider) and absf(rider.global_position.x - global_position.x) <= PICKUP_DISTANCE
	if collected:
		GlobalGame.player2_health = mini(GlobalGame.player2_health + GlobalGame.health_power_up_gain, GlobalGame.max_health)
		GlobalGame.play_match_sound.call_deferred(HEAL_SOUND)
	if collected or is_zero_approx(time_remaining):
		hide()
		time_remaining = GlobalGame.ceiling_heal_spawn_interval
	elif time_remaining <= GlobalGame.ceiling_heal_blink_duration:
		self_modulate.a = 0.66 + 0.34 * cos(TAU * 3.0 * time_remaining)
