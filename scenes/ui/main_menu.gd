extends "res://scenes/ui/menu_motion.gd"

const START_SLIDE_TIME := 0.49
const SHOP_SLIDE_TIME := 0.59
const TITLE_DELAY := 0.55

@onready var start_button: Button = %StartButton
@onready var shop_button: Button = %ShopButton
@onready var title_group: Control = %TitleGroup
@onready var credits: Label = $Credits


func _ready() -> void:
	$ControlsButton.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui/controls/controls.tscn")
	)
	
	title_group.hide()
	credits.hide()
	for button in [start_button, shop_button]:
		button.hide()
		_set_button_input(button, false)

	# Wait for the containers to place the intro slots before measuring the screen edges.
	await get_tree().process_frame
	start_button.position.x = _offscreen_x(start_button, 1.0)
	shop_button.position.x = _offscreen_x(shop_button, -1.0)
	start_button.show()
	shop_button.show()

	await get_tree().process_frame
	_slide_in(start_button, -26.0, START_SLIDE_TIME)
	_slide_in(shop_button, 26.0, SHOP_SLIDE_TIME)
	await _drop_title(title_group, TITLE_DELAY).finished

	for button in [start_button, shop_button]:
		_set_button_input(button, true)


func _on_title_impact() -> void:
	credits.show()
	super._on_title_impact()


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/world/world.tscn")

func _on_shop_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/shop.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/settings.tscn")

func _on_credits_pressed() -> void:
	pass
	#get_tree().change_scene_to_file()
