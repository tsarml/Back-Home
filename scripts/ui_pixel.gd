class_name UiPixel
extends RefCounted
## Petits outils pour dessiner les menus dans le style du jeu
## (mêmes couleurs et même police que la boîte de dialogue).

const POLICE: Font = preload("res://assets/fonts/PixelMonoFallback.ttf")
const CREME := Color("F4EBD9")
const VERT_FONCE := Color("30483F")
const TEXTE := Color("263B34")
const BRUN := Color("986B4F")
const GRIS_VERT := Color("59786B")
const VERT := Color("91C57A")


static func cadre(fond: Color, marge := 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = VERT_FONCE
	style.set_border_width_all(4)
	style.set_corner_radius_all(0)
	style.set_content_margin_all(marge)
	return style


static func label(texte: String, taille: int, couleur: Color) -> Label:
	var l := Label.new()
	l.text = texte
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", POLICE)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	return l


## Bouton crème qui devient vert quand il est sélectionné (souris ou clavier).
static func bouton(texte: String, largeur := 420, taille := 22) -> Button:
	var b := Button.new()
	b.text = texte
	b.custom_minimum_size = Vector2(largeur, 56)
	b.add_theme_font_override("font", POLICE)
	b.add_theme_font_size_override("font_size", taille)
	for nom in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(nom, TEXTE)
	b.add_theme_color_override("font_disabled_color", Color("9AA79F"))
	b.add_theme_stylebox_override("normal", cadre(CREME))
	for nom in ["hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(nom, cadre(VERT))
	b.add_theme_stylebox_override("disabled", cadre(Color("DCD3BE")))
	b.mouse_entered.connect(b.grab_focus)
	b.focus_entered.connect(AudioManager.jouer.bind("curseur"))
	b.pressed.connect(AudioManager.jouer.bind("clic"))
	return b


## Panneau centré avec un titre. Renvoie la boîte où ajouter les boutons.
static func fenetre(parent: Control, titre: String, sous_titre := "") -> VBoxContainer:
	var centre := CenterContainer.new()
	parent.add_child(centre)
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panneau := PanelContainer.new()
	panneau.add_theme_stylebox_override("panel", cadre(CREME, 28))
	centre.add_child(panneau)
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 14)
	panneau.add_child(boite)
	boite.add_child(label(titre, 40, BRUN))
	if sous_titre != "":
		boite.add_child(label(sous_titre, 14, GRIS_VERT))
	var contenu := VBoxContainer.new()
	contenu.add_theme_constant_override("separation", 12)
	boite.add_child(contenu)
	return contenu
