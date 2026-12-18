extends Node
## Charge les PNG, polices et sons s'ils existent. Sinon le jeu utilise des formes
## de remplacement : on peut ajouter les fichiers un par un sans toucher au code.

const EXT_SON := ["ogg", "wav", "mp3"]

var police_titre: Font
var _musique := AudioStreamPlayer.new()
var _nom_musique := ""

func _ready() -> void:
	add_child(_musique)
	_musique.volume_db = -8.0
	# La musique reboucle quel que soit le réglage d'import du fichier.
	_musique.finished.connect(func(): _musique.play())
	var texte := _police("texte")
	if texte:
		ThemeDB.fallback_font = texte
	police_titre = _police("titre")

func _police(nom: String) -> Font:
	for ext in ["ttf", "otf"]:
		var chemin := "res://assets/polices/%s.%s" % [nom, ext]
		if ResourceLoader.exists(chemin):
			return load(chemin)
	return null

func image(chemin: String) -> Texture2D:
	var complet := "res://assets/images/%s.png" % chemin
	return load(complet) if ResourceLoader.exists(complet) else null

func _flux(nom: String) -> AudioStream:
	for ext in EXT_SON:
		var chemin := "res://assets/sons/%s.%s" % [nom, ext]
		if ResourceLoader.exists(chemin):
			return load(chemin)
	return null

func son(nom: String) -> void:
	var flux := _flux(nom)
	if flux == null:
		return
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = flux
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()

func musique(nom: String) -> void:
	if nom == _nom_musique:
		return
	_nom_musique = nom
	_musique.stop()
	_musique.stream = _flux("musique_" + nom)
	if _musique.stream:
		_musique.play()

func texte(contenu: String, taille := 22, couleur := Color.WHITE, titre := false) -> Label:
	var l := Label.new()
	l.text = contenu
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	if titre and police_titre:
		l.add_theme_font_override("font", police_titre)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func texte_centre(contenu: String, y: float, taille := 22, couleur := Color.WHITE, titre := false) -> Label:
	var l := texte(contenu, taille, couleur, titre)
	l.position = Vector2(0, y)
	l.size = Vector2(1280, 0)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func rect(couleur: Color, position: Vector2, taille: Vector2) -> ColorRect:
	var r := ColorRect.new()
	r.color = couleur
	r.position = position
	r.size = taille
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

## Image centrée dans une boîte, ou rectangle coloré avec le nom si le PNG manque.
func sprite(chemin: String, taille: Vector2, couleur: Color, legende := "") -> Control:
	var texture := image(chemin)
	if texture:
		var t := TextureRect.new()
		t.texture = texture
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.size = taille
		t.position = -taille / 2
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return t
	var r := rect(couleur, -taille / 2, taille)
	if legende != "":
		var l := texte(legende, 16)
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		r.add_child(l)
	return r

func fond(nom: String, couleur: Color) -> Control:
	var s := sprite("fonds/" + nom, Vector2(1280, 720), couleur)
	s.position = Vector2.ZERO
	if s is TextureRect:
		s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	return s

func bouton(contenu: String, position: Vector2, taille := Vector2(280, 56)) -> Button:
	var b := Button.new()
	b.text = contenu
	b.position = position
	b.size = taille
	b.add_theme_font_size_override("font_size", 22)
	b.pressed.connect(son.bind("clic"))
	return b
