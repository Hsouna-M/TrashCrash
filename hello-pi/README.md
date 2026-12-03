# Hello Pi

Scène de validation Godot 4 pour Raspberry Pi 4 (RetroPie, Raspbian Buster 32 bits). Ce n'est pas le jeu.
Plan complet : `../docs/Plan – Hello Pi.md`.

Affiche : 42 cases animées (taille de la grille), FPS (actuel + min), dernière touche / bouton manette, manettes détectées, infos GPU. Quitter : Échap ou Select + Start.

## Lancer rapidement sur le PC (sans installer l'éditeur)
Godot est un seul exécutable : pas besoin d'installation pour tester.
```bash
# 1. Télécharger Godot (une fois)
mkdir -p ~/godot && cd ~/godot
curl -L -o godot.zip https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
unzip godot.zip

# 2. Importer le projet (une fois, crée le dossier .godot/)
cd ~/claude/Cesi/game/hello-pi
~/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --import

# 3. Lancer la scène dans une fenêtre
~/godot/Godot_v4.7.2-stable_linux.x86_64 --path .
```
Variantes utiles :
- `--headless --quit` : démarre sans fenêtre et quitte (équivalent du Test 0 sur le Pi).
- `--quit-after 200` : quitte tout seul après 200 images.
- `--editor` (ou `-e`) : ouvre l'éditeur sur le projet.

Résultat attendu dans le terminal : une ligne `HELLO PI | OS=Linux | arch=x86_64 | display=X11 | renderer=gl_compatibility | driver=opengl3 | gpu=...`. L'avertissement `wd.xic` est sans importance.

## Sur le PC (export)
1. Installer Godot 4.7.x (Linux x86_64) depuis godotengine.org + Éditeur → Gérer les modèles d'export → Télécharger.
2. Ouvrir `project.godot`, F5 pour tester.
3. Projet → Exporter → **Linux arm32 (Pi)** → Exporter le projet (décocher « Exporter avec débogage » si vous voulez la version release).
   Résultat : `build/pi/hello-pi/hello-pi.arm32` + `hello-pi.pck`.
4. Copier sur la clé USB :
   - le dossier `build/pi/hello-pi/` + le contenu de `pi/` (`run.sh`, `test0-headless.sh`) **dans** ce dossier ;
   - `pi/Hello Pi.sh` à part.

## Sur le Pi
```bash
sudo mount /dev/sda1 /mnt                       # vérifier le nom avec lsblk
mkdir -p ~/RetroPie/roms/ports
cp -r /mnt/hello-pi ~/RetroPie/roms/ports/
cp "/mnt/Hello Pi.sh" ~/RetroPie/roms/ports/
chmod +x ~/RetroPie/roms/ports/hello-pi/* ~/RetroPie/roms/ports/*.sh
```

**Test 0 (sans X, sans internet)** :
```bash
~/RetroPie/roms/ports/hello-pi/test0-headless.sh
```

**Tests A/B/C (après `sudo apt install xorg xinit`)** :
- A : `xinit ~/RetroPie/roms/ports/hello-pi/run.sh -- :0 -nocursor`
- B : `bash ~/RetroPie/roms/ports/"Hello Pi.sh"`
- C : EmulationStation → Ports → Hello Pi

Journaux : `hello-pi/log.txt`, `hello-pi/test0.log`. La 1re ligne `HELLO PI | ...` donne l'architecture, le pilote et le GPU.
