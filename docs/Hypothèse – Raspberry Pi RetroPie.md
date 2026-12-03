# Hypothèse – Exécution sur Raspberry Pi (RetroPie)

> **Statut : NON VALIDÉE.** Ce document isole tout ce qui concerne la cible Raspberry Pi.
> Le cahier des charges reste valable sans elle. On valide (ou on abandonne) avec le test du §4.

## 1. L'hypothèse
Le jeu tourne sur un Raspberry Pi avec RetroPie, se lance depuis le menu EmulationStation comme les autres jeux, et se joue à la manette / au stick d'arcade.

## 2. Ce que ça implique
| Contrainte | Conséquence pour le projet |
|---|---|
| CPU ARM, GPU faible | Moteur 2D léger, pas de navigateur (Chromium sur Pi = lent) |
| Linux ARM64 | Le moteur doit exporter en `linux arm64` (Godot 4 : oui, officiel) |
| RetroPie = émulateurs | Le jeu n'est **pas** émulé : il se lance en natif via la section **Ports** (script `.sh`) |
| Pas de clavier / souris | Tout doit se jouer à la manette (flèches + A + B + Start) |
| Écran TV / borne | Résolution 1280 × 720, texte ≥ 18 px (déjà prévu) |
| Démarrage hors ligne | Polices et icônes en local (déjà prévu) |

## 3. Points d'incertitude
- **Modèle de Pi :** Pi 4 ou Pi 5 recommandé. Pi 3 = risque élevé avec Godot 4 (prévoir LÖVE en plan B).
- **RetroPie sur Pi 5 :** pas d'image officielle à ce jour, installation manuelle sur Raspberry Pi OS. À vérifier.
- **Pilote graphique :** Godot doit utiliser le rendu **Compatibilité** (OpenGL ES 3). Sous RetroPie (sans bureau), le lancement hors X11/Wayland est à tester.
- **Mappage manette :** la manette configurée dans EmulationStation doit aussi être reconnue par le jeu (Godot lit les manettes via SDL, en général OK).

## 4. Test de validation (à faire en semaine 1)
Objectif : un « Hello Pi » avant d'écrire le vrai jeu.

1. Créer une scène Godot 4 vide en rendu Compatibilité, 1280 × 720.
2. Y mettre 42 sprites SVG (la grille 6 × 7) animés en boucle par des Tweens + un affichage FPS.
3. Exporter en `Linux / arm64`.
4. Copier sur le Pi dans `~/RetroPie/roms/ports/matiere-en-boucle/` + un script `~/RetroPie/roms/ports/Matiere en boucle.sh` qui lance l'exécutable.
5. Lancer depuis EmulationStation.

| Critère | Seuil | Résultat |
|---|---|---|
| Le jeu se lance depuis Ports | oui | ☐ |
| FPS avec 42 sprites animés | ≥ 50 | ☐ |
| Temps de démarrage | < 10 s | ☐ |
| Manette reconnue (flèches + A + Start) | oui | ☐ |
| Quitter rend la main à EmulationStation | oui | ☐ |

**Décision :**
- Tout est vert → hypothèse validée, on continue en Godot.
- FPS insuffisant → baisser la résolution interne / passer en plan B LÖVE.
- Ne se lance pas sous RetroPie → lancer depuis Raspberry Pi OS bureau, ou abandonner la cible Pi (le jeu reste jouable sur PC).

## 5. Règles à respecter dès maintenant (coût nul, même si l'hypothèse tombe)
- Rendu **Compatibilité** dans Godot dès la création du projet.
- Toutes les actions passent par l'**Input Map** (`ui_up`, `ui_accept`…), jamais par des touches en dur → clavier et manette marchent pareil.
- Pas de shaders lourds, pas de particules par milliers, pas de vidéo.
- Tester régulièrement sur le Pi, pas seulement à la fin.
