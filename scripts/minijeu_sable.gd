extends Epreuve
## Mini-jeu 2 : traverser le sable mouvant, gauche ou droite à chaque étape.
## Une carte montre tout le chemin sûr, une seule fois par tentative.

const GAUCHE := 0
const DROITE := 1
const COLONNES := [520.0, 760.0]
const DEPART := Vector2(640, 660)
const ARRIVEE := Vector2(640, 130)
const HAUTEUR_CASE := 74.0

@export_range(3, 8) var nombre_etapes := 6
@export var duree_carte := 6.0
@export var duree_saut := 0.35
## Score : 100 points, moins ce nombre à chaque chute dans le sable (minimum 20).
@export var points_par_chute := 20
## Coché : un nouveau chemin est tiré après chaque mort.
@export var nouveau_chemin_apres_echec := true

var chemin: Array[int] = []
var etape := 0          # nombre de cases franchies
var chutes := 0         # nombre de fois où Oryn est tombée
var carte_utilisee := false
var carte_visible := false
var en_saut := false

var _pos := DEPART
var _hauteur := 0.0
var _enfoncement := 0.0
var _reste_carte := 0.0
var _stables: Dictionary = {}   # cases déjà réussies : étape -> côté
var _couche_carte: CanvasLayer
var _dessin_carte: Control
var _label_info: Label


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	RenderingServer.set_default_clear_color(Color("E8D0A5"))
	image_reussite = "lapins"
	if not InputMap.has_action("carte"):
		InputMap.add_action("carte")
		var touche := InputEventKey.new()
		touche.physical_keycode = KEY_C
		InputMap.action_add_event("carte", touche)
	_construire_interface()
	_tirer_chemin()
	recommencer()


func _tirer_chemin() -> void:
	chemin.clear()
	for i in nombre_etapes:
		chemin.append(randi() % 2)


func recommencer() -> void:
	if nouveau_chemin_apres_echec and carte_utilisee_ou_avance():
		_tirer_chemin()
	etape = 0
	carte_utilisee = false
	fermer_carte()
	en_saut = false
	_pos = DEPART
	_hauteur = 0.0
	_enfoncement = 0.0
	_stables.clear()
	_maj_texte()
	queue_redraw()


func carte_utilisee_ou_avance() -> bool:
	return carte_utilisee or etape > 0 or _enfoncement > 0.0


## Position à l'écran d'une case (étape 0 = la plus proche du départ).
func position_case(i: int, cote: int) -> Vector2:
	var pas := 390.0 / (nombre_etapes - 1)
	return Vector2(COLONNES[cote], 580.0 - i * pas)


func ouvrir_carte() -> void:
	if not peut_jouer() or en_saut or carte_utilisee:
		return
	carte_utilisee = true
	carte_visible = true
	_reste_carte = duree_carte
	_couche_carte.visible = true
	_dessin_carte.queue_redraw()
	AudioManager.jouer("carte")
	_maj_texte()


func fermer_carte() -> void:
	carte_visible = false
	_couche_carte.visible = false
	_maj_texte()


func sauter(cote: int) -> void:
	if not peut_jouer() or en_saut or carte_visible or etape >= nombre_etapes:
		return
	en_saut = true
	AudioManager.jouer("saut")
	await _animer_saut(position_case(etape, cote))
	_atterrir(cote)


func _animer_saut(cible: Vector2) -> void:
	var origine := _pos
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		_pos = origine.lerp(cible, k)
		_hauteur = sin(k * PI) * 45.0
		, 0.0, 1.0, duree_saut)
	await t.finished


## Détection de la case d'atterrissage.
func _atterrir(cote: int) -> void:
	if cote != chemin[etape]:
		chutes += 1
		AudioManager.jouer("plouf")
		var t := create_tween()
		t.tween_property(self, "_enfoncement", 1.0, 0.5)
		echouer("Sable mouvant ! Oryn s'est enfoncée.", "oryn_peur")
		return   # en_saut reste vrai jusqu'au redémarrage
	_stables[etape] = cote
	etape += 1
	AudioManager.jouer("bloup")
	_maj_texte()
	if etape >= nombre_etapes:
		await _animer_saut(ARRIVEE)
		reussir(maxi(20, 100 - chutes * points_par_chute))
	else:
		en_saut = false


func _unhandled_input(event: InputEvent) -> void:
	if not peut_jouer():
		return
	if event.is_action_pressed("carte"):
		if carte_visible:
			fermer_carte()
		else:
			ouvrir_carte()
	elif event.is_action_pressed("gauche"):
		sauter(GAUCHE)
	elif event.is_action_pressed("droite"):
		sauter(DROITE)


func _process(delta: float) -> void:
	if carte_visible:
		_reste_carte -= delta
		_dessin_carte.queue_redraw()
		if _reste_carte <= 0.0:
			fermer_carte()
	queue_redraw()


func _maj_texte() -> void:
	if _label_info == null:
		return
	var carte := "C : voir la carte (1 seule fois)"
	if carte_visible:
		carte = "Mémorise ! (C pour fermer)"
	elif carte_utilisee:
		carte = "Carte déjà utilisée"
	_label_info.text = "Case %d / %d\nGauche / droite : sauter\n%s" % [etape, nombre_etapes, carte]


func _construire_interface() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color("F4EBD9")
	panel_style.border_color = Color("30483F")
	panel_style.set_border_width_all(3)
	panel_style.set_corner_radius_all(0)

	var titre_panel := Panel.new()
	titre_panel.position = Vector2(20, 14)
	titre_panel.size = Vector2(420, 44)
	titre_panel.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(titre_panel)
	var titre := creer_label(titre_panel, Vector2(10, 8), 12, Color("263B34"))
	titre.text = "2. LE CHAMP DE SABLES MOUVANTS"

	var carte_panel := Panel.new()
	carte_panel.position = Vector2(870, 14)
	carte_panel.size = Vector2(135, 44)
	carte_panel.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(carte_panel)
	var carte_label := creer_label(carte_panel, Vector2(10, 8), 12, Color("263B34"))
	carte_label.text = "CARTE [C]"

	var progression_noms := ["labyrinthe", "sable", "enigmes"]
	for i in 3:
		var slot := Panel.new()
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color("91C57A") if GameState.minijeu_reussi(progression_noms[i]) else Color("EAE0C8")
		slot_style.border_color = Color("30483F")
		slot_style.set_border_width_all(3)
		slot_style.set_corner_radius_all(0)
		slot.add_theme_stylebox_override("panel", slot_style)
		slot.position = Vector2(1164 + i * 30, 27)
		slot.size = Vector2(23, 25)
		hud.add_child(slot)

	var info_panel := Panel.new()
	info_panel.position = Vector2(20, 610)
	info_panel.size = Vector2(500, 90)
	info_panel.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(info_panel)
	_label_info = creer_label(info_panel, Vector2(16, 12), 11, Color("263B34"))
	_label_info.size = Vector2(460, 66)
	_label_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_couche_carte    = CanvasLayer.new()
	_couche_carte.layer = 5
	_couche_carte.visible = false
	add_child(_couche_carte)
	_dessin_carte = Control.new()
	_dessin_carte.draw.connect(_dessiner_carte)
	_couche_carte.add_child(_dessin_carte)


func _image_case(i: int, cote: int) -> String:
	return "case_%d_%d" % [i % 6, cote]


func _dessiner_carte() -> void:
	_dessin_carte.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.35))
	Images.poser(_dessin_carte, "carte", Vector2(640, 365), 690)
	_dessin_carte.draw_string(ThemeDB.fallback_font, Vector2(490, 165), "Carte : %d s" % ceili(_reste_carte),
			HORIZONTAL_ALIGNMENT_CENTER, 300, 26, Color.BLACK)
	var pas := 380.0 / nombre_etapes
	for i in nombre_etapes:
		for cote in 2:
			var centre := Vector2(590 + cote * 100, 560 - (i + 0.5) * pas)
			var sure: bool = chemin[i] == cote
			if sure:
				_dessin_carte.draw_circle(centre, pas * 0.55, Color("76B729"))
			Images.poser(_dessin_carte, _image_case(i, cote), centre, pas - 4, Color.WHITE if sure else Color(1, 1, 1, 0.35))


func _draw() -> void:
	draw_texture_rect(Images.texture("grass_field"), Rect2(0, 0, 1280, 720), false)
	draw_texture_rect(Images.texture("champ_sable"), Rect2(390, 145, 500, 490), false)
	Images.poser(self, "maison_lapin", Vector2(640, 90), 105)
	Images.poser(self, "fourmi", Vector2(470, 665), 38)
	# Toutes les cases se ressemblent : impossible de deviner.
	for i in nombre_etapes:
		for cote in 2:
			var teinte := Color("9BE06A") if _stables.get(i, -1) == cote else Color.WHITE
			Images.poser(self, _image_case(i, cote), position_case(i, cote), HAUTEUR_CASE, teinte)
	var arrive := etape >= nombre_etapes
	if arrive:
		Images.poser(self, "lapins", Vector2(820, 100), 78)
	var pose := "oryn_en_route"
	if _enfoncement > 0.0:
		pose = "oryn_peur"
	elif en_saut or arrive:
		pose = "oryn_rentre"
	var hauteur := 42.0 * (1.0 - _enfoncement * 0.7)
	var centre := _pos + Vector2(0, -28 - _hauteur + _enfoncement * 30)
	Images.poser(self, pose, centre, hauteur, Color(1, 1, 1, 1.0 - _enfoncement * 0.5))
