# Cahier des charges – [Nom du jeu]

> Modèle hybride : cahier des charges (CDC) logiciel + Game Design Document (GDD).
> Remplacer tout ce qui est entre [crochets]. Supprimer les sections inutiles.

| Version | Date | Auteur(s) | Modifications |
|---|---|---|---|
| 0.1 | [JJ/MM/AAAA] | [Nom] | Création |

---

## 1. Présentation du projet

### 1.1 Contexte
[Cadre du projet (école, module, client), problème auquel il répond, origine de l'idée.]

### 1.2 Objectifs
- **Objectif principal :** [ex. sensibiliser au recyclage et au CO₂ par le jeu]
- **Objectifs secondaires :** [pédagogiques, techniques, évaluation…]
- **Indicateurs de réussite :** [ex. un joueur comprend la règle en < 1 min sans texte]

### 1.3 Public cible
| Critère | Description |
|---|---|
| Âge | [ ] |
| Profil | [élèves, grand public, visiteurs d'un stand…] |
| Expérience de jeu | [débutant / occasionnel / confirmé] |
| Contraintes | [daltonisme, lecture à distance, session courte…] |

### 1.4 Pitch
- **En une phrase :** [ ]
- **Genre :** [puzzle match-3, plateforme, serious game…]
- **Plateforme(s) :** [navigateur PC, borne d'arcade, mobile…]
- **Durée d'une partie :** [ ]

### 1.5 Périmètre
- **Inclus :** [ ]
- **Hors périmètre :** [ce qu'on ne fera pas, pour éviter les dérives]

---

## 2. Game design

### 2.1 Boucle de jeu (core loop)
[Décrire en 3-5 étapes ce que le joueur fait sans arrêt. Un schéma aide beaucoup.]

### 2.2 Règles et mécaniques
| Mécanique | Description | Effet sur le jeu |
|---|---|---|
| [ ] | [ ] | [ ] |

### 2.3 Conditions de victoire / défaite
- **Victoire :** [ ]
- **Défaite :** [ ]
- **Score / étoiles :** [seuils]

### 2.4 Progression et niveaux
| Niveau | Thème | Nouveautés introduites | Difficulté |
|---|---|---|---|
| 1 | [ ] | [ ] | [ ] |

### 2.5 Contenu du jeu
[Liste des éléments : objets, personnages, ennemis, matériaux, bonus… avec leurs propriétés.]

| Élément | Type | Propriétés | Niveau(x) |
|---|---|---|---|
| [ ] | [ ] | [ ] | [ ] |

### 2.6 Contrôles
| Action | Clavier | Manette / borne | Souris / tactile |
|---|---|---|---|
| [ ] | [ ] | [ ] | [ ] |

### 2.7 Dimension pédagogique (serious game)
- **Message à faire passer :** [ ]
- **Comment le gameplay porte ce message :** [ ]
- **Sources des données utilisées :** [références vérifiables]

---

## 3. Direction artistique et sonore

### 3.1 Style visuel
[Parti pris, références, alternatives écartées. Renvoyer au document de DA si il existe.]

### 3.2 Charte graphique
- **Palette :** [couleurs + rôles]
- **Typographies :** [polices, tailles minimales]
- **Iconographie :** [règles de construction des sprites/icônes]

### 3.3 Interface (UI / UX)
| Écran | Contenu | Maquette |
|---|---|---|
| Menu | [ ] | [lien] |
| Jeu | [ ] | [lien] |
| Fin de niveau | [ ] | [lien] |

### 3.4 Animations et retours (feedback)
| Événement | Animation | Son | Durée |
|---|---|---|---|
| [ ] | [ ] | [ ] | [ ] |

### 3.5 Son et musique
[Ambiance, effets sonores, musique, licences.]

### 3.6 Accessibilité
- [Daltonisme : information jamais portée par la seule couleur]
- [Taille de texte minimale, contraste]
- [Option son coupé, remappage des touches…]

---

## 4. Spécifications fonctionnelles

### 4.1 Exigences fonctionnelles
| ID | Exigence | Priorité (MoSCoW) | Critère d'acceptation |
|---|---|---|---|
| F01 | [Le joueur peut échanger deux cases adjacentes] | Must | [ ] |
| F02 | [ ] | Should | [ ] |
| F03 | [ ] | Could | [ ] |

### 4.2 Exigences non fonctionnelles
| ID | Catégorie | Exigence |
|---|---|---|
| NF01 | Performance | [60 FPS sur PC de salle de cours] |
| NF02 | Compatibilité | [Chrome, Firefox, résolution 1280×720] |
| NF03 | Disponibilité | [fonctionne hors ligne] |
| NF04 | Accessibilité | [ ] |
| NF05 | Maintenabilité | [données des niveaux dans un fichier JSON] |

### 4.3 Sauvegarde et données
[Ce qui est sauvegardé (progression, scores), où (localStorage, fichier…), format.]

---

## 5. Spécifications techniques

### 5.1 Choix technologiques
| Domaine | Choix | Justification |
|---|---|---|
| Langage / moteur | [HTML/CSS/JS, Phaser, Godot, Unity…] | [ ] |
| Outils graphiques | [Figma, Inkscape…] | [ ] |
| Versionnement | [Git + GitHub/GitLab] | [ ] |

### 5.2 Architecture
[Schéma des modules : moteur de grille, gestion des niveaux, UI, audio, sauvegarde.]

### 5.3 Arborescence des fichiers
```
/src        code
/assets     images, sons, polices
/data       niveaux, matériaux (JSON)
/docs       documentation
```

### 5.4 Contraintes techniques
[Matériel cible, poids max, pas de connexion internet, licences libres…]

---

## 6. Organisation du projet

### 6.1 Équipe et rôles
| Membre | Rôle(s) | Responsabilités |
|---|---|---|
| [ ] | Chef de projet | [ ] |
| [ ] | Développeur | [ ] |
| [ ] | Graphiste / DA | [ ] |
| [ ] | Game designer / contenu | [ ] |

### 6.2 Méthodologie
[Agile/Scrum, sprints de X semaines, outil de suivi (Trello, Jira, GitHub Projects).]

### 6.3 Planning et jalons
| Jalon | Livrable | Date |
|---|---|---|
| J1 | Cahier des charges validé | [ ] |
| J2 | Prototype jouable (1 niveau, sans graphismes) | [ ] |
| J3 | Version alpha (tous les mécanismes) | [ ] |
| J4 | Version bêta (tout le contenu, tests) | [ ] |
| J5 | Version finale + soutenance | [ ] |

### 6.4 Livrables
- [ ] Exécutable / lien du jeu
- [ ] Code source
- [ ] Documentation (CDC, DA, manuel utilisateur)
- [ ] Présentation / soutenance

---

## 7. Tests et validation

### 7.1 Stratégie de test
- **Tests fonctionnels :** [chaque exigence F0x]
- **Playtests :** [qui, combien de joueurs, quand]
- **Tests d'accessibilité :** [simulation daltonisme, lecture à 1 m]

### 7.2 Plan de test
| ID | Exigence testée | Scénario | Résultat attendu | Statut |
|---|---|---|---|---|
| T01 | F01 | [ ] | [ ] | ☐ |

---

## 8. Risques
| Risque | Probabilité | Impact | Mesure préventive |
|---|---|---|---|
| Retard sur les graphismes | [ ] | [ ] | [assets temporaires, règles simples] |
| Gameplay pas compris | [ ] | [ ] | [playtests tôt] |
| Données non sourcées | [ ] | [ ] | [ ] |

---

## 9. Budget et ressources
[Coûts (souvent 0 € : outils gratuits), matériel, licences des polices / sons / images.]

---

## 10. Annexes
- Glossaire
- Document de direction artistique
- Maquettes
- Sources et références
