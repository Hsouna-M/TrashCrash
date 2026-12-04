# Contribuer

## Le flux de travail

```mermaid
gitGraph
    commit id: "main à jour"
    branch feature/jauge-son
    checkout feature/jauge-son
    commit id: "son de la jauge"
    commit id: "réglage volume"
    checkout main
    merge feature/jauge-son id: "Pull request relue"
    commit id: "suite…"
```

1. **Mettre à jour** : `git checkout main && git pull`
2. **Créer une branche** par tâche : `git checkout -b feature/nom-court` (ou `fix/…`, `docs/…`)
3. **Travailler**, tester (le jeu se lance, `tests/sim.gd` passe).
4. **Commiter** souvent avec un message clair : `git commit -m "Ajoute le son du recyclage"`
5. **Pousser** : `git push -u origin feature/nom-court`
6. Ouvrir une **Pull Request** sur GitHub ; **une autre personne relit** avant de fusionner.

On ne pousse jamais directement sur `main`.

## Fusionner sur `main` = livrer sur le Pi
Chaque fusion sur `main` qui touche `poc/` est **exportée automatiquement par GitHub** et **installée sur le Pi** au prochain lancement (s'il a internet). Donc :
- `main` doit **toujours** être jouable : on ne fusionne pas un travail à moitié fini.
- Avant de fusionner : le jeu se lance sur son PC, et `tests/sim.gd` passe.
- Après la fusion : vérifier que la tâche **« Build Pi »** est verte dans l'onglet **Actions**. Si elle est rouge, la corriger en priorité (le Pi reste sur l'ancienne version en attendant).
- Pour essayer une branche sur le Pi **avant** de fusionner : installation à la main + fichier `NO_UPDATE` (voir [`04-installation.md`](04-installation.md#installer-à-la-main-tester-une-branche-ou-pi-sans-internet)).
- Ne pas modifier ni supprimer à la main la release `pi-latest` sur GitHub : elle est recréée à chaque fusion.

## Règles du projet
- **Godot 4.7.2 pour tout le monde.** Si Godot propose de convertir le projet vers une autre version : refuser.
- **Ne pas commiter** `poc/.godot/` ni `poc/build/` (déjà ignorés).
- **Contenu dans le JSON**, pas dans le code : points, coups, CO₂, objets, matériaux → `poc/data/cuisine.json`.
- **Respecter la DA** : vert / orange / rouge réservés à la jauge CO₂ ; texte ≥ 18 px ; icônes 64×64, contour 3 px `#1E2A33`.
- **Une scène Godot (`.tscn`) = une personne à la fois** : ces fichiers fusionnent mal. Prévenir l'équipe avant de modifier `main.tscn`.
- Après un changement de règle : relancer `godot --headless --path poc -s tests/sim.gd` et noter le résultat dans la PR.
- Lancer le jeu sur le Pi au moins une fois par semaine (il se met à jour tout seul) et noter les FPS de `log.txt` en cas de doute.

## Messages de commit
Verbe à l'impératif, en français, court : « Ajoute… », « Corrige… », « Équilibre… », « Documente… ».

## Utiliser un assistant IA
Donner à l'assistant le dossier [`agents/`](../agents/README.md) (ou lui dire de lire `AGENTS.md` à la racine). Relire tout ce qu'il produit avant de commiter.
