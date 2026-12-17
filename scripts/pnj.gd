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


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	if id != "":
		await Dialogue.jouer(id)


func _draw() -> void:
	# Bitsi et les lapins sont déjà intégrés au décor de leurs maquettes.
	if nom_affiche == "Bitsi" or nom_affiche == "Rabbits":
		_dessiner_invite()
		return
	var sprite_name := "fourmi"
	match nom_affiche:
		"Mama Frog", "Mama Frog ":
			sprite_name = "mama_rakoto"
		"Vitsika":
			sprite_name = "fourmi"
		"Bitsi":
			sprite_name = "bitsy"
		"Rabbits":
			sprite_name = "lapins"
		_:
			sprite_name = "fourmi"
	Images.poser(self, sprite_name, Vector2(0, -4), 56)
	_dessiner_texte(nom_affiche, Vector2(0, -40))
	_dessiner_invite()
