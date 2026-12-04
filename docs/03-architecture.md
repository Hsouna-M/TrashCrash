# Architecture

## Le principe : la logique ne dessine pas, l'affichage ne décide pas

```mermaid
flowchart LR
    J([Joueur<br/>clavier · manette · souris]) --> M[main.gd<br/>orchestration]
    M -->|swap a, b| B[board.gd<br/>LOGIQUE PURE]
    D[(cuisine.json<br/>niveau · objets · matériaux)] --> B
    B -->|liste d'événements| M
    M -->|anime chaque événement| V[Affichage<br/>tile · gauge · card · screens]
    A[art.gd<br/>palette · polices · dessins] --> V
```

- **`core/board.gd`** connaît les règles, ne sait rien des images. On lui donne une action, il renvoie la liste de ce qui s'est passé.
- **`scenes/main.gd`** reçoit les entrées, appelle `board`, puis joue une animation par événement, dans l'ordre.
- **`data/cuisine.json`** contient tout le contenu réglable.

Avantages : on teste les règles sans lancer le jeu (`tests/sim.gd`), on change le contenu sans toucher au code, plusieurs personnes travaillent en parallèle.

## Un coup, pas à pas

```mermaid
sequenceDiagram
    actor J as Joueur
    participant M as main.gd
    participant B as board.gd
    participant V as Affichage
    J->>M: choisit 2 cases voisines
    M->>B: swap(a, b)
    B-->>M: [swapped, token_created, scored, fell, refilled, …]
    loop pour chaque événement
        M->>V: animation (glisser, fusionner, voler vers l'usine…)
        V-->>M: terminée
    end
    M->>J: rend la main (ou écran de fin)
```

Pendant les animations, les entrées sont bloquées.

## La boucle du jeu

```mermaid
flowchart TD
    O[3, 4 ou 5 objets identiques alignés] --> T[1 jeton matériau<br/>+30 points ×1, ×2 ou ×3]
    T --> X{3, 4 ou 5 jetons identiques alignés}
    X -->|recyclable| U[partent à l'usine<br/>+100 points, 0 CO₂]
    X -->|partiellement| P[partent à l'usine<br/>+60 points, un peu de CO₂]
    X -->|non recyclable| R[bloc résidu<br/>0 point, +2,8 kg CO₂<br/>colonne bloquée]
    U -->|à côté d'un résidu| C[résidu cassé<br/>+80 points<br/>le CO₂ reste]
    U & P & C --> F[les pièces tombent,<br/>de nouveaux objets arrivent]
    F --> O
```

## États d'une partie

```mermaid
stateDiagram-v2
    [*] --> Titre
    Titre --> EnJeu: Jouer
    EnJeu --> EnJeu: coup joué
    EnJeu --> Titre: Échap / B
    EnJeu --> Gagné: score ≥ objectif
    EnJeu --> Perdu: plus de coups
    EnJeu --> Perdu: CO₂ ≥ 8 kg (zone rouge)
    Gagné --> EnJeu: Rejouer
    Perdu --> EnJeu: Réessayer
    Titre --> [*]: Quitter
```

## Les fichiers

```
poc/
├─ project.godot            configuration Godot (1280×720, rendu Compatibilité)
├─ export_presets.cfg       exports : Linux arm32 (Pi), Linux x86_64 (PC)
├─ core/
│  └─ board.gd              règles : échanges, alignements, recyclage, résidus, gravité, score, CO₂
├─ scenes/
│  ├─ main.tscn / main.gd   entrées + animations
│  ├─ art.gd                palette, polices, dessin des jetons, badges, résidus, étoiles
│  ├─ tile.gd               une case (objet, jeton ou résidu)
│  ├─ gauge.gd              jauge CO₂
│  ├─ card.gd               fiche matériau / aide
│  ├─ screens.gd            écran titre et écran de fin
│  └─ painter.gd            petit nœud de dessin réutilisable
├─ data/cuisine.json        niveau, points, objets, matériaux (valeurs d'exemple)
├─ assets/icons/*.svg       icônes (règles de la DA : 64×64, contour 3 px)
├─ assets/fonts/            Fredoka, Atkinson Hyperlegible (licence OFL)
├─ tests/sim.gd             simulation de parties sans graphismes
└─ pi/                      scripts de lancement Raspberry Pi
```

## Liste des événements

| Événement | Quand | Animation |
|---|---|---|
| `rejected` | échange sans alignement | aller-retour |
| `swapped` / `slid` | échange / glissement dans une case vide | glissement 150 ms |
| `token_created` | 3 objets → 1 jeton | cadre jaune, fusion, apparition du jeton, fiche |
| `recycled` | 3 jetons recyclables | envol en arc vers l'usine |
| `partially_recycled` | 3 jetons partiels | usine + nuage CO₂ |
| `residue_created` | 3 jetons non recyclables | chute du bloc, tremblement, nuage vers la jauge, cadenas |
| `residue_broken` | recyclage voisin d'un résidu | fissures, éclats vers l'usine |
| `scored` | points gagnés (× chaîne × bonus 4/5) | « +100 » flottant, compteur |
| `fell` / `refilled` | gravité / nouveaux objets | chute |
| `shuffled` | plus de coup possible | la grille se mélange |
| `game_over` | victoire / défaite | écran de fin |

## Déploiement

### Livraison automatique (cas normal)
```mermaid
flowchart LR
    subgraph GH[GitHub]
        M[main] -->|push / fusion| A[Action « Build Pi »<br/>.github/workflows/pi-build.yml]
        A -->|1. vérifie les scripts<br/>2. simulation 120 parties<br/>3. export Linux arm32| R[Release pi-latest<br/>matiere-pi.tar.gz<br/>version.txt]
    end
    R -->|HTTPS, au lancement| U
    subgraph P[Raspberry Pi 4 — RetroPie]
        ES[EmulationStation<br/>menu Ports] --> S[Matiere en boucle.sh]
        S --> U[update.sh<br/>8 s max, sinon on passe]
        U --> X[xinit]
        X --> RS[run.sh<br/>OpenGL 3.3 forcé, 1280×720]
        RS --> Jeu[matiere.arm32 + matiere.pck]
    end
```

### Mise à jour sur le Pi, pas à pas
```mermaid
sequenceDiagram
    participant J as Joueur
    participant L as Matiere en boucle.sh
    participant U as update.sh
    participant G as GitHub (pi-latest)
    participant D as dossier matiere/
    J->>L: Ports → Matiere en boucle
    L->>U: lance la vérification
    alt fichier NO_UPDATE présent
        U-->>L: rien à faire
    else
        U->>G: version.txt (8 s max)
        alt pas de réponse ou même version
            G-->>U: —
            U-->>L: rien à faire
        else nouvelle version
            G-->>U: version différente
            U->>G: matiere-pi.tar.gz
            U->>U: vérifie l'archive, l'extrait à côté
            U->>D: remplace le dossier d'un coup (l'ancien est gardé si erreur)
            U-->>L: mis à jour
        end
    end
    L->>J: xinit run.sh → le jeu démarre
```

### Installation à la main (tester une branche)
```mermaid
flowchart LR
    G[Godot 4.7.2 sur le PC] -->|export Linux arm32| E[matiere.arm32<br/>matiere.pck]
    E -->|scp par câble Ethernet<br/>ou clé USB<br/>+ fichier NO_UPDATE| P[Pi : ~/RetroPie/roms/ports/matiere/]
```
