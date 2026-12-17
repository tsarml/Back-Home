extends Minijeu
## 6 sauts : le bon côté s'allume brièvement, puis il faut choisir.

const SAUTS := 6

var _saut := 0
var _bon := 0
var _indice := 0.0


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("E8D0A5"))
	_suivant()


func _suivant() -> void:
	_bon = randi() % 2
	_indice = 0.7


func _process(delta: float) -> void:
	_indice -= delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _termine or _indice > 0:
		return
	var choix := -1
	if event.is_action_pressed("gauche"):
		choix = 0
	elif event.is_action_pressed("droite"):
		choix = 1
	if choix == -1:
		return
	if choix != _bon:
		terminer(false, _saut)
		return
	_saut += 1
	if _saut >= SAUTS:
		terminer(true, _saut)
	else:
		_suivant()


func _draw() -> void:
	for cote in 2:
		var couleur := Color("A4BE70") if _indice > 0 and cote == _bon else Color("A77B58")
		draw_rect(Rect2(300 + cote * 480, 250, 200, 140), couleur)
	draw_circle(Vector2(640, 600), 22, Color("526F5B"))
	var texte := "Regarde..." if _indice > 0 else "Gauche ou droite ?"
	draw_string(ThemeDB.fallback_font, Vector2(0, 120), "%s   Saut %d / %d" % [texte, _saut + 1, SAUTS], HORIZONTAL_ALIGNMENT_CENTER, 1280, 36, Color.BLACK)
