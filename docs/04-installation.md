# Installation de l'environnement

Tout le monde utilise **la même version : Godot 4.7.2 (standard, pas .NET)**. Une autre version peut modifier les fichiers du projet et créer des conflits Git.

| Outil | Pourquoi | Obligatoire |
|---|---|---|
| Git | Partager le code | Oui |
| Godot 4.7.2 | Ouvrir, jouer, exporter le jeu | Oui |
| Modèles d'export Godot 4.7.2 (~1 Go) | Exporter pour le Raspberry Pi à la main | Non : GitHub exporte tout seul. Seulement pour tester une branche sur le Pi |
| SSH / SCP | Copier le jeu sur le Pi à la main | Non : seulement pour tester une branche sur le Pi |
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

## Mettre le jeu sur le Raspberry Pi

### Le cas normal : rien à faire à la main
```mermaid
flowchart LR
    A[Pull request<br/>fusionnée sur main] --> B[GitHub Actions « Build Pi »<br/>vérifie, simule, exporte arm32]
    B --> C[Release pi-latest<br/>matiere-pi.tar.gz + version.txt]
    C -->|au lancement,<br/>si internet| D[Pi : update.sh]
    D --> E[Le jeu démarre]
```
1. Fusionner sa pull request sur `main`.
2. Attendre que la tâche **« Build Pi »** soit verte dans l'onglet **Actions** du dépôt (environ 5 min). Si elle est rouge : le jeu ne se lance pas ou un script a une erreur, ouvrir la tâche pour lire le message. Le Pi garde alors la version précédente.
3. Sur le Pi : **Ports → Matiere en boucle**. S'il a internet, il télécharge la nouvelle version (quelques secondes) puis démarre.
4. Vérifier le numéro de version en bas à gauche du menu principal : c'est le début du numéro du commit (visible sur GitHub).

**Personne n'a besoin d'installer les modèles d'export ni de brancher le Pi** pour ce cas.

### Le Pi a besoin d'internet
Au choix :
- **Wi-Fi** (NetworkManager est installé sur le Pi de l'équipe, en cours de vérification) :
  ```bash
  nmcli device wifi list
  sudo nmcli device wifi connect "NOM_DU_RESEAU" password "MOT_DE_PASSE"
  ```
  Le Pi s'en souvient et se reconnecte seul. Les réseaux d'entreprise (identifiant + mot de passe, WPA2-Enterprise) demandent une autre commande.
- **Câble Ethernet** vers un PC qui partage sa connexion (voir « Partager internet avec le Pi » plus haut).

Sans internet, le Pi lance simplement la dernière version reçue (la vérification abandonne après 8 secondes au plus, souvent bien moins : sans réseau du tout, c'est immédiat).

### Premier lancement sur un nouveau Pi (une fois)
Prérequis : X et le menu Ports installés (voir [`Plan – Hello Pi.md`](Plan%20–%20Hello%20Pi.md)), et internet. Sur le Pi (console : touche F4 dans EmulationStation) :
```bash
curl -fsSL https://raw.githubusercontent.com/Hsouna-M/TrashCrash/main/poc/pi/install.sh | bash
```
Puis redémarrer EmulationStation.

### Installer à la main (tester une branche, ou Pi sans internet)
Nécessite les **modèles d'export** (une fois) : dans l'éditeur, *Éditeur → Gérer les modèles d'export → Télécharger et installer* (version 4.7.2).

Exporter :
- Éditeur : *Projet → Exporter → « Linux arm32 (Pi) » → Exporter le projet*.
- Ou en ligne de commande :
```bash
godot --headless --path poc --export-release "Linux arm32 (Pi)" build/pi/matiere/matiere.arm32
```
Résultat : `poc/build/pi/matiere/matiere.arm32` et `matiere.pck` (le dossier `build/` n'est pas dans Git).

Copier sur le Pi (Pi relié en Ethernet, adresse du Pi = `<IP>`) :
```bash
cd poc
scp build/pi/matiere/matiere.arm32 build/pi/matiere/matiere.pck pi/run.sh pi/update.sh pi@<IP>:RetroPie/roms/ports/matiere/
scp "pi/Matiere en boucle.sh" pi@<IP>:RetroPie/roms/ports/
ssh pi@<IP> "chmod +x ~/RetroPie/roms/ports/matiere/* ~/RetroPie/roms/ports/*.sh; touch ~/RetroPie/roms/ports/matiere/NO_UPDATE"
```
Le fichier `NO_UPDATE` empêche la mise à jour automatique d'écraser cette version. **Le supprimer après le test** (`rm ~/RetroPie/roms/ports/matiere/NO_UPDATE`), sinon le Pi ne se mettra plus jamais à jour.

Sans réseau : clé USB, mêmes fichiers, mêmes dossiers.

### Lancer sur le Pi
EmulationStation → **Ports** → **Matiere en boucle**. Quitter : **Select + Start** (manette) ou **Échap** (clavier).
Détails et dépannage : [`poc/README.md`](../poc/README.md).

### Ce qui a été configuré sur le Pi de l'équipe (déjà fait)
- Dépôts de paquets passés sur `legacy.raspbian.org` (Buster est archivé).
- Paquets installés : `xserver-xorg`, `xinit`, `love`, `mesa-utils`, `network-manager`.
- Système « Ports » ajouté à `/etc/emulationstation/es_systems.cfg`.
- Wi-Fi géré par NetworkManager, Ethernet par `dhcpcd` (fichiers `/etc/NetworkManager/conf.d/99-keep-eth0.conf` et ligne `denyinterfaces wlan0` dans `/etc/dhcpcd.conf`). **À vérifier** : la liaison Ethernet a été perdue juste après ce changement, cause pas encore trouvée.

Sur un **autre** Pi, il faut refaire ces étapes : voir [`Plan – Hello Pi.md`](Plan%20–%20Hello%20Pi.md).
