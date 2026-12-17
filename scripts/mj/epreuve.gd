class_name Epreuve
extends Minijeu

const POLICE_PIXEL: Font = preload("res://assets/fonts/PixelMonoFallback.ttf")
## Base commune aux trois mini-jeux de Leila.
## Hérite du Minijeu de l'équipe : la réussite passe par terminer(true, score).
## Un échec ne quitte PAS le mini-jeu : il le fait recommencer.

## Émis à chaque échec (utile pour l'intégration : compteur de morts, dialogue...).
signal echoue(raison: String)

const DUREE_ECHEC := 1.8
const MENU_TEST := "res://scenes/menu.tscn"

## Vrai pendant l'écran d'échec : toutes les commandes sont ignorées.
var bloque := false
## Image (dossier assets/) affichée sur l'écran de réussite.
var image_reussite := ""


## À redéfinir : remet le mini-jeu dans son état de départ.
func recommencer() -> void:
	pass


func peut_jouer() -> bool:
	return not bloque and not _termine


func echouer(raison: String, image := "") -> void:
	if not peut_jouer():
		return
	bloque = true
	echoue.emit(raison)
	jouer_son(130.0, 0.5)
	secouer()

	var couche := CanvasLayer.new()
	couche.layer = 15
	add_child(couche)
	if image == "bitsy_mange":
		var ecran := TextureRect.new()
		ecran.texture = load("res://assets/game_over_screen.png")
		ecran.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ecran.stretch_mode = TextureRect.STRETCH_SCALE
		ecran.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ecran.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		couche.add_child(ecran)
	else:
		var fond := ColorRect.new()
		fond.color = Color(0.13, 0.20, 0.17, 0.88)
		couche.add_child(fond)
		fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var texte := creer_label(couche, Vector2(0, 300), 24, Color("F4EBD9"))
		texte.size = Vector2(1280, 120)
		texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texte.text = raison + "\\nOn recommence..."

	await get_tree().create_timer(DUREE_ECHEC).timeout
	couche.queue_free()
	recommencer()
	bloque = false


func reussir(score: int) -> void:
	if not peut_jouer():
		return
	jouer_son(880.0, 0.4)
	terminer(true, score)


func _vignette(parent: Node, nom: String, cadre: Rect2) -> TextureRect:
	var vignette := TextureRect.new()
	vignette.texture = Images.texture(nom)
	vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vignette.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vignette.position = cadre.position
	vignette.size = cadre.size
	parent.add_child(vignette)
	return vignette


## Ajoute l'image de réussite à l'écran de fin de la classe Minijeu.
func _afficher_resultat(reussi: bool, score: int) -> void:
	super(reussi, score)
	if reussi and image_reussite != "":
		var couche := CanvasLayer.new()
		couche.layer = 21
		add_child(couche)
		_vignette(couche, image_reussite, Rect2(440, 20, 400, 270))


func secouer(force := 12.0) -> void:
	var t := create_tween()
	for i in 6:
		var ecart := Vector2(randf_range(-force, force), randf_range(-force, force))
		t.tween_property(self, "position", ecart, 0.04)
	t.tween_property(self, "position", Vector2.ZERO, 0.04)


## Petit « bip » fabriqué par le code : aucun fichier son nécessaire.
func jouer_son(frequence: float, duree := 0.12) -> void:
	const TAUX := 22050
	var n := int(TAUX * duree)
	var donnees := PackedByteArray()
	donnees.resize(n * 2)
	for i in n:
		var volume := 0.25 * (1.0 - float(i) / n)
		donnees.encode_s16(i * 2, int(sin(TAU * frequence * i / TAUX) * volume * 32767))
	var flux := AudioStreamWAV.new()
	flux.format = AudioStreamWAV.FORMAT_16_BITS
	flux.mix_rate = TAUX
	flux.data = donnees
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = flux
	add_child(lecteur)
	lecteur.finished.connect(lecteur.queue_free)
	lecteur.play()


func creer_label(parent: Node, pos: Vector2, taille: int, couleur: Color) -> Label:
	var label := Label.new()
	label.position = pos
	label.add_theme_font_override("font", POLICE_PIXEL)
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	parent.add_child(label)
	return label


## Échap : retour au menu de test (sans effet dans le jeu complet).
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and GameState.lieu_retour == MENU_TEST:
		retour()
