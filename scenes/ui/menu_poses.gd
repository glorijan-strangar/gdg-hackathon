extends Control

@onready var trouble_pose = $MenuCharacter


func _ready() -> void:
	Signals.update_devil_skin_player1.connect(_update_trouble_pose)
	_update_trouble_pose()


func _update_trouble_pose() -> void:
	trouble_pose.show_skin(Looks.current("devils").get("menu_pose"))
