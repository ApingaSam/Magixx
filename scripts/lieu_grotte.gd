extends "res://scripts/lieu.gd"
## La grotte (scène 4), puis son entrée (scènes 5 et 6).

func _construire() -> void:
	if GameState.etape == GameState.Etape.VERITE:
		_entree()
		return
	decor("grotte", Color("1d2a3a"), "grotte")
	sortie(Vector2(90, 320))
	point("persos/gardien", "Gardien", Vector2(900, 360), Color("3f6f6a"), _gardien, Vector2(190, 200))

func _entree() -> void:
	decor("grotte_entree", Color("46505a"), "duel")
	point("persos/lova", "Lova", Vector2(820, 420), Color("7a4a3a"), _lova)

func arrivee() -> void:
	if GameState.etape == GameState.Etape.GROTTE:
		await _gardien()

func _gardien() -> void:
	await dialogue("grotte_avant")
	await minijeu("mj_gardien")
	GameState.drapeaux["minijeu_gardien_reussi"] = true
	GameState.ajouter_objet("Pierre bleue")
	await dialogue("grotte_apres")
	GameState.etape = GameState.Etape.VERITE
	GameState.changer_scene("res://scenes/grotte.tscn")

func _lova() -> void:
	await dialogue("verite")
	GameState.objets.erase("Pierre bleue")
	_maj_hud()
	Art.musique("duel")
	await dialogue("duel_avant")
	await minijeu("mj_duel")
	GameState.drapeaux["minijeu_duel_reussi"] = true
	Art.musique("fin")
	await dialogue("duel_apres")
	GameState.changer_scene("res://scenes/epilogue.tscn")
