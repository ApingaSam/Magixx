class_name Minijeu
extends Control
## Classe de base. Un minijeu remplit _demarrer() puis appelle terminer(reussi, score).

signal fini

var titre := ""
var consigne := ""
var nom_fond := ""
var en_jeu := false
var zone := Node2D.new()
var info: Label
var _panneau: Control

func _ready() -> void:
	size = Vector2(1280, 720)
	add_child(Art.rect(Color(0.05, 0.04, 0.1), Vector2.ZERO, size))
	if Art.image("fonds/" + nom_fond):
		add_child(Art.fond(nom_fond, Color.BLACK))
	add_child(zone)
	add_child(Art.texte_centre(titre, 24, 40, Color(1, 0.84, 0.45), true))
	info = Art.texte_centre("", 90, 22)
	add_child(info)
	_montrer_panneau(consigne, "Commencer", _lancer)

func _montrer_panneau(message: String, libelle: String, action: Callable) -> void:
	_panneau = Control.new()
	add_child(_panneau)
	_panneau.add_child(Art.rect(Color(0, 0, 0, 0.8), Vector2(240, 210), Vector2(800, 300)))
	var l := Art.texte(message, 24)
	l.position = Vector2(280, 240)
	l.size = Vector2(720, 170)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_panneau.add_child(l)
	var b := Art.bouton(libelle, Vector2(500, 420))
	b.pressed.connect(func():
		_panneau.queue_free()
		action.call())
	_panneau.add_child(b)
	b.grab_focus.call_deferred()

func _lancer() -> void:
	for enfant in zone.get_children():
		enfant.queue_free()
	en_jeu = true
	_demarrer()

func _demarrer() -> void:
	pass

func terminer(reussi: bool, score := 0) -> void:
	if not en_jeu:
		return
	en_jeu = false
	GameState.drapeaux["score_" + titre] = score
	Art.son("victoire" if reussi else "defaite")
	if reussi:
		_montrer_panneau("Réussi !", "Continuer", func(): fini.emit())
	else:
		_montrer_panneau("Raté… Reprends ton souffle et recommence.", "Réessayer", _lancer)
