extends Control

const CARD := preload("res://scenes/ui/look_card.tscn")
@export var selecting_skin := false
@onready var cards: HBoxContainer = %Cards

func _ready() -> void:
	PaymentClient.purchase_finished.connect(_on_purchase_finished)
	%Close.pressed.connect(_back)
	if selecting_skin:
		%Title.text = Looks.category.to_upper()
		for id in Looks.CATALOG[Looks.category]:
			var skin: Dictionary = Looks.CATALOG[Looks.category][id]
			var card := _add_card(skin.name.to_upper(), skin.preview)
			card.name = id
			card.get_node("Column/Price").text = "%d RSD" % Looks.SKIN_PRICE_RSD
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
		if id in GlobalGame.inventory.get("devil_skins"):
			action.text = "EQUIP"
			action.disabled = false
		elif id == Looks.equipped[group]:
			action.text = "EQUIPPED"
			action.disabled = true
		elif id in Looks.owned[group]:
			action.text = "EQUIP"
			action.disabled = false
		else:
			action.text = "PURCHASE"
			action.disabled = false

func _on_action(id: String) -> void:
	var group := Looks.category

	if id in Looks.owned[group]:
		Looks.select(group, id)
		_refresh_actions()
	elif id in GlobalGame.inventory.get("devil_skins"):
		# if has skin
		#Looks.select(group, id)
		GlobalGame.inventory["current_devil_skin"] = id
		Signals.update_devil_skin_player1.emit()
	elif group == "devils" and id == "ember":
		PaymentClient.buy_skin("skin1", group, id)
	else:
		print("Za sada je povezano samo plaćanje za Ember Imp.")

func _open_category(group: String) -> void:
	Looks.category = group
	get_tree().change_scene_to_file("res://scenes/ui/skin_selection.tscn")

func _back() -> void:
	var path := "res://scenes/ui/shop.tscn" if selecting_skin else "res://scenes/ui/main_menu.tscn"
	get_tree().change_scene_to_file(path)
	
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
