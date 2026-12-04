# Matière en boucle – POC

Un niveau jouable (Cuisine) selon `../docs/Direction artistique – Jeu dev durable.pdf` et `../docs/Cahier des charges – POC.md`.
Godot 4.7, GDScript, rendu Compatibilité, 1280 × 720. Testé sur PC (60 FPS) et Raspberry Pi 4 / RetroPie Buster 32 bits (46–60 FPS).

## Structure
| Dossier | Rôle |
|---|---|
| `core/board.gd` | Logique pure : échanges, glissements, alignements, jetons, recyclage, résidus, gravité, CO₂, fin de partie. Renvoie une liste d'événements. |
| `scenes/main.gd` | Entrées (clavier, manette, souris) → `Board` → animations de chaque événement |
| `scenes/art.gd` | Palette, polices, dessin des jetons / badges / résidus / étoiles |
| `scenes/tile.gd`, `gauge.gd`, `card.gd`, `screens.gd`, `painter.gd` | Case, jauge CO₂, fiche matériau, écran de fin, nœud de dessin |
| `scenes/menu.gd`, `menu_panel.gd`, `menu_style.gd`, `pill_button.gd` | Menu principal (maquette), fenêtres Leaderboard / Paramètres / Comment jouer, style Poppins, bouton dessiné |
| `scenes/sfx.gd`, `core/profile.gd` | Effets sonores du menu ; réglages, classement et partie en cours (`user://`) |
| `data/cuisine.json` | **Tout le contenu** : niveau, objets, matériaux, CO₂, caractéristiques (valeurs d'exemple) |
| `assets/` | Icônes SVG (DA), polices Fredoka, Atkinson Hyperlegible et Poppins (OFL), logo du menu, sons WAV |
| `tools/` | `generate_sfx.py` (régénère les sons), `extract_logo.py` (détoure le logo de la maquette) |
| `tests/sim.gd` | Simulation de 120 parties sans graphismes (stats de difficulté) |
| `tests/menu_check.gd` | Test du menu : clics sur chaque bouton, clavier, sons, sauvegarde et reprise |
| `pi/` | Scripts de lancement Raspberry Pi / RetroPie |

## Règles du POC (décisions provisoires, à valider)
- **But : atteindre le score objectif (2200) en 25 coups.** Score affiché en haut avec une barre de progression.
- **Perdu** si les coups sont épuisés avant l'objectif, **ou si la jauge CO₂ atteint la zone rouge (8 kg)**, même avec le score atteint.
- Points (dans `data/cuisine.json`) : objets démontés 30, recyclage 100, recyclage partiel 60, résidu cassé 80 ; ×2, ×3… pour les réactions en chaîne. Créer un résidu ne rapporte rien et ajoute du CO₂.
- De nouveaux objets tombent toujours du haut, **sauf sous un résidu** : la colonne reste bloquée tant qu'il n'est pas cassé (glisser une pièce sur le côté dans une case vide reste possible).
- Un alignement consomme exactement 3 pièces. S'il n'y a plus de coup possible, la grille est mélangée.
- Équilibrage : un bot glouton (`tests/sim.gd`) gagne environ 50 % des parties. À ajuster en playtest.

## Lancer sur le PC
```bash
~/godot/Godot_v4.7.2-stable_linux.x86_64 --path .                         # jouer
~/godot/Godot_v4.7.2-stable_linux.x86_64 --path . -- --autoshot /tmp/shots   # joue seul + captures
~/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path . -s tests/sim.gd # stats de difficulté
```
Contrôles : flèches / D-pad pour déplacer, Entrée / A pour choisir, puis une direction pour échanger ; souris : cliquer deux cases voisines ; Échap / B pour annuler ; Select + Start pour quitter.

## Menu principal
Affiché avant chaque partie, avec un son d'intro. Souris, clavier et manette fonctionnent partout.
- **Nouvelle partie** : repart de zéro. **Continuer** : reprend la partie sauvegardée (nouvelle partie s'il n'y en a pas).
- **Leaderboard** : classement complet (10 scores, vos scores sous le nom « Toi »). **Paramètres** : volume, effets sonores, plein écran. **Comment jouer** : règles lues dans `data/cuisine.json`.
- **Commandes Clavier / Manette** : change les pastilles d'aide en bas à droite (Entrée / Échap ou OK / Retour).
- **Quitter** : ferme le jeu. Échap ou B : ferme une fenêtre, sinon sélectionne Quitter.
```bash
~/godot/Godot_v4.7.2-stable_linux.x86_64 --path . -s tests/menu_check.gd -- /tmp/menu_check   # test du menu + captures
```
Les sons sont synthétisés (`tools/generate_sfx.py`), sans droits à gérer. Données du joueur : `user://settings.cfg`, `leaderboard.json`, `save.json`.

## Jouer sur le Raspberry Pi (sans câble ni PC)
Le jeu est installé sur la carte SD du Pi : il n'a besoin ni du câble, ni d'internet, ni du PC.

Fichiers sur le Pi :
```
~/RetroPie/roms/ports/Matiere en boucle.sh     ← entrée du menu Ports
~/RetroPie/roms/ports/matiere/                 ← matiere.arm32, matiere.pck, run.sh
```

### Lancer
1. Allumer le Pi : EmulationStation démarre.
2. **Première fois seulement** : redémarrer EmulationStation pour qu'il voie le menu Ports
   (Start → Quit → Restart EmulationStation, ou redémarrer le Pi).
3. Dans EmulationStation, aller sur **Ports** → **Matiere en boucle** → A.

Sans EmulationStation (depuis la console du Pi, après F4) :
```bash
bash ~/RetroPie/roms/ports/"Matiere en boucle.sh"
```

### Jouer
| Action | Manette | Clavier | Souris |
|---|---|---|---|
| Déplacer le curseur | D-pad / stick | Flèches | — |
| Choisir une case | A | Entrée / Espace | Clic |
| Échanger | une direction après avoir choisi | une flèche après avoir choisi | clic sur la case voisine |
| Annuler / retour au menu | B | Échap | — |
| Jouer / Rejouer | A | Entrée | clic sur le bouton |

### Quitter
- **Manette : Select + Start**, à tout moment → retour à EmulationStation.
- **Clavier : Échap** (en partie : Échap revient au menu).
- En dernier recours, depuis un PC en SSH : `ssh pi@<IP> 'sudo pkill -f matiere.arm32'`.

### Si ça ne marche pas
- Journal du jeu : `~/RetroPie/roms/ports/matiere/log.txt` (la 2e ligne doit indiquer `OpenGL API 3.3 ... V3D 4.2`).
- Pas d'entrée Ports : vérifier le bloc `<name>ports</name>` dans `/etc/emulationstation/es_systems.cfg` (copie d'origine : `es_systems.cfg.before-ports`), puis redémarrer EmulationStation.
- Écran noir puis retour au menu : lancer à la main depuis la console (commande ci-dessus) pour voir l'erreur.

## Mettre à jour le jeu sur le Pi (depuis le PC)
Relier le Pi au PC par câble Ethernet (partage de connexion du PC, IP du Pi : `hostname -I`), puis :
```bash
godot --headless --export-release "Linux arm32 (Pi)" build/pi/matiere/matiere.arm32
cp pi/run.sh build/pi/matiere/
scp build/pi/matiere/* pi@<IP>:RetroPie/roms/ports/matiere/
scp "pi/Matiere en boucle.sh" pi@<IP>:RetroPie/roms/ports/
```
Sans réseau : copier les mêmes fichiers avec une clé USB aux mêmes emplacements, puis `chmod +x` sur `matiere.arm32`, `run.sh` et `Matiere en boucle.sh`.

### Notes techniques
`run.sh` force OpenGL 3.3 (le Mesa de Buster ne gère pas OpenGL ES sous X) et passe l'écran en 1280 × 720.
