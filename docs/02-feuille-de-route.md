# Feuille de route

> Dates indicatives : à ajuster avec la date de soutenance.

## Vue d'ensemble

```mermaid
gantt
    title Matière en boucle — du POC au jeu final
    dateFormat YYYY-MM-DD
    axisFormat %d/%m
    section Fait
    Direction artistique, cahier des charges   :done, 2026-11-24, 2026-12-01
    Validation Godot sur le Pi                 :done, 2026-12-02, 1d
    POC jouable (1 niveau)                      :done, 2026-12-02, 2d
    section Phase 1 — Valider le POC
    Test menu Ports + manette sur le Pi        :p1a, 2026-12-04, 2d
    Playtests (5+ joueurs)                     :p1b, 2026-12-04, 5d
    Équilibrage score / coups / CO₂            :p1c, after p1b, 3d
    Données CO₂ sourcées                       :p1d, 2026-12-04, 7d
    section Phase 2 — Contenu
    Objets et matériaux restants (DA)          :p2a, after p1c, 5d
    Niveaux 2 à 5                              :p2b, after p2a, 7d
    Menu de choix du niveau + progression      :p2c, after p1c, 5d
    section Phase 3 — Finition
    Son et musique                             :p3a, after p2b, 4d
    Accessibilité (daltonisme, lecture 1 m)    :p3b, after p2b, 3d
    Tests sur borne, corrections               :p3c, after p3a, 4d
    Soutenance                                 :milestone, after p3c, 0d
```

## Phase 1 — Valider le POC (prochaine étape)
**But :** savoir si le jeu est compris et amusant avant d'ajouter du contenu.

| Tâche | Détail | Critère de fin |
|---|---|---|
| Tester le lancement RetroPie | EmulationStation → Ports → Matiere en boucle | Le jeu se lance et rend la main au menu |
| Tester la manette | Flèches, A, B, Select + Start | Toutes les actions marchent |
| Playtests | 5 joueurs ou plus qui n'ont jamais vu le jeu, sans explication | On note : compris en < 1 min ? Gagné ? Pourquoi le CO₂ a monté ? |
| Équilibrage | Ajuster `target_score`, `moves`, `points`, `co2_kg` dans le JSON | Partie de 2 à 5 min, victoire possible mais pas automatique |
| Sources | Valeurs CO₂, résistance, poids, prix pour Al, Ve, Ca, PET, Mix | Chaque valeur a une source citée |
| Décider des règles | Voir les questions ouvertes dans l'état du projet | Décision notée dans le cahier des charges |

## Phase 2 — Contenu
- Les 15 objets et 12 matériaux de la DA (icônes à dessiner selon les règles de la DA).
- Matériaux **partiellement recyclables** (caoutchouc, lithium) : le code les gère déjà.
- Niveaux 2 à 5 : Logistique, Atelier vélo, Sport, Électroménager (répartition dans la DA, p. 7).
- Menu de choix du niveau, niveaux verrouillés, étoiles sauvegardées.

## Phase 3 — Finition
- Son : un effet court par événement, musique légère.
- Accessibilité : test en simulation daltonisme, lecture à 1 m.
- Tests sur la vraie borne, démarrage automatique éventuel du jeu.

## Répartition proposée (à adapter)

| Rôle | Périmètre | Fichiers |
|---|---|---|
| Logique / règles | Règles, niveaux, simulation | `poc/core/`, `poc/tests/` |
| Affichage / animations | Écrans, animations, interface | `poc/scenes/` |
| Contenu / DA / sources | Icônes, données, sources CO₂ | `poc/assets/`, `poc/data/` |
| Intégration / Raspberry Pi | Exports, Pi, manette, playtests | `poc/pi/`, `export_presets.cfg` |
