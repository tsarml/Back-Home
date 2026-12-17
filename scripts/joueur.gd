class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Le rendu utilise deux images pixel art, sans modifier le déplacement.

@export var vitesse := 240.0
@export var couleur := Color("76B729")

var _sprite: AnimatedSprite2D
var _temps_pas := 0.0


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.global_scale = Vector2.ONE
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)
	_creer_sprite()


func _creer_sprite() -> void:
	var frames := SpriteFrames.new()
	frames.add_animation("marche")
	frames.set_animation_speed("marche", 7.0)
	frames.set_animation_loop("marche", true)
	frames.add_frame("marche", load("res://assets/oryn_marche_1.png"))
	frames.add_frame("marche", load("res://assets/oryn_marche_2.png"))
	_sprite = AnimatedSprite2D.new()
	_sprite.name = "OrynPixel"
	_sprite.sprite_frames = frames
	_sprite.animation = "marche"
	_sprite.scale = Vector2(0.8, 0.8)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_sprite.z_index = 5
	add_child(_sprite)
	_sprite.stop()
	_sprite.frame = 0


func _physics_process(delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()
	if get_real_velocity().length() > 1.0:
		_temps_pas += delta
		if _temps_pas >= 0.32:
			AudioManager.jouer("pas", -12.0)
			_temps_pas = 0.0
	else:
		_temps_pas = 0.0
	if _sprite != null:
		if velocity.length() > 1.0:
			if not _sprite.is_playing():
				_sprite.play("marche")
		else:
			_sprite.stop()
			_sprite.frame = 0


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				AudioManager.jouer("clic")
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)
