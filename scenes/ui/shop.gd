extends "res://scenes/ui/menu_motion.gd"

const CARD := preload("res://scenes/ui/look_card.tscn")
const PANEL_SLIDE_TIME := 0.59
const TITLE_DELAY := 0.18

@export var selecting_skin := false
@onready var cards: HBoxContainer = %Cards
@onready var title: Label = %Title
@onready var card_scroll: ScrollContainer = %Scroll

var entering := true
var next_scene := ""

func _ready() -> void:
	PaymentClient.purchase_finished.connect(_on_purchase_finished)
	%Close.pressed.connect(_back)
	if selecting_skin:
		title.text = Looks.category.to_upper()
		for id in Looks.CATALOG[Looks.category]:
			var skin: Dictionary = Looks.CATALOG[Looks.category][id]
			var card := _add_card(skin.name.to_upper(), skin.preview)
			card.name = id
			card.get_node("Column/Price").text = "INCLUDED" if id == "classic" else "%d RSD" % Looks.SKIN_PRICE_RSD
			if id in GlobalGame.inventory.get("devil_skins"):
				card.get_node("Column/Price").text = ""
			card.get_node("Column/Action").pressed.connect(_on_action.bind(id))
		_refresh_actions()
	else:
		for group in Looks.CATALOG:
			var card := _add_card(group.to_upper(), Looks.current(group).preview)
			card.custom_minimum_size.x = 304
			card.get_node("Column/Price").hide()
			var action: Button = card.get_node("Column/Action")
			action.text = "CHANGE"
			action.pressed.connect(_open_category.bind(group))

	_set_card_input(false)
	var entry_sides: Dictionary[Control, float] = {card_scroll: 1.0}
	await _menu_entrance(title, entry_sides, PANEL_SLIDE_TIME, TITLE_DELAY)
	if not is_inside_tree():
		return
	entering = false
	if next_scene.is_empty():
		_set_card_input(true)
	else:
		_leave_shop()


func _set_card_input(enabled: bool) -> void:
	for card in cards.get_children():
		_set_button_input(card.get_node("Column/Action"), enabled)


func _add_card(title: String, texture: Texture2D) -> PanelContainer:
	var card := CARD.instantiate() as PanelContainer
	card.get_node("Column/Name").text = title
	card.get_node("Column/Preview").texture = texture
	cards.add_child(card)
	card.name = title
	return card

func _refresh_actions() -> void:
	var group := Looks.category
	for card in cards.get_children():
		var id := String(card.name)
		var action: Button = card.get_node("Column/Action")
		if id == Looks.equipped[group]:
			action.text = "EQUIPPED"
			action.disabled = true
		#elif id in Looks.owned[group] or id in GlobalGame.inventory.get("devil_skins", []):
			#print("OWNED: ", id)
			#action.text = "EQUIP"
			#action.disabled = false
		elif id == "classic" or id in GlobalGame.inventory.get("devil_skins", []):
			action.text = "EQUIP"
			action.disabled = false
		else:
			action.text = "PURCHASE"
			action.disabled = false

func _on_action(id: String) -> void:
	if entering or not next_scene.is_empty():
		return
	var group := Looks.category

	#if id in Looks.owned[group] or id in GlobalGame.inventory.get("devil_skins", []):
	#if id in Looks.owned[group] or id in GlobalGame.inventory.get("devil_skins", []):
	if id == "classic" or id in GlobalGame.inventory.get("devil_skins", []):
		GlobalGame.inventory["current_devil_skin"] = id
		Looks.select(group, id)
		GlobalGame.save_data()
		_refresh_actions()
	#elif group == "devils" and id == "ember":
		#PaymentClient.buy_skin("skin1", group, id)
	elif group == "devils" and id == "clown":
		PaymentClient.buy_skin("skin1", group, id)
	else:
		print("Za sada je povezano samo plaćanje za Clown.")

func _open_category(group: String) -> void:
	if not next_scene.is_empty():
		return
	Looks.category = group
	_request_exit("res://scenes/ui/skin_selection.tscn")

func _back() -> void:
	var path := "res://scenes/ui/shop.tscn" if selecting_skin else "res://scenes/ui/main_menu.tscn"
	_request_exit(path)


func _request_exit(destination: String) -> void:
	if not next_scene.is_empty():
		return
	next_scene = destination
	if not entering:
		_leave_shop()


func _leave_shop() -> void:
	_set_card_input(false)
	%Close.disabled = true
	var exit_sides: Dictionary[Control, float] = {card_scroll: -1.0}
	await _menu_exit(title, exit_sides).finished
	get_tree().change_scene_to_file(next_scene)


func _on_purchase_finished(
	group: String,
	look_id: String,
	success: bool,
	message: String
) -> void:
	print("look id: ",  look_id)
	if success and not look_id in GlobalGame.inventory['devil_skins']:
		GlobalGame.inventory['devil_skins'].append(look_id)
	print(message)
	GlobalGame.save_data()

	if success and selecting_skin and Looks.category == group:
		_refresh_actions()
