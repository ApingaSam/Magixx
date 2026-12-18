extends Minijeu
## La Lance d'aube : attendre que Lova s'élance, puis frapper.

enum Phase { GARDE, ELAN, PAUSE }
const FENETRE := 0.55
var _phase := Phase.PAUSE
var _t := 0.0
var _lova: Node2D
var _mage: Node2D
var _vies := 3
var _touches := 0

func _init() -> void:
	titre = "Le duel : la Lance d'aube"
	nom_fond = "grotte_entree"
	consigne = "Ne frappe pas le premier. Attends que Lova s'élance, puis appuie sur Espace. Touche-le 3 fois. Frapper trop tôt ou trop tard te coûte une vie."

func _demarrer() -> void:
	_vies = 3
	_touches = 0
	_mage = _combattant("persos/arnaut_baton", Color("5566cc"), "Arnaut", 340)
	_lova = _combattant("persos/lova", Color("7a4a3a"), "Lova", 940)
	_garde("Attends…")

func _combattant(chemin: String, couleur: Color, nom: String, x: float) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(x, 450)
	n.add_child(Art.sprite(chemin, Vector2(150, 230), couleur, nom))
	zone.add_child(n)
	return n

func _maj(message: String) -> void:
	info.text = "%s\nTouches : %d / 3    Vies : %d" % [message, _touches, _vies]

func _garde(message: String) -> void:
	_phase = Phase.GARDE
	_t = randf_range(1.2, 3.5)
	_lova.position.x = 940
	_lova.modulate = Color.WHITE
	_maj(message)

func _resoudre(gagne: bool, message: String) -> void:
	_phase = Phase.PAUSE
	_t = 1.4
	if gagne:
		_touches += 1
		Art.son("lance")
		var lance := Art.sprite("objets/lance", Vector2(360, 50), Color("ffe9a0"))
		lance.position += Vector2(580, 440)
		zone.add_child(lance)
		create_tween().tween_property(lance, "modulate:a", 0.0, 0.8)
		_lova.modulate = Color("ff8080")
	else:
		_vies -= 1
		Art.son("degat")
		_mage.modulate = Color("ff8080")
		create_tween().tween_property(_mage, "modulate", Color.WHITE, 0.8)
	_maj(message)
	if _touches >= 3:
		terminer(true, _vies)
	elif _vies <= 0:
		terminer(false, _touches)

func _process(delta: float) -> void:
	if not en_jeu:
		return
	_t -= delta
	match _phase:
		Phase.GARDE:
			if _t <= 0:
				_phase = Phase.ELAN
				_t = FENETRE
				Art.son("elan")
				_maj("IL S'ÉLANCE !")
		Phase.ELAN:
			_lova.position.x = lerpf(460, 940, clampf(_t / FENETRE, 0, 1))
			if _t <= 0:
				_resoudre(false, "Trop tard !")
		Phase.PAUSE:
			if _t <= 0:
				_garde("Attends…")

func _unhandled_input(event: InputEvent) -> void:
	if not en_jeu or not event.is_action_pressed("agir"):
		return
	if _phase == Phase.GARDE:
		_resoudre(false, "Trop tôt ! Celui qui se précipite oublie de se protéger.")
	elif _phase == Phase.ELAN:
		_resoudre(true, "La Lance d'aube le frappe !")
