extends Minijeu

const RUNE_NAMES := ["Feu", "Vent", "Lune"]

var sequence := []
var saisie := []
var essais := 3
var actif := true
var label: Label


func _ready() -> void:
	nom_minijeu = "runeforging"
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	label = Label.new()
	label.position = Vector2(24, 16)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color("222E76"))
	add_child(label)
	for i in 3:
		sequence.append(randi() % 3)
	_maj_label()
	queue_redraw()


func _maj_label() -> void:
	var cibles := []
	for rune in sequence:
		cibles.append(RUNE_NAMES[rune])
	var saisies := []
	for rune in saisie:
		saisies.append(RUNE_NAMES[rune])
	label.text = "Séquence : %s\nTa saisie : %s\nEssais restants : %d" % [
		" - ".join(cibles),
		" - ".join(saisies) if saisies.size() > 0 else "—",
		essais,
	]


func _unhandled_input(event: InputEvent) -> void:
	if not actif:
		return
	var choix := -1
	if event.is_action_pressed("rune_1"):
		choix = 0
	elif event.is_action_pressed("rune_2"):
		choix = 1
	elif event.is_action_pressed("rune_3"):
		choix = 2
	if choix >= 0:
		saisie.append(choix)
		_maj_label()
		queue_redraw()
		if saisie.size() == 3:
			if saisie == sequence:
				actif = false
				terminer(true, 100)
			else:
				essais -= 1
				saisie.clear()
				if essais <= 0:
					actif = false
					terminer(false, 0)
				else:
					_maj_label()


func _draw() -> void:
	var couleurs := [Color("C0392B"), Color("76B729"), Color("8E44AD")]
	for i in 3:
		var centre := Vector2(390 + i * 250, 340)
		draw_circle(centre, 86, couleurs[i])
		draw_arc(centre, 86, 0, TAU, 36, Color("222E76"), 5)
		draw_string(ThemeDB.fallback_font, centre - Vector2(90, -12),
			"%d  %s" % [i + 1, RUNE_NAMES[i]],
			HORIZONTAL_ALIGNMENT_CENTER, 180, 28, Color.WHITE)
