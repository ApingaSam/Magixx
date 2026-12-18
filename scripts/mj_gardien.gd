extends Minijeu
## Le Gardien : esquiver ses éclats pendant 30 secondes.

const DUREE := 30.0
var _mage: Node2D
var _eclats: Array[Node2D] = []
var _temps := 0.0
var _prochain := 0.0
var _vies := 3
var _invincible := 0.0

func _init() -> void:
	titre = "L'épreuve du Gardien"
	nom_fond = "grotte"
	consigne = "Ton désir doit être plus fort que ta peur. Esquive les éclats du Gardien pendant 30 secondes avec ZQSD ou les flèches. Tu as 3 vies."

func _demarrer() -> void:
	_eclats.clear()
	_temps = 0.0
	_prochain = 1.0
	_vies = 3
	_invincible = 0.0
	var gardien := Art.sprite("persos/gardien", Vector2(180, 180), Color("3f6f6a"), "Gardien")
	gardien.position += Vector2(640, 210)
	zone.add_child(gardien)
	_mage = Node2D.new()
	_mage.position = Vector2(640, 600)
	_mage.add_child(Art.sprite("persos/arnaut_baton", Vector2(70, 90), Color("5566cc"), "Toi"))
	zone.add_child(_mage)

func _process(delta: float) -> void:
	if not en_jeu:
		return
	_temps += delta
	_invincible -= delta
	_mage.position += Input.get_vector("gauche", "droite", "haut", "bas") * 360.0 * delta
	_mage.position = _mage.position.clamp(Vector2(60, 160), Vector2(1220, 660))
	_mage.modulate.a = 0.4 if _invincible > 0 else 1.0
	_prochain -= delta
	if _prochain <= 0:
		_prochain = lerpf(0.55, 0.25, _temps / DUREE)
		_tirer()
	for eclat in _eclats.duplicate():
		eclat.position += eclat.get_meta("vitesse") * delta
		if _invincible <= 0 and eclat.position.distance_to(_mage.position) < 40:
			_vies -= 1
			_invincible = 1.2
			Art.son("degat")
		if not Rect2(-60, -60, 1400, 840).has_point(eclat.position):
			_eclats.erase(eclat)
			eclat.queue_free()
	info.text = "Tiens bon : %d s    Vies : %d" % [ceili(DUREE - _temps), _vies]
	if _vies <= 0:
		terminer(false, int(_temps))
	elif _temps >= DUREE:
		terminer(true, _vies)

func _tirer() -> void:
	var e := Node2D.new()
	e.add_child(Art.sprite("objets/eclat", Vector2(36, 36), Color("7fe0d0")))
	e.position = Vector2(640, 220)
	var direction := e.position.direction_to(_mage.position).rotated(randf_range(-0.6, 0.6))
	e.set_meta("vitesse", direction * randf_range(230, 330))
	zone.add_child(e)
	_eclats.append(e)
