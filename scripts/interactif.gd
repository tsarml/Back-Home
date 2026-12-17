class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le signal « active » permet de brancher n'importe quelle action
## (la borne d'un minijeu, par exemple).

signal active

@export var libelle := "Borne"

## Vrai quand le joueur est à portée (mis à jour par le joueur).
var proche := false


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	proche = valeur
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(-25, -18, 50, 36)
	draw_rect(rect, Color("F4EBD9"))
	draw_rect(rect, Color("30483F"), false, 3.0)
	draw_rect(Rect2(-19, -12, 38, 24), Color("D9C9A8"), false, 1.0)
	_dessiner_texte(libelle, Vector2(0, -28))
	_dessiner_invite()


func _dessiner_texte(texte: String, position_texte: Vector2) -> void:
	draw_string(ThemeDB.fallback_font, position_texte - Vector2(60, 0), texte,
			HORIZONTAL_ALIGNMENT_CENTER, 120, 14, Color("263B34"))


func _dessiner_invite() -> void:
	if proche:
		draw_rect(Rect2(-10, -58, 20, 20), Color("F4EBD9"))
		draw_rect(Rect2(-10, -58, 20, 20), Color("30483F"), false, 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(-4, -43), "E",
				HORIZONTAL_ALIGNMENT_CENTER, 8, 12, Color("263B34"))
