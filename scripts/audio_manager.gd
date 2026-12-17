extends Node

const MUSIQUE_FOND := preload("res://sons/musique_cozy_aventure.ogg")
const MARMONNEMENTS_NARRATEUR: Array[AudioStream] = [
	preload("res://sons/narrateur_marmonne_1.wav"),
	preload("res://sons/narrateur_marmonne_2.wav"),
	preload("res://sons/narrateur_marmonne_3.wav"),
	preload("res://sons/narrateur_marmonne_4.wav"),
	preload("res://sons/narrateur_marmonne_5.wav"),
	preload("res://sons/narrateur_marmonne_6.wav"),
]

const EFFETS := {
	"apparition": preload("res://sons/apparition.wav"),
	"bloup": preload("res://sons/bloup.wav"),
	"bonne": preload("res://sons/bonne.wav"),
	"carte": preload("res://sons/carte.wav"),
	"clic": preload("res://sons/clic.wav"),
	"curseur": preload("res://sons/curseur.wav"),
	"echec": preload("res://sons/echec.wav"),
	"fanfare": preload("res://sons/fanfare.wav"),
	"mauvaise": preload("res://sons/mauvaise.wav"),
	"objet": preload("res://sons/objet.wav"),
	"pas": preload("res://sons/pas.wav"),
	"plouf": preload("res://sons/plouf.wav"),
	"porte": preload("res://sons/porte.wav"),
	"reussite": preload("res://sons/reussite.wav"),
	"saut": preload("res://sons/saut.wav"),
	"tictac": preload("res://sons/tictac.wav"),
	"toile": preload("res://sons/toile.wav"),
	"transition": preload("res://sons/transition.wav"),
	"valider": preload("res://sons/valider.wav"),
	"voix_bitsi": preload("res://sons/voix_bitsi.wav"),
	"voix_fourmi": preload("res://sons/voix_fourmi.wav"),
	"voix_grenouille": preload("res://sons/voix_grenouille.wav"),
	"voix_lapin": preload("res://sons/voix_lapin.wav"),
	"voix_oryn": preload("res://sons/voix_oryn.wav"),
	"voix_tetard": preload("res://sons/voix_tetard.wav"),
}

const VOIX := {
	"bitsi": "bitsi",
	"famille rabbit": "lapin",
	"mama frog": "grenouille",
	"narrateur": "narrateur",
	"oryn": "oryn",
	"rakoto": "tetard",
	"têtard": "tetard",
	"vitsika": "fourmi",
}

var _dernier_marmonnement := -1


func _ready() -> void:
	var original := MUSIQUE_FOND as AudioStreamOggVorbis
	if original == null:
		push_error("La musique de fond doit être au format Ogg Vorbis.")
		return
	var musique := original.duplicate() as AudioStreamOggVorbis
	musique.loop = true
	var lecteur := AudioStreamPlayer.new()
	lecteur.name = "MusiqueFond"
	lecteur.stream = musique
	lecteur.volume_db = -20.0
	add_child(lecteur)
	lecteur.play()


func jouer(nom: String, volume_db := -5.0) -> void:
	if not EFFETS.has(nom):
		push_error("Effet sonore introuvable : " + nom)
		return
	_jouer_flux(EFFETS[nom], volume_db)


func _jouer_flux(flux: AudioStream, volume_db: float) -> void:
	var lecteur := AudioStreamPlayer.new()
	lecteur.stream = flux
	lecteur.volume_db = volume_db
	lecteur.finished.connect(lecteur.queue_free)
	add_child(lecteur)
	lecteur.play()


func jouer_voix(nom: String) -> void:
	var cle: String = str(VOIX.get(nom.strip_edges().to_lower(), ""))
	if cle == "":
		return
	if cle == "narrateur":
		var index := randi_range(0, MARMONNEMENTS_NARRATEUR.size() - 1)
		if index == _dernier_marmonnement:
			index = (index + 1) % MARMONNEMENTS_NARRATEUR.size()
		_dernier_marmonnement = index
		_jouer_flux(MARMONNEMENTS_NARRATEUR[index], -12.0)
	else:
		jouer("voix_" + cle, -12.0)
