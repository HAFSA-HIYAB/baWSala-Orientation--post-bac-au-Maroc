# BaWSala (بوصلة) — Système expert d'orientation post-bac au Maroc

Projet réalisé par le binôme **Hiyab – Saloumy**
Mini-projet « Système expert avec Prolog » — module Fondements avancés de l'IA, Master IA S1, année 2026-2027.

BaWSala recommande des formations après le bac et **explique chaque choix** : raisons, points forts, risques et alternatives de repli. Le raisonnement (faits, règles, moteur) est entièrement écrit en **SWI-Prolog**.

## Fonctionnalités
- 56 formations post-bac (ENSA, ENCG, FST, EST, CPGE, BTS, médecine, facultés, écoles privées) dans 26 villes.
- 12 règles d'orientation (filtres éliminatoires, critères pondérés, risques, repli) et un score sur 100.
- Top 5 équilibré, classé en choix **ambitieux**, **réalistes** et **sûrs** (selon la marge moyenne − seuil).
- Questions « Pourquoi ? » et « Comment ? » avec mémorisation des règles déclenchées (assert/retract).
- Trois interfaces : application web, console Prolog pur, version React (optionnelle, français et arabe).
- Application installable (icône, manifeste), impression des résultats, thème clair et sombre.

## Lancer le projet
Prérequis : **SWI-Prolog 9 ou plus** (https://www.swi-prolog.org/Download.html).

| Usage | Commande |
|---|---|
| Application web | double-clic sur `lancer_serveur.bat`, puis http://localhost:8080 (ou `swipl -s serveur.pl -g demarrer`) |
| Console en Prolog pur | double-clic sur `lancer_console.bat` (ou `swipl -s console.pl -g lancer -t halt`) |
| Démo console sans saisie | `swipl -s console.pl` puis `?- demo.` |
| Moteur seul | `swipl -s moteur_orientation.pl` puis `?- orienter_eleve(sm, 16.2, [maths-16.5, physique-11.5], [informatique], [marrakech], 5, public, 0, Res).` |

Ne pas ouvrir `web/index.html` directement : le serveur Prolog doit tourner (sinon l'interface affiche que le moteur ne répond pas).

## L'utiliser comme une application
1. **Installer l'app** : avec le serveur lancé, ouvrir http://localhost:8080 dans Edge ou Chrome, menu ⋯ → Applications → Installer BaWSala.
2. **Raccourci Windows** : clic droit sur `lancer_serveur.bat` → Créer un raccourci → Propriétés → Changer d'icône → `web/icons/BaWSala.ico`.
3. **En ligne** : `docker build -t bawsala .` puis `docker run -p 8080:8080 bawsala`. Pour un hébergement gratuit (Render, Railway, Fly), pointer le service vers ce dépôt : le `Dockerfile` et `render.yaml` sont fournis, le port est lu dans la variable `PORT`.

## Commandes de la console
`pourquoi N` · `comment N` · `risques N` · `alternatives N` · `ecartees` · `pourquoi_pas ID` · `profil` · `top5` · `recommencer` · `quitter`
Pendant les questions, taper `pourquoi` explique pourquoi la question est posée.

## API REST
| Méthode | Route | Rôle |
|---|---|---|
| GET | `/api/status` | État du serveur |
| GET | `/api/formations` | Catalogue des formations |
| POST | `/api/orienter` | Profil JSON → Top 5, formations écartées, composantes du score |
| POST | `/api/expliquer` | Profil + `id` → explication ou motif d'écart |

## Structure
```
base_connaissances.pl   faits : formations, débouchés, alternatives
moteur_orientation.pl   règles R1-R12, score, catégories, Top 5, explications
console.pl              version console (assert/retract, Pourquoi ? / Comment ?)
serveur.pl              serveur HTTP et API REST
web/                    interface web + icônes + manifeste
web_react/, frontend/   version React/TypeScript (optionnelle) et ses sources
Dockerfile, render.yaml déploiement en ligne
Hiyab_Saloumy_Rapport_BaWSala.pdf   rapport détaillé
```

## Remarques
- Les seuils et frais de scolarité sont **indicatifs** : à actualiser avant tout usage réel.
- BaWSala est un outil d'aide à la décision : il ne remplace ni les plateformes officielles ni un conseiller d'orientation.
