# Spécifications techniques – Matière en boucle (POC)

> Complète la section 5 du `Cahier des charges – POC.md`.
> Cible Raspberry Pi : voir `Hypothèse – Raspberry Pi RetroPie.md` (non validée). Les choix ci-dessous fonctionnent sur PC **et** restent compatibles Pi 4.

| Version | Date       | Auteur(s) | Modifications |
| ------- | ---------- | --------- | ------------- |
| 0.1     | 02/12/2026 | [Équipe] | Création     |

---

## 1. Choix technologiques

| Domaine       | Choix                                               | Justification                                                             |
| ------------- | --------------------------------------------------- | ------------------------------------------------------------------------- |
| Moteur        | **Godot 4** (dernière version stable 4.x)    | Gratuit, léger, éditeur visuel, export officiel Linux ARM64 (Pi 4)      |
| Langage       | **GDScript**                                  | Syntaxe proche de Python, intégré à l'éditeur, idéal pour débutants |
| Rendu         | **Compatibilité** (OpenGL ES 3 / OpenGL 3.3) | Seul rendu fiable sur le GPU du Pi 4 ; suffisant pour de la 2D            |
| Graphismes    | SVG (Figma / Inkscape) importés par Godot          | Conforme à la DA, net à toute échelle                                  |
| Polices       | Fredoka, Atkinson Hyperlegible (`.ttf`, OFL)      | Conformes à la DA, embarquées → hors ligne                             |
| Données      | JSON                                                | Le sujet peut changer : contenu modifiable sans toucher au code           |
| Tests         | GUT (Godot Unit Test, addon)                        | Tester la logique du plateau sans graphismes                              |
| Versionnement | Git + GitHub / GitLab                               | Travail en équipe, historique                                            |
| Suivi         | GitHub Projects ou Trello                           | Tâches = exigences F01…F34                                              |

**Plan B** si le Pi 4 ne suit pas : baisser la résolution interne (960 × 540) ; en dernier recours LÖVE (Lua). La séparation logique / affichage (§2) limite le coût d'un tel changement.

---

## 2. Architecture

### 2.1 Principe : la logique ne dessine pas, l'affichage ne décide pas

```
 Entrée joueur ──► GameScene ──► Board.swap(a, b) ──► liste d'événements
                      ▲                                    │
                      │       Animator joue chaque         │
                      └────── événement, dans l'ordre ◄────┘
                              puis rend la main au joueur
```

- **Couche logique (`core/`)** : classes GDScript pures (`RefCounted`), aucun nœud, aucune image. Elles reçoivent une action et renvoient ce qui s'est passé.
- **Couche affichage (`scenes/`)** : nœuds Godot. Elles lisent l'état, jouent les animations, transmettent les entrées.
- **Données (`data/`)** : tout le contenu (objets, matériaux, niveaux, valeurs CO₂).

Bénéfices : logique testable sans lancer le jeu, travail en parallèle, changement de sujet = changement de JSON.

### 2.2 Modules

| Module                | Fichier                            | Rôle                                                                                               |
| --------------------- | ---------------------------------- | --------------------------------------------------------------------------------------------------- |
| Data                  | `autoload/data.gd`               | Charge les JSON au démarrage, expose `materials`, `objects`, `levels`                        |
| Board                 | `core/board.gd`                  | Grille, échange, détection d'alignements, transformations, résidus, colonnes bloquées, gravité |
| Cell                  | `core/cell.gd`                   | Contenu d'une case : `EMPTY`, `OBJECT`, `TOKEN`, `RESIDUE` + identifiant                    |
| GameState             | `core/game_state.gd`             | CO₂, coups restants, historique CO₂ par matériau, victoire / défaite, étoiles                  |
| GameEvent             | `core/game_event.gd`             | Description d'un événement (type + données)                                                      |
| GameScene             | `scenes/game/game.gd`            | Orchestration : entrées → logique → animations                                                   |
| GridView              | `scenes/game/grid_view.gd`       | Affiche les 42 `TileView`, curseur, cadenas                                                       |
| TileView              | `scenes/game/tile_view.tscn`     | Une case visuelle (objet, jeton ou résidu)                                                         |
| Co2Gauge              | `scenes/game/co2_gauge.tscn`     | Jauge verticale, seuils, couleur de zone                                                            |
| MaterialCard          | `scenes/game/material_card.tscn` | Fiche du dernier matériau                                                                          |
| MoveCounter           | `scenes/game/move_counter.tscn`  | Pastille du compteur                                                                                |
| Animator              | `scenes/game/animator.gd`        | File d'animations (Tweens) jouée événement par événement                                       |
| TitleScene / EndScene | `scenes/title/`, `scenes/end/` | Écrans annexes                                                                                     |
| SceneRouter           | `autoload/router.gd`             | Changement d'écran                                                                                 |

### 2.3 Événements émis par `Board`

| Événement                  | Données              | Animation associée                              |
| ---------------------------- | --------------------- | ------------------------------------------------ |
| `swapped`                  | a, b                  | Glissement 150 ms                                |
| `swap_rejected`            | a, b                  | Aller-retour                                     |
| `matched`                  | cases                 | Cadre jaune 200 ms                               |
| `token_created`            | case, matériau       | Décomposition + pop 300 + 250 ms                |
| `recycled`                 | cases, matériau      | Départ usine 500 ms                             |
| `partially_recycled`       | cases, matériau, kg  | Usine + petit nuage 500 ms                       |
| `residue_created`          | case, kg              | Écrasement + nuage + cadenas 600 ms             |
| `residue_broken`           | case                  | Fissures + éclats 400 ms                        |
| `co2_changed`              | ancien, nouveau, zone | Remplissage jauge (+ tremblement si zone change) |
| `cells_fell`               | déplacements         | Chute                                            |
| `game_won` / `game_lost` | raison                | Transition vers EndScene                         |

Une action du joueur produit une **liste** d'événements (réactions en chaîne incluses). L'`Animator` les joue dans l'ordre ; les entrées sont bloquées pendant ce temps (F34).

### 2.4 Exemple de code (forme attendue)

```gdscript
# core/board.gd
class_name Board extends RefCounted

var width := 6
var height := 7
var cells: Array = []            # Array[Cell], index = y * width + x

func swap(a: Vector2i, b: Vector2i) -> Array[GameEvent]:
    var events: Array[GameEvent] = []
    if not _can_swap(a, b):
        events.append(GameEvent.new("swap_rejected", {"a": a, "b": b}))
        return events
    _do_swap(a, b)
    events.append(GameEvent.new("swapped", {"a": a, "b": b}))
    events.append_array(_resolve_all())   # alignements + chaînes
    return events
```

```gdscript
# scenes/game/game.gd
func _on_swap_requested(a: Vector2i, b: Vector2i) -> void:
    input_locked = true
    var events := board.swap(a, b)
    await animator.play(events)
    input_locked = false
```

---

## 3. Données (JSON)

### 3.1 `data/materials.json`

```json
{
  "Al": {
    "name": "Aluminium recyclé",
    "color": "#C5CED6",
    "recyclability": "recyclable",
    "co2_kg": 0.0,
    "stats": { "resistance": 6, "weight": 1, "price": 2, "co2": 1 },
    "icon": "res://assets/icons/mat-al.svg"
  },
  "Mix": {
    "name": "Plastiques mélangés",
    "color": "#ECE6F3",
    "recyclability": "none",
    "co2_kg": 2.8,
    "stats": { "resistance": 3, "weight": 1, "price": 1, "co2": 4 },
    "icon": "res://assets/icons/mat-mix.svg"
  }
}
```

`recyclability` ∈ `recyclable` | `partial` | `none`. Valeurs d'exemple, à sourcer.

### 3.2 `data/objects.json`

```json
{
  "canette":   { "name": "Canette",   "material": "Al",  "icon": "res://assets/icons/obj-canette.svg" },
  "pot_yaourt":{ "name": "Pot de yaourt", "material": "Mix", "icon": "res://assets/icons/obj-pot-yaourt.svg" }
}
```

### 3.3 `data/levels/cuisine.json`

```json
{
  "name": "Cuisine",
  "grid": { "width": 6, "height": 7 },
  "moves": 20,
  "co2_max": 10,
  "co2_zones": [5, 8],
  "stars": [3, 6],
  "objects": ["canette", "bouteille_verre", "bouteille_eau", "pot_yaourt", "boite_carton"],
  "layout": "random",
  "fact": "Le savais-tu ? …"
}
```

`layout` : `"random"` ou un tableau de 7 lignes d'identifiants (disposition fixe) — décision ouverte du CDC.

---

## 4. Arborescence du projet

```
matiere-en-boucle/
├─ project.godot
├─ autoload/        data.gd, router.gd
├─ core/            board.gd, cell.gd, game_state.gd, game_event.gd
├─ scenes/
│   ├─ title/       title.tscn, title.gd
│   ├─ game/        game.tscn, game.gd, grid_view.gd, tile_view.tscn,
│   │               co2_gauge.tscn, material_card.tscn, move_counter.tscn, animator.gd
│   └─ end/         end.tscn, end.gd
├─ data/            materials.json, objects.json, levels/cuisine.json
├─ assets/
│   ├─ icons/       obj-*.svg, mat-*.svg, residu.svg, usine.svg
│   └─ fonts/       Fredoka-SemiBold.ttf, AtkinsonHyperlegible-*.ttf
├─ theme/           main_theme.tres   (couleurs, polices, boutons de la DA)
├─ tests/           test_board.gd, test_game_state.gd   (GUT)
├─ export/          scripts de lancement RetroPie
└─ docs/
```

Conventions : fichiers en `snake_case`, classes en `PascalCase`, un script par scène, commentaires en français.

---

## 5. Configuration du projet Godot

| Paramètre                             | Valeur                                         |
| -------------------------------------- | ---------------------------------------------- |
| Rendering → Renderer                  | `gl_compatibility`                           |
| Display → Window → Size              | 1280 × 720                                    |
| Display → Window → Stretch → Mode   | `canvas_items`                               |
| Display → Window → Stretch → Aspect | `keep`                                       |
| Display → Window → Mode              | Plein écran (export), fenêtré (dev)         |
| Physics                                | Non utilisée                                  |
| Import SVG                             | Échelle d'import ×2 pour rester net à 78 px |

### 5.1 Input Map (clavier + manette)

| Action                                | Clavier         | Manette              |
| ------------------------------------- | --------------- | -------------------- |
| `ui_up/down/left/right`             | Flèches        | D-pad / stick gauche |
| `ui_accept` (sélection / échange) | Espace, Entrée | A                    |
| `ui_cancel` (annuler la sélection) | Retour arrière | B                    |
| `pause`                             | Échap          | Start                |
| `quit`                              | —              | Select + Start       |

Règle : **jamais de touche en dur dans le code**, toujours `Input.is_action_pressed("…")`. La souris reste un bonus PC.

### 5.2 Thème

Un seul `theme/main_theme.tres` reprenant la palette de la DA (fond `#F4F1EA`, encre `#1E2A33`, jaune `#FFC83D`, etc.) et les polices. Les couleurs de la jauge CO₂ sont des constantes dans `co2_gauge.gd` uniquement (règle n°1 de la DA).

---

## 6. Performance (budget Pi 4)

| Poste                           | Budget                                            |
| ------------------------------- | ------------------------------------------------- |
| FPS cible                       | 60 (min. accepté 50)                             |
| Nœuds affichés simultanément | < 200                                             |
| Textures                        | SVG rasterisés à l'import, ≤ 256 × 256 chacun |
| Tweens simultanés              | < 30                                              |
| Particules                      | `CPUParticles2D` uniquement, < 50 par effet     |
| Shaders                         | Aucun dans le POC                                 |
| Temps de démarrage             | < 10 s                                            |
| Poids de l'export               | < 100 Mo                                          |

Afficher un compteur FPS en mode debug (`Engine.get_frames_per_second()`).

---

## 7. Build et déploiement

### 7.1 PC (développement)

Lancer depuis l'éditeur (F5). Export Windows / Linux x86_64 pour les démos.

### 7.2 Raspberry Pi 4 (sous réserve de validation)

1. Installer les modèles d'export Godot.
2. Créer un preset **Linux**, architecture **arm64**, rendu Compatibilité.
3. Exporter → `matiere-en-boucle.arm64` + `.pck`.
4. Copier sur le Pi :
   ```
   ~/RetroPie/roms/ports/matiere-en-boucle/        (exécutable + .pck)
   ~/RetroPie/roms/ports/Matiere en boucle.sh
   ```
5. Script de lance ment :
   ```bash
   #!/bin/bash
   cd "$HOME/RetroPie/roms/ports/matiere-en-boucle"
   ./matiere-en-boucle.arm64 --fullscreen
   ```
6. `chmod +x`, redémarrer EmulationStation → le jeu apparaît dans **Ports**.

Le Pi doit tourner en **OS 64 bits** pour l'export arm64 (sinon exporter en `arm32`).

---

## 8. Qualité et tests

- **Tests unitaires (GUT)** sur `core/` : chaque exigence de logique (F04–F15, F16–F23) a au moins un test.
  Exemple : « 3 canettes alignées → un jeton Al au centre, 2 cases vides ».
- **Plateaux de test** : dispositions fixes en JSON dans `tests/boards/` pour reproduire un cas précis.
- **Test sur Pi** au moins une fois par semaine (FPS, manette).
- **Revue de code** : toute modification passe par une pull request relue par un autre membre.

---

## 9. Répartition technique suggérée

| Rôle                  | Périmètre                                                                 |
| ---------------------- | --------------------------------------------------------------------------- |
| Logique                | `core/`, tests GUT                                                        |
| Affichage / animations | `scenes/game/`, `animator.gd`, thème                                   |
| Contenu / DA           | `data/`, `assets/`, valeurs sourcées                                   |
| Intégration / Pi      | Configuration projet, Input Map, export, test RetroPie, écrans titre / fin |

---

## 10. Jalons techniques

| Semaine | Livrable                                                  | Exigences     |
| ------- | --------------------------------------------------------- | ------------- |
| S1      | Tutoriel Godot fait par tous + test « Hello Pi »        | Hypothèse Pi |
| S2      | Grille + échanges avec carrés colorés, tests de base   | F01–F06      |
| S3      | Boucle complète (jetons, recyclage, résidus, CO₂, fin) | F07–F23      |
| S4      | Icônes, fiche, animations, écrans                       | F24–F34      |
| S5      | Playtests, corrections, export Pi final                   | NF01–NF08    |
