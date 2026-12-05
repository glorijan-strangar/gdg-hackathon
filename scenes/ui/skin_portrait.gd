extends TextureRect

@export var classic_bounds: Rect2
@export var clown_bounds: Rect2

@onready var classic_texture: Texture2D = texture
var skin_portrait: TextureRect


func show_skin(skin_texture: Texture2D) -> void:
	if not skin_portrait:
		skin_portrait = TextureRect.new()
		skin_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		skin_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		add_child(skin_portrait)
		resized.connect(_fit_skin)
	skin_portrait.texture = skin_texture
	texture = null if skin_texture else classic_texture
	_fit_skin()


func _fit_skin() -> void:
	if not skin_portrait.texture:
		return
	var original_size := classic_texture.get_size()
	var fit := minf(size.x / original_size.x, size.y / original_size.y)
	var origin := (size - original_size * fit) / 2.0
	var scale_to_bounds := classic_bounds.size * fit / clown_bounds.size
	skin_portrait.size = skin_portrait.texture.get_size() * scale_to_bounds
	skin_portrait.position = origin + classic_bounds.position * fit - clown_bounds.position * scale_to_bounds
