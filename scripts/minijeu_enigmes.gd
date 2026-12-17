extends Minijeu
## Trois énigmes, aucune erreur permise. Haut / bas pour choisir, Entrée pour valider.

# [question, réponses, numéro de la bonne réponse (commence à 0)]
const ENIGMES := [
	["Je tombe sans jamais me faire mal. Qui suis-je ?", ["Une pierre", "La pluie", "Un lapin"], 1],
	["Plus je sèche, plus je suis mouillée. Qui suis-je ?", ["La serviette", "La rivière", "La feuille"], 0],
	["J'ai des dents mais je ne mords pas. Qui suis-je ?", ["Le loup", "L'araignée", "Le peigne"], 2],
]

var _numero := 0
var _choix := 0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("2B2B33"))


func _unhandled_input(event: InputEvent) -> void:
	if _termine:
		return
	if event.is_action_pressed("haut"):
		_choix = posmod(_choix - 1, 3)
	elif event.is_action_pressed("bas"):
		_choix = posmod(_choix + 1, 3)
	elif event.is_action_pressed("interagir"):
		if _choix != ENIGMES[_numero][2]:
			terminer(false, _numero)
		elif _numero == ENIGMES.size() - 1:
			terminer(true, 3)
		else:
			_numero += 1
			_choix = 0
	queue_redraw()


func _draw() -> void:
	var police := ThemeDB.fallback_font
	draw_string(police, Vector2(0, 180), ENIGMES[_numero][0], HORIZONTAL_ALIGNMENT_CENTER, 1280, 34, Color.WHITE)
	for i in 3:
		var couleur := Color("E8D879") if i == _choix else Color.WHITE
		draw_string(police, Vector2(0, 320 + i * 80), ENIGMES[_numero][1][i], HORIZONTAL_ALIGNMENT_CENTER, 1280, 32, couleur)
