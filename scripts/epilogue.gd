extends Control
## Épilogue dans le monde réel, puis écran de fin.

func _ready() -> void:
	add_child(Art.fond("monde_reel", Color("6a7f8f")))
	Art.musique("fin")
	var sabine := Art.sprite("persos/sabine", Vector2(160, 260), Color("b0607a"), "Sabine")
	sabine.position += Vector2(820, 360)
	add_child(sabine)
	await Dialogue.jouer("epilogue")
	GameState.etape = GameState.Etape.FIN
	add_child(Art.rect(Color(0, 0, 0, 0.75), Vector2.ZERO, Vector2(1280, 720)))
	var casque := Art.sprite("objets/casque", Vector2(200, 150), Color("777788"), "Casque")
	casque.position += Vector2(640, 190)
	add_child(casque)
	add_child(Art.texte_centre("Un jour, il retournera chercher Lova.", 310, 30))
	add_child(Art.texte_centre("FIN", 380, 72, Color(1, 0.84, 0.45), true))
	var menu := Art.bouton("Menu principal", Vector2(500, 540))
	menu.pressed.connect(func(): GameState.changer_scene("res://scenes/titre.tscn"))
	add_child(menu)
	menu.grab_focus.call_deferred()
