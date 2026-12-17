extends Minijeu
## Trouver Rakoto (R) puis revenir vers Mama Frog (M) avant la fin du temps.

const PLAN := [
	"#####################",
	"#M..#...........#...#",
	"###.#.#########.###.#",
	"#...#.#.......#.....#",
	"#.###.#.#.#########.#",
	"#.#...#.#...#.......#",
	"#.#.#.#.###.#.#######",
	"#.#.#.#...#...#...#.#",
	"#.#.#.###.#####.#.#.#",
	"#.#.#.#R#.......#...#",
	"#.###.#.###########.#",
	"#.....#.............#",
	"#####################",
]
const CASE := 50
const ORIGINE := Vector2(115, 65)

var _oryn := Vector2i(1, 1)
var _temps := 90.0
var _trouve := false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("C2D78B"))


func _process(delta: float) -> void:
	if _termine:
		return
	_temps -= delta
	queue_redraw()
	if _temps <= 0:
		terminer(false, 0)


func _unhandled_input(event: InputEvent) -> void:
	if _termine:
		return
	var directions := {"haut": Vector2i.UP, "bas": Vector2i.DOWN, "gauche": Vector2i.LEFT, "droite": Vector2i.RIGHT}
	for action in directions:
		if event.is_action_pressed(action, true):
			var cible: Vector2i = _oryn + directions[action]
			if PLAN[cible.y][cible.x] == "#":
				return
			_oryn = cible
			if PLAN[cible.y][cible.x] == "R":
				_trouve = true
			elif PLAN[cible.y][cible.x] == "M" and _trouve:
				terminer(true, int(_temps))


func _draw() -> void:
	for y in PLAN.size():
		for x in PLAN[y].length():
			var c: String = PLAN[y][x]
			var centre := ORIGINE + Vector2(x, y) * CASE + Vector2(CASE, CASE) / 2
			if c == "#":
				draw_rect(Rect2(ORIGINE + Vector2(x, y) * CASE, Vector2(CASE, CASE)), Color("526F5B"))
			elif c == "M":
				draw_circle(centre, 19, Color("8EAD8A"))
			elif c == "R" and not _trouve:
				draw_circle(centre, 14, Color("2E5E2E"))
	draw_circle(ORIGINE + Vector2(_oryn) * CASE + Vector2(CASE, CASE) / 2, 16, Color("A77B58"))
	var consigne := "Ramène Rakoto à Mama Frog" if _trouve else "Trouve Rakoto"
	draw_string(ThemeDB.fallback_font, Vector2(24, 45), "%s   Temps : %d" % [consigne, ceili(_temps)], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color.BLACK)
