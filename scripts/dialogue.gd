extends CanvasLayer
## Boîte de dialogue. Les textes sont dans dialogues/dialogues.json.

signal termine

var actif := false
var _textes := {}
var _lignes: Array = []
var _i := 0
var _boite: Control
var _nom: Label
var _texte: Label
var _portrait: Control

func _ready() -> void:
	layer = 20
	var f := FileAccess.open("res://dialogues/dialogues.json", FileAccess.READ)
	_textes = JSON.parse_string(f.get_as_text())
	_boite = Control.new()
	_boite.visible = false
	add_child(_boite)
	var cadre := Art.sprite("ui/boite_dialogue", Vector2(1200, 190), Color(0.06, 0.05, 0.12, 0.93))
	cadre.position = Vector2(40, 510)
	_boite.add_child(cadre)
	_nom = Art.texte("", 26, Color(1, 0.84, 0.45), true)
	_nom.position = Vector2(270, 525)
	_boite.add_child(_nom)
	_texte = Art.texte("", 24)
	_texte.position = Vector2(270, 572)
	_texte.size = Vector2(940, 90)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_boite.add_child(_texte)
	var aide := Art.texte("Espace / E / clic ▶", 16, Color(0.75, 0.75, 0.85))
	aide.position = Vector2(1050, 665)
	_boite.add_child(aide)

## Utilisation : await Dialogue.jouer("forge_avant")
func jouer(id: String) -> void:
	_lignes = _textes[id]
	_i = 0
	actif = true
	_boite.visible = true
	_afficher()
	await termine

func _afficher() -> void:
	var ligne: Dictionary = _lignes[_i]
	_nom.text = ligne["qui"]
	_texte.text = ligne["texte"]
	_texte.visible_ratio = 0.0
	create_tween().tween_property(_texte, "visible_ratio", 1.0, _texte.text.length() * 0.015)
	if _portrait:
		_portrait.queue_free()
	var cle: String = ligne["qui"].to_lower().replace("è", "e")
	var chemin := "persos/" + cle
	if Art.image("portraits/" + cle):
		chemin = "portraits/" + cle
	_portrait = Art.sprite(chemin, Vector2(170, 170), Color(0.25, 0.22, 0.4), ligne["qui"])
	_portrait.position += Vector2(150, 605)
	_boite.add_child(_portrait)

func _input(event: InputEvent) -> void:
	if not actif:
		return
	var clic: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if not (clic or event.is_action_pressed("agir")):
		return
	get_viewport().set_input_as_handled()
	Art.son("dialogue")
	_i += 1
	if _i < _lignes.size():
		_afficher()
	else:
		actif = false
		_boite.visible = false
		termine.emit()
