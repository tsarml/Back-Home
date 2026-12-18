extends Control
## Écran final ORYN : fond issu de la maquette de réussite.
## Les zones de clic recouvrent les boutons déjà dessinés dans l'image.

const SCENE_CREDITS := "res://scenes/credits.tscn"


func _ready() -> void:
	# Première arrivée : les crédits passent avant l'écran Rejouer / Quitter.
	# L'écran reste caché ; il s'affiche (avec la fanfare) quand les crédits reviennent ici.
	if EcranCredits.deja_vus or not ResourceLoader.exists(SCENE_CREDITS):
		_montrer_ecran()   # si credits.tscn manque, on ne reste pas sur un écran noir
	else:
		visible = false
		_lancer_credits()


func _montrer_ecran() -> void:
	visible = true
	AudioManager.jouer("fanfare")
	$Rejouer.pressed.connect(_rejouer)
	$Quitter.pressed.connect(_quitter)


func _rejouer() -> void:
	AudioManager.jouer("clic")
	GameState.reinitialiser()
	EcranCredits.deja_vus = false   # une nouvelle partie reverra les crédits
	Transition.aller_vers("res://scenes/carte.tscn")


func _quitter() -> void:
	AudioManager.jouer("clic")
	get_tree().quit()


func _lancer_credits() -> void:
	# On arrive ici pendant l'ouverture de la transition : on attend qu'elle soit finie,
	# sinon Transition.aller_vers() ignorerait la demande et l'écran resterait noir.
	while Transition.occupe:
		await get_tree().process_frame
	EcranCredits.retour = scene_file_path
	Transition.aller_vers(SCENE_CREDITS)
