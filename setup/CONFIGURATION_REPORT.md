# Rapport de configuration ? 30 novembre 2026

## Environnement
R 4.6.2 (2026-10-29 ucrt), executable `C:/Program Files/R/R-4.6.2/bin/Rscript.exe`. R 4.6.1 est egalement present, conserve. R et Rscript ne sont pas dans le PATH Windows initial. Les chemins explicites fonctionnent et le PATH des nouveaux terminaux est configure pour le projet. Aucune modification du PATH global.

Ouvrir `Ligue1.code-workspace` : le workspace initial est le dossier parent du veritable projet. Les parametres .vscode du sous-dossier s'appliquent une fois le bon dossier ouvert.

VS Code : R 3.4.0 installe avec accord, Jupyter 2025.9.1 et Python 2026.10.0 presents. Extension Git integree presente ; aucune desactivation dans les parametres utilisateur inspectes. Git 2.51.0.windows.1 disponible. Identite Git deja configuree ; aucune modification globale.

Locale : l'environnement de l'agent transmet LC_ALL/LC_CTYPE/LANG=C.UTF-8, non accepte par R Windows. Un lancement sans ces variables a confirme French_France.utf8 sans avertissement. Les nouveaux terminaux du projet retirent ces variables. Les premiers tests ont reussi malgre ces avertissements.

## Packages
Les neuf packages initialement absents (readr, lubridate, slider, rpart.plot, ranger, caret, yardstick, IRkernel, renv) et leurs dependances ont ete installes apres accord, en binaires CRAN dans la bibliotheque utilisateur. Les 18 namespaces se chargent sans erreur ; cela ne valide pas encore les futurs algorithmes.

| Package | Installe | Version | Action necessaire |
|---|---|---|---|
| readr | Oui | 2.2.0 | Aucune |
| dplyr | Oui | 1.2.1 | Aucune |
| tidyr | Oui | 1.3.2 | Aucune |
| ggplot2 | Oui | 4.0.3 | Aucune |
| scales | Oui | 1.4.0 | Aucune |
| lubridate | Oui | 1.9.5 | Aucune |
| zoo | Oui | 1.9-1 | Aucune |
| slider | Oui | 0.3.3 | Aucune |
| nnet | Oui | 7.3-21 | Aucune |
| class | Oui | 7.3-24 | Aucune |
| rpart | Oui | 4.1.27 | Aucune |
| rpart.plot | Oui | 3.1.5 | Aucune |
| ranger | Oui | 0.18.0 | Aucune |
| xgboost | Oui | 3.2.1.1 | Aucune |
| caret | Oui | 7.1-0 | Aucune |
| yardstick | Oui | 1.5.0 | Aucune |
| IRkernel | Oui | 1.3.2 | Aucune |
| renv | Oui | 1.3.1 | Aucune |

renv.lock enregistre R 4.6.2 et les dependances transitives. Pas d'activation automatique renv ni de test de restauration dans un environnement vierge. R 4.6.2 est la version de reference du projet.

## Donnees
Le CSV existant a ete preserve octet pour octet. SHA256 : d46c97dab5ab16966e6c9c7667f8e25e5d0b210ae4c616ee9890e2b89f9163df.
Dimensions : 3 476 lignes, 17 colonnes. Dates du 2016-08-12 au 2026-05-17. Dix saisons de 2016-2017 a 2025-2026. Aucune valeur manquante ou chaine vide ; dates valides et triees, nombres entiers non negatifs, aucune cle de match dupliquee, resultats H/D/A coherents avec les scores. readr ne signale aucun probleme de parsing.

Colonnes : Season, Date, HomeTeam, AwayTeam, FTHG, FTAG, FTR, HS, AS, HST, AST, HC, AC, HY, AY, HR, AR. Avec read.csv, Date est initialement une chaine : la conversion explicite as.Date est prevue dans 01_Preprocessing. readr infere les dates lors du test du kernel.

Effectifs par saison : 379, 380, 380, 279, 380, 380, 380, 306, 306, 306. Le notebook historique explique l'exclusion de Bastia?Lyon ; aucune nouvelle correction des donnees n'a ete effectuee.

La politique https://football-data.co.uk/contact.php autorise l'usage de recherche academique avec telechargement modere mais ne clarifie pas la redistribution. CSV et sauvegarde integrale exclus de Git. Les extraits individuels des sorties ont ete retires du notebook partageable ; graphiques et agregats conserves, original integral disponible localement dans setup/backups/00_Dataset_Commun.original.ipynb.

## Structure et notebooks
00_Dataset_Commun.ipynb : 39 cellules, travail et graphiques conserves, chemins de sauvegarde locaux corriges, cellules Drive remplacees par verification locale. Le CSV existant ne peut plus etre ecrase par la cellule de sauvegarde. Les cellules de collecte initiales et leurs installations historiques restent documentees ; ne pas executer tout le notebook pour simplement charger le CSV.
01_Preprocessing.ipynb etait vide (0 octet) : initialise en notebook R valide. 02 a 05 crees avec kernelspec ir, cellule de verification et cadre scientifique, sans modele implemente.
Dossiers setup, data/raw, models, figures, results, Rapport et configuration VS Code crees. README, .gitignore, renv.lock et instructions GitHub disponibles. Aucune licence choisie.

## Tests
| Test | Statut | Preuve / limite |
|---|---|---|
| R executable | Reussi | Rscript --vanilla, calcul 1+1 et diagnostic executes |
| PATH Windows initial | Echec initial, configuration locale ajoutee | R absent du PATH initial ; chemins explicites valides |
| Terminal integre VS Code | Non realise visuellement | Configuration fournie ; ouvrir le workspace puis un nouveau terminal |
| Packages | Reussi | 18 namespaces charges individuellement |
| CSV relatif | Reussi | read.csv et readr, dimensions et controles stricts |
| Format notebooks | Reussi | Six notebooks valides avec nbformat |
| Kernel R | Reussi | Kernel ir enregistre ; vraie execution Jupyter 1+1 et lecture readr sans erreur |
| Selection graphique du kernel VS Code | Non realise | Choisir R dans Select Kernel apres ouverture |
| Git local | Reussi | Depot initialise sur main ; commit local prepare apres controle |
| GitHub | Non realise | gh absent ; authentification inconnue ; aucun distant cree |
| Restauration renv vierge | Non realise | Lockfile cree, restauration complete non testee |

Le client Jupyter Python a emis un avertissement non bloquant sur la boucle evenementielle Windows ; les cellules R ont reussi.

## GitHub et suite
Nom propose : ligue1-match-prediction-r, prive. Description : Academic Data Mining project for predicting French Ligue 1 match outcomes using supervised Machine Learning techniques in R.
Aucun push ni creation distante sans confirmation. Voir setup/GITHUB.md pour gh ou la procedure manuelle. L'installation de gh n'a pas ete effectuee.

Prochaine etape scientifique : reprendre l'EDA approfondie dans 01_Preprocessing.ipynb, puis calculer les variables historiques et Elo sans fuite d'information. Aucun modele developpe. Decoupage : train 2016-2017 a 2022-2023 ; validation 2023-2024 ; test 2024-2025 a 2025-2026.
