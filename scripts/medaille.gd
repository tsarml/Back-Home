class_name Medaille
extends Control
## Médaille dessinée en code : ruban, disque et étoile (pas besoin d'image).

const COULEURS := {
	"or": [Color("E8B923"), Color("8A6A12")],
	"argent": [Color("C9D1D3"), Color("6F7A7C")],
	"bronze": [Color("CD8B4A"), Color("7A4A22")],
}

var rang := "bronze"


func _init() -> void:
	custom_minimum_size = Vector2(120, 120)


func _draw() -> void:
	var centre := Vector2(60, 66)
	var fond: Color = COULEURS[rang][0]
	var bord: Color = COULEURS[rang][1]
	# Ruban
	draw_rect(Rect2(34, 4, 22, 40), UiPixel.VERT)
	draw_rect(Rect2(64, 4, 22, 40), UiPixel.VERT_FONCE)
	# Disque
	draw_circle(centre, 46, bord)
	draw_circle(centre, 40, fond)
	draw_circle(centre + Vector2(-14, -14), 8, fond.lightened(0.4))
	# Étoile
	var etoile := PackedVector2Array()
	for i in 10:
		var rayon := 24.0 if i % 2 == 0 else 10.0
		var angle := -PI / 2 + i * PI / 5
		etoile.append(centre + Vector2(cos(angle), sin(angle)) * rayon)
	draw_colored_polygon(etoile, bord)
