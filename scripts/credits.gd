class_name EcranCredits
extends Control
## Écran de crédits : défilement automatique, noms, rôles et ressources.
## Pour modifier un texte, changer la liste CREDITS ci-dessous.
## Lancés automatiquement par l'écran de fin. À la fin du défilement, retour automatique.
## Touches : E / Espace / Entrée maintenus = plus vite, Échap ou bouton « Retour » = passer.

## Scène à rejoindre en quittant (remplie par l'écran qui ouvre les crédits).
static var retour := ""
## Vrai dès que les crédits ont été lancés : l'écran de fin ne les relance pas en boucle.
static var deja_vus := false

const VITESSE := 50.0
## Secondes d'arrêt sur « Merci d'avoir joué ! » avant le retour automatique.
const PAUSE_FIN := 4.0
const VITESSE_RAPIDE := 200.0
const POLICE := "res://assets/fonts/PixelMonoFallback.ttf"
const FOND := Color("8EAD8A")
const BRUN := Color("6B4326")
const FONCE := Color("263B34")
const CLAIR := Color("F4EBD9")

## Types de lignes : titre, sous (sous-titre), section, role (rôle, nom), texte, espace.
const CREDITS := [
	["titre", "BACK HOME"],
	["sous", "Les maîtres chapardeurs"],
	["espace"],
	["section", "ÉQUIPE"],
	["role", "Programmation", "Tsara (ETU 4274)"],
	["role", "Mini-jeux et game feel", "Leila (ETU 4159)"],
	["role", "Graphisme, interface et son", "Paolah (ETU 4259)"],
	["role", "Direction et narration", "Leila, Paolah et Tsara"],
	["texte", "GDD, scénario, journal de décisions"],
	["espace"],
	["section", "RESSOURCES"],
	["role", "Images Décors Environnements", "Pack d'assets de l'équipe (ETU 4259)"],
	["role", "", "Images générées avec l'aide de Gemini (Google)"],
	["role", "Personnages et illustrations", "Images générées avec l'aide de Gemini (Google) : Oryn, Mama Frog, Rakoto, Vitsika, la famille Rabbits et Bitsi"],
	["role", "Effets sonores et voix", "Équipe, fichiers du dossier sons/ (ETU 4259)"],
	["role", "", "Sons générés avec l'aide de Claude (Anthropic)"],
	["role", "Dialogues audio", "générés avec l'aide de Claude (Anthropic)"],
	["role", "Police de caractères", "PixelMonoFallback (Anthropic)"],
	["role", "Police de caractères", "Police fournie avec l'aide de Claude (Anthropic)"],
	["role", "Moteur de jeu", "Godot Engine 4.7, licence MIT, godotengine.org"],
	["role", "Musique de fond", "« Cozy aventure », composée par synthèse avec l'aide de Claude (Anthropic)"],
    ["role", "Voix du narrateur", "Sons synthétisés avec l'aide de Claude (Anthropic)"],
	["espace"],
	["section", "INSPIRATIONS"],
	["texte", "Arrietty, Poucelina, The Legend of Zelda , Squid Game"],
	["espace"],
	["section", "PROJET"],
	["texte", "ITUniversity · Design et programmation"],
	["espace"],
	["espace"],
	["titre", "Merci d'avoir joué !"],
]

var _contenu: VBoxContainer
var _fin_y := 0.0
var _police: Font = null
var _quitte := false
var _pause := 0.0


func _ready() -> void:
	deja_vus = true
	if ResourceLoader.exists(POLICE):
		_police = load(POLICE)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fond := ColorRect.new()
	fond.color = FOND
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Zone de défilement : tout ce qui sort de l'écran est coupé.
	var zone := Control.new()
	zone.clip_contents = true
	add_child(zone)
	zone.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_contenu = VBoxContainer.new()
	_contenu.add_theme_constant_override("separation", 14)
	_contenu.custom_minimum_size.x = 1000
	zone.add_child(_contenu)
	for ligne in CREDITS:
		_ajouter_ligne(ligne)

	var retour_bouton := _creer_bouton("Retour (Échap)")
	add_child(retour_bouton)
	retour_bouton.position = Vector2(1280 - 220 - 16, 16)
	retour_bouton.pressed.connect(quitter)

	# La taille du contenu n'est connue qu'après un passage de mise en page.
	await get_tree().process_frame
	_contenu.position = Vector2((1280 - _contenu.size.x) / 2.0, 720.0)
	# On s'arrête quand la dernière ligne (« Merci ») arrive au milieu de l'écran.
	_fin_y = 360.0 - _contenu.size.y + 40.0


func _process(delta: float) -> void:
	if _contenu == null or _fin_y == 0.0 or _quitte:
		return
	var vitesse := VITESSE_RAPIDE if Input.is_action_pressed("interagir") else VITESSE
	_contenu.position.y = maxf(_fin_y, _contenu.position.y - vitesse * delta)
	if is_equal_approx(_contenu.position.y, _fin_y):
		_pause += delta
		if _pause >= PAUSE_FIN:
			quitter()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		quitter()


func quitter() -> void:
	if _quitte:
		return
	_quitte = true
	var audio := get_node_or_null("/root/AudioManager")
	if audio != null:
		audio.jouer("clic")
	var cible := retour if retour != "" else "res://scenes/carte.tscn"
	var transition := get_node_or_null("/root/Transition")
	if transition != null:
		transition.aller_vers(cible)
	else:
		get_tree().change_scene_to_file(cible)


func _ajouter_ligne(ligne: Array) -> void:
	match ligne[0]:
		"titre":
			_contenu.add_child(_label(ligne[1], 44, CLAIR, true))
		"sous":
			_contenu.add_child(_label(ligne[1], 26, FONCE))
		"section":
			_contenu.add_child(_label(ligne[1], 28, BRUN))
		"role":
			_contenu.add_child(_label(ligne[1], 18, BRUN))
			_contenu.add_child(_label(ligne[2], 22, FONCE))
		"texte":
			_contenu.add_child(_label(ligne[1], 20, FONCE))
		"espace":
			var vide := Control.new()
			vide.custom_minimum_size.y = 36
			_contenu.add_child(vide)


func _label(texte: String, taille: int, couleur: Color, contour := false) -> Label:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = 1000
	if _police != null:
		label.add_theme_font_override("font", _police)
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	if contour:
		label.add_theme_constant_override("outline_size", 10)
		label.add_theme_color_override("font_outline_color", Color("30483F"))
	return label


func _creer_bouton(texte: String) -> Button:
	var bouton := Button.new()
	bouton.text = texte
	bouton.focus_mode = Control.FOCUS_NONE   # E / Espace / Entrée ne l'actionnent pas par erreur
	bouton.custom_minimum_size = Vector2(220, 44)
	if _police != null:
		bouton.add_theme_font_override("font", _police)
	bouton.add_theme_font_size_override("font_size", 14)
	for couleur in ["font_color", "font_hover_color", "font_pressed_color"]:
		bouton.add_theme_color_override(couleur, FONCE)
	var fonds := {"normal": Color("F4EBD9"), "hover": Color("FFF6E4"), "pressed": Color("EAE0C8")}
	for etat in fonds:
		var style := StyleBoxFlat.new()
		style.bg_color = fonds[etat]
		style.border_color = Color("30483F")
		style.set_border_width_all(3)
		bouton.add_theme_stylebox_override(etat, style)
	return bouton
