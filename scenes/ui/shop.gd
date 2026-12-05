extends Control

const CARD := preload("res://scenes/ui/look_card.tscn")
@export var selecting_skin := false
@onready var cards: HBoxContainer = %Cards

func _ready() -> void:
	%Close.pressed.connect(_back)
	%Balance.visible = selecting_skin
	if selecting_skin:
		%Title.text = Looks.category.to_upper()
		for id in Looks.CATALOG[Looks.category]:
			var skin: Dictionary = Looks.CATALOG[Looks.category][id]
			var card := _add_card(skin.name.to_upper(), skin.preview)
			card.name = id
			card.get_node("Column/Price").text = "%d COINS" % skin.price
			card.get_node("Column/Action").pressed.connect(_select.bind(id))
		_refresh_actions()
	else:
		for group in Looks.CATALOG:
			var card := _add_card(group.to_upper(), Looks.current(group).preview)
			card.custom_minimum_size.x = 244
			card.get_node("Column/Price").hide()
			var action: Button = card.get_node("Column/Action")
			action.text = "CHANGE"
			action.pressed.connect(_open_category.bind(group))

func _add_card(title: String, texture: Texture2D) -> PanelContainer:
	var card := CARD.instantiate() as PanelContainer
	card.get_node("Column/Name").text = title
	card.get_node("Column/Preview").texture = texture
	cards.add_child(card)
	return card

func _refresh_actions() -> void:
	var group := Looks.category
	%Balance.text = "%d COINS" % Looks.coins
	for card in cards.get_children():
		var id := String(card.name)
		var action: Button = card.get_node("Column/Action")
		if id == Looks.equipped[group]:
			action.text = "EQUIPPED"
			action.disabled = true
		elif id in Looks.owned[group]:
			action.text = "EQUIP"
			action.disabled = false
		else:
			action.text = "PURCHASE"
			action.disabled = Looks.CATALOG[group][id].price > Looks.coins

func _select(id: String) -> void:
	if Looks.select(Looks.category, id) == OK:
		_refresh_actions()
	else:
		%Balance.text = "Could not save selection"

func _open_category(group: String) -> void:
	Looks.category = group
	get_tree().change_scene_to_file("res://scenes/ui/skin_selection.tscn")

func _back() -> void:
	var path := "res://scenes/ui/shop.tscn" if selecting_skin else "res://scenes/ui/main_menu.tscn"
	get_tree().change_scene_to_file(path)
