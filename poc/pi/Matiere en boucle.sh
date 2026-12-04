#!/bin/bash
# Entrée RetroPie (menu Ports). À copier dans ~/RetroPie/roms/ports/ (install.sh le fait).
# Vérifie la mise à jour (3 s max), puis démarre un serveur X juste pour le jeu ;
# quand le jeu se ferme, retour à EmulationStation.
bash "$HOME/RetroPie/roms/ports/matiere/update.sh" || true
xinit "$HOME/RetroPie/roms/ports/matiere/run.sh" -- :0 -nocursor -keeptty vt$(fgconsole 2>/dev/null || echo 1)
