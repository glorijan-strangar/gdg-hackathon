extends Node

const SKIN_PRICE_RSD := 198
const FRONT := preload("res://assets/Front.png")
const BALL := preload("res://assets/ball.png")
const FLOOR_FRAMES := preload("res://assets/devil_floor_frames.tres")
const CEILING_FRAMES := preload("res://assets/player2_unicycle_red_balloon_frames.tres")

# Replace the placeholder preview and both SpriteFrames on each devil independently.
const CATALOG := {
	"devils": {
		"classic": {"name": "Classic Devil", "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
		#"ember": {"name": "Ember Imp", "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
		"clown": {"name": "Clown", "preview": preload("res://assets/skins/clown/Front.png"), "floor": preload("res://assets/skins/clown/floor_frames.tres"), "ceiling": CEILING_FRAMES},
		#"midnight": {"name": "Midnight Hex", "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
		#"royal": {"name": "Royal Fiend", "preview": FRONT, "floor": FLOOR_FRAMES, "ceiling": CEILING_FRAMES},
	}
	#"bubbles": {
		#"classic": {"name": "Classic Bubble", "preview": BALL, "tint": Color.RED},
		#"cherry": {"name": "Cherry Pop", "preview": BALL, "tint": Color.RED},
		#"moon": {"name": "Moon Drop", "preview": BALL, "tint": Color.RED},
	#},
}

var category := "devils"
var owned := {"devils": ["classic", "clown"], "bubbles": ["classic"]}
var equipped := {"devils": "classic", "bubbles": "classic"}

func current(group: String) -> Dictionary:
	return CATALOG[group][equipped[group]]

func select(group: String, id: String) -> void:
	if id not in owned[group]:
		owned[group].append(id)
	equipped[group] = id
