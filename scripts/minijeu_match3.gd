extends Minijeu

const GRID_SIZE := 6
const CELL_SIZE := 68
const GRID_POS := Vector2(180, 160)

var grille: Array = []
var selection := Vector2i(-1, -1)
var vie_gardien := 60
var tours := 20
var resolvant := false
var actif := true
var label: Label

var couleurs := [
	Color("E4572E"),
	Color("F5B700"),
	Color("76B729"),
	Color("2D8BCB"),
	Color("8E44AD"),
]


func _ready() -> void:
	nom_minijeu = "combat_corrompu"
	RenderingServer.set_default_clear_color(Color("F3EFE6"))
	label = Label.new()
	label.position = Vector2(24, 16)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", Color("222E76"))
	add_child(label)
	_initialiser_grille()
	_maj_label()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not actif or resolvant or not event is InputEventMouseButton:
		return
	if not event.pressed or event.button_index != MOUSE_BUTTON_LEFT:
		return
	var case := _case_sous_souris(event.position)
	if case == Vector2i(-1, -1):
		return
	if selection == Vector2i(-1, -1):
		selection = case
	else:
		if _adjacent(selection, case):
			_tenter_echange(selection, case)
		else:
			selection = case
	queue_redraw()


func _case_sous_souris(position: Vector2) -> Vector2i:
	var relative := position - GRID_POS
	if relative.x < 0 or relative.y < 0:
		return Vector2i(-1, -1)
	var colonne := int(relative.x / float(CELL_SIZE))
	var ligne := int(relative.y / float(CELL_SIZE))
	if colonne >= GRID_SIZE or ligne >= GRID_SIZE:
		return Vector2i(-1, -1)
	return Vector2i(colonne, ligne)


func _adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1


func _tenter_echange(a: Vector2i, b: Vector2i) -> void:
	resolvant = true
	selection = Vector2i(-1, -1)
	_echanger(a, b)
	queue_redraw()
	await get_tree().process_frame
	var correspondances := _trouver_correspondances()
	if correspondances.is_empty():
		await get_tree().create_timer(0.18).timeout
		_echanger(a, b)
	else:
		tours -= 1
		await _resoudre_correspondances()
	if correspondances.is_empty():
		tours -= 1
	_maj_label()
	resolvant = false
	if vie_gardien <= 0:
		actif = false
		terminer(true, 60 - vie_gardien)
	elif tours <= 0:
		actif = false
		terminer(false, vie_gardien)
	queue_redraw()


func _echanger(a: Vector2i, b: Vector2i) -> void:
	var temporaire = grille[a.y][a.x]
	grille[a.y][a.x] = grille[b.y][b.x]
	grille[b.y][b.x] = temporaire


func _initialiser_grille() -> void:
	grille.clear()
	for ligne in GRID_SIZE:
		grille.append([])
		for colonne in GRID_SIZE:
			var type := randi() % couleurs.size()
			while (colonne >= 2 and grille[ligne][colonne - 1] == type and grille[ligne][colonne - 2] == type) \
				or (ligne >= 2 and grille[ligne - 1][colonne] == type and grille[ligne - 2][colonne] == type):
				type = randi() % couleurs.size()
			grille[ligne].append(type)


func _trouver_correspondances() -> Array:
	var matches := {}
	for ligne in GRID_SIZE:
		var colonne := 0
		while colonne < GRID_SIZE:
			var debut := colonne
			var type = grille[ligne][colonne]
			while colonne + 1 < GRID_SIZE and grille[ligne][colonne + 1] == type:
				colonne += 1
			if colonne - debut >= 2:
				for c in range(debut, colonne + 1):
					matches[Vector2i(c, ligne)] = true
			colonne += 1
	for colonne in GRID_SIZE:
		var ligne := 0
		while ligne < GRID_SIZE:
			var debut := ligne
			var type = grille[ligne][colonne]
			while ligne + 1 < GRID_SIZE and grille[ligne + 1][colonne] == type:
				ligne += 1
			if ligne - debut >= 2:
				for l in range(debut, ligne + 1):
					matches[Vector2i(colonne, l)] = true
			ligne += 1
	return matches.keys()


func _resoudre_correspondances() -> void:
	while true:
		var matches := _trouver_correspondances()
		if matches.is_empty():
			break
		vie_gardien = maxi(0, vie_gardien - matches.size() * 10)
		_maj_label()
		queue_redraw()
		await get_tree().create_timer(0.22).timeout
		for case in matches:
			grille[case.y][case.x] = -1
		queue_redraw()
		await get_tree().create_timer(0.10).timeout
		_appliquer_gravite()
		queue_redraw()
		await get_tree().create_timer(0.18).timeout


func _appliquer_gravite() -> void:
	for colonne in GRID_SIZE:
		var ecrits := GRID_SIZE - 1
		for ligne in range(GRID_SIZE - 1, -1, -1):
			if grille[ligne][colonne] >= 0:
				if ligne != ecrits:
					grille[ecrits][colonne] = grille[ligne][colonne]
					grille[ligne][colonne] = -1
				ecrits -= 1
		while ecrits >= 0:
			grille[ecrits][colonne] = randi() % couleurs.size()
			ecrits -= 1


func _maj_label() -> void:
	label.text = "Gardien : %d PV     Tours : %d     Échange deux cristaux adjacents" % [vie_gardien, tours]


func _draw() -> void:
	for ligne in GRID_SIZE:
		for colonne in GRID_SIZE:
			var pos := GRID_POS + Vector2(colonne * CELL_SIZE, ligne * CELL_SIZE)
			draw_rect(Rect2(pos, Vector2(CELL_SIZE - 4, CELL_SIZE - 4)), Color("222E76", 0.12))
			var type = grille[ligne][colonne] if grille.size() > ligne else -1
			if type >= 0:
				draw_circle(pos + Vector2(CELL_SIZE / 2.0 - 2, CELL_SIZE / 2.0 - 2),
					24, couleurs[type])
	if selection != Vector2i(-1, -1):
		var pos := GRID_POS + Vector2(selection.x * CELL_SIZE, selection.y * CELL_SIZE)
		draw_rect(Rect2(pos, Vector2(CELL_SIZE - 4, CELL_SIZE - 4)),
			Color.TRANSPARENT, false, 5.0)
	draw_string(ThemeDB.fallback_font, Vector2(720, 300), "GARDIEN",
		HORIZONTAL_ALIGNMENT_CENTER, 300, 34, Color("222E76"))
	draw_rect(Rect2(760, 340, 220, 28), Color("C0392B").darkened(0.4))
	draw_rect(Rect2(760, 340, 220.0 * vie_gardien / 60.0, 28), Color("76B729"))
