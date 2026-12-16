class_name Lieu
extends Node2D
## Scène de base d'un lieu : un écran fixe de 1280 x 720.
## Chaque lieu du jeu est une scène qui utilise ce script.
##
## Le script gère :
##   - les murs autour de l'écran ;
##   - le placement du joueur sur le bon repère à l'arrivée ;
##   - le dialogue d'arrivée (joué une seule fois) ;
##   - le lancement automatique du minijeu à la première arrivée ;
##   - une petite barre d'information (titre du lieu et objets).
##
## Repères attendus dans la scène (noeuds nommés) :
##   Joueur  : instance de joueur.tscn
##   Depart  : Marker2D, position par défaut du joueur
##   Borne   : (facultatif) Interactif pour relancer le minijeu

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
@export var dialogue_arrivee := ""
@export_file("*.tscn") var minijeu_scene := ""
@export var minijeu_nom := ""
@export var taille_ecran := Vector2(1280, 720)
@export var minijeu_auto := false

var _label_hud: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(couleur_fond)
	_creer_murs()
	_creer_obstacles()
	_creer_hud()
	_placer_joueur()
	queue_redraw()
	if has_node("Borne"):
		get_node("Borne").active.connect(lancer_minijeu)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)
	if minijeu_auto and minijeu_scene != "" and not GameState.minijeu_tente(minijeu_nom):
		lancer_minijeu()


## Lance le minijeu du lieu (appelée à l'arrivée ou par la borne).
func lancer_minijeu() -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if nom_lieu == "carte":
		if GameState.minijeu_reussi("runeforging"):
			Dialogue.dire("", "Ce défi est déjà réussi.")
			return
		GameState.minijeu_en_cours = "runeforging"
		GameState.lieu_retour = scene_file_path
		Transition.aller_vers("res://scenes/minijeux/minijeu_runeforging.tscn")
		return
	if minijeu_scene == "":
		return
	if minijeu_nom == "combat_corrompu" and not GameState.baton_obtenu:
		Dialogue.dire("", "Le gardien repousse toute attaque. Il te faut le bâton magique.")
		return
	if GameState.minijeu_reussi(minijeu_nom):
		Dialogue.dire("", "Ce défi est déjà réussi.")
		return
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_file_path
	Transition.aller_vers(minijeu_scene)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		push_warning("Aucun noeud « Joueur » dans ce lieu.")
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "Murs"
	add_child(murs)
	var e := 60.0
	var l := taille_ecran.x
	var h := taille_ecran.y
	var definitions := [
		[Vector2(l / 2.0, -e / 2.0), Vector2(l, e)],
		[Vector2(l / 2.0, h + e / 2.0), Vector2(l, e)],
		[Vector2(-e / 2.0, h / 2.0), Vector2(e, h)],
		[Vector2(l + e / 2.0, h / 2.0), Vector2(e, h)],
	]
	for d in definitions:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = d[1]
		forme.shape = rectangle
		forme.position = d[0]
		murs.add_child(forme)


func _creer_obstacles() -> void:
	var obstacles: Array = []
	match nom_lieu:
		"asteria":
			obstacles = [
				[Vector2(210, 250), Vector2(280, 80)],
				[Vector2(640, 420), Vector2(320, 70)],
			]
		"foret":
			obstacles = [
				[Vector2(180, 180), Vector2(180, 220)],
				[Vector2(1100, 180), Vector2(180, 220)],
				[Vector2(220, 540), Vector2(260, 120)],
				[Vector2(1060, 540), Vector2(260, 120)],
			]
		"nexus":
			obstacles = [
				[Vector2(300, 360), Vector2(300, 220)],
				[Vector2(980, 360), Vector2(300, 220)],
				[Vector2(640, 170), Vector2(420, 90)],
			]
	if obstacles.is_empty():
		return

	var groupe := StaticBody2D.new()
	groupe.name = "Obstacles"
	add_child(groupe)
	for data in obstacles:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = data[1]
		forme.shape = rectangle
		forme.position = data[0]
		groupe.add_child(forme)
	queue_redraw()


func _draw() -> void:
	match nom_lieu:
		"asteria":
			_dessiner_bloc(Vector2(210, 250), Vector2(280, 80), Color("C9A66B"), "GUILDE")
			_dessiner_bloc(Vector2(640, 420), Vector2(320, 70), Color("76B729"), "PLACE")
		"foret":
			for position in [Vector2(180,180), Vector2(1100,180), Vector2(220,540), Vector2(1060,540)]:
				_dessiner_bloc(position, Vector2(180, 220 if position.y < 300 else 120),
					Color("4F7D46"), "ARBRE")
		"nexus":
			_dessiner_bloc(Vector2(300, 360), Vector2(300, 220), Color("7E86A8"), "COLONNE")
			_dessiner_bloc(Vector2(980, 360), Vector2(300, 220), Color("7E86A8"), "COLONNE")
			_dessiner_bloc(Vector2(640, 170), Vector2(420, 90), Color("575B82"), "PORTAIL")
			draw_circle(Vector2(640, 360), 78, Color("E8E4F3"))
			draw_arc(Vector2(640, 360), 78, 0, TAU, 40, Color("76B729"), 8)
			draw_string(ThemeDB.fallback_font, Vector2(600, 410), "NEXUS",
				HORIZONTAL_ALIGNMENT_CENTER, 80, 20, Color("222E76"))
		"carte":
			_dessiner_carte()


func _dessiner_bloc(position: Vector2, taille: Vector2, couleur: Color, texte: String) -> void:
	var rect := Rect2(position - taille / 2.0, taille)
	draw_rect(rect, couleur)
	draw_rect(rect, Color("222E76"), false, 3)
	draw_string(ThemeDB.fallback_font, position - Vector2(taille.x / 2.0, -4),
		texte, HORIZONTAL_ALIGNMENT_CENTER, taille.x, 22, Color.WHITE)


func _dessiner_carte() -> void:
	var lignes := [
		[Vector2(260,230), "LIEU 1", Color("C9A66B")],
		[Vector2(640,230), "LIEU 2", Color("76B729")],
		[Vector2(1020,230), "LIEU 3", Color("7E86A8")],
	]
	for item in lignes:
		var position: Vector2 = item[0]
		draw_circle(position, 70, item[2])
		draw_arc(position, 70, 0, TAU, 40, Color("222E76"), 5)
		draw_string(ThemeDB.fallback_font, position - Vector2(100, -82),
			item[1], HORIZONTAL_ALIGNMENT_CENTER, 200, 24, Color("222E76"))


func _creer_hud() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	_label_hud = Label.new()
	_label_hud.position = Vector2(24, 16)
	_label_hud.add_theme_font_size_override("font_size", 22)
	_label_hud.add_theme_color_override("font_color", Color("222E76"))
	couche.add_child(_label_hud)
	_maj_hud()


func _maj_hud() -> void:
	var objets := ", ".join(PackedStringArray(GameState.inventaire))
	var texte := titre
	if objets != "":
		texte += "   |   Objets : " + objets
	_label_hud.text = texte


func _on_objet_ajoute(_nom: String) -> void:
	_maj_hud()
