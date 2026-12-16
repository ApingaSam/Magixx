extends Node
## État global du jeu (autoload « GameState »).
## Il mémorise l'avancement : drapeaux, objets, résultats des minijeux.
## Il définit aussi les touches du jeu (voir _creer_actions).

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)

## Drapeaux : petites informations vrai/faux (ex. "parle_rado").
var drapeaux: Dictionary = {}
## Objets collectés, dans l'ordre d'obtention.
var inventaire: Array[String] = []
## Résultats des minijeux : nom -> { "reussi": bool, "score": int }
var minijeux: Dictionary = {}

## Repère (Marker2D) où le joueur apparaît dans la prochaine scène.
var point_arrivee := ""
## Scène à rejoindre à la fin d'un minijeu.
var lieu_retour := ""
## Nom du minijeu en cours (fixé par le lieu avant le lancement).
var minijeu_en_cours := ""

var baton_obtenu := false
var runeforging_reussi := false
var combat_reussi := false
var foret_debloquee := false
var sanctuaire_debloque := false
var quete_terminee := false


func _ready() -> void:
	_creer_actions()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)
	match nom:
		"runeforging_reussi", "minijeu_runeforging_reussi":
			runeforging_reussi = valeur
			foret_debloquee = valeur
		"combat_reussi", "minijeu_combat_corrompu_reussi":
			combat_reussi = valeur
			sanctuaire_debloque = valeur
		"fin_jeu":
			quete_terminee = valeur
			if valeur:
				afficher_fin()


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Objets -----------------------------------------------------------------

func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	if nom == "Bâton magique":
		baton_obtenu = true
	objet_ajoute.emit(nom)


func a_objet(nom: String) -> bool:
	return nom in inventaire


# --- Minijeux ---------------------------------------------------------------

## Appelée par un minijeu à sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le défi est réussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": score}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))
		if nom == "runeforging":
			poser_drapeau("runeforging_reussi")
		elif nom == "combat_corrompu":
			poser_drapeau("combat_reussi")


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""
	baton_obtenu = false
	runeforging_reussi = false
	combat_reussi = false
	foret_debloquee = false
	sanctuaire_debloque = false
	quete_terminee = false


func afficher_fin() -> void:
	var couche := CanvasLayer.new()
	couche.name = "EcranVictoire"
	couche.layer = 80
	get_tree().root.add_child(couche)

	var fond := ColorRect.new()
	fond.color = Color("222E76")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	couche.add_child(fond)

	var boite := VBoxContainer.new()
	boite.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	boite.custom_minimum_size = Vector2(700, 300)
	boite.add_theme_constant_override("separation", 24)
	couche.add_child(boite)

	var titre := Label.new()
	titre.text = "AVENTURE TERMINÉE"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 52)
	titre.add_theme_color_override("font_color", Color("76B729"))
	boite.add_child(titre)

	var texte := Label.new()
	texte.text = "Tu as restauré le Nexus et retrouvé ton chemin vers le monde réel."
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.add_theme_font_size_override("font_size", 26)
	texte.add_theme_color_override("font_color", Color.WHITE)
	boite.add_child(texte)

	var bouton := Button.new()
	bouton.text = "Revenir à la carte"
	bouton.custom_minimum_size = Vector2(260, 55)
	bouton.pressed.connect(func():
		couche.queue_free()
		Transition.aller_vers("res://scenes/carte.tscn")
	)
	boite.add_child(bouton)


## Définit les touches par code : flèches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entrée.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"rune_1": [KEY_1],
		"rune_2": [KEY_2],
		"rune_3": [KEY_3],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
