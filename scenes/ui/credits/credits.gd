extends Control

var text = "Made with Godot Engine [img=500]res://assets/extras/logo_large_monochrome_dark.svg[/img]" + "\n"

func _ready() -> void:
	$TextureButton.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)
	text +=  Engine.get_license_text()
	text += """
	\nSounds:
		- https://pixabay.com/sound-effects/film-special-effects-classic-punch-impact-352711
		- https://pixabay.com/sound-effects/film-special-effects-ice-walk-23887
		- https://pixabay.com/sound-effects/film-special-effects-real-swish-3-304242
		- https://pixabay.com/sound-effects/film-special-effects-bulletimpact2-442718
		- https://pixabay.com/sound-effects/film-special-effects-heal-up-39285
	\n
	Fonts:
		- https://www.dafont.com/blackbold.font
		- https://www.1001fonts.com/fredoka-one-font.html
	\nAIs:
		- Gemini
		- Codex
	"""
	
	$RichTextLabel.text = text
