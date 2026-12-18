extends Epreuve
## Mini-jeu 3 : les trois énigmes de Bitsy. Une erreur et Oryn meurt.

## question, réponses, numéro de la bonne réponse (commence à 0).
const ENIGMES := [
	{
		"question": "Je n'ai pas encore de pattes, je nage,\net un jour je sauterai comme ma maman.\nQui suis-je ?",
		"reponses": ["Un petit poisson", "Un têtard", "Une libellule", "Un ver de terre"],
		"bonne": 1,
	},
	{
		"question": "Combien d'enfants a le PAPA LAPIN ?",
		"reponses": ["2", "3", "1", "4"],
		"bonne": 0,
	},
	{
		"question": "Je suis tombée du ciel toute la nuit,\net c'est à cause de moi que tu es loin de chez toi.\nQui suis-je ?",
		"reponses": ["La pluie", "La nuit", "La rivière", "La rosée"],
		"bonne": 0,
	},
]
const ORYN := Vector2(290, 450)

@export var melanger_reponses := true

var numero := 0
var choix := 0
## Réponses affichées et position de la bonne (après mélange).
var reponses: Array = []
var bonne := 0
var liberee := false

var _en_pause := false
var _phase := 0.0
var _oryn := ORYN
var _label_titre: Label
var _label_question: Label
var _boutons: Array[Button] = []


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("2B2B33"))
	AudioManager.jouer("toile")
	image_reussite = "maison_oryn"
	_construire_interface()
	recommencer()


func recommencer() -> void:
	numero = 0
	liberee = false
	_en_pause = false
	_oryn = ORYN
	_afficher_enigme()


func _construire_interface() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)
	_label_titre = creer_label(hud, Vector2(580, 50), 28, Color("E8D879"))
	_label_question = creer_label(hud, Vector2(580, 110), 30, Color.WHITE)
	for i in 4:
		var bouton := Button.new()
		bouton.position = Vector2(580, 290 + i * 90)
		bouton.size = Vector2(620, 70)
		bouton.focus_mode = Control.FOCUS_NONE
		bouton.add_theme_font_size_override("font_size", 28)
		bouton.pressed.connect(repondre.bind(i))
		bouton.mouse_entered.connect(_selectionner.bind(i))
		hud.add_child(bouton)
		_boutons.append(bouton)
	creer_label(hud, Vector2(580, 670), 20, Color(1, 1, 1, 0.6)).text = \
			"Haut / bas puis Entrée, touches 1 à 4, ou clic"


func _afficher_enigme() -> void:
	var enigme: Dictionary = ENIGMES[numero]
	var ordre := [0, 1, 2, 3]
	if melanger_reponses:
		ordre.shuffle()
	reponses = ordre.map(func(i: int) -> String: return enigme["reponses"][i])
	bonne = ordre.find(enigme["bonne"])
	_label_titre.text = "Énigme %d / %d" % [numero + 1, ENIGMES.size()]
	_label_question.text = enigme["question"]
	for i in 4:
		_boutons[i].text = "%d.  %s" % [i + 1, reponses[i]]
		_boutons[i].visible = true
	_selectionner(0)


func _selectionner(i: int) -> void:
	if i != choix:
		AudioManager.jouer("curseur", -9.0)
	choix = i
	for j in _boutons.size():
		_boutons[j].modulate = Color("E8D879") if j == choix else Color.WHITE


## Détection et vérification de la réponse choisie.
func repondre(i: int) -> void:
	if not peut_jouer() or _en_pause:
		return
	AudioManager.jouer("clic")
	_selectionner(i)
	if i != bonne:
		AudioManager.jouer("mauvaise")
		_boutons[i].modulate = Color("E4572E")
		echouer("Mauvaise réponse ! Bitsy a dévoré Oryn.", "bitsy_mange")
		return
	_en_pause = true
	AudioManager.jouer("bonne")
	_boutons[i].modulate = Color("76B729")
	numero += 1
	if numero >= ENIGMES.size():
		_liberer()
	else:
		await get_tree().create_timer(0.8, false).timeout
		_en_pause = false
		_afficher_enigme()


func _liberer() -> void:
	liberee = true
	_label_titre.text = "Bravo !"
	_label_question.text = "Grr... Bitsy détache Oryn.\nElle est libre !"
	for bouton in _boutons:
		bouton.visible = false
	var t := create_tween()
	t.tween_property(self, "_oryn", Vector2(160, 560), 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "_oryn", Vector2(400, 570), 1.0)
	await t.finished
	reussir(ENIGMES.size())


func _unhandled_input(event: InputEvent) -> void:
	if not peut_jouer() or _en_pause:
		return
	if event.is_action_pressed("haut"):
		_selectionner(posmod(choix - 1, 4))
	elif event.is_action_pressed("bas"):
		_selectionner(posmod(choix + 1, 4))
	elif event.is_action_pressed("interagir"):
		repondre(choix)
	elif event is InputEventKey and event.pressed and not event.echo:
		# physical_keycode : marche aussi sur la rangée de chiffres d'un clavier AZERTY.
		var n: int = event.physical_keycode - KEY_1
		if n >= 0 and n < 4:
			repondre(n)


func _process(delta: float) -> void:
	_phase += delta
	queue_redraw()


func _draw() -> void:
	# La trappe du conduit d'aération.
	draw_rect(Rect2(40, 10, 500, 700), Color("6F7D6E"))
	draw_texture_rect(Images.texture("trappe"), Rect2(40, 10, 500, 700), false)
	if liberee:
		Images.poser(self, "maison_oryn", Vector2(400, 530), 190)
		Images.poser(self, "oryn_rentre", _oryn + Vector2(0, -absf(sin(_phase * 8.0)) * 14), 210)
	else:
		Images.poser(self, "oryn_toile", _oryn + Vector2(sin(_phase * 3.0) * 4, 0), 390)
		# Les fils qui retiennent Oryn cassent à chaque bonne réponse.
		for i in range(numero, ENIGMES.size()):
			for j in 3:
				var a := (i * 3 + j) * TAU / 9 + 0.3
				draw_line(_oryn + Vector2.from_angle(a) * 225, _oryn + Vector2.from_angle(a) * 70, Color.WHITE, 4.0)
	var balance := Vector2(0, sin(_phase * 2.0) * 10)
	draw_line(Vector2(290, 0), Vector2(290, 90) + balance, Color.WHITE, 2.0)
	Images.poser(self, "bitsy", Vector2(290, 140) + balance, 210)
