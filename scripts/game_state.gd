extends Node
## État global du jeu (autoload « GameState »).
## Il mémorise l'avancement : drapeaux, objets, résultats des minijeux.
## Il définit aussi les touches du jeu (voir _creer_actions).

const SCENE_CARTE := "res://scenes/carte.tscn"

signal drapeau_pose(nom: String)
signal objet_ajoute(nom: String)

## Drapeaux : petites informations vrai/faux (ex. "parle_rado").
var drapeaux: Dictionary = {}
## Objets collectés, dans l'ordre d'obtention.
var inventaire: Array[String] = []
## Résultats des minijeux : nom -> { "reussi": bool, "score": int }
var minijeux: Dictionary = {}

## Repère (Marker2D) où le joueur apparaît dans la prochaine scène.
var point_arrivee := ""
## Scène à rejoindre à la fin d'un minijeu.
var lieu_retour := ""
## Nom du minijeu en cours (fixé par le lieu avant le lancement).
var minijeu_en_cours := ""
## Position exacte du joueur à la reprise d'une sauvegarde (INF = aucune).
var position_reprise := Vector2.INF


func _ready() -> void:
	_creer_actions()


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("retour_carte", false):
		return
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path == SCENE_CARTE or Transition.occupe:
		return
	get_viewport().set_input_as_handled()
	revenir_a_la_carte(scene.scene_file_path)


func revenir_a_la_carte(chemin_scene: String) -> void:
	if chemin_scene.begins_with("res://scenes/minijeux/") and lieu_retour != "":
		chemin_scene = lieu_retour
	match chemin_scene:
		"res://scenes/lieu_1_labyrinthe.tscn":
			point_arrivee = "DepuisLabyrinthe"
		"res://scenes/lieu_2_sable.tscn":
			point_arrivee = "DepuisSable"
		"res://scenes/lieu_3_conduit.tscn":
			point_arrivee = "DepuisConduit"
		_:
			point_arrivee = "Depart"
	minijeu_en_cours = ""
	lieu_retour = ""
	Transition.aller_vers(SCENE_CARTE)
	if Dialogue.actif:
		Dialogue.interrompre()


# --- Drapeaux ---------------------------------------------------------------

func poser_drapeau(nom: String, valeur: bool = true) -> void:
	drapeaux[nom] = valeur
	drapeau_pose.emit(nom)


func a_drapeau(nom: String) -> bool:
	return drapeaux.get(nom, false)


# --- Objets -----------------------------------------------------------------

func ajouter_objet(nom: String) -> void:
	if nom in inventaire:
		return
	inventaire.append(nom)
	AudioManager.jouer("objet")
	objet_ajoute.emit(nom)


func a_objet(nom: String) -> bool:
	return nom in inventaire


# --- Minijeux ---------------------------------------------------------------

## Appelée par un minijeu à sa fin. Pose aussi le drapeau
## "minijeu_<nom>_reussi" quand le défi est réussi.
func enregistrer_minijeu(nom: String, reussi: bool, score: int) -> void:
	var deja_reussi := minijeu_reussi(nom)
	# On garde le meilleur score d'une réussite : un échec ne l'efface pas.
	var meilleur := 0
	if minijeux.has(nom):
		meilleur = minijeux[nom]["score"]
	if reussi:
		meilleur = maxi(meilleur, score)
	minijeux[nom] = {"reussi": reussi or deja_reussi, "score": meilleur}
	if reussi:
		poser_drapeau(drapeau_minijeu(nom))


func minijeu_tente(nom: String) -> bool:
	return minijeux.has(nom)


func minijeu_reussi(nom: String) -> bool:
	if not minijeux.has(nom):
		return false
	return minijeux[nom]["reussi"]


func drapeau_minijeu(nom: String) -> String:
	return "minijeu_" + nom + "_reussi"


# --- Divers -----------------------------------------------------------------

func reinitialiser() -> void:
	drapeaux.clear()
	inventaire.clear()
	minijeux.clear()
	point_arrivee = ""
	lieu_retour = ""
	minijeu_en_cours = ""
	position_reprise = Vector2.INF


## Définit les touches par code : flèches, ZQSD/WASD (position physique des
## touches, donc valable en AZERTY et en QWERTY), E / Espace / Entrée.
func _creer_actions() -> void:
	var touches := {
		"haut": [KEY_UP, KEY_W],
		"bas": [KEY_DOWN, KEY_S],
		"gauche": [KEY_LEFT, KEY_A],
		"droite": [KEY_RIGHT, KEY_D],
		"interagir": [KEY_E, KEY_SPACE, KEY_ENTER],
		"retour_carte": [KEY_M],
	}
	for action in touches:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for code in touches[action]:
			var evenement := InputEventKey.new()
			evenement.physical_keycode = code as Key
			InputMap.action_add_event(action, evenement)
