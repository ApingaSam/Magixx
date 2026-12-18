extends "res://scripts/lieu.gd"
## La Runeforge des dieux (scène 2).

func _construire() -> void:
	decor("forge", Color("4a2418"), "forge")
	sortie(Vector2(1180, 560))
	point("persos/jomaka", "Jomaka", Vector2(760, 360), Color("8a3a2a"), _jomaka, Vector2(130, 160))

func arrivee() -> void:
	if GameState.etape == GameState.Etape.FORGE:
		await _jomaka()
		_maj_hud()

func _jomaka() -> void:
	if GameState.etape != GameState.Etape.FORGE:
		return
	await dialogue("forge_avant")
	await minijeu("mj_forge")
	GameState.drapeaux["minijeu_forge_reussi"] = true
	GameState.ajouter_objet("Bâton")
	_habiller_joueur()
	await dialogue("forge_apres")
	GameState.ajouter_objet("Lance d'aube")
	GameState.etape = GameState.Etape.RENCONTRE
