# Conception des mini-jeux et Game Feel


# Épreuve 1 — Le labyrinthe d'herbe

## 1. Présentation
La chapardeuse entre dans un labyrinthe d'herbe afin de retrouver un têtard. Une fois celui-ci retrouvé, elle doit retrouver elle-même le chemin vers la sortie et quitter le labyrinthe avec lui.

## 2. Objectif du joueur
- Explorer le labyrinthe.
- Retrouver le têtard.
- Trouver le chemin du retour.
- Atteindre la sortie avec le têtard avant la fin du temps imparti.

## 3. Mécaniques de jeu
- **Déplacement libre :** le joueur dirige la chapardeuse dans les différents passages du labyrinthe.
- **Exploration :** le joueur cherche le têtard sans connaître nécessairement le bon chemin.
- **Récupération :** le joueur doit retrouver le têtard.
- **Retour :** après avoir retrouvé le têtard, le joueur doit rejoindre la sortie avec lui.
- **Chronomètre :** un compte à rebours de 1 minute 30 secondes (90 secondes) démarre dès l'entrée dans le labyrinthe.

## 4. Conditions de réussite
Le joueur réussit l'épreuve lorsque la chapardeuse atteint la sortie avec le têtard avant que le chronomètre arrive à zéro.

## 5. Conditions d'échec
Si le chronomètre arrive à zéro avant que le joueur ait atteint la sortie avec le têtard, l'épreuve échoue.

**Conséquence :** le joueur recommence l'épreuve depuis le début. Il n'y a ni prédateur ni mort dans cette épreuve.

## 6. Réinitialisation après un échec
Après un échec :
- le labyrinthe est relancé depuis le début ;
- le têtard doit être retrouvé à nouveau ;
- le chronomètre repart à 1 minute 30 secondes.

## 7. Game Feel — pistes de travail
L'expérience recherchée repose sur :
- **L'exploration :** donner au joueur envie de découvrir les passages.
- **L'urgence :** rendre le temps restant perceptible sans empêcher le joueur de se repérer.
- **La satisfaction :** valoriser la découverte du têtard et l'arrivée à la sortie.

Feedbacks possibles à étudier avec l'équipe :
- affichage lisible du chronomètre ;
- changement de son ou de musique lorsque le temps diminue ;
- réaction visuelle lorsque le têtard est retrouvé ;
- indication claire de réussite ou d'échec ;
- transition visuelle lors du recommencement.

Ces éléments sont des pistes de conception, pas encore des fonctionnalités confirmées.

## 8. Éléments à préciser
- La disposition et la taille du labyrinthe.
- La position du têtard.
- Les commandes de déplacement.
- La possibilité ou non de rencontrer des obstacles supplémentaires.
- Le comportement du chronomètre pendant les pauses ou les menus.
- Le comportement du têtard lorsqu'il accompagne la chapardeuse.

---

# Épreuve 2 — Le sable mouvant

## 1. Présentation
La chapardeuse doit traverser une zone de sable composée de deux itinéraires possibles. Le principe rappelle le jeu de la passerelle de verre de *Squid Game* : le joueur doit choisir les bonnes cases pour avancer.

## 2. Objectif du joueur
Traverser toute la zone en empruntant uniquement les cases de sable stable.

## 3. Mécaniques de jeu
- **Deux itinéraires :** le joueur voit deux possibilités de passage à chaque étape du parcours.
- **Sauts :** la chapardeuse progresse en sautant de case en case.
- **Carte d'observation :** le joueur peut consulter une petite carte une seule fois pendant l'épreuve.
- **Information complète :** lors de cette unique consultation, la carte révèle le chemin sûr dans son intégralité.
- **Mémorisation :** après avoir consulté la carte, le joueur doit mémoriser le parcours sûr et effectuer ses choix sans pouvoir observer à nouveau la carte.

## 4. Conditions de réussite
Le joueur réussit lorsqu'il atteint l'autre côté en passant uniquement par les cases de sable stable.

## 5. Conditions d'échec
Il existe deux types de cases :
- **Sable stable :** la chapardeuse peut marcher ou atterrir dessus sans danger.
- **Sable mouvant :** dès que la chapardeuse le touche, elle meurt instantanément.

Après sa mort, le joueur doit recommencer l'épreuve.

## 6. Game Feel — intention
L'épreuve repose principalement sur :
- **La mémoire :** retenir le chemin sûr après l'unique observation de la carte.
- **La tension :** hésiter entre les deux possibilités à chaque saut.
- **La prise de risque :** choisir une case en se fiant aux informations mémorisées.

---

# Épreuve 3 — Le conduit d'aération et les énigmes de Bitsy

## 1. Présentation
Dans le conduit d'aération, Oryn est retenue dans la toile de l'araignée Bitsy. Pour être libérée, elle doit répondre correctement à trois énigmes posées par Bitsy.

## 2. Objectif du joueur
Répondre correctement aux trois énigmes afin que Bitsy libère Oryn de sa toile.

## 3. Mécaniques de jeu
- **Annonce :** Bitsy annonce simplement qu'il y a trois énigmes.
- **Présentation successive :** Bitsy pose les questions une par une.
- **Choix de réponse :** chaque énigme propose quatre réponses possibles ; le joueur en sélectionne une.
- **Énigmes indépendantes :** les trois questions peuvent être résolues indépendamment les unes des autres.
- **Lien avec les épreuves précédentes :** chaque énigme fait référence aux aventures ou aux éléments rencontrés pendant les épreuves précédentes.
- **Aucun indice préalable :** Bitsy pose directement chaque question, sans donner d'indice ni ajouter de mise en scène avant celle-ci.

## 4. Conditions de réussite
Le joueur doit sélectionner la bonne réponse aux trois énigmes. Après les trois bonnes réponses, Bitsy décolle Oryn de sa toile d'araignée et Oryn s'enfuit vers sa maison.

## 5. Conditions d'échec
Une mauvaise réponse entraîne la mort immédiate d'Oryn.

Après sa mort, le joueur doit recommencer l'épreuve depuis la première énigme.

## 6. Game Feel — intention
L'épreuve repose principalement sur :
- **La réflexion :** mobiliser les souvenirs des épreuves précédentes.
- **La pression :** chaque réponse est importante, car une erreur entraîne une mort immédiate.
- **Le soulagement :** réussir les trois énigmes permet enfin à Oryn d'être libérée.

---

## Collaboration avec l'équipe
- **Conception des mini-jeux :** définir les objectifs, règles, mécaniques, difficultés et conditions de réussite ou d'échec.
- **Programmation :** transmettre les règles au responsable de programmation et coordonner les tests et l'intégration dans Godot.
- **Graphisme, interface et son :** préciser les besoins visuels et sonores nécessaires au ressenti des mini-jeux.
- **Tests :** vérifier que les règles sont compréhensibles, que les défis sont réalisables et que la difficulté est adaptée.

> **État du document :** les règles principales des trois épreuves sont définies. Les détails de réalisation (disposition des niveaux, commandes, interface, animations et sons) restent à préciser avec l'équipe.
