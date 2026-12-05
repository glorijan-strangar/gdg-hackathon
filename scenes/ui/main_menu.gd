extends "res://scenes/ui/menu_motion.gd"

const START_SLIDE_TIME := 0.49
const SHOP_SLIDE_TIME := 0.59
const TITLE_DELAY := 0.55
const MUSIC_AFTER_IMPACT := 0.19

@onready var start_button: Button = %StartButton
@onready var shop_button: Button = %ShopButton
@onready var title_group: Control = %TitleGroup
@onready var credits: Button = $Credits
@onready var settings_button: TextureButton = $TextureButton

var entering := true
var next_scene := ""


func _ready() -> void:
	$ControlsButton.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui/controls/controls.tscn")
	)
	$Credits.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui/credits/credits.tscn")
	)
	
	title_group.hide()
	credits.hide()
	for button in [start_button, shop_button]:
		button.hide()
		_set_button_input(button, false)

	# Wait for the containers to place the intro slots before measuring the screen edges.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	start_button.position.x = _offscreen_x(start_button, 1.0)
	shop_button.position.x = _offscreen_x(shop_button, -1.0)
	start_button.show()
	shop_button.show()

	await get_tree().process_frame
	if not is_inside_tree():
		return
	_slide_in(start_button, -26.0, START_SLIDE_TIME)
	_slide_in(shop_button, 26.0, SHOP_SLIDE_TIME)
	await _slam_title_from_camera(title_group, TITLE_DELAY).finished

	entering = false
	if next_scene.is_empty():
		for button in [start_button, shop_button]:
			_set_button_input(button, true)
	else:
		_leave_menu()


func _on_title_impact() -> void:
	$LogoWallImpact.play()
	credits.show()
	_shake_menu(STRONG_TITLE_IMPACT)
	var music_entry := create_tween()
	music_entry.tween_interval(MUSIC_AFTER_IMPACT)
	music_entry.tween_callback(Soundtrack.play_menu)


func _on_start_pressed() -> void:
	_request_exit("res://scenes/world/world.tscn")

func _on_shop_pressed() -> void:
	_request_exit("res://scenes/ui/shop.tscn")

func _on_settings_pressed() -> void:
	_request_exit("res://scenes/ui/settings.tscn")


func _request_exit(destination: String) -> void:
	if not next_scene.is_empty():
		return
	next_scene = destination
	if not entering:
		_leave_menu()


func _leave_menu() -> void:
	for button in [start_button, shop_button, settings_button]:
		_set_button_input(button, false)
	credits.hide()
	var exit_sides: Dictionary[Control, float] = {start_button: 1.0, shop_button: -1.0}
	await _menu_exit(title_group, exit_sides).finished
	get_tree().change_scene_to_file(next_scene)
