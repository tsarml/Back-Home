extends Node2D
## Menu de test : sert uniquement à lancer chaque mini-jeu (pas à intégrer).

const JEUX := [
	["labyrinthe", "1. Labyrinthe d'herbe"],
	["sable", "2. Sable mouvant"],
	["enigmes", "3. Énigmes de Bitsy"],
]


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("8EAD8A"))
	var boite := VBoxContainer.new()
	boite.position = Vector2(390, 160)
	boite.size = Vector2(500, 400)
	boite.add_theme_constant_override("separation", 24)
	add_child(boite)
	var titre := Label.new()
	titre.text = "Back Home : test des mini-jeux"
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.add_theme_font_size_override("font_size", 34)
	boite.add_child(titre)
	for jeu in JEUX:
		var bouton := Button.new()
		bouton.text = jeu[1] + ("   (réussi)" if GameState.minijeu_reussi(jeu[0]) else "")
		bouton.custom_minimum_size = Vector2(500, 80)
		bouton.add_theme_font_size_override("font_size", 30)
		bouton.pressed.connect(_lancer.bind(jeu[0]))
		boite.add_child(bouton)
	var aide := Label.new()
	aide.text = "Clic ou touches 1 à 3.  Échap dans un mini-jeu : retour ici."
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aide.add_theme_font_size_override("font_size", 20)
	boite.add_child(aide)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var n: int = event.physical_keycode - KEY_1
		if n >= 0 and n < JEUX.size():
			_lancer(JEUX[n][0])


func _lancer(nom: String) -> void:
	GameState.minijeu_en_cours = nom
	GameState.lieu_retour = Epreuve.MENU_TEST
	Transition.aller_vers("res://scenes/minijeux/minijeu_%s.tscn" % nom)
