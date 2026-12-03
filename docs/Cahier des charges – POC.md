# Cahier des charges – Matière en boucle (POC)

> Statut : **Proof of Concept**. Le sujet, le nom et les valeurs sont provisoires et pourront évoluer.
> Sections remplies : 1 à 4. Sections 5 à 10 à compléter plus tard.
> Référence visuelle : `docs/Direction artistique – Jeu dev durable.pdf`.

| Version | Date | Auteur(s) | Modifications |
|---|---|---|---|
| 0.1 | 02/12/2026 | [Équipe] | Création, périmètre POC |

---

## 1. Présentation du projet

### 1.1 Contexte
Projet réalisé dans le cadre d'un module CESI sur le développement durable. Une première version du jeu n'avait pas été comprise par l'enseignant : l'état du jeu demandait trop de lecture. Ce POC doit prouver qu'un joueur comprend **ce qui se passe à l'écran avant de lire le moindre texte**.

### 1.2 Objectifs
- **Objectif principal du POC :** valider que la boucle « objet → matériau → recyclage / pollution » est compréhensible et amusante sur un seul niveau.
- **Objectifs secondaires :**
  - Valider la lisibilité de la grammaire visuelle (case carrée / jeton rond / bloc résidu).
  - Valider la jauge CO₂ comme moteur de tension du jeu.
  - Poser une base de code réutilisable pour la suite.
- **Indicateurs de réussite :**
  - Un joueur qui n'a jamais vu le jeu termine le niveau sans explication orale.
  - Après une partie, il sait dire pourquoi sa jauge CO₂ a monté.
  - Une partie dure entre 2 et 5 minutes.

### 1.3 Public cible
| Critère | Description |
|---|---|
| Âge | 15 ans et plus |
| Profil | Étudiants, enseignants, visiteurs d'un stand |
| Expérience de jeu | Occasionnel : le match-3 est un genre connu de tous |
| Contraintes | Joueurs daltoniens, lecture possible à ~1 m (borne), parties courtes |

### 1.4 Pitch
- **En une phrase :** Démonte les objets, recycle les matériaux, vide la grille sans faire exploser ton CO₂.
- **Genre :** Puzzle match-3 / serious game.
- **Plateforme(s) :** Navigateur web sur PC (cible future : vidéoprojecteur et borne d'arcade).
- **Durée d'une partie :** 2 à 5 minutes par niveau.

### 1.5 Périmètre

**Inclus dans le POC :**
- 1 niveau jouable : **Cuisine** (grille 6 × 7).
- 5 objets : canette, bouteille en verre, bouteille d'eau, pot de yaourt, boîte en carton.
- Les matériaux issus de ces objets, couvrant les 3 cas : recyclable, partiellement recyclable, non recyclable.
- La jauge CO₂, le compteur de coups, la fiche matériau.
- Le bloc résidu et sa destruction.
- Écran de fin (victoire / défaite) avec bilan CO₂ simple.
- Animations principales, dont le nuage de CO₂ vers la jauge.

**Hors périmètre du POC :**
- Niveaux 2 à 5, menu de choix de niveau, verrouillage des niveaux.
- Sauvegarde de la progression.
- Son et musique (optionnel si le temps le permet).
- Support manette / borne (clavier et souris uniquement).
- Données CO₂ sourcées définitives (valeurs d'exemple acceptées).

---

## 2. Game design

### 2.1 Boucle de jeu (core loop)
1. Le joueur **échange deux cases voisines** pour aligner 3 objets identiques.
2. Les 3 objets **se décomposent** en un **jeton matériau** (ex. 3 canettes → 1 jeton Al).
3. Le joueur aligne 3 jetons du même matériau.
4. Selon le matériau :
   - **Recyclable** → les jetons partent à l'usine, la case se vide, aucun CO₂.
   - **Partiellement recyclable** → la case se vide, la jauge CO₂ monte un peu.
   - **Non recyclable** → un **bloc résidu** apparaît, bloque la colonne, la jauge monte beaucoup.
5. Il recommence jusqu'à vider la grille, ou jusqu'à perdre.

### 2.2 Règles et mécaniques
| Mécanique | Description | Effet sur le jeu |
|---|---|---|
| Échange | Permuter 2 cases adjacentes (horizontal / vertical) | Coûte 1 coup |
| Échange invalide | Un échange qui ne crée aucun alignement est annulé | Ne coûte pas de coup |
| Alignement d'objets | 3 objets identiques alignés | Donne 1 jeton matériau sur la case du milieu, les 2 autres cases se vident |
| Alignement de jetons recyclables | 3 jetons identiques recyclables | Les cases se vident (contour pointillé), 0 kg CO₂ |
| Alignement de jetons partiels | 3 jetons identiques partiellement recyclables | Les cases se vident, + CO₂ faible |
| Alignement de jetons non recyclables | 3 jetons identiques non recyclables | 1 bloc résidu au centre, + CO₂ fort, colonne bloquée |
| Colonne bloquée | Un résidu empêche la chute des cases au-dessus dans sa colonne | Cadenas sous la colonne |
| Destruction du résidu | Un alignement recyclable adjacent au résidu le casse | La colonne est libérée, **le CO₂ émis reste dans la jauge** |
| Gravité / remplissage | [À décider : les cases vidées restent vides (but = vider la grille) ou de nouveaux objets tombent ?] | Impacte fortement la difficulté |

### 2.3 Conditions de victoire / défaite
- **Victoire :** la grille ne contient plus d'objet ni de jeton recyclable / partiel (les résidus restants ne bloquent pas la victoire — à confirmer).
- **Défaite :**
  - la jauge CO₂ atteint **10 kg** → « Trop de CO₂ ! »
  - le compteur de coups tombe à 0 → « Plus de coups ! »
- **Étoiles :** 3 étoiles sous 3 kg, 2 étoiles sous 6 kg, 1 étoile si gagné.

### 2.4 Progression et niveaux
| Niveau | Thème | Nouveautés introduites | Difficulté |
|---|---|---|---|
| 1 (POC) | Cuisine | Toute la boucle : objets, jetons, recyclage, résidu | Facile |
| 2–5 | Logistique, Atelier vélo, Sport, Électroménager | Hors POC | — |

### 2.5 Contenu du jeu (POC)

**Objets**
| Objet | Matériau obtenu | Recyclabilité |
|---|---|---|
| Canette | Aluminium recyclé (Al) | Recyclable |
| Bouteille en verre | Verre (Ve) | Recyclable |
| Bouteille d'eau | PET | Recyclable |
| Pot de yaourt | Plastiques mélangés (Mix) | Non recyclable |
| Boîte en carton | Carton (Ca) | Recyclable |

> Le niveau Cuisine ne contient pas de matériau « partiellement recyclable ». Pour tester ce cas dans le POC, **proposition :** ajouter un 6e objet (ex. pneu → Caoutchouc), ou accepter de ne pas le tester. **À décider.**

**Fiche matériau** (valeurs d'exemple, à sourcer)
| Matériau | Résistance /10 | Poids | Prix | CO₂ par alignement |
|---|---|---|---|---|
| Al | 6 | très léger | moyen | 0 kg |
| Ve | [ ] | [ ] | [ ] | 0 kg |
| PET | [ ] | [ ] | [ ] | 0 kg |
| Ca | [ ] | [ ] | [ ] | 0 kg |
| Mix | [ ] | [ ] | [ ] | +2,8 kg |

**Paramètres du niveau**
| Paramètre | Valeur POC |
|---|---|
| Taille de grille | 6 colonnes × 7 lignes |
| Nombre de coups | [ex. 20] |
| Disposition initiale | [Fixe (conçue à la main) ou aléatoire — à décider] |

### 2.6 Contrôles
| Action | Clavier | Souris |
|---|---|---|
| Déplacer le curseur | Flèches | Survol |
| Sélectionner une case | Espace / Entrée | Clic |
| Échanger | Sélection puis flèche | Clic sur une case voisine ou glisser |
| Pause | Échap | Bouton pause |

### 2.7 Dimension pédagogique
- **Message :** recycler évite d'émettre du CO₂ ; ce qui n'est pas recyclable pollue et encombre. Réparer après coup ne supprime pas la pollution déjà émise.
- **Comment le gameplay le porte :** la jauge ne redescend jamais ; casser un résidu libère la grille mais pas l'atmosphère.
- **Sources :** à compléter (ADEME, Citeo… ) — les valeurs du POC sont des exemples.

---

## 3. Direction artistique et sonore

> Résumé du document de DA. En cas de doute, le PDF fait foi.

### 3.1 Style visuel
Pictogrammes plats vectoriels, aplats de 2–3 couleurs, gros contour sombre uniforme, sans dégradé ni ombre. Reconnaissable à 40 px.

**Grammaire des formes :**
- Objet = case carrée à coins arrondis, fond clair.
- Matériau = jeton rond + code 2–3 lettres + badge de recyclabilité.
- Résidu = bloc irrégulier hachuré qui déborde de sa case.

### 3.2 Charte graphique
- **Règle n°1 :** vert / orange / rouge sont **réservés à la jauge CO₂**.
- **Accent :** jaune signal `#FFC83D` (curseur, alignement, « Nouveau matériau », étoiles).
- **Encre :** `#1E2A33` pour textes et contours. **Fond :** `#F4F1EA`.
- **Polices :** Fredoka 600 (titres, chiffres), Atkinson Hyperlegible 400/700 (reste), en local. Minimum 18 px.
- **Icônes :** plan 64 × 64, contour 3 px, export SVG (`obj-canette.svg`, …).

### 3.3 Interface (POC)
| Écran | Contenu |
|---|---|
| Jeu | Jauge CO₂ à gauche, grille au centre, fiche matériau à droite, compteur de coups en haut, bouton pause |
| Fin de niveau | Titre (réussi / « Trop de CO₂ ! » / « Plus de coups ! »), étoiles, barre CO₂, « D'où vient ton CO₂ », boutons Rejouer / (Suivant : hors POC) |
| Écran titre minimal | Nom du jeu + bouton Jouer (pas de choix de niveau) |

### 3.4 Animations et retours
| Événement | Animation | Durée |
|---|---|---|
| Échange | Les 2 cases glissent | 150 ms |
| Alignement trouvé | Cadre jaune, cases à 110 % | 200 ms |
| Décomposition | Objets latéraux glissent vers le centre | 300 ms |
| Apparition du jeton | 0 → 115 → 100 %, fiche glisse depuis la droite | 250 ms |
| Départ à l'usine | Jetons en arc vers l'usine | 500 ms |
| Recyclage partiel | Idem + petit nuage + « +x kg » | 500 ms |
| Résidu qui apparaît | Écrasement, bloc tombe, tremblement 4 px, gros nuage vers la jauge, cadenas | 600 ms |
| Résidu cassé | Fissures jaunes, éclats vers l'usine | 400 ms |
| Changement de zone CO₂ | Jauge tremble, change de couleur | 300 ms |

**Priorité absolue :** le nuage de CO₂ qui vole vers la jauge.

### 3.5 Son et musique
Hors POC. Si le temps le permet : un son court par événement de la table ci-dessus.

### 3.6 Accessibilité
- Aucune information portée par la seule couleur (silhouette, code, badge, hachures).
- Jauge lisible sans couleur : hauteur, seuils pointillés, valeur chiffrée.
- Texte ≥ 18 px, aucun texte dans la grille hormis les codes des jetons.

---

## 4. Spécifications fonctionnelles

Priorités : **M** = Must (indispensable au POC), **S** = Should, **C** = Could (si le temps le permet).

### 4.1 Exigences fonctionnelles

**Grille et déplacements**
| ID | Exigence | Prio | Critère d'acceptation |
|---|---|---|---|
| F01 | Afficher une grille 6 × 7 remplie selon une configuration de niveau | M | La grille correspond au fichier de niveau au chargement |
| F02 | Permettre l'échange de 2 cases adjacentes (souris) | M | Clic case A puis case voisine B → les deux s'échangent |
| F03 | Permettre l'échange au clavier avec un curseur | S | Flèches + Espace permettent le même échange |
| F04 | Annuler un échange qui ne crée aucun alignement | M | Les cases reviennent, le compteur ne change pas |
| F05 | Interdire l'échange avec une case vide ou un résidu | M | Aucun mouvement, retour visuel léger |

**Alignements et transformations**
| ID | Exigence | Prio | Critère d'acceptation |
|---|---|---|---|
| F06 | Détecter les alignements de 3 éléments identiques (horizontal et vertical) | M | Tout alignement de 3 est détecté après un échange |
| F07 | Gérer les alignements de 4 ou 5 | S | Règle définie et appliquée (à préciser) |
| F08 | Transformer 3 objets alignés en 1 jeton matériau | M | Jeton correct sur la case du milieu, 2 cases vidées |
| F09 | Recycler 3 jetons recyclables alignés | M | 3 cases vidées, CO₂ inchangé |
| F10 | Recycler partiellement 3 jetons partiels alignés | S | 3 cases vidées, CO₂ + valeur du matériau |
| F11 | Créer un résidu à partir de 3 jetons non recyclables | M | 1 résidu au centre, 2 cases vidées, CO₂ + valeur |
| F12 | Bloquer la colonne d'un résidu | M | Les cases au-dessus ne descendent pas, cadenas affiché |
| F13 | Casser un résidu par un alignement recyclable adjacent | M | Résidu supprimé, cadenas retiré, CO₂ inchangé |
| F14 | Gérer les réactions en chaîne (alignements créés après un mouvement) | S | Résolues dans l'ordre, sans blocage |
| F15 | Appliquer la règle de gravité / remplissage retenue | M | Comportement conforme à la décision §2.2 |

**Jauge CO₂, coups, fin de partie**
| ID | Exigence | Prio | Critère d'acceptation |
|---|---|---|---|
| F16 | Afficher la jauge CO₂ (0–10 kg) avec valeur chiffrée | M | Valeur exacte affichée, virgule française |
| F17 | Colorer la jauge selon la zone (vert < 5, orange < 8, rouge ≤ 10) | M | La couleur change au passage des seuils |
| F18 | Afficher et décrémenter le compteur de coups | M | −1 par échange valide |
| F19 | Mettre le compteur en jaune et faire pulser à 3 coups restants | C | Visible à 3 coups |
| F20 | Déclencher la défaite à 10 kg de CO₂ | M | Écran « Trop de CO₂ ! » |
| F21 | Déclencher la défaite à 0 coup | M | Écran « Plus de coups ! » |
| F22 | Déclencher la victoire selon la condition §2.3 | M | Écran « Niveau réussi ! » |
| F23 | Calculer les étoiles (< 3 kg : 3, < 6 kg : 2, sinon 1) | M | Nombre d'étoiles correct |

**Fiche matériau et écrans**
| ID | Exigence | Prio | Critère d'acceptation |
|---|---|---|---|
| F24 | Afficher la fiche du dernier matériau obtenu | M | Nom, objet d'origine, 4 caractéristiques, phrase de règle |
| F25 | Afficher le bandeau « Nouveau matériau » à la 1re apparition | S | Une seule fois par matériau et par partie |
| F26 | Écran de fin avec étoiles, barre CO₂ et « D'où vient ton CO₂ » | M | Liste des matériaux responsables avec leurs kg |
| F27 | Bouton Rejouer | M | Relance le niveau à l'état initial |
| F28 | Écran titre avec bouton Jouer | S | Lance le niveau |
| F29 | Pause | C | Le jeu se fige, reprise possible |
| F30 | « Le savais-tu ? » sur l'écran de fin | C | Une phrase affichée |

**Animations**
| ID | Exigence | Prio | Critère d'acceptation |
|---|---|---|---|
| F31 | Animer échange, alignement, décomposition, apparition du jeton | M | Durées §3.4 (± 50 ms) |
| F32 | Animer le nuage de CO₂ vers la jauge | M | Visible à chaque hausse de CO₂ |
| F33 | Animer départ à l'usine, apparition et casse du résidu | S | Durées §3.4 |
| F34 | Bloquer les entrées du joueur pendant les animations | M | Aucun échange possible pendant une séquence |

### 4.2 Exigences non fonctionnelles
| ID | Catégorie | Exigence |
|---|---|---|
| NF01 | Performance | Animations fluides (≥ 60 FPS) sur un PC de salle de cours |
| NF02 | Réactivité | Séquence complète d'un coup < 1 s (hors chaînes) |
| NF03 | Compatibilité | Chrome et Firefox récents, résolution de référence 1280 × 720, mise à l'échelle 16:9 |
| NF04 | Hors ligne | Aucune ressource externe (polices et icônes en local) |
| NF05 | Accessibilité | Jouable par un joueur daltonien ; texte ≥ 18 px |
| NF06 | Lisibilité | Compréhension de l'état du jeu sans lecture (validée en playtest) |
| NF07 | Maintenabilité | Niveaux, objets et matériaux décrits dans des fichiers de données (JSON), modifiables sans toucher au code — indispensable car le sujet peut changer |
| NF08 | Évolutivité | Ajouter un objet ou un matériau = ajouter une entrée de données + une icône SVG |

### 4.3 Sauvegarde et données
- **Sauvegarde :** aucune dans le POC (une partie = une session).
- **Données de configuration (JSON) :**
  - `materials.json` : code, nom, couleur, recyclabilité, CO₂, caractéristiques de la fiche.
  - `objects.json` : nom, icône, matériau produit.
  - `levels/cuisine.json` : taille de grille, nombre de coups, disposition initiale, seuils CO₂ et étoiles.

---

## Décisions ouvertes (à trancher avant le développement)
- [ ] Gravité : les cases vidées restent vides, ou de nouveaux objets tombent ?
- [ ] Condition de victoire exacte (les résidus restants comptent-ils ?)
- [ ] Ajouter un objet « partiellement recyclable » au niveau POC ?
- [ ] Disposition initiale fixe ou aléatoire ?
- [ ] Règle des alignements de 4 / 5
- [ ] Nombre de coups du niveau
- [ ] Valeurs CO₂ et caractéristiques sourcées

---

## 5. à 10.
*À compléter : spécifications techniques, organisation, tests, risques, budget, annexes.*
