extends Node
## Mémoire du jeu : étape de l'histoire, drapeaux et objets.

enum Etape { PROLOGUE, INSCRIPTION, FORGE, RENCONTRE, GROTTE, VERITE, FIN }

var etape: int = Etape.PROLOGUE
var drapeaux := {}
var objets: Array[String] = []

func _ready() -> void:
	# Touches physiques : WASD correspond à ZQSD sur un clavier AZERTY.
	_action("haut", [KEY_W, KEY_UP])
	_action("bas", [KEY_S, KEY_DOWN])
	_action("gauche", [KEY_A, KEY_LEFT])
	_action("droite", [KEY_D, KEY_RIGHT])
	_action("agir", [KEY_E, KEY_SPACE, KEY_ENTER])

func _action(nom: String, touches: Array) -> void:
	if not InputMap.has_action(nom):
		InputMap.add_action(nom)
	for touche in touches:
		var ev := InputEventKey.new()
		ev.physical_keycode = touche
		InputMap.action_add_event(nom, ev)

func nouvelle_partie() -> void:
	etape = Etape.PROLOGUE
	drapeaux.clear()
	objets.clear()

func ajouter_objet(nom: String) -> void:
	if nom not in objets:
		objets.append(nom)

func changer_scene(chemin: String) -> void:
	get_tree().change_scene_to_file.call_deferred(chemin)

func objectif() -> String:
	match etape:
		Etape.INSCRIPTION: return "Inscris-toi à la guilde : parle à Apinga."
		Etape.FORGE: return "Rejoins la Runeforge des dieux."
		Etape.RENCONTRE:
			if drapeaux.has("marche_conclu"):
				return "Rapporte la pierre bleue de la grotte."
			return "Retourne à la guilde et cherche comment rentrer."
		Etape.GROTTE: return "Rapporte la pierre bleue de la grotte."
		Etape.VERITE: return "Sors de la grotte : Lova t'attend."
	return ""
