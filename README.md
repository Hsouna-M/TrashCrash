# Matière en boucle

Jeu de puzzle « match-3 » sur le recyclage et le CO₂ — projet CESI développement durable.
Démonte les objets, recycle les matériaux, atteins le score sans faire passer la jauge CO₂ dans le rouge.
Fait avec **Godot 4.7.2**, pour **PC** et **Raspberry Pi 4 / RetroPie**.

## Démarrer
1. Installer l'environnement : [docs/04-installation.md](docs/04-installation.md) (Windows, Fedora, Ubuntu/Pop!_OS).
2. Lancer le jeu : `godot --path poc` (ou ouvrir `poc/project.godot` dans Godot et appuyer sur F5).
3. Comprendre où on en est : [docs/01-etat-du-projet.md](docs/01-etat-du-projet.md).

## Le dépôt
| Dossier | Pour qui | Contenu |
|---|---|---|
| [`docs/`](docs/README.md) | **L'équipe** | État du projet, feuille de route, architecture (schémas), installation, règles Git, DA et cahier des charges |
| [`agents/`](agents/README.md) | **Les assistants IA** | Contexte, architecture, commandes et contraintes à donner à votre IA |
| [`poc/`](poc/README.md) | Tous | **Le jeu** (projet Godot) |
| `hello-pi/` | Référence | Scène minimale ayant servi à valider Godot sur le Raspberry Pi |

## Contribuer
Une branche par tâche, une Pull Request relue par quelqu'un d'autre : [docs/05-contribuer.md](docs/05-contribuer.md).

## Licences
Polices Fredoka, Atkinson Hyperlegible et Poppins : SIL Open Font License (`poc/assets/fonts/OFL-*.txt`).
