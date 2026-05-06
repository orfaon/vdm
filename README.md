# CityBuilder 2D — Projet Godot 4

## Installation

1. Ouvrir **Godot 4.3+**
2. Cliquer **Import** → sélectionner le dossier `city_builder/`
3. Ouvrir la scène `scenes/Main.tscn`
4. Appuyer sur **F5** (ou le bouton ▶) pour lancer

---

## Contrôles

| Action                       | Commande                         |
|------------------------------|----------------------------------|
| Déplacer la caméra           | Clic gauche + glisser  **ou**  ZQSD |
| Zoomer / Dézoomer            | Molette souris                   |
| Sélectionner un bâtiment     | Clic sur un bouton (barre du bas)|
| Placer un bâtiment           | Clic gauche sur une tuile        |
| Supprimer un bâtiment        | Clic droit sur une tuile         |
| Désélectionner               | Échap                            |
| Menu (quitter)               | Bouton ☰ en haut à gauche        |

---

## Bâtiments disponibles

| Icône  | Nom       | Coût    |
|--------|-----------|---------|
| R gris | Route     | 100 €   |
| É bleu | École     | 500 €   |
| C rose | Commerce  | 400 €   |

---

## Structure du projet

```
city_builder/
├── project.godot
├── icon.svg
├── scenes/
│   └── Main.tscn          ← scène principale (racine Node2D + Main.gd)
└── scripts/
	├── GameManager.gd     ← Autoload : état global, budget, temps
	├── GameMap.gd         ← Grille + dessin des bâtiments
	├── UI.gd              ← Interface : top bar, bottom bar, modale
	└── Main.gd            ← Caméra, saisie clavier/souris
```

---

## Paramètres à ajuster facilement

| Fichier           | Constante                   | Rôle                           |
|-------------------|-----------------------------|--------------------------------|
| `GameManager.gd`  | `GAME_HOURS_PER_SECOND`     | Vitesse du temps (défaut : 6)  |
| `GameManager.gd`  | `budget` (var)              | Budget de départ (défaut : 10 000) |
| `GameManager.gd`  | `BUILDING_COSTS`            | Coût de chaque bâtiment        |
| `GameManager.gd`  | `GRID_WIDTH / GRID_HEIGHT`  | Taille de la carte             |
| `Main.gd`         | `CAMERA_SPEED`              | Vitesse de déplacement caméra  |
| `Main.gd`         | `MIN_ZOOM / MAX_ZOOM`       | Limites de zoom                |

---

## Ajouter un nouveau bâtiment

1. Dans `GameManager.gd`, ajouter une entrée dans l'enum `BuildingType`
2. Renseigner son coût dans `BUILDING_COSTS`, sa couleur dans `BUILDING_COLORS`,
   sa lettre dans `BUILDING_LABELS` et son nom dans `BUILDING_NAMES`
3. Dans `UI.gd`, ajouter le type dans la liste du `for btype` de `_build_bottom_bar()`
4. Dans `BTN_COLORS`, ajouter la couleur du bouton correspondant
