# Boulomatic

Simulateur de métiers en VR pour Quest, fait avec Godot 4.7.2. Huit métiers, des clients robots, tout s'attrape, se lance et se mange. Univers, robots, objets, sons et musiques sont originaux.

## Installer

Récupère `boulomatic.apk` dans **Releases**, puis envoie-le sur le casque (mode développeur activé) avec SideQuest, Meta Quest Developer Hub ou `adb install -r boulomatic.apk`. Le jeu apparaît dans la bibliothèque, rubrique « Sources inconnues ».

## Jouer

- **Manettes** : grip ou gâchette pour attraper, gâchette pour utiliser un outil, stick pour tourner, bouton menu maintenu pour revenir au hall.
- **Mains nues** : pose les manettes. Ferme le poing ou pince pour attraper ; un outil s'active dès qu'il est en main.
- Dans le hall : prends une carte, glisse-la dans la pointeuse, tire le levier.
- Dans un métier : le panneau dit quoi faire, une flèche jaune aide si tu cales, le cordon SORTIE ramène au hall.

## Développer

Ouvre `jeu/` dans Godot 4.7.2. Sur PC sans casque : souris pour regarder, clic pour attraper, molette pour avancer la main.

- `core` moteur d'objets, `hands` mains, `interact` boutons et leviers, `machines`, `tools`, `robots`, `jobs` métiers, `hub` hall
- `items` : un fichier par objet
- `tests` : une main virtuelle joue chaque métier en entier
  `godot --headless --fixed-fps 72 --path jeu res://tests/run.tscn -- job=cuistot`

Chaque envoi sur `main` refabrique l'APK (onglet Actions). Sans le secret `CLE_APK`, chaque APK a une signature différente : désinstalle l'ancien avant d'installer le nouveau.
