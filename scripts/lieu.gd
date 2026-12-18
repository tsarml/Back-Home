class_name Lieu
extends Node2D
## Scène de base d'un lieu : un écran fixe de 1280 x 720.
## Chaque lieu du jeu est une scène qui utilise ce script.
##
## Le script gère :
##   - les murs autour de l'écran ;
##   - le placement du joueur sur le bon repère à l'arrivée ;
##   - le dialogue d'arrivée (joué une seule fois) ;
##   - le lancement automatique du minijeu à la première arrivée ;
##   - une petite barre d'information (titre du lieu et objets).
##
## Repères attendus dans la scène (noeuds nommés) :
##   Joueur  : instance de joueur.tscn
##   Depart  : Marker2D, position par défaut du joueur
##   Borne   : (facultatif) Interactif pour relancer le minijeu

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
@export var background_texture: Texture2D
@export var dialogue_arrivee := ""
@export_file("*.tscn") var minijeu_scene := ""
@export var minijeu_nom := ""
## Faux : le joueur parle d'abord au personnage puis utilise la borne.
@export var lancement_auto := true
@export var taille_ecran := Vector2(1280, 720)

var _label_hud: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(couleur_fond)
	_creer_fond()
	_creer_murs()
	_creer_hud()
	_placer_joueur()
	if has_node("Borne"):
		get_node("Borne").active.connect(lancer_minijeu)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	GameState.drapeau_pose.connect(_on_progression_changee)
	Sauvegarde.sauvegarde_auto()
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	await get_tree().process_frame
	while Transition.occupe:
		await get_tree().process_frame
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		await Dialogue.jouer(dialogue_arrivee)
	if lancement_auto and minijeu_scene != "" and not GameState.minijeu_tente(minijeu_nom):
		lancer_minijeu()


## Lance le minijeu du lieu (appelée à l'arrivée ou par la borne).
func lancer_minijeu() -> void:
	if minijeu_scene == "" or Dialogue.actif or Transition.occupe:
		return
	if GameState.minijeu_reussi(minijeu_nom):
		Dialogue.dire("", "Ce défi est déjà réussi.")
		return
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_file_path
	Transition.aller_vers(minijeu_scene)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		push_warning("Aucun noeud « Joueur » dans ce lieu.")
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""
	# Reprise d'une sauvegarde : on remet le joueur à l'endroit exact.
	if GameState.position_reprise != Vector2.INF:
		joueur.position = GameState.position_reprise
		GameState.position_reprise = Vector2.INF


func _creer_murs() -> void:
	var murs := StaticBody2D.new()
	murs.name = "Murs"
	add_child(murs)
	var e := 60.0
	var l := taille_ecran.x
	var h := taille_ecran.y
	var definitions := [
		[Vector2(l / 2.0, -e / 2.0), Vector2(l, e)],
		[Vector2(l / 2.0, h + e / 2.0), Vector2(l, e)],
		[Vector2(-e / 2.0, h / 2.0), Vector2(e, h)],
		[Vector2(l + e / 2.0, h / 2.0), Vector2(e, h)],
	]
	for d in definitions:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = d[1]
		forme.shape = rectangle
		forme.position = d[0]
		murs.add_child(forme)


func _creer_fond() -> void:
	if background_texture == null:
		return
	var fond := Sprite2D.new()
	fond.name = "FondGraphique"
	fond.texture = background_texture
	fond.position = taille_ecran / 2.0
	fond.z_index = -100
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(fond)


func _creer_hud() -> void:
	# Les titres et les cadres du HUD sont déjà dessinés dans les maquettes.
	# On ne dessine ici que le remplissage dynamique des trois indicateurs.
	var couche := CanvasLayer.new()
	couche.name = "HUDProgression"
	couche.layer = 10
	add_child(couche)
	for i in 3:
		var case := ColorRect.new()
		case.name = "Epreuve%d" % (i + 1)
		case.position = Vector2(1167 + i * 30, 29)
		case.size = Vector2(17, 17)
		case.mouse_filter = Control.MOUSE_FILTER_IGNORE
		couche.add_child(case)
	_maj_hud()


func _maj_hud() -> void:
	var couche := get_node_or_null("HUDProgression")
	if couche == null:
		return
	var noms := ["labyrinthe", "sable", "enigmes"]
	for i in 3:
		var case := couche.get_node("Epreuve%d" % (i + 1)) as ColorRect
		case.color = Color("91C57A") if GameState.minijeu_reussi(noms[i]) else Color(0, 0, 0, 0)


func _on_progression_changee(_nom: String) -> void:
	_maj_hud()

func _on_objet_ajoute(_nom: String) -> void:
	_maj_hud()
