extends Node2D
## Script commun à tous les lieux : décor, joueur, PNJ, sorties et minijeux.

const VITESSE := 320.0
const CARTE := "res://scenes/carte.tscn"

var joueur := Node2D.new()
var occupe := false
var points: Array[Dictionary] = []
var _decor: Control
var _objectif: Label
var _aide: Label

func _ready() -> void:
	_construire()
	_maj_hud()
	arrivee()

## À redéfinir dans chaque lieu.
func _construire() -> void:
	pass

func arrivee() -> void:
	pass

func decor(nom: String, couleur: Color, musique: String) -> void:
	_decor = Art.fond(nom, couleur)
	add_child(_decor)
	Art.musique(musique)
	joueur.position = Vector2(200, 520)
	joueur.z_index = 2
	_habiller_joueur()
	add_child(joueur)
	_objectif = Art.texte("", 22, Color(1, 0.9, 0.6))
	_objectif.position = Vector2(24, 16)
	_objectif.z_index = 5
	add_child(_objectif)
	_aide = Art.texte_centre("", 672, 22)
	_aide.z_index = 5
	add_child(_aide)

func _habiller_joueur() -> void:
	for enfant in joueur.get_children():
		enfant.queue_free()
	var chemin := "persos/arnaut_baton" if "Bâton" in GameState.objets else "persos/arnaut"
	joueur.add_child(Art.sprite(chemin, Vector2(90, 130), Color("5566cc"), "Arnaut"))

## Ajoute un personnage ou une sortie avec lequel interagir (touche E).
func point(chemin: String, nom: String, position_: Vector2, couleur: Color, action: Callable, taille := Vector2(100, 140)) -> Node2D:
	var n := Node2D.new()
	n.position = position_
	n.add_child(Art.sprite(chemin, taille, couleur, nom))
	add_child(n)
	points.append({"noeud": n, "nom": nom, "action": action})
	return n

func sortie(position_: Vector2) -> void:
	point("objets/sortie", "Carte", position_, Color(0.2, 0.5, 0.35, 0.8), func(): GameState.changer_scene(CARTE))

func retirer(noeud: Node2D) -> void:
	points = points.filter(func(p): return p["noeud"] != noeud)
	noeud.queue_free()

func dialogue(id: String) -> void:
	occupe = true
	_aide.text = ""
	await Dialogue.jouer(id)
	occupe = false

func minijeu(script: String) -> void:
	occupe = true
	_aide.text = ""
	var couche := CanvasLayer.new()
	couche.layer = 10
	add_child(couche)
	var jeu: Minijeu = load("res://scripts/%s.gd" % script).new()
	couche.add_child(jeu)
	await jeu.fini
	couche.queue_free()
	occupe = false
	_habiller_joueur()

func _maj_hud() -> void:
	_objectif.text = "Objectif : " + GameState.objectif()
	if not GameState.objets.is_empty():
		_objectif.text += "\nObtenu : " + ", ".join(GameState.objets)

func _proche() -> Dictionary:
	for p in points:
		if joueur.position.distance_to(p["noeud"].position) < 120:
			return p
	return {}

func _process(delta: float) -> void:
	if occupe or Dialogue.actif:
		_aide.text = ""
		return
	joueur.position += Input.get_vector("gauche", "droite", "haut", "bas") * VITESSE * delta
	joueur.position = joueur.position.clamp(Vector2(60, 250), Vector2(1220, 640))
	var p := _proche()
	_aide.text = "E : " + p["nom"] if p else "ZQSD / flèches : se déplacer"

func _unhandled_input(event: InputEvent) -> void:
	if occupe or Dialogue.actif or not event.is_action_pressed("agir"):
		return
	var p := _proche()
	if p:
		get_viewport().set_input_as_handled()
		await p["action"].call()
		if is_inside_tree():
			_maj_hud()
