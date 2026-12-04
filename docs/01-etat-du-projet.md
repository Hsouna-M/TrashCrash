# État du projet — 3 décembre 2026

## En une phrase
**Matière en boucle** (nom provisoire) est un jeu de puzzle « match-3 » sur le recyclage : on démonte des objets usés en matériaux, on recycle les matériaux pour marquer des points, et on évite de faire monter le CO₂. Il doit tourner sur un **Raspberry Pi 4 avec RetroPie** (borne d'arcade) et sur PC.

## Où on en est

```mermaid
flowchart LR
    A[Direction artistique<br/>PDF] -->|fait| B[Cahier des charges<br/>+ specs techniques]
    B -->|fait| C[Hello Pi<br/>Godot validé sur le Pi]
    C -->|fait| D[POC jouable<br/>1 niveau]
    D -->|en cours| E[Playtests<br/>+ équilibrage]
    E -.->|à faire| F[Jeu complet<br/>5 niveaux]
    F -.->|à faire| G[Soutenance]
    style A fill:#2E9E5B,color:#fff
    style B fill:#2E9E5B,color:#fff
    style C fill:#2E9E5B,color:#fff
    style D fill:#2E9E5B,color:#fff
    style E fill:#FFC83D
```

| Élément | État | Où |
|---|---|---|
| Direction artistique | ✅ Terminée | `docs/Direction artistique – Jeu dev durable.pdf` |
| Cahier des charges (sections 1–4) | ✅ Rédigé (règles d'origine) | `docs/Cahier des charges – POC.md` |
| Spécifications techniques | ✅ Rédigées | `docs/Spécifications techniques – POC.md` |
| Validation Raspberry Pi | ✅ Godot 4.7 tourne sur le Pi 4 | `hello-pi/`, `docs/Plan – Hello Pi.md` |
| **POC jouable** | ✅ 1 niveau (Cuisine), PC + Pi | `poc/` |
| Lancement depuis le menu RetroPie | ⚠️ Installé, **pas encore testé** | `poc/pi/` |
| Manette sur le Pi | ⚠️ Pas encore testée | — |
| Données CO₂ sourcées | ❌ Valeurs d'exemple | `poc/data/cuisine.json` |
| Niveaux 2 à 5, menu des niveaux | ❌ À faire | — |
| Son | ❌ À faire | — |

## Ce que contient le POC
- **Écran titre** : nom du jeu, bouton Jouer, résumé de la boucle objet → matériau → usine.
- **Écran de jeu** conforme à la DA : jauge CO₂ à gauche, grille 6 × 7 au centre, fiche matériau à droite, score + coups en haut.
- **Toute la boucle** : 3 objets → 1 jeton matériau ; 3 jetons recyclables → usine (+ points) ; 3 jetons non recyclables → bloc résidu (+ CO₂, colonne bloquée) ; un recyclage à côté d'un résidu le casse.
- **Animations** : échange, décomposition, envol vers l'usine, nuage de CO₂ vers la jauge, tremblement, points flottants.
- **Écran de fin** : étoiles, bilan CO₂, « D'où vient ton CO₂ », matériaux découverts, « Le savais-tu ? ».
- **Contrôles** : clavier, manette, souris.
- **Performances** : 60 FPS sur PC ; 46 à 60 FPS sur le Raspberry Pi 4.

## Règles actuelles
Les règles ont évolué après les premiers tests (elles **diffèrent du cahier des charges**, à valider par l'équipe) :

| Règle | Valeur |
|---|---|
| Objectif | Atteindre **2200 points en 25 coups** |
| Défaite | Plus de coups avant l'objectif, **ou** jauge CO₂ dans la **zone rouge (≥ 8 kg)** — même si le score est atteint |
| Remplissage | De nouveaux objets tombent toujours du haut, **sauf sous un résidu** |
| Points | Objets démontés 30 · recyclage 100 · recyclage partiel 60 · résidu cassé 80 · ×2, ×3 en réaction en chaîne |
| Résidu | 0 point, +2,8 kg de CO₂, bloque sa colonne |
| Alignement de 4 ou 5 | Consomme toutes ses pièces ; points ×2 (4) ou ×3 (5 et plus) ; un seul jeton / résidu |
| Plus de coup possible | La grille se mélange |
| Étoiles | Selon le CO₂ : 3 sous 3 kg, 2 sous 6 kg |

Tout se règle dans `poc/data/cuisine.json`, sans toucher au code.
Équilibrage mesuré par simulation : un bot simple gagne environ 50 % des parties.

## Décisions techniques
| Décision | Pourquoi |
|---|---|
| **Godot 4.7** + GDScript | Gratuit, léger, facile pour débutants, exporte pour le Raspberry Pi |
| Rendu **Compatibilité** | Seul rendu qui marche sur le GPU du Pi |
| Tout dessiné en vectoriel (SVG + dessin Godot) | Net à toute taille, léger, fidèle à la DA |
| Logique séparée de l'affichage | Tester les règles sans graphismes, travailler à plusieurs |
| Contenu en JSON | Le sujet peut changer : on modifie les données, pas le code |

## Le Raspberry Pi
- **Modèle** : Raspberry Pi 4, RetroPie sur Raspbian 10 Buster **32 bits**.
- **Ajouts** : serveur graphique X installé (`xorg`, `xinit`), LÖVE (plan B), entrée « Ports » ajoutée à EmulationStation.
- **Point technique** : le pilote graphique de Buster est ancien → le jeu force OpenGL 3.3 (voir `poc/pi/run.sh`).
- **Le jeu est installé** sur la carte SD : il fonctionne sans câble ni PC.

## Questions ouvertes (à trancher en équipe)
- [ ] Garder les nouvelles règles (score + remplissage) ou revenir à « vider la grille » ?
- [ ] Objectif de score et nombre de coups après playtests.
- [ ] Le seuil de défaite à 8 kg (zone rouge) est-il trop sévère ?
- [ ] Sources des valeurs CO₂ et des caractéristiques des matériaux.
- [ ] Nom définitif du jeu.
