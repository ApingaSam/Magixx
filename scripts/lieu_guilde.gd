extends "res://scripts/lieu.gd"
## La guilde : inscription (scène 1), puis rencontre avec Lova (scène 3).

var _parle := {}

func _construire() -> void:
	decor("guilde", Color("5a4030"), "guilde")
	sortie(Vector2(1180, 560))
	if GameState.etape == GameState.Etape.RENCONTRE and not GameState.drapeaux.has("marche_conclu"):
		point("persos/aventuriere", "Aventurière", Vector2(480, 360), Color("3f7a4a"), _aventuriere)
		point("persos/marchand", "Marchand", Vector2(850, 360), Color("8a6a2a"), _marchand)
	else:
		point("persos/apinga", "Apinga", Vector2(640, 340), Color("7fb8e0"), _apinga)

func _apinga() -> void:
	if GameState.etape != GameState.Etape.INSCRIPTION:
		return
	await dialogue("inscription_avant")
	await minijeu("mj_cristal")
	GameState.drapeaux["minijeu_cristal_reussi"] = true
	GameState.ajouter_objet("Classe : Mage")
	await dialogue("inscription_apres")
	GameState.etape = GameState.Etape.FORGE

func _aventuriere() -> void:
	await dialogue("rencontre_aventuriere")
	_parle["aventuriere"] = true
	await _lova_aborde()

func _marchand() -> void:
	if not _parle.has("aventuriere"):
		# Respecte l'ordre du script : la question est d'abord posée à l'aventurière.
		await _aventuriere()
	await dialogue("rencontre_marchand")
	_parle["marchand"] = true
	await _lova_aborde()

func _lova_aborde() -> void:
	if _parle.size() < 2 or GameState.drapeaux.has("marche_conclu"):
		return
	point("persos/lova", "Lova", joueur.position + Vector2(130, 0), Color("7a4a3a"), func(): pass)
	await dialogue("rencontre_lova")
	GameState.drapeaux["marche_conclu"] = true
	GameState.etape = GameState.Etape.GROTTE
