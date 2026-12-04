#!/bin/bash
# Mise à jour automatique de Matière en boucle depuis GitHub (release « pi-latest »).
# Appelé par « Matiere en boucle.sh » avant chaque lancement.
# Règle d'or : ne JAMAIS empêcher le jeu de démarrer. Toute erreur → on garde la version actuelle, code 0.
#
#   bash update.sh            vérifie et met à jour si besoin
#   MATIERE_DIR=... bash update.sh   (tests) dossier du jeu à mettre à jour
#   MATIERE_URL=... bash update.sh   (tests) adresse de la release

URL="${MATIERE_URL:-https://github.com/Hsouna-M/TrashCrash/releases/download/pi-latest}"
GAME="${MATIERE_DIR:-$HOME/RetroPie/roms/ports/matiere}"
PARENT="$(dirname "$GAME")"
WORK="$PARENT/.matiere-dl"

[ -f "$GAME/NO_UPDATE" ] && exit 0                       # mises à jour désactivées (test d'une branche)

remote="$(curl -fsSL --connect-timeout 3 --max-time 3 "$URL/version.txt" 2>/dev/null | head -c 100 | tr -d '\r\n')"
[ -z "$remote" ] && exit 0                               # pas d'internet ou GitHub injoignable
local_v="$(cat "$GAME/VERSION" 2>/dev/null | tr -d '\r\n')"
[ "$remote" = "$local_v" ] && exit 0                     # déjà à jour

echo
echo "  Matière en boucle : mise à jour vers la version $remote…"
fail() { echo "  Mise à jour impossible ($1). On garde la version actuelle."; rm -rf "$WORK"; sleep 2; exit 0; }

rm -rf "$WORK" && mkdir -p "$WORK" || fail "dossier temporaire"
curl -fL --connect-timeout 5 --max-time 120 --progress-bar -o "$WORK/matiere-pi.tar.gz" "$URL/matiere-pi.tar.gz" || fail "téléchargement"
tar -tzf "$WORK/matiere-pi.tar.gz" > "$WORK/list" 2>/dev/null || fail "archive abîmée"
for f in matiere/matiere.arm32 matiere/matiere.pck matiere/run.sh matiere/VERSION; do
	grep -qx "$f" "$WORK/list" || fail "fichier $f absent de l'archive"
done
tar -xzf "$WORK/matiere-pi.tar.gz" -C "$WORK" || fail "extraction"
chmod +x "$WORK/matiere/"*.arm32 "$WORK/matiere/"*.sh

# Le journal du jeu suit la nouvelle version (utile pour comparer).
[ -f "$GAME/log.txt" ] && cp "$GAME/log.txt" "$WORK/matiere/log.previous.txt"

# Échange d'un coup : l'ancien dossier n'est supprimé qu'une fois le nouveau en place.
rm -rf "$PARENT/matiere.old"
if [ -d "$GAME" ]; then mv "$GAME" "$PARENT/matiere.old" || fail "dossier actuel verrouillé"; fi
if ! mv "$WORK/matiere" "$GAME"; then
	[ -d "$PARENT/matiere.old" ] && mv "$PARENT/matiere.old" "$GAME"
	fail "remplacement"
fi
rm -rf "$PARENT/matiere.old" "$WORK"
echo "  Mise à jour terminée : version $remote."
sleep 1
exit 0
