extends CanvasLayer
## Menu pause (autoload « MenuPause »), ouvert avec Échap ou avec le bouton « II »
## en haut de l'écran. Disponible dans le jardin, les lieux, les minijeux et
## pendant les dialogues. Boutons : Continuer / Sauvegarder / Quitter.

## Position du bouton « II » (jardin et lieux / minijeux), à ajuster selon l'interface.
const POSITION_BOUTON := Vector2(614, 10)
const POSITION_BOUTON_MINIJEU := Vector2(1060, 10)

var _fenetre: Control
var _contenu: VBoxContainer
var _panneau: PanneauEmplacements
var _quitter_arme := false
var _bouton: Button


func _ready() -> void:
	layer = 60
	# Le menu et les sons doivent continuer à fonctionner pendant la pause.
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioManager.process_mode = Node.PROCESS_MODE_ALWAYS
	# Bouton cliquable. Sans focus clavier, pour que E / Entrée ne le déclenchent jamais.
	_bouton = UiPixel.bouton("II", 52, 22)
	_bouton.focus_mode = Control.FOCUS_NONE
	_bouton.pressed.connect(_ouvrir_si_possible)
	add_child(_bouton)


func _process(_delta: float) -> void:
	_bouton.visible = _fenetre == null and _scene_jouable()
	_bouton.position = POSITION_BOUTON_MINIJEU if _dans_minijeu() else POSITION_BOUTON


func _ouvrir_si_possible() -> void:
	if _fenetre == null and _peut_ouvrir():
		_ouvrir()


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _fenetre == null:
		if _peut_ouvrir():
			get_viewport().set_input_as_handled()
			_ouvrir()
	elif _fenetre != null and _panneau == null:
		get_viewport().set_input_as_handled()
		_fermer()


func _dans_minijeu() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path.begins_with("res://scenes/minijeux/")


## Vrai dans le jardin, les lieux et les minijeux.
func _scene_jouable() -> bool:
	var scene := get_tree().current_scene
	if scene == null:
		return false
	var chemin := scene.scene_file_path
	return chemin == GameState.SCENE_CARTE or chemin.begins_with("res://scenes/lieu_") or _dans_minijeu()


func _peut_ouvrir() -> bool:
	return _scene_jouable() and not Transition.occupe


func _ouvrir() -> void:
	# Position exacte du joueur au moment de la pause.
	Sauvegarde.sauvegarde_auto()
	get_tree().paused = true
	_bouton.visible = false
	AudioManager.jouer("valider")
	_fenetre = Control.new()
	add_child(_fenetre)
	_fenetre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var voile := ColorRect.new()
	voile.color = Color(0.13, 0.18, 0.46, 0.6)
	_fenetre.add_child(voile)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_contenu = UiPixel.fenetre(_fenetre, "PAUSE")
	_afficher_pause()


func _fermer() -> void:
	_fenetre.queue_free()
	_fenetre = null
	_panneau = null
	get_tree().paused = false


func _vider() -> void:
	for enfant in _contenu.get_children():
		enfant.queue_free()
	_panneau = null
	_quitter_arme = false


func _afficher_pause(message := "") -> void:
	_vider()
	if message != "":
		_contenu.add_child(UiPixel.label(message, 16, UiPixel.VERT_FONCE))
	var continuer := UiPixel.bouton("Continuer")
	continuer.pressed.connect(_fermer)
	_contenu.add_child(continuer)
	var sauvegarder := UiPixel.bouton("Sauvegarder")
	sauvegarder.pressed.connect(_afficher_emplacements)
	_contenu.add_child(sauvegarder)
	var quitter := UiPixel.bouton("Quitter")
	quitter.pressed.connect(_quitter.bind(quitter))
	quitter.focus_exited.connect(_desarmer_quitter.bind(quitter))
	_contenu.add_child(quitter)
	continuer.grab_focus()


func _afficher_emplacements() -> void:
	_vider()
	_panneau = PanneauEmplacements.new()
	_panneau.sauver = true
	_panneau.choisi.connect(_sauvegarder)
	_panneau.retour.connect(_afficher_pause)
	_contenu.add_child(_panneau)


func _sauvegarder(numero: int) -> void:
	if Sauvegarde.ecrire(numero):
		AudioManager.jouer("valider")
		_afficher_pause("Partie sauvegardée !")
	else:
		_afficher_pause("La sauvegarde a échoué.")


## Quitter demande une confirmation : un 2e appui est nécessaire.
func _quitter(bouton: Button) -> void:
	if not _quitter_arme:
		_quitter_arme = true
		bouton.text = "Confirmer ?"
		return
	get_tree().quit()


func _desarmer_quitter(bouton: Button) -> void:
	_quitter_arme = false
	bouton.text = "Quitter"
