extends Control
## Écran final ORYN : fond issu de la maquette de réussite.
## Les zones de clic recouvrent les boutons déjà dessinés dans l'image.

func _ready() -> void:
	AudioManager.jouer("fanfare")
	# La partie est terminée : plus de reprise automatique.
	Sauvegarde.supprimer(Sauvegarde.AUTO)
	Sauvegarde.oublier_lieu()
	$Rejouer.pressed.connect(_rejouer)
	$Quitter.pressed.connect(_quitter)


func _rejouer() -> void:
	AudioManager.jouer("clic")
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")


func _quitter() -> void:
	AudioManager.jouer("clic")
	get_tree().quit()
