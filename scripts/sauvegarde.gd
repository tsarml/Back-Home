extends Node
## Sauvegarde de la partie (autoload « Sauvegarde »).
## 3 emplacements, chacun dans un petit fichier texte (JSON) du dossier utilisateur.
## On enregistre ce que GameState mémorise + le lieu et la position exacte d'Oryn.
##
## Emplacement 0 = sauvegarde automatique (« Continuer ») : elle est mise à jour
## toute seule. Emplacements 1 à 3 = sauvegardes choisies par le joueur.

const NOMBRE := 3
const AUTO := 0

# Dernier endroit connu d'Oryn (gardé même pendant un minijeu).
var _lieu := ""
var _titre := ""
var _position := Vector2.ZERO


func _ready() -> void:
	var minuteur := Timer.new()
	minuteur.wait_time = 5.0
	minuteur.autostart = true
	minuteur.timeout.connect(sauvegarde_auto)
	add_child(minuteur)
	GameState.drapeau_pose.connect(_on_progression)
	GameState.objet_ajoute.connect(_on_progression)


func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_WM_CLOSE_REQUEST:
		sauvegarde_auto()


func _on_progression(_nom: String) -> void:
	sauvegarde_auto()


func _chemin(numero: int) -> String:
	if numero == AUTO:
		return "user://sauvegarde_auto.json"
	return "user://sauvegarde_%d.json" % numero


func existe(numero: int) -> bool:
	return FileAccess.file_exists(_chemin(numero))


func a_une_sauvegarde() -> bool:
	for numero in range(1, NOMBRE + 1):
		if existe(numero):
			return true
	return false


func a_auto() -> bool:
	return existe(AUTO)


## À appeler quand une nouvelle partie commence ou se termine.
func oublier_lieu() -> void:
	_lieu = ""


## Résumé d'une sauvegarde : lieu, défis réussis, date.
func resume(donnees: Dictionary) -> String:
	var defis := 0
	for resultat in donnees.get("minijeux", {}).values():
		if resultat.get("reussi", false):
			defis += 1
	return "%s · %d/3 défis · %s" % [donnees.get("lieu", "?"), defis, donnees.get("date", "")]


## Renvoie le contenu d'un emplacement (dictionnaire vide s'il n'y a rien).
func lire(numero: int) -> Dictionary:
	if not existe(numero):
		return {}
	var fichier := FileAccess.open(_chemin(numero), FileAccess.READ)
	if fichier == null:
		return {}
	var donnees = JSON.parse_string(fichier.get_as_text())
	if donnees is Dictionary:
		return donnees
	return {}


## Retient où se trouve Oryn (seulement dans le jardin ou un lieu).
func _noter_position() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var chemin := scene.scene_file_path
	if chemin != GameState.SCENE_CARTE and not chemin.begins_with("res://scenes/lieu_"):
		return
	var joueur := scene.get_node_or_null("Joueur")
	if joueur == null:
		return
	_lieu = chemin
	_titre = scene.get("titre")
	_position = joueur.position


## Sauvegarde automatique : appelée par un minuteur, à chaque progression et à la fermeture.
func sauvegarde_auto() -> void:
	if Transition.occupe:
		return
	ecrire(AUTO)


## Sauvegarde la partie dans l'emplacement. Renvoie vrai si tout s'est bien passé.
func ecrire(numero: int) -> bool:
	_noter_position()
	if _lieu == "":
		return false
	var heure := Time.get_datetime_dict_from_system()
	var donnees := {
		"scene": _lieu,
		"lieu": _titre,
		"joueur": [_position.x, _position.y],
		"date": "%02d/%02d/%d %02d:%02d" % [heure.day, heure.month, heure.year, heure.hour, heure.minute],
		"drapeaux": GameState.drapeaux,
		"inventaire": GameState.inventaire,
		"minijeux": GameState.minijeux,
	}
	var fichier := FileAccess.open(_chemin(numero), FileAccess.WRITE)
	if fichier == null:
		return false
	fichier.store_string(JSON.stringify(donnees, "\t"))
	return true


func supprimer(numero: int) -> void:
	if existe(numero):
		DirAccess.remove_absolute(_chemin(numero))


## Recharge un emplacement et reprend la partie dans le lieu sauvegardé.
func charger(numero: int) -> void:
	var donnees := lire(numero)
	if donnees.is_empty():
		return
	GameState.reinitialiser()
	GameState.drapeaux = donnees.get("drapeaux", {})
	GameState.inventaire.assign(donnees.get("inventaire", []))
	var resultats: Dictionary = donnees.get("minijeux", {})
	for nom in resultats:
		# Le JSON rend tous les nombres décimaux : on remet le score en entier.
		GameState.minijeux[nom] = {
			"reussi": resultats[nom].get("reussi", false),
			"score": int(resultats[nom].get("score", 0)),
		}
	var scene: String = donnees.get("scene", GameState.SCENE_CARTE)
	if not ResourceLoader.exists(scene):
		scene = GameState.SCENE_CARTE
	GameState.point_arrivee = "Depart"
	_lieu = scene
	_titre = donnees.get("lieu", "")
	var joueur = donnees.get("joueur")
	if joueur is Array and joueur.size() == 2:
		GameState.position_reprise = Vector2(joueur[0], joueur[1])
		_position = GameState.position_reprise
	Transition.aller_vers(scene)
