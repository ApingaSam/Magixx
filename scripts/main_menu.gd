extends Control


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("222E76"))


func nouvelle_partie() -> void:
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn")


func quitter() -> void:
	get_tree().quit()
