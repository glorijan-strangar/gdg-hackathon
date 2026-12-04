extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Signals.spawn_projectile.connect(func(pos):
		var p = Scenes.projectile.instantiate()
		p.set_xy(pos.x, pos.y)
		add_child(p)
	)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
