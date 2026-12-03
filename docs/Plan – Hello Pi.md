# Plan – « Hello Pi » : valider Godot 4 sur Raspberry Pi 4 (RetroPie)

> But : faire tourner une scène minimale (pas le jeu) sur le Pi avant de commencer le développement.
> Lié à : `Hypothèse – Raspberry Pi RetroPie.md`, `Spécifications techniques – POC.md` §7.2.

## Contexte connu
- PC : Pop!_OS 22.04, x86_64 → aucun problème (Godot natif, export vers le Pi = un preset).
- Pi : Raspberry Pi 4, RetroPie, **pas de xinit**, **pas d'internet**.
- Étape 0 (02/12/2026) : **Raspbian 10 (Buster)**, **32 bits** → export **arm32**. Pas d'IP (pas de réseau) → copie par **clé USB**.
- Risque Buster : Mesa ancien → probablement OpenGL ES 3.0 seulement → lancer Godot avec `--rendering-driver opengl3_es`.
- Étape 0 suite : **aucun serveur X** (`Xorg`, `startx`, `xinit` absents ; seul le dossier de bibliothèques `X11`). **LÖVE absent.** Émulateurs installés : `mupen64plus`, `retroarch`. Pas de `/opt/retropie/ports` (normal : aucun port installé).
- Conséquence : Godot (X) **et** le plan B LÖVE nécessitent tous deux une installation → internet requis pour la validation complète.
- **Mise à jour réseau :** Pi relié au PC par câble (partage de connexion), IP `10.42.0.140`, SSH OK.
- `/etc/apt/sources.list` pointé vers `legacy.raspbian.org` (Buster archivé ; copie `.bak` conservée). Installés : `xserver-xorg`, `xinit`, `love`, `mesa-utils`.
- GPU : **V3D 4.2**, Mesa 19.3.2, `dtoverlay=vc4-fkms-v3d`, glibc 2.28. **OpenGL 2.1** seulement en desktop, **OpenGL ES 3.1** → `--rendering-driver opengl3_es` **obligatoire**.
- **Résultats 02/12/2026 (Godot 4.7.2, export arm32) :**
  - Test 0 (headless) : **OK**.
  - `opengl3_es` sous X : **échec** (`EGL_KHR_platform_x11 not found`, Mesa 19.3 trop ancien).
  - `opengl3` + `MESA_GL_VERSION_OVERRIDE=3.3 MESA_GLSL_VERSION_OVERRIDE=330` : **fonctionne** (OpenGL 3.3 Core, V3D 4.2) → retenu dans `run.sh`.
  - FPS (42 cases animées) : **35** en 1920×1080, **44** en 1280×720 — sous l'objectif de 50.
  - Test sans vsync : non concluant (journal vide), à refaire.
  - Restent : test A vu à l'écran, manette, tests B et C.
- Lancer X depuis SSH demande `sudo` (pas de console) ; les tests A/B/C se font sur l'écran du Pi.
- Test possible **sans X ni internet** : `./hello-pi.arm32 --headless --quit` valide architecture + glibc.
- Problème : Godot 4 a besoin d'un serveur d'affichage (X11) pour ouvrir une fenêtre. RetroPie tourne en console, sans X.

## Comment obtenir X (choix à faire)

### Option 1 – Internet temporaire sur le Pi (recommandée, ~10 min)
Une seule fois, juste pour installer X :
- **Câble Ethernet PC ↔ Pi** : sur Pop!_OS, Paramètres → Réseau → Filaire → ⚙ → IPv4 → **« Partagé avec d'autres ordinateurs »**. Brancher le Pi : il reçoit l'internet du Wi-Fi du PC.
- **Ou téléphone** : partage de connexion USB branché au Pi, ou point d'accès Wi-Fi.

Puis sur le Pi :
```bash
sudo apt update && sudo apt install -y xorg xinit
```
Ensuite le Pi peut redevenir hors ligne : le jeu n'a pas besoin d'internet.

### Option 2 – Installer X hors ligne (possible, fastidieux)
Télécharger sur le PC les `.deb` de `xorg` + `xinit` pour la version et l'architecture exactes du Pi, les copier (clé USB / `scp`) et installer avec `dpkg -i`. X entraîne ~100 dépendances qui doivent correspondre exactement → source d'erreurs. Seulement si l'option 1 est impossible.

### Option 3 – Moteur sans X (plan B)
Des moteurs comme **LÖVE** dessinent directement à l'écran (comme les émulateurs RetroPie), sans X. Peut-être déjà installé dans RetroPie. Implique de changer de moteur (moins d'outils, plus de code) mais zéro installation sur le Pi.

## Étapes

### Étape 0 – Infos du Pi (10 min)
Sur le Pi (quitter EmulationStation avec F4, ou via SSH) :
```bash
cat /etc/os-release | head -3
getconf LONG_BIT                 # 32 ou 64 → export arm32 ou arm64
hostname -I                      # IP du Pi
ls /usr/bin/ | grep -iE '^(X|Xorg|startx|xinit)'
ls /opt/retropie/emulators/ /opt/retropie/ports/ 2>/dev/null
```
Activer SSH si besoin : `sudo raspi-config` → Interface Options → SSH.
L'image RetroPie officielle pour Pi 4 est souvent **32 bits** → export **arm32**.

### Étape 1 – Installer X sur le Pi
Selon l'option choisie ci-dessus.

### Étape 2 – Installer Godot sur le PC (15 min)
Godot 4.x stable, Linux x86_64, depuis godotengine.org (préférer au Flatpak).
Éditeur → Gérer les modèles d'export → Télécharger et installer.

### Étape 3 – Projet minimal `hello-pi/`
Rendu Compatibilité, 1280 × 720, une scène avec :
- un titre en Fredoka (test des polices) ;
- 42 carrés animés (taille de la grille) → test de performance ;
- un compteur **FPS** ;
- le nom de la dernière touche / **bouton manette** pressé ;
- quitter avec Échap ou Select + Start.

### Étape 4 – Test sur le PC (5 min)
F5 dans Godot. Tout doit marcher ici avant le Pi.

### Étape 5 – Export (10 min)
Projet → Exporter → Linux → architecture **arm32** ou **arm64** selon l'étape 0 → `hello-pi.arm32` (ou `.arm64`) + `hello-pi.pck`.

### Étape 6 – Copie vers le Pi (5 min)
```bash
scp -r export/ pi@<IP>:~/RetroPie/roms/ports/hello-pi/
scp "Hello Pi.sh" pi@<IP>:~/RetroPie/roms/ports/
```
(Ou clé USB si pas de réseau.)

### Étape 7 – Trois tests, du plus simple au plus complet
| # | Comment | Prouve que |
|---|---|---|
| A | Terminal du Pi : `xinit ~/RetroPie/roms/ports/hello-pi/run.sh` | Godot tourne sur le Pi (bibliothèques, OpenGL) |
| B | Terminal du Pi : `bash "~/RetroPie/roms/ports/Hello Pi.sh"` | Le script de lancement marche |
| C | Relancer EmulationStation → **Ports** → Hello Pi | Intégration RetroPie complète |

### Étape 8 – Résultats
Remplir la grille de `Hypothèse – Raspberry Pi RetroPie.md` : lancement, FPS ≥ 50, démarrage < 10 s, manette, retour à EmulationStation.

## Si ça échoue
| Symptôme | Piste |
|---|---|
| Erreur `GLIBC` / « cannot execute » | Mauvaise architecture ou OS trop ancien → autre export, ou système basé sur Bullseye |
| Erreur OpenGL / écran noir | `--rendering-driver opengl3_es` ; vérifier `dtoverlay=vc4-kms-v3d` dans `/boot/config.txt` |
| « no display » | Pas lancé via `xinit` / X absent → étape 1 |
| FPS faibles | Résolution interne 960 × 540 |
| Rien ne marche | Plan B LÖVE, ou Raspberry Pi OS avec bureau au lieu de RetroPie |

## Questions ouvertes
- [ ] Option 1 possible (câble vers le PC ou téléphone) ?
- [ ] Sortie des commandes de l'étape 0
- [ ] Comment les fichiers sont copiés sur le Pi aujourd'hui (clé USB, SSH par câble…) ?
