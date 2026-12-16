class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joué quand le drapeau « drapeau_apres » est posé
##                  (par exemple après la réussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var couleur := Color("E4572E")
@export var drapeau_requis := ""
@export var message_bloque := "Cette rencontre n'est pas encore disponible."


func _ready() -> void:
	GameState.drapeau_pose.connect(_on_drapeau_pose)
	_appliquer_acces()


func _on_drapeau_pose(_nom: String) -> void:
	_appliquer_acces()


func _appliquer_acces() -> void:
	var accessible := drapeau_requis == "" or GameState.a_drapeau(drapeau_requis)
	visible = accessible
	monitoring = accessible
	monitorable = accessible
	queue_redraw()


func interagir() -> void:
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		await Dialogue.dire("", message_bloque)
		return
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 22, couleur)
	draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color("222E76"), 3.0)
	draw_circle(Vector2(-7, -5), 3, Color("222E76"))
	draw_circle(Vector2(7, -5), 3, Color("222E76"))
	_dessiner_invite()
