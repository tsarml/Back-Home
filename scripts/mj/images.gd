class_name Images
extends RefCounted
## Accès aux images du dossier assets/.


static var _cache: Dictionary = {}


## Les textures sont gardées en mémoire, sinon elles disparaissent après le dessin.
static func texture(nom: String) -> Texture2D:
	if not _cache.has(nom):
		_cache[nom] = load("res://assets/%s.png" % nom)
	return _cache[nom]


## Dessine une image centrée sur « centre », à la hauteur voulue (proportions gardées).
static func poser(ci: CanvasItem, nom: String, centre: Vector2, hauteur: float, teinte := Color.WHITE) -> void:
	ci.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var t := texture(nom)
	var taille := t.get_size() * (hauteur / t.get_height())
	ci.draw_texture_rect(t, Rect2(centre - taille / 2, taille), false, teinte)
