extends Control
## Écran final ORYN : fond issu de la maquette de réussite.
## Les zones de clic recouvrent les boutons déjà dessinés dans l'image.

func _ready() -> void:
	$Rejouer.pressed.connect(_rejouer)
	$Quitter.pressed.connect(_quitter)


func _rejouer() -> void:
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")


func _quitter() -> void:
	get_tree().quit()
