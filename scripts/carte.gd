extends Control
## Carte reliant les 3 lieux, avec passages verrouillés selon l'histoire.

func _ready() -> void:
	add_child(Art.fond("carte", Color("2f3b2f")))
	Art.musique("carte")
	add_child(Art.texte_centre("Aetheria", 40, 48, Color(1, 0.84, 0.45), true))
	add_child(Art.texte_centre(GameState.objectif(), 120, 24))
	var e: int = GameState.etape
	var E := GameState.Etape
	_lieu("La guilde", "guilde", Vector2(140, 380), true)
	_lieu("Runeforge des dieux", "forge", Vector2(500, 240), e == E.FORGE or e >= E.RENCONTRE)
	_lieu("La grotte", "grotte", Vector2(860, 420), e == E.GROTTE)

func _lieu(nom: String, scene: String, position_: Vector2, ouvert: bool) -> void:
	var b := Art.bouton(nom if ouvert else nom + " 🔒", position_, Vector2(280, 90))
	b.disabled = not ouvert
	b.pressed.connect(func(): GameState.changer_scene("res://scenes/%s.tscn" % scene))
	add_child(b)
