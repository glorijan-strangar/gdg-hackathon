extends Node2D

const BALL_SCENE := preload("res://scenes/ball/ball.tscn")
const DAMAGE_FLASH := preload("res://scenes/player/damage_flash.gdshader")
const DAMAGE_FONT := preload("res://assets/fonts/Blackbold.ttf")
const KNOCKOUT_FRAMES := preload("res://assets/player_2x/knockout_frames.tres")
const MENU_TITLE := preload("res://scenes/ui/menu_title.tscn")
const FIGHT_INTRO := preload("res://scenes/ui/fight_intro.tscn")
const CARPET_FOOTSTEPS := preload("res://scenes/player/carpet_footsteps.gd")
const KNOCKOUT_HOLD_TIME := 0.55
const WINNER_TITLE_DROP_TIME := 0.45
const WINNER_TITLE_HOLD_TIME := 1.70

var damage_flashes: Dictionary[int, Tween] = {}
var knockout_active := false
var fight_intro_active := true

func _enter_tree() -> void:
	GlobalGame.start_match()
	GlobalGame.set_match_paused(true)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalGame.player_damaged.connect(_show_damage_feedback, CONNECT_DEFERRED)
	GlobalGame.match_finished.connect(_play_match_end, CONNECT_DEFERRED)
	Signals.spawn_power_up.connect(func(pos):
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
	Signals.blue_ball_fired.connect(_on_ceiling_player_ball_fired.bind(true))

	var footsteps := CARPET_FOOTSTEPS.new()
	footsteps.name = "CarpetFootsteps"
	$Player.add_child(footsteps)

	var intro := FIGHT_INTRO.instantiate()
	add_child(intro)
	var overlay = intro.get_node("Overlay")
	overlay.fight_started.connect(_unlock_fight)
	overlay.play($Camera2D)


func _unlock_fight() -> void:
	fight_intro_active = false
	GlobalGame.set_match_paused(false)


func _exit_tree() -> void:
	if fight_intro_active:
		GlobalGame.set_match_paused(false)
	elif knockout_active:
		get_tree().paused = false


func _play_match_end(winner: int) -> void:
	var tree := get_tree()
	knockout_active = true
	Soundtrack.stop_backing()
	tree.paused = true
	var bubble_lost := winner == 1
	var player: Node2D = $CeilingPlayer if bubble_lost else $Player
	var sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D")
	var knockout := AnimatedSprite2D.new()
	knockout.name = "Knockout"
	knockout.sprite_frames = KNOCKOUT_FRAMES
	if not bubble_lost and sprite.sprite_frames.has_animation(&"trouble"):
		knockout.sprite_frames = sprite.sprite_frames
	knockout.position = sprite.position
	knockout.scale = sprite.scale
	knockout.flip_h = sprite.flip_h if bubble_lost else false
	knockout.material = sprite.material
	knockout.process_mode = Node.PROCESS_MODE_ALWAYS
	player.add_child(knockout)
	sprite.hide()
	player.queue_redraw()
	knockout.play(&"bubble" if bubble_lost else &"trouble")

	await knockout.animation_finished
	await tree.create_timer(KNOCKOUT_HOLD_TIME).timeout
	await _reveal_winner(winner).finished
	await tree.create_timer(WINNER_TITLE_HOLD_TIME).timeout
	knockout_active = false
	tree.paused = false
	tree.change_scene_to_file("res://scenes/ui/game_over.tscn")


func _reveal_winner(winner: int) -> Tween:
	Soundtrack.play_winner(winner)
	var overlay := CanvasLayer.new()
	overlay.name = "WinnerReveal"
	overlay.layer = 10
	add_child(overlay)

	var title := MENU_TITLE.instantiate() as Label
	title.name = "Title"
	title.text = "TROUBLE WINS" if winner == 1 else "BUBBLE WINS"
	title.add_theme_font_size_override("font_size", 68)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.modulate.a = 0.0
	overlay.add_child(title)
	title.anchor_right = 1.0
	title.anchor_top = 0.37
	title.anchor_bottom = 0.37
	title.offset_left = 0.0
	title.offset_top = -106.0
	title.offset_right = 0.0
	title.offset_bottom = -6.0

	var drop := title.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel()
	drop.tween_property(title, "position:y", title.position.y + 56.0, WINNER_TITLE_DROP_TIME).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	drop.tween_property(title, "modulate:a", 1.0, WINNER_TITLE_DROP_TIME)
	return drop


func _show_damage_feedback(player_number: int, health_lost: int) -> void:
	var player: Node2D = $Player if player_number == 1 else $CeilingPlayer
	var sprite: AnimatedSprite2D = player.get_node("AnimatedSprite2D")
	if damage_flashes.has(player_number):
		damage_flashes[player_number].kill()
	var flash := ShaderMaterial.new()
	flash.shader = DAMAGE_FLASH
	flash.set_shader_parameter("strength", 1.0)
	sprite.material = flash
	var flash_tween := sprite.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	damage_flashes[player_number] = flash_tween
	flash_tween.tween_property(flash, "shader_parameter/strength", 0.0, 0.25)

	var popup := Label.new()
	popup.text = "-%d" % health_lost
	popup.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup.z_index = 4
	popup.add_theme_font_override("font", DAMAGE_FONT)
	popup.add_theme_font_size_override("font_size", 48)
	popup.add_theme_color_override("font_color", Color("#ff6668"))
	popup.add_theme_color_override("font_outline_color", Color("#351422"))
	popup.add_theme_color_override("font_shadow_color", Color("#351422"))
	popup.add_theme_constant_override("outline_size", 10)
	popup.add_theme_constant_override("shadow_offset_y", 5)
	add_child(popup)
	popup.size.x = 120
	var side := -1.0 if randf() < 0.5 else 1.0
	popup.global_position = player.global_position + Vector2(side * 92.0 - popup.size.x * 0.5, -92)

	var rise := popup.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel()
	rise.tween_property(popup, "position:y", popup.position.y - 76.0, 0.75).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	rise.tween_property(popup, "position:x", popup.position.x + side * 50.0, 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	rise.tween_property(popup, "modulate:a", 0.0, 0.25).set_delay(0.50)
	rise.chain().tween_callback(popup.queue_free)


func _on_ceiling_player_ball_fired(spawn_position: Vector2, direction: Vector2, is_blue := false) -> void:
	var ball_scene := preload("res://scenes/ball/blue_ball.tscn") if is_blue else BALL_SCENE
	var ball := ball_scene.instantiate() as RigidBody2D
	var is_medium := not is_blue and randf() < GlobalGame.ball_medium_shot_chance

	ball.position = to_local(spawn_position)
	var radius := GlobalGame.ball_base_radius * GlobalGame.ball_large_size_multiplier
	if is_blue:
		radius = GlobalGame.ball_base_radius * GlobalGame.ball_min_size * GlobalGame.ball_small_size_multiplier
	elif is_medium:
		ball.set_size_factor(GlobalGame.ball_split_scale)
		radius = GlobalGame.ball_base_radius * GlobalGame.ball_split_scale * GlobalGame.ball_medium_size_multiplier
	var left_edge := to_local($leftWall/CollisionShape2D.global_position).x
	var right_edge := to_local($rightWall/CollisionShape2D.global_position).x
	ball.position.x = clampf(ball.position.x, left_edge + radius, right_edge - radius)
	ball.add_collision_exception_with($CeilingPlayer)
	ball.linear_velocity = direction * GlobalGame.ball_launch_speed
	add_child(ball)

	if not is_blue and not is_medium:
		_play_large_ball_launch_effect(ball.position, direction)
		_add_large_ball_fire_trail(ball)


func _add_large_ball_fire_trail(ball: RigidBody2D) -> void:
	var embers := CPUParticles2D.new()
	embers.name = "Embers"
	embers.local_coords = false
	embers.amount = 24
	embers.lifetime = 0.28
	embers.lifetime_randomness = 0.45
	embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	embers.emission_sphere_radius = 27.0
	embers.spread = 180.0
	embers.gravity = Vector2(0, -65)
	embers.initial_velocity_min = 35.0
	embers.initial_velocity_max = 100.0
	embers.scale_amount_min = 2.0
	embers.scale_amount_max = 5.0
	embers.color_ramp = Gradient.new()
	embers.color_ramp.colors = PackedColorArray([Color("#ffd479e6"), Color("#ff572600")])
	embers.z_index = 1
	ball.add_child(embers)

	var smoke_texture := GradientTexture2D.new()
	smoke_texture.width = 34
	smoke_texture.height = 34
	smoke_texture.fill = GradientTexture2D.FILL_RADIAL
	smoke_texture.fill_from = Vector2(0.5, 0.5)
	smoke_texture.fill_to = Vector2(1.0, 0.5)
	smoke_texture.gradient = Gradient.new()
	smoke_texture.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])

	var smoke := CPUParticles2D.new()
	smoke.name = "Smoke"
	smoke.local_coords = false
	smoke.texture = smoke_texture
	smoke.amount = 12
	smoke.lifetime = 0.55
	smoke.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	smoke.emission_sphere_radius = 15.0
	smoke.direction = Vector2.UP
	smoke.spread = 45.0
	smoke.gravity = Vector2(0, -36)
	smoke.initial_velocity_min = 10.0
	smoke.initial_velocity_max = 32.0
	smoke.scale_amount_min = 0.55
	smoke.scale_amount_max = 1.15
	smoke.color_ramp = Gradient.new()
	smoke.color_ramp.colors = PackedColorArray([Color("#66595170"), Color("#66595100")])
	smoke.z_index = -1
	ball.add_child(smoke)


func _play_large_ball_launch_effect(launch_position: Vector2, direction: Vector2) -> void:
	var burst := CPUParticles2D.new()
	burst.position = launch_position
	burst.emitting = false
	burst.one_shot = true
	burst.amount = 14
	burst.lifetime = 0.25
	burst.explosiveness = 1.0
	burst.direction = direction
	burst.spread = 135.0
	burst.gravity = Vector2.ZERO
	burst.initial_velocity_min = 145.0
	burst.initial_velocity_max = 260.0
	burst.scale_amount_min = 3.0
	burst.scale_amount_max = 6.0
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color("#ffda9166"), Color("#ff8c4000")])
	burst.color_ramp = fade
	burst.z_index = 1
	burst.finished.connect(burst.queue_free)
	add_child(burst)
	burst.emitting = true

	var camera := $Camera2D as Camera2D
	var rest_offset := camera.offset
	var shake_offset := direction * GlobalGame.ball_large_launch_shake_strength
	var shake := create_tween()
	shake.tween_property(camera, "offset", rest_offset - shake_offset, 0.035)
	shake.tween_property(camera, "offset", rest_offset + shake_offset * 0.5, 0.045)
	shake.tween_property(camera, "offset", rest_offset, 0.1)

func spawn_power_up(pos, power_up_type):
	var p = Scenes.power_up.instantiate()
	p.set_type(power_up_type)
	call_deferred_thread_group("add_child", p)
	p.call_deferred("set_global_position", pos)
