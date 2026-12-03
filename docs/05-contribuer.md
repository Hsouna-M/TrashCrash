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

## Règles du projet
- **Godot 4.7.2 pour tout le monde.** Si Godot propose de convertir le projet vers une autre version : refuser.
- **Ne pas commiter** `poc/.godot/` ni `poc/build/` (déjà ignorés).
- **Contenu dans le JSON**, pas dans le code : points, coups, CO₂, objets, matériaux → `poc/data/cuisine.json`.
- **Respecter la DA** : vert / orange / rouge réservés à la jauge CO₂ ; texte ≥ 18 px ; icônes 64×64, contour 3 px `#1E2A33`.
- **Une scène Godot (`.tscn`) = une personne à la fois** : ces fichiers fusionnent mal. Prévenir l'équipe avant de modifier `main.tscn`.
- Après un changement de règle : relancer `godot --headless --path poc -s tests/sim.gd` et noter le résultat dans la PR.
- Tester sur le Pi au moins une fois par semaine.

## Messages de commit
Verbe à l'impératif, en français, court : « Ajoute… », « Corrige… », « Équilibre… », « Documente… ».

## Utiliser un assistant IA
Donner à l'assistant le dossier [`agents/`](../agents/README.md) (ou lui dire de lire `AGENTS.md` à la racine). Relire tout ce qu'il produit avant de commiter.
