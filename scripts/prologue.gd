extends Control
## Scène 0 : la connexion, dans l'espace blanc.

func _ready() -> void:
	add_child(Art.fond("espace_blanc", Color("e8eaf2")))
	Art.musique("oree")
	var casque := Art.sprite("objets/casque", Vector2(180, 140), Color("777788"), "Casque")
	casque.position += Vector2(640, 280)
	add_child(casque)
	Art.son("connexion")
	await Dialogue.jouer("connexion")
	GameState.etape = GameState.Etape.INSCRIPTION
	GameState.changer_scene("res://scenes/guilde.tscn")
