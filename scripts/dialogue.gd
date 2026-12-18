extends CanvasLayer
## Boîte de dialogue globale (autoload « Dialogue »).
##
## Usage :
##   await Dialogue.jouer("id_du_dialogue")        # lit res://dialogues/dialogues.json
##   await Dialogue.dire("Nom", "Une réplique")    # réplique rapide, sans fichier
##
## Les répliques se modifient dans dialogues/dialogues.json, sans toucher au code.
##
## Langue : le bouton FR / MLG de la boîte lit dialogues/dialogues_mg.json.
##   Mêmes identifiants et même nombre de lignes que dialogues.json.
##   Seuls "nom" et "lignes" y sont lus : les effets (objet, drapeau) viennent toujours du fichier français.
##   Une réplique ou un dialogue sans version malagasy reste en français.
## Passer : le bouton « Passer » (ou Échap) ferme le dialogue en appliquant ses effets (objet, drapeau).

signal dialogue_fini

const FICHIER := "res://dialogues/dialogues.json"
const FICHIER_MG := "res://dialogues/dialogues_mg.json"
const POLICE_PIXEL: Font = preload("res://assets/fonts/PixelMonoFallback.ttf")
const INTERVALLE_MARMONNEMENT := 0.12
const FICHIER_REGLAGES := "user://reglages_dialogue.cfg"

## Vrai pendant qu'un dialogue est affiché : le joueur ne peut pas bouger.
var actif := false
## Langue des répliques : "fr" ou "mlg". Mémorisée d'une partie à l'autre.
var langue := "fr"

var _donnees: Dictionary = {}
var _donnees_mg: Dictionary = {}
var _lignes: Array = []
var _lignes_mlg: Array = []
var _nom_mlg := ""
var _index := 0
var _effets: Dictionary = {}
var _nom_dialogue := ""
var _temps_marmonnement := 0.0
var _panneau: PanelContainer
var _label_nom: Label
var _label_texte: Label
var _bouton_langue: Button
var _bouton_passer: Button
var _tween: Tween


func _ready() -> void:
	layer = 50
	_charger_langue()
	_charger()
	_construire()
	_panneau.visible = false


func jouer(id: String) -> void:
	if not _donnees.has(id):
		push_warning("Dialogue introuvable : " + id)
		return
	var d: Dictionary = _donnees[id]
	var mg: Dictionary = _donnees_mg.get(id, {})
	if mg.has("lignes") and mg["lignes"].size() != d.get("lignes", []).size():
		push_warning("dialogues_mg.json : « %s » n'a pas le même nombre de lignes que le français." % id)
	await _jouer_donnees(d.get("nom", ""), d.get("lignes", []), d, str(mg.get("nom", "")), mg.get("lignes", []))


func dire(nom: String, texte: String) -> void:
	await _jouer_donnees(nom, [texte], {})


func interrompre() -> void:
	if not actif:
		return
	if _tween != null and _tween.is_running():
		_tween.kill()
	_panneau.visible = false
	actif = false
	_effets.clear()
	dialogue_fini.emit()


func _jouer_donnees(nom: String, lignes: Array, effets: Dictionary, nom_mlg := "", lignes_mlg: Array = []) -> void:
	if actif or lignes.is_empty():
		return
	actif = true
	_lignes = lignes
	_lignes_mlg = lignes_mlg
	_nom_mlg = nom_mlg
	_effets = effets
	_nom_dialogue = nom
	_index = 0
	_temps_marmonnement = 0.0
	_maj_nom()
	_panneau.visible = true
	_afficher_ligne()
	await dialogue_fini


func _afficher_ligne() -> void:
	var texte := _texte_ligne()
	_label_texte.text = texte
	_label_texte.visible_ratio = 0.0
	_temps_marmonnement = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_label_texte, "visible_ratio", 1.0, maxf(0.2, texte.length() * 0.02))


## Réplique courante dans la langue choisie (français si la traduction manque).
func _texte_ligne() -> String:
	if langue == "mlg" and _index < _lignes_mlg.size() and str(_lignes_mlg[_index]) != "":
		return str(_lignes_mlg[_index])
	return str(_lignes[_index])


func _maj_nom() -> void:
	var nom := _nom_dialogue
	if langue == "mlg" and _nom_mlg != "":
		nom = _nom_mlg
	_label_nom.text = nom
	_label_nom.visible = nom != ""


func _changer_langue() -> void:
	langue = "mlg" if langue == "fr" else "fr"
	_maj_boutons()
	_sauver_langue()
	AudioManager.jouer("clic")
	if actif:
		_maj_nom()
		_label_texte.text = _texte_ligne()   # l'affichage progressif continue sur le nouveau texte


## Ferme le dialogue tout de suite. Les effets (objet, drapeau) sont quand même appliqués.
func passer() -> void:
	if not actif:
		return
	if _tween != null and _tween.is_running():
		_tween.kill()
	AudioManager.jouer("clic")
	_terminer()


func _maj_boutons() -> void:
	_bouton_langue.text = "Langue : " + langue.to_upper()
	_bouton_passer.text = "Passer >>"


func _charger_langue() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(FICHIER_REGLAGES) == OK and str(cfg.get_value("dialogue", "langue", "fr")) in ["fr", "mlg"]:
		langue = str(cfg.get_value("dialogue", "langue", "fr"))


func _sauver_langue() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("dialogue", "langue", langue)
	cfg.save(FICHIER_REGLAGES)


func _creer_bouton(action: Callable) -> Button:
	var bouton := Button.new()
	bouton.focus_mode = Control.FOCUS_NONE   # E / Espace / Entrée ne l'actionnent pas par erreur
	bouton.add_theme_font_override("font", POLICE_PIXEL)
	bouton.add_theme_font_size_override("font_size", 12)
	for couleur in ["font_color", "font_hover_color", "font_pressed_color"]:
		bouton.add_theme_color_override(couleur, Color("263B34"))
	var fonds := {"normal": Color("EAE0C8"), "hover": Color("FFF6E4"), "pressed": Color("D9CDB0")}
	for etat in fonds:
		var style := StyleBoxFlat.new()
		style.bg_color = fonds[etat]
		style.border_color = Color("30483F")
		style.set_border_width_all(3)
		style.set_content_margin(SIDE_LEFT, 10)
		style.set_content_margin(SIDE_RIGHT, 10)
		style.set_content_margin(SIDE_TOP, 4)
		style.set_content_margin(SIDE_BOTTOM, 4)
		bouton.add_theme_stylebox_override(etat, style)
	bouton.pressed.connect(action)
	return bouton


func _process(delta: float) -> void:
	if not actif or _label_texte.visible_ratio >= 1.0:
		_temps_marmonnement = 0.0
		return
	_temps_marmonnement += delta
	if _temps_marmonnement >= INTERVALLE_MARMONNEMENT:
		_temps_marmonnement = 0.0
		AudioManager.jouer_voix(_nom_dialogue)


func _input(event: InputEvent) -> void:
	if not actif:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		passer()
		return
	if event.is_action_pressed("interagir"):
		get_viewport().set_input_as_handled()
		AudioManager.jouer("valider")
		if _label_texte.visible_ratio < 1.0:
			_tween.kill()
			_label_texte.visible_ratio = 1.0
		else:
			_index += 1
			if _index >= _lignes.size():
				_terminer()
			else:
				_afficher_ligne()


func _terminer() -> void:
	_panneau.visible = false
	actif = false
	# Effets facultatifs décrits dans le fichier JSON.
	if _effets.has("pose_drapeau"):
		GameState.poser_drapeau(str(_effets["pose_drapeau"]))
	if _effets.has("donne_objet"):
		GameState.ajouter_objet(str(_effets["donne_objet"]))
	dialogue_fini.emit()


func _charger() -> void:
	_donnees = _lire_json(FICHIER)
	_donnees_mg = _lire_json(FICHIER_MG)


func _lire_json(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		push_warning("Fichier de dialogues introuvable : " + chemin)
		return {}
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	var resultat = JSON.parse_string(fichier.get_as_text())
	if resultat is Dictionary:
		return resultat
	push_error(chemin.get_file() + " est invalide : vérifiez les virgules et les guillemets.")
	return {}


func _construire() -> void:
	_panneau = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("F4EBD9")
	style.border_color = Color("30483F")
	style.set_border_width_all(4)
	style.set_corner_radius_all(0)
	style.set_content_margin_all(18)
	_panneau.add_theme_stylebox_override("panel", style)
	add_child(_panneau)
	_panneau.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_panneau.offset_left = 40
	_panneau.offset_right = -40
	_panneau.offset_top = -200
	_panneau.offset_bottom = -30
	_panneau.grow_vertical = Control.GROW_DIRECTION_BEGIN

	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 6)
	_panneau.add_child(boite)

	# Ligne du haut : nom du personnage à gauche, boutons à droite.
	var entete := HBoxContainer.new()
	entete.add_theme_constant_override("separation", 8)
	boite.add_child(entete)

	_label_nom = Label.new()
	_label_nom.add_theme_font_override("font", POLICE_PIXEL)
	_label_nom.add_theme_font_size_override("font_size", 18)
	_label_nom.add_theme_color_override("font_color", Color("986B4F"))
	entete.add_child(_label_nom)

	var espace := Control.new()
	espace.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entete.add_child(espace)

	_bouton_langue = _creer_bouton(_changer_langue)
	entete.add_child(_bouton_langue)
	_bouton_passer = _creer_bouton(passer)
	entete.add_child(_bouton_passer)
	_maj_boutons()

	_label_texte = Label.new()
	_label_texte.add_theme_font_override("font", POLICE_PIXEL)
	_label_texte.add_theme_font_size_override("font_size", 16)
	_label_texte.add_theme_color_override("font_color", Color("263B34"))
	_label_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label_texte.custom_minimum_size = Vector2(1100, 70)
	boite.add_child(_label_texte)

	var aide := Label.new()
	aide.text = "E, Espace ou Entrée : suite   |   Échap : passer"
	aide.add_theme_font_override("font", POLICE_PIXEL)
	aide.add_theme_font_size_override("font_size", 10)
	aide.add_theme_color_override("font_color", Color("59786B"))
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	boite.add_child(aide)
