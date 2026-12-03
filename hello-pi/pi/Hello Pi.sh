#!/bin/bash
# Entrée RetroPie : à copier dans ~/RetroPie/roms/ports/
# Démarre un serveur X minimal juste pour le jeu, puis rend la main à EmulationStation.
xinit "$HOME/RetroPie/roms/ports/hello-pi/run.sh" -- :0 -nocursor vt$(fgconsole 2>/dev/null || echo 1)
