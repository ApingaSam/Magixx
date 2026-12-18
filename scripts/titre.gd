extends Control

func _ready() -> void:
	add_child(Art.fond("titre", Color("14102a")))
	Art.musique("titre")
	if Art.image("ui/logo"):
		var logo := Art.sprite("ui/logo", Vector2(800, 300), Color.WHITE)
		logo.position += Vector2(640, 230)
		add_child(logo)
	else:
		add_child(Art.texte_centre("La Dernière Pièce", 170, 72, Color(1, 0.84, 0.45), true))
	var jouer := Art.bouton("Jouer", Vector2(500, 450))
	jouer.pressed.connect(func():
		GameState.nouvelle_partie()
		GameState.changer_scene("res://scenes/prologue.tscn"))
	add_child(jouer)
	jouer.grab_focus.call_deferred()
	var quitter := Art.bouton("Quitter", Vector2(500, 520))
	quitter.pressed.connect(func(): get_tree().quit())
	quitter.visible = not OS.has_feature("web")
	add_child(quitter)
