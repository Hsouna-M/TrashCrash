# Matière en boucle – POC

Un niveau jouable (Cuisine) selon `../docs/Direction artistique – Jeu dev durable.pdf` et `../docs/Cahier des charges – POC.md`.
Godot 4.7, GDScript, rendu Compatibilité, 1280 × 720. Testé sur PC (60 FPS) et Raspberry Pi 4 / RetroPie Buster 32 bits (46–60 FPS).

## Structure
| Dossier | Rôle |
|---|---|
| `core/board.gd` | Logique pure : échanges, glissements, alignements, jetons, recyclage, résidus, gravité, CO₂, fin de partie. Renvoie une liste d'événements. |
| `scenes/main.gd` | Entrées (clavier, manette, souris) → `Board` → animations de chaque événement |
| `scenes/art.gd` | Palette, polices, dessin des jetons / badges / résidus / étoiles |
| `scenes/tile.gd`, `gauge.gd`, `card.gd`, `screens.gd`, `painter.gd` | Case, jauge CO₂, fiche matériau, écrans titre / fin, nœud de dessin |
| `data/cuisine.json` | **Tout le contenu** : niveau, objets, matériaux, CO₂, caractéristiques (valeurs d'exemple) |
| `assets/` | Icônes SVG (DA), polices Fredoka + Atkinson Hyperlegible (OFL) |
| `tests/sim.gd` | Simulation de 120 parties sans graphismes (stats de difficulté) |
| `pi/` | Scripts Raspberry Pi / RetroPie : lancement (`run.sh`, `Matiere en boucle.sh`), mise à jour (`update.sh`), première installation (`install.sh`) |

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

## Jouer sur le Raspberry Pi (sans câble ni PC)
Le jeu est installé sur la carte SD du Pi : pour jouer, il n'a besoin ni du câble, ni du PC.
**Avec internet, il se met à jour tout seul au lancement** (voir « Mises à jour automatiques »). Sans internet, il lance la dernière version reçue.

Fichiers sur le Pi :
```
~/RetroPie/roms/ports/Matiere en boucle.sh     ← entrée du menu Ports (vérifie la mise à jour, puis lance le jeu)
~/RetroPie/roms/ports/matiere/                 ← matiere.arm32, matiere.pck, run.sh, update.sh, VERSION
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
| Annuler / retour au titre | B | Échap | — |
| Jouer / Rejouer | A | Entrée | clic sur le bouton |

### Quitter
- **Manette : Select + Start**, à tout moment → retour à EmulationStation.
- **Clavier : Échap** (en partie : Échap revient au titre, Échap encore quitte).
- En dernier recours, depuis un PC en SSH : `ssh pi@<IP> 'sudo pkill -f matiere.arm32'`.

### Si ça ne marche pas
- Journal du jeu : `~/RetroPie/roms/ports/matiere/log.txt` (la 2e ligne doit indiquer `OpenGL API 3.3 ... V3D 4.2`).
- Pas d'entrée Ports : vérifier le bloc `<name>ports</name>` dans `/etc/emulationstation/es_systems.cfg` (copie d'origine : `es_systems.cfg.before-ports`), puis redémarrer EmulationStation.
- Écran noir puis retour au menu : lancer à la main depuis la console (commande ci-dessus) pour voir l'erreur.
- La version ne change pas : vérifier que le Pi a internet (`ping -c1 github.com`), que l'Action « Build Pi » est verte sur GitHub, puis forcer avec `update.sh` (commande ci-dessus) pour voir le message d'erreur.

## Mises à jour automatiques
```
fusion sur main ──► GitHub Actions : vérifie + exporte pour le Pi ──► release « pi-latest »
Pi : Ports → Matiere en boucle ──► update.sh (8 s max) ──► nouvelle version ? téléchargée ──► le jeu démarre
```
1. Une pull request est fusionnée sur `main` (et touche `poc/`).
2. GitHub Actions (onglet **Actions**, tâche « Build Pi ») vérifie les scripts, lance la simulation, exporte pour le Pi et publie le résultat dans la release **`pi-latest`** (environ 5 minutes).
3. Au prochain lancement depuis le menu Ports, le Pi compare sa version (`matiere/VERSION`) avec celle de GitHub. Si elle est différente, il affiche « Mise à jour… », télécharge (quelques secondes) et remplace le dossier `matiere/`, puis lance le jeu.

Vérifier la version : elle est affichée en bas de l'écran titre (ex. `version 3f2a1c9 · 2026-12-05`), et dans la ligne `MATIERE | version=…` de `log.txt` (le journal de la version précédente est gardé dans `log.previous.txt`).

- **Pas d'internet** : la vérification abandonne après 8 secondes au plus (immédiat si le Pi n'a aucun réseau), le jeu démarre avec la version actuelle.
- **Téléchargement raté** (coupure, fichier abîmé) : l'ancienne version n'est pas touchée.
- **Sauvegardes** (`~/.local/share/godot/app_userdata/`) : jamais touchées par la mise à jour.
- **Forcer une mise à jour** depuis la console du Pi : `bash ~/RetroPie/roms/ports/matiere/update.sh`.

### Installer sur un nouveau Pi (une fois)
Le Pi doit déjà avoir X et le menu Ports (voir `../docs/Plan – Hello Pi.md`) et une connexion internet. Puis, sur le Pi :
```bash
curl -fsSL https://raw.githubusercontent.com/Hsouna-M/TrashCrash/main/poc/pi/install.sh | bash
```
Ce script télécharge la dernière version, crée `~/RetroPie/roms/ports/matiere/` et l'entrée du menu Ports. Redémarrer ensuite EmulationStation.

### Installer à la main (sans internet sur le Pi, ou pour tester une branche)
Relier le Pi au PC par câble Ethernet (partage de connexion du PC, IP du Pi : `hostname -I`), puis :
```bash
godot --headless --export-release "Linux arm32 (Pi)" build/pi/matiere/matiere.arm32
cp pi/run.sh pi/update.sh build/pi/matiere/
scp build/pi/matiere/* pi@<IP>:RetroPie/roms/ports/matiere/
scp "pi/Matiere en boucle.sh" pi@<IP>:RetroPie/roms/ports/
```
Sans réseau : copier les mêmes fichiers avec une clé USB aux mêmes emplacements, puis `chmod +x` sur `matiere.arm32`, `run.sh`, `update.sh` et `Matiere en boucle.sh`.

> Une version installée à la main serait remplacée par celle de `main` au prochain lancement avec internet. Pour la garder (tester une branche, une démo hors ligne), créer le fichier `matiere/NO_UPDATE` : `touch ~/RetroPie/roms/ports/matiere/NO_UPDATE`. Le supprimer pour réactiver les mises à jour.

### Notes techniques
`run.sh` force OpenGL 3.3 (le Mesa de Buster ne gère pas OpenGL ES sous X) et passe l'écran en 1280 × 720.
