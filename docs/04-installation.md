# Installation de l'environnement

Tout le monde utilise **la même version : Godot 4.7.2 (standard, pas .NET)**. Une autre version peut modifier les fichiers du projet et créer des conflits Git.

| Outil | Pourquoi | Obligatoire |
|---|---|---|
| Git | Partager le code | Oui |
| Godot 4.7.2 | Ouvrir, jouer, exporter le jeu | Oui |
| Modèles d'export Godot 4.7.2 (~1 Go) | Exporter pour le Raspberry Pi | Seulement pour qui déploie sur le Pi |
| SSH / SCP | Copier le jeu sur le Pi | Seulement pour qui déploie sur le Pi |
| Un éditeur (VS Code…) | Confort | Non (Godot a son éditeur de script) |

---

> Dépôt : https://github.com/Hsouna-M/TrashCrash (accès sur invitation).
> HTTPS (`https://github.com/…`) est le plus simple pour commencer ; SSH (`git@github.com:Hsouna-M/TrashCrash.git`) évite de retaper ses identifiants.

## Windows 10 / 11

### 1. Git
Dans PowerShell :
```powershell
winget install --id Git.Git -e
```
(ou télécharger sur https://git-scm.com). Fermer et rouvrir PowerShell, puis :
```powershell
git config --global user.name "Prénom Nom"
git config --global user.email "adresse@email"
```

### 2. Godot 4.7.2
1. Télécharger **Godot 4.7.2 – Windows 64 bits** (standard) : https://godotengine.org/download/archive/4.7.2-stable/
   (fichier `Godot_v4.7.2-stable_win64.exe.zip`, lien direct : https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip).
2. Extraire dans `C:\Godot\`. On obtient :
   - `Godot_v4.7.2-stable_win64.exe` → l'éditeur ;
   - `Godot_v4.7.2-stable_win64_console.exe` → même chose, mais affiche les messages dans la console (utile pour les commandes ci-dessous).
3. Pas d'installation : double-cliquer sur l'exe suffit.

### 3. Récupérer le projet
```powershell
cd $HOME\Documents
git clone https://github.com/Hsouna-M/TrashCrash.git
cd TrashCrash
```

### 4. Lancer le jeu
- **Éditeur** : ouvrir Godot → *Importer* → choisir `poc\project.godot` → *Importer et éditer* → **F5**.
- **Ligne de commande** :
```powershell
& "C:\Godot\Godot_v4.7.2-stable_win64_console.exe" --path poc
```

### Particularités Windows
- **Fins de ligne** : le dépôt force les fins de ligne Linux (fichier `.gitattributes`). Ne pas le modifier : un script `.sh` avec des fins de ligne Windows ne s'exécute pas sur le Pi.
- **SSH et SCP** sont inclus dans Windows 10/11 (taper `ssh` dans PowerShell pour vérifier).
- **Partager internet avec le Pi** (câble Ethernet) : Panneau de configuration → Centre Réseau et partage → Modifier les paramètres de la carte → clic droit sur la carte **Wi-Fi** → Propriétés → Partage → cocher *Autoriser d'autres utilisateurs…* → choisir la carte **Ethernet**. Le Pi reçoit une adresse en `192.168.137.x`.

---

## Linux Fedora

### 1. Git et SSH
```bash
sudo dnf install -y git openssh-clients unzip
git config --global user.name "Prénom Nom"
git config --global user.email "adresse@email"
```

### 2. Godot 4.7.2
Version officielle (recommandée, version exacte garantie) :
```bash
mkdir -p ~/godot && cd ~/godot
curl -L -o godot.zip https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
unzip godot.zip && rm godot.zip
chmod +x Godot_v4.7.2-stable_linux.x86_64
# Raccourci « godot » dans le terminal :
mkdir -p ~/.local/bin && ln -sf ~/godot/Godot_v4.7.2-stable_linux.x86_64 ~/.local/bin/godot
godot --version          # doit afficher 4.7.2.stable…
```
> Éviter `dnf install godot` et Flathub : la version peut être différente de 4.7.2.

### 3. Récupérer et lancer
```bash
git clone https://github.com/Hsouna-M/TrashCrash.git && cd TrashCrash
godot --path poc            # jouer
godot -e --path poc         # ouvrir l'éditeur
```
Fedora utilise Wayland : Godot 4.7 fonctionne directement.

### Partager internet avec le Pi
Même méthode qu'Ubuntu (NetworkManager), voir ci-dessous.

---

## Ubuntu / Pop!_OS

```bash
sudo apt install -y git openssh-client unzip curl
```
Puis Godot exactement comme pour Fedora (étape 2), et :
```bash
git clone https://github.com/Hsouna-M/TrashCrash.git && cd TrashCrash
godot --path poc
```

### Partager internet avec le Pi (Fedora et Ubuntu)
Brancher le câble Ethernet entre le PC et le Pi, puis :
```bash
nmcli device status                     # repérer la connexion filaire, ex. « Wired connection 1 »
nmcli connection modify "Wired connection 1" ipv4.method shared
nmcli connection up "Wired connection 1"
```
Le PC devient `10.42.0.1`, le Pi reçoit une adresse en `10.42.0.x` (`hostname -I` sur le Pi).
Pour annuler : `nmcli connection modify "Wired connection 1" ipv4.method auto`.

---

## Vérifier que tout marche (tous systèmes)

| Test | Commande (dans le dossier du dépôt) | Résultat attendu |
|---|---|---|
| Le jeu se lance | `godot --path poc` | Écran titre « Matière en boucle » |
| Les règles fonctionnent | `godot --headless --path poc -s tests/sim.gd` | Une ligne `SIM 120 parties : …` |
| Captures automatiques | `godot --path poc -- --autoshot <dossier>` | 6 images PNG dans le dossier |

Sous Windows, remplacer `godot` par `& "C:\Godot\Godot_v4.7.2-stable_win64_console.exe"`.

> La première ouverture importe les fichiers (dossier `poc/.godot/`, ignoré par Git) : c'est normal que ça prenne quelques secondes.

---

## Exporter et déployer sur le Raspberry Pi

### Modèles d'export (une fois)
Dans l'éditeur : *Éditeur → Gérer les modèles d'export → Télécharger et installer* (version 4.7.2).

### Exporter
- Éditeur : *Projet → Exporter → « Linux arm32 (Pi) » → Exporter le projet*.
- Ou en ligne de commande :
```bash
godot --headless --path poc --export-release "Linux arm32 (Pi)" build/pi/matiere/matiere.arm32
```
Résultat : `poc/build/pi/matiere/matiere.arm32` et `matiere.pck` (le dossier `build/` n'est pas dans Git).

### Copier sur le Pi
Pi relié en Ethernet (voir « Partager internet »), adresse du Pi = `<IP>` :
```bash
cd poc
scp build/pi/matiere/matiere.arm32 build/pi/matiere/matiere.pck pi/run.sh pi@<IP>:RetroPie/roms/ports/matiere/
scp "pi/Matiere en boucle.sh" pi@<IP>:RetroPie/roms/ports/
ssh pi@<IP> "chmod +x ~/RetroPie/roms/ports/matiere/* ~/RetroPie/roms/ports/*.sh"
```
Sans réseau : clé USB, mêmes fichiers, mêmes dossiers.

### Lancer sur le Pi
EmulationStation → **Ports** → **Matiere en boucle**. Quitter : **Select + Start** (manette) ou **Échap** (clavier).
Détails et dépannage : [`poc/README.md`](../poc/README.md).

### Ce qui a été configuré sur le Pi de l'équipe (déjà fait)
- Dépôts de paquets passés sur `legacy.raspbian.org` (Buster est archivé).
- Paquets installés : `xserver-xorg`, `xinit`, `love`, `mesa-utils`.
- Système « Ports » ajouté à `/etc/emulationstation/es_systems.cfg`.

Sur un **autre** Pi, il faut refaire ces étapes : voir [`Plan – Hello Pi.md`](Plan%20–%20Hello%20Pi.md).
