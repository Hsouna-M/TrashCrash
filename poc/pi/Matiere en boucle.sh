#!/bin/bash
# Entrée RetroPie (menu Ports). À copier dans ~/RetroPie/roms/ports/
# Démarre un serveur X juste pour le jeu ; quand le jeu se ferme, retour à EmulationStation.
xinit "$HOME/RetroPie/roms/ports/matiere/run.sh" -- :0 -nocursor -keeptty vt$(fgconsole 2>/dev/null || echo 1)
