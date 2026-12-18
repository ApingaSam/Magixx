extends Minijeu
## Le cristal lit ton âme : répéter la suite de runes (3, 4 puis 5).

const COULEURS := [Color("d9534f"), Color("4a90d9"), Color("5cb85c"), Color("e0b341")]
var _runes: Array[Button] = []
var _suite: Array[int] = []
var _saisie := 0
var _manche := 0
var _ecoute := false
var _essai := 0

func _init() -> void:
	titre = "Le cristal des âmes"
	nom_fond = "guilde"
	consigne = "Le cristal allume des runes. Reproduis la suite, à la souris ou avec les touches 1 à 4. Trois manches, deux erreurs permises."

var _erreurs := 0

func _demarrer() -> void:
	_essai += 1
	_runes.clear()
	_manche = 0
	_erreurs = 0
	var cristal := Art.sprite("objets/cristal", Vector2(150, 200), Color("9fd8ff"), "Cristal")
	cristal.position += Vector2(640, 260)
	zone.add_child(cristal)
	for i in 4:
		var b := Art.bouton(str(i + 1), Vector2(330 + i * 160, 440), Vector2(130, 130))
		b.focus_mode = Control.FOCUS_NONE
		var texture := Art.image("objets/rune_%d" % (i + 1))
		if texture:
			b.icon = texture
			b.expand_icon = true
			b.text = ""
		b.self_modulate = COULEURS[i]
		b.pressed.connect(_choisir.bind(i))
		zone.add_child(b)
		_runes.append(b)
	_nouvelle_manche()

func _nouvelle_manche() -> void:
	_suite.clear()
	for i in 3 + _manche:
		_suite.append(randi() % 4)
	_montrer()

func _montrer() -> void:
	var essai := _essai
	_ecoute = false
	_saisie = 0
	info.text = "Manche %d / 3 : regarde bien…" % (_manche + 1)
	await get_tree().create_timer(0.9).timeout
	for i in _suite:
		if essai != _essai:
			return
		_allumer(i)
		await get_tree().create_timer(0.65).timeout
	info.text = "À toi ! (erreurs : %d / 2)" % _erreurs
	_ecoute = true

func _allumer(i: int) -> void:
	Art.son("rune")
	_runes[i].self_modulate = Color.WHITE
	create_tween().tween_property(_runes[i], "self_modulate", COULEURS[i], 0.45)

func _choisir(i: int) -> void:
	if not (en_jeu and _ecoute):
		return
	_allumer(i)
	if i != _suite[_saisie]:
		_erreurs += 1
		if _erreurs > 2:
			terminer(false, _manche)
		else:
			_montrer()
		return
	_saisie += 1
	if _saisie == _suite.size():
		_ecoute = false
		_manche += 1
		if _manche == 3:
			terminer(true, 3 - _erreurs)
		else:
			_nouvelle_manche()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo:
		var i: int = event.physical_keycode - KEY_1
		if i >= 0 and i < 4:
			_choisir(i)
