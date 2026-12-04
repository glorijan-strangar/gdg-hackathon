extends Area2D

@export var img: ImageTexture = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not img: return
	$Sprite2D.texture = img


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_texture(new_img):
	img = new_img
