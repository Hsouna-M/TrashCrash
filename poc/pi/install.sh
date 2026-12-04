#!/bin/bash
# Première installation de Matière en boucle sur un Raspberry Pi RetroPie (ou réparation).
# Prérequis : X installé (xserver-xorg, xinit), menu Ports dans EmulationStation, internet.
# Usage, sur le Pi :
#   curl -fsSL https://raw.githubusercontent.com/Hsouna-M/TrashCrash/main/poc/pi/install.sh | bash
set -e
PORTS="$HOME/RetroPie/roms/ports"
mkdir -p "$PORTS"

echo "Téléchargement de la dernière version…"
rm -f "$PORTS/matiere/VERSION" "$PORTS/matiere/NO_UPDATE"   # force la mise à jour
MATIERE_DIR="$PORTS/matiere" bash <(curl -fsSL https://raw.githubusercontent.com/Hsouna-M/TrashCrash/main/poc/pi/update.sh)
[ -f "$PORTS/matiere/VERSION" ] || { echo "Échec : pas de connexion à GitHub ? Rien n'a été installé."; exit 1; }

cat > "$PORTS/Matiere en boucle.sh" <<'EOF'
#!/bin/bash
# Entrée RetroPie (menu Ports). Vérifie la mise à jour (3 s max), puis démarre un serveur X juste pour le jeu ;
# quand le jeu se ferme, retour à EmulationStation.
bash "$HOME/RetroPie/roms/ports/matiere/update.sh" || true
xinit "$HOME/RetroPie/roms/ports/matiere/run.sh" -- :0 -nocursor -keeptty vt$(fgconsole 2>/dev/null || echo 1)
EOF
chmod +x "$PORTS/Matiere en boucle.sh"

echo "Installé : version $(cat "$PORTS/matiere/VERSION")"
echo "Dans EmulationStation : Ports → Matiere en boucle (redémarrer EmulationStation si l'entrée n'apparaît pas)."
