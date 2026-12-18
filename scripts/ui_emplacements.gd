class_name PanneauEmplacements
extends VBoxContainer
## Liste des 3 emplacements de sauvegarde, avec un bouton « Supprimer » par ligne.
## Utilisé par le menu principal (charger) et par le menu pause (sauvegarder).
## Un bouton qui demande confirmation change de texte : il faut appuyer une 2e fois.

## Émis quand le joueur choisit un emplacement (numéro de 1 à 3).
signal choisi(numero: int)
signal retour

## À fixer avant d'ajouter le panneau : vrai = sauvegarder, faux = charger.
var sauver := false

var _boutons: Array[Button] = []
var _supprimer: Array[Button] = []
var _retour: Button
var _a_confirmer := -1
var _a_supprimer := -1


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var consigne := "Où sauvegarder ?" if sauver else "Quelle partie reprendre ?"
	add_child(UiPixel.label(consigne, 18, UiPixel.TEXTE))
	for numero in range(1, Sauvegarde.NOMBRE + 1):
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		add_child(ligne)
		var bouton := UiPixel.bouton("", 640, 16)
		bouton.pressed.connect(_on_emplacement.bind(numero))
		bouton.focus_exited.connect(_desarmer)
		ligne.add_child(bouton)
		_boutons.append(bouton)
		var suppr := UiPixel.bouton("Supprimer", 170, 16)
		suppr.pressed.connect(_on_supprimer.bind(numero))
		suppr.focus_exited.connect(_desarmer)
		ligne.add_child(suppr)
		_supprimer.append(suppr)
	_retour = UiPixel.bouton("Retour")
	_retour.pressed.connect(retour.emit)
	add_child(_retour)
	_rafraichir()
	_focus_premier()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		retour.emit()


func _texte(numero: int) -> String:
	var donnees := Sauvegarde.lire(numero)
	if donnees.is_empty():
		return "Emplacement %d : vide" % numero
	return "%d · %s" % [numero, Sauvegarde.resume(donnees)]


func _rafraichir() -> void:
	for i in Sauvegarde.NOMBRE:
		var numero := i + 1
		var plein := Sauvegarde.existe(numero)
		_boutons[i].text = _texte(numero)
		_boutons[i].disabled = not sauver and not plein
		if sauver and plein and _a_confirmer == numero:
			_boutons[i].text = "Écraser l'emplacement %d ? Appuie encore" % numero
		_supprimer[i].visible = plein
		_supprimer[i].text = "Sûr ?" if _a_supprimer == numero else "Supprimer"


func _focus_premier() -> void:
	for bouton in _boutons:
		if not bouton.disabled:
			bouton.grab_focus()
			return
	_retour.grab_focus()


func _desarmer() -> void:
	if _a_confirmer == -1 and _a_supprimer == -1:
		return
	_a_confirmer = -1
	_a_supprimer = -1
	_rafraichir()


func _on_emplacement(numero: int) -> void:
	if sauver and Sauvegarde.existe(numero) and _a_confirmer != numero:
		_a_confirmer = numero
		_rafraichir()
		return
	choisi.emit(numero)


func _on_supprimer(numero: int) -> void:
	if _a_supprimer != numero:
		_a_supprimer = numero
		_rafraichir()
		return
	Sauvegarde.supprimer(numero)
	_a_supprimer = -1
	_rafraichir()
	_focus_premier()
