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
	# Clavier : flèches (ou Q / D) pour choisir, Entrée, Espace ou E pour valider.
	for bouton: Button in [$Rejouer, $Quitter]:
		bouton.focus_mode = Control.FOCUS_ALL
		bouton.add_theme_stylebox_override("focus", _cadre_selection())
	$Rejouer.grab_focus()
	_creer_rang()


## Rang final (bronze, argent ou or) sous le message « Bravo ! ».
func _creer_rang() -> void:
	var total := Rang.total()
	var rang := Rang.rang(total)
	var cadre := PanelContainer.new()
	cadre.position = Vector2(216, 512)
	cadre.custom_minimum_size = Vector2(848, 150)
	cadre.add_theme_stylebox_override("panel", UiPixel.cadre(UiPixel.CREME, 14))
	add_child(cadre)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 28)
	cadre.add_child(ligne)

	var medaille := Medaille.new()
	medaille.rang = rang
	medaille.pivot_offset = Vector2(60, 66)
	medaille.scale = Vector2.ZERO
	ligne.add_child(medaille)

	var textes := VBoxContainer.new()
	textes.alignment = BoxContainer.ALIGNMENT_CENTER
	textes.add_theme_constant_override("separation", 8)
	ligne.add_child(textes)
	textes.add_child(_texte("RANG : " + rang.to_upper(), 34, UiPixel.BRUN))
	textes.add_child(_texte("Score total : %d / %d" % [total, Rang.maximum()], 20, UiPixel.TEXTE))
	var detail := "Labyrinthe %d · Sable %d · Énigmes %d  (sur 100 chacun)" % [Rang.points("labyrinthe"), Rang.points("sable"), Rang.points("enigmes")]
	textes.add_child(_texte(detail, 14, UiPixel.GRIS_VERT))

	# La médaille apparaît avec un petit rebond.
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_callback(AudioManager.jouer.bind("reussite"))
	t.tween_property(medaille, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _texte(texte: String, taille: int, couleur: Color) -> Label:
	var l := UiPixel.label(texte, taille, couleur)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return l


## Cadre qui entoure le bouton choisi au clavier.
func _cadre_selection() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = UiPixel.VERT_FONCE
	style.set_border_width_all(4)
	style.set_expand_margin_all(7)
	return style


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("gauche"):
		$Rejouer.grab_focus()
	elif event.is_action_pressed("droite"):
		$Quitter.grab_focus()
	elif event.is_action_pressed("interagir"):
		var choix := get_viewport().gui_get_focus_owner()
		if choix is Button:
			choix.pressed.emit()


func _rejouer() -> void:
	AudioManager.jouer("clic")
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/carte.tscn")


func _quitter() -> void:
	AudioManager.jouer("clic")
	get_tree().quit()
