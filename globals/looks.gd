extends Node

const SAVE_PATH := "user://looks.cfg"
const STARTING_COINS := 700
const FRONT := preload("res://assets/player_2x/Front.png")
const BALL := preload("res://assets/ball.png")
const FLOOR_FRAMES := preload("res://assets/devil_floor_frames.tres")
const CEILING_FRAMES := preload("res://assets/player2_unicycle_red_balloon_frames.tres")

# Replace the placeholder preview and both SpriteFrames on each devil independently.
const CATALOG := {
	"devils": {
		"classic": {"name": "Classic Devil", "price": 0, "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
		"ember": {"name": "Ember Imp", "price": 100, "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
		"midnight": {"name": "Midnight Hex", "price": 150, "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
		"royal": {"name": "Royal Fiend", "price": 200, "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
	},
	"bubbles": {
		"classic": {"name": "Classic Bubble", "price": 0, "preview": BALL, "tint": Color.RED},
		"cherry": {"name": "Cherry Pop", "price": 100, "preview": BALL, "tint": Color.RED},
		"moon": {"name": "Moon Drop", "price": 150, "preview": BALL, "tint": Color.RED},
	},
}

var category := "devils"
var coins := STARTING_COINS
var owned := {"devils": ["classic"], "bubbles": ["classic"]}
var equipped := {"devils": "classic", "bubbles": "classic"}

func _ready() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_PATH) != OK:
		return
	coins = maxi(0, int(save.get_value("wallet", "coins", STARTING_COINS)))
	for group in CATALOG:
		var unlocked = save.get_value(group, "owned", [])
		if unlocked is Array:
			for id in CATALOG[group]:
				if id != "classic" and id in unlocked:
					owned[group].append(id)
		var current = save.get_value(group, "equipped", "classic")
		if current in owned[group]:
			equipped[group] = current

func current(group: String) -> Dictionary:
	return CATALOG[group][equipped[group]]

func select(group: String, id: String) -> Error:
	if not CATALOG.has(group) or not CATALOG[group].has(id):
		return ERR_INVALID_PARAMETER
	var unlocked: Array = owned[group].duplicate()
	var cost := 0
	if id not in unlocked:
		cost = CATALOG[group][id].price
		if cost > coins:
			return ERR_UNAVAILABLE
		unlocked.append(id)

	var save := ConfigFile.new()
	save.set_value("wallet", "coins", coins - cost)
	for key in CATALOG:
		save.set_value(key, "owned", unlocked if key == group else owned[key])
		save.set_value(key, "equipped", id if key == group else equipped[key])
	var error := save.save(SAVE_PATH + ".tmp")
	if error == OK:
		error = DirAccess.rename_absolute(SAVE_PATH + ".tmp", SAVE_PATH)
	if error == OK:
		coins -= cost
		owned[group] = unlocked
		equipped[group] = id
	return error
