class_name Rang
extends RefCounted
## Rang final du jeu : bronze, argent ou or.
##
## Chaque minijeu rapporte un score (voir GameState.minijeux). On le ramène en
## pourcentage de son score maximum, puis on additionne : total sur 300.
## Pour rendre le rang plus facile ou plus difficile, change les deux seuils.

## Score maximum de chaque minijeu.
## labyrinthe : secondes restantes (90 s au départ) · sable : 100 points,
## moins 20 par chute · enigmes : 3 bonnes réponses.
const MAXIMUM := {"labyrinthe": 90, "sable": 100, "enigmes": 3}

const SEUIL_OR := 230
const SEUIL_ARGENT := 160


## Points (de 0 à 100) gagnés dans un minijeu.
static func points(nom: String) -> int:
	if not GameState.minijeu_reussi(nom):
		return 0
	var score: int = GameState.minijeux[nom]["score"]
	return roundi(clampf(float(score) / MAXIMUM[nom], 0.0, 1.0) * 100.0)


## Total des trois minijeux (de 0 à 300).
static func total() -> int:
	var somme := 0
	for nom in MAXIMUM:
		somme += points(nom)
	return somme


static func maximum() -> int:
	return MAXIMUM.size() * 100


## "or", "argent" ou "bronze".
static func rang(total_points: int) -> String:
	if total_points >= SEUIL_OR:
		return "or"
	if total_points >= SEUIL_ARGENT:
		return "argent"
	return "bronze"
