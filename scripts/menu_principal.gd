extends Control
## Menu de départ.
## Rien de sauvegardé : Jouer / Quitter.
## Sinon : Continuer (dernière partie, automatique) / Charger une sauvegarde /
## Nouvelle partie / Quitter.

const FOND: Texture2D = preload("res://assets/carte_jardin_fond.png")

var _contenu: VBoxContainer


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("222E76"))
	var image := TextureRect.new()
	image.texture = FOND
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_SCALE
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var voile := ColorRect.new()
	voile.color = Color(0.13, 0.18, 0.46, 0.45)
	add_child(voile)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_contenu = UiPixel.fenetre(self, "BACK HOME", "Oryn veut rentrer chez elle")
	_afficher_menu()


func _vider() -> void:
	for enfant in _contenu.get_children():
		enfant.queue_free()


func _ajouter(texte: String, action: Callable) -> Button:
	var bouton := UiPixel.bouton(texte)
	bouton.pressed.connect(action)
	_contenu.add_child(bouton)
	return bouton


func _afficher_menu() -> void:
	_vider()
	var premier: Button
	if Sauvegarde.a_auto() or Sauvegarde.a_une_sauvegarde():
		if Sauvegarde.a_auto():
			var infos := Sauvegarde.resume(Sauvegarde.lire(Sauvegarde.AUTO))
			_contenu.add_child(UiPixel.label("Dernière partie : " + infos, 14, UiPixel.GRIS_VERT))
			premier = _ajouter("Continuer", Sauvegarde.charger.bind(Sauvegarde.AUTO))
		if Sauvegarde.a_une_sauvegarde():
			var charger := _ajouter("Charger une sauvegarde", _afficher_emplacements)
			if premier == null:
				premier = charger
		_ajouter("Nouvelle partie", _nouvelle_partie)
	else:
		premier = _ajouter("Jouer", _nouvelle_partie)
	_ajouter("Quitter", get_tree().quit)
	premier.grab_focus()


func _afficher_emplacements() -> void:
	_vider()
	var panneau := PanneauEmplacements.new()
	panneau.choisi.connect(Sauvegarde.charger)
	panneau.retour.connect(_afficher_menu)
	_contenu.add_child(panneau)


func _nouvelle_partie() -> void:
	GameState.reinitialiser()
	Sauvegarde.oublier_lieu()
	Transition.aller_vers(GameState.SCENE_CARTE)
