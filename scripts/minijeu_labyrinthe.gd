extends Epreuve
## Mini-jeu 1 : retrouver le têtard Rakoto et rejoindre la sortie en 90 s.

## Murs tirés de labyrinthe.png (voir outils/extraire_labyrinthe.py).
const PLAN: Array = preload("res://scripts/mj/plan_labyrinthe.gd").PLAN
## Cases du plan (colonne, ligne). La sortie est l'ouverture du mur de gauche.
const DEPART_CASE := Vector2i(1, 23)
const SORTIE_CASE := Vector2i(0, 23)
const TETARD_CASE := Vector2i(71, 23)
const MUR := 6.0
const COULOIR := 20.8
const ORIGINE := Vector2(58, 74)

@export var temps_limite := 90.0
@export var vitesse := 150.0
## Coché : on ne voit qu'autour d'Oryn. Décoché : labyrinthe entièrement éclairé.
@export var brouillard := true
@export var rayon_vision := 110.0

var temps := 0.0
var tetard_trouve := false
var oryn: CharacterBody2D
var depart := Vector2.ZERO
var sortie := Vector2.ZERO
var pos_tetard := Vector2.ZERO

var _pose := "oryn_devant"
var _phase := 0.0
var _temps_pas := 0.0
var _persos: Node2D
var _label_temps: Label
var _label_consigne: Label


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	RenderingServer.set_default_clear_color(Color("8EAD8A"))
	image_reussite = "mama_rakoto"
	_construire()
	recommencer()


func recommencer() -> void:
	temps = temps_limite
	tetard_trouve = false
	_pose = "oryn_devant"
	oryn.position = depart
	oryn.velocity = Vector2.ZERO
	_label_consigne.text = "Trouve Rakoto le têtard !"
	_maj_affichage()


## Rectangle à l'écran d'une case du plan (indice pair = mur fin, impair = couloir).
static func rect_case(x: int, y: int) -> Rect2:
	var pas := MUR + COULOIR
	var coin := ORIGINE + Vector2((x / 2) * pas + (x % 2) * MUR, (y / 2) * pas + (y % 2) * MUR)
	return Rect2(coin, Vector2(COULOIR if x % 2 else MUR, COULOIR if y % 2 else MUR))


static func centre(x: int, y: int) -> Vector2:
	return rect_case(x, y).get_center()


## Les murs voisins d'une même ligne sont regroupés en un seul rectangle.
static func rects_murs() -> Array[Rect2]:
	var liste: Array[Rect2] = []
	for y in PLAN.size():
		var x := 0
		while x < PLAN[y].length():
			if PLAN[y][x] != "#":
				x += 1
				continue
			var rect := rect_case(x, y)
			while x + 1 < PLAN[y].length() and PLAN[y][x + 1] == "#":
				x += 1
				rect = rect.merge(rect_case(x, y))
			liste.append(rect)
			x += 1
	return liste


func _construire() -> void:
	depart = centre(DEPART_CASE.x, DEPART_CASE.y)
	sortie = centre(SORTIE_CASE.x, SORTIE_CASE.y)
	pos_tetard = centre(TETARD_CASE.x, TETARD_CASE.y)

	var murs := StaticBody2D.new()
	add_child(murs)
	var rects := rects_murs()
	# Ferme l'ouverture derrière la sortie pour qu'Oryn ne sorte pas de l'écran.
	rects.append(Rect2(sortie - Vector2(MUR + 16, 16), Vector2(12, 32)))
	for r in rects:
		var forme := CollisionShape2D.new()
		var rectangle := RectangleShape2D.new()
		rectangle.size = r.size
		forme.shape = rectangle
		forme.position = r.get_center()
		murs.add_child(forme)

	oryn = CharacterBody2D.new()
	oryn.motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var corps := CollisionShape2D.new()
	var cercle := CircleShape2D.new()
	cercle.radius = 7.5
	corps.shape = cercle
	oryn.add_child(corps)
	oryn.position = depart
	add_child(oryn)

	_creer_zone(pos_tetard).body_entered.connect(_on_tetard)
	_creer_zone(sortie).body_entered.connect(_on_sortie)

	_persos = Node2D.new()
	_persos.draw.connect(_dessiner_persos)
	add_child(_persos)

	var hud := CanvasLayer.new()
	add_child(hud)

	var titre_panel := Panel.new()
	titre_panel.position = Vector2(20, 14)
	titre_panel.size = Vector2(370, 44)
	var titre_style := StyleBoxFlat.new()
	titre_style.bg_color = Color("F4EBD9")
	titre_style.border_color = Color("30483F")
	titre_style.set_border_width_all(3)
	titre_style.set_corner_radius_all(0)
	titre_panel.add_theme_stylebox_override("panel", titre_style)
	hud.add_child(titre_panel)
	var titre := creer_label(titre_panel, Vector2(10, 8), 12, Color("263B34"))
	titre.text = "1. LE LABYRINTHE VERDOYANT"

	var temps_panel := Panel.new()
	temps_panel.position = Vector2(555, 14)
	temps_panel.size = Vector2(170, 44)
	temps_panel.add_theme_stylebox_override("panel", titre_style)
	hud.add_child(temps_panel)
	_label_temps = creer_label(temps_panel, Vector2(18, 8), 16, Color("B45D4C"))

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

	var dialogue_panel := Panel.new()
	dialogue_panel.position = Vector2(500, 620)
	dialogue_panel.size = Vector2(760, 75)
	dialogue_panel.add_theme_stylebox_override("panel", titre_style)
	hud.add_child(dialogue_panel)
	_label_consigne = creer_label(dialogue_panel, Vector2(18, 16), 20, Color("263B34"))
	_label_consigne.size = Vector2(720, 48)
	_label_consigne.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _creer_zone(pos: Vector2) -> Area2D:
	var zone := Area2D.new()
	zone.position = pos
	var forme := CollisionShape2D.new()
	var cercle := CircleShape2D.new()
	cercle.radius = 5.0
	forme.shape = cercle
	zone.add_child(forme)
	add_child(zone)
	return zone


func _on_tetard(corps: Node2D) -> void:
	if corps != oryn or tetard_trouve or not peut_jouer():
		return
	tetard_trouve = true
	_label_consigne.text = "Rakoto est avec toi ! Retourne à la sortie, à gauche."
	AudioManager.jouer("apparition")
	AudioManager.jouer_voix("Rakoto")


func _on_sortie(corps: Node2D) -> void:
	if corps != oryn or not peut_jouer():
		return
	if tetard_trouve:
		reussir(ceili(temps))
	else:
		_label_consigne.text = "Pas sans Rakoto ! Trouve-le d'abord."


func _physics_process(delta: float) -> void:
	if not peut_jouer():
		return
	var direction := Input.get_vector("gauche", "droite", "haut", "bas")
	oryn.velocity = direction * vitesse
	oryn.move_and_slide()
	if direction != Vector2.ZERO:
		_temps_pas += delta
		if _temps_pas >= 0.32:
			AudioManager.jouer("pas", -12.0)
			_temps_pas = 0.0
		_phase += delta * 14.0
		if tetard_trouve:
			_pose = "oryn_tetard"
		else:
			_pose = "oryn_en_route" if direction.y < 0 else "oryn_devant"
	else:
		_temps_pas = 0.0

	var avant := ceili(temps)
	temps = maxf(0.0, temps - delta)
	if ceili(temps) != avant and temps > 0.0 and temps <= 10.0:
		AudioManager.jouer("tictac", -8.0)
	_maj_affichage()
	if temps <= 0.0:
		echouer("Temps écoulé !", "mama_pleure")


func _maj_affichage() -> void:
	var s := ceili(temps)
	_label_temps.text = "%d:%02d" % [s / 60, s % 60]
	_label_temps.add_theme_color_override("font_color", Color("B45D4C") if s <= 15 else Color("263B34"))
	_persos.queue_redraw()


func _draw() -> void:
	draw_texture_rect(Images.texture("labyrinthe_bg"), Rect2(0, 0, 1280, 720), false)
	var haie := Images.texture("hedge_tile")
	for r in rects_murs():
		# L'habillage suit les rectangles issus du PLAN existant : aucune collision ni case ne change.
		draw_texture_rect(haie, r, false)


func _dessiner_persos() -> void:
	# Flèche de sortie et halos pour repérer les personnages dans le labyrinthe.
	_persos.draw_colored_polygon(PackedVector2Array([sortie + Vector2(-36, 0), sortie + Vector2(-22, -10),
			sortie + Vector2(-22, 10)]), Color("E8792B"))
	_persos.draw_circle(oryn.position, 13, Color(1.0, 0.75, 0.1, 0.65))
	if not tetard_trouve:
		_persos.draw_circle(pos_tetard, 15, Color(0.95, 0.35, 0.2, 0.45 + 0.2 * sin(temps * 6.0)))
	Images.poser(_persos, "mama_pleure", Vector2(29, sortie.y - 38), 52)
	if not tetard_trouve:
		Images.poser(_persos, "tetard", pos_tetard + Vector2(0, sin(temps * 6.0) * 2), 34)
	var saut := absf(sin(_phase)) * 2.0
	Images.poser(_persos, _pose, oryn.position + Vector2(0, -7 - saut), 36)
	if brouillard:
		# Anneau très épais : tout ce qui dépasse le rayon de vision est caché.
		_persos.draw_arc(oryn.position, rayon_vision + 900.0, 0, TAU, 160, Color(0.12, 0.2, 0.14), 1800.0)
