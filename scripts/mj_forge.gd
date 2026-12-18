extends Minijeu
## Forger le bâton : frapper quand le curseur passe dans la zone chaude.

const X0 := 290.0
const LARGEUR := 700.0
var _curseur: ColorRect
var _cible: ColorRect
var _baton: Control
var _t := 0.0
var _coups := 0
var _rates := 0

func _init() -> void:
	titre = "Le feu de la Runeforge"
	nom_fond = "forge"
	consigne = "Garde l'image de ta mère dans le feu. Appuie sur Espace quand le curseur est dans la zone dorée. 6 bons coups ; au 4e raté, le métal se brise."

func _demarrer() -> void:
	_t = 0.0
	_coups = 0
	_rates = 0
	var enclume := Art.sprite("objets/enclume", Vector2(300, 160), Color("555566"), "Enclume")
	enclume.position += Vector2(640, 390)
	zone.add_child(enclume)
	_baton = Art.sprite("objets/baton", Vector2(320, 80), Color("b5562f"), "Bâton")
	_baton.position += Vector2(640, 270)
	_baton.modulate = Color(0.5, 0.35, 0.3)
	zone.add_child(_baton)
	zone.add_child(Art.rect(Color("2b2b38"), Vector2(X0, 540), Vector2(LARGEUR, 40)))
	_cible = Art.rect(Color("e0b341"), Vector2.ZERO, Vector2(140, 40))
	zone.add_child(_cible)
	_curseur = Art.rect(Color.WHITE, Vector2(X0, 530), Vector2(10, 60))
	zone.add_child(_curseur)
	_placer_cible()
	_maj()

func _placer_cible() -> void:
	_cible.size.x = 140.0 - _coups * 12.0
	_cible.position = Vector2(X0 + randf() * (LARGEUR - _cible.size.x), 540)

func _maj() -> void:
	info.text = "Coups : %d / 6    Ratés : %d / 4" % [_coups, _rates]

func _process(delta: float) -> void:
	if not en_jeu:
		return
	_t += delta * (0.55 + _coups * 0.07)
	_curseur.position.x = X0 + pingpong(_t, 1.0) * (LARGEUR - _curseur.size.x)

func _unhandled_input(event: InputEvent) -> void:
	if not en_jeu or not event.is_action_pressed("agir"):
		return
	var centre := _curseur.position.x + _curseur.size.x / 2
	if centre >= _cible.position.x and centre <= _cible.position.x + _cible.size.x:
		_coups += 1
		Art.son("marteau")
		_baton.modulate = Color(0.5, 0.35, 0.3).lerp(Color.WHITE, _coups / 6.0)
		_placer_cible()
	else:
		_rates += 1
		Art.son("erreur")
	_maj()
	if _coups >= 6:
		terminer(true, 6 - _rates)
	elif _rates >= 4:
		terminer(false, _coups)
