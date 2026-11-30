# Prediction des resultats des matchs de Ligue 1

Projet universitaire de Master 2 Informatique Decisionnelle : etude comparative des methodes de classification supervisee, entierement en **R**.

## Problematique et objectifs
Predire FTR (H : victoire domicile, D : nul, A : victoire exterieure) a partir des informations disponibles avant le match. Comparer baseline majoritaire, regression logistique multinomiale, KNN, CART, Random Forest et XGBoost. Elo sera une variable historique. Le clustering ne fait pas partie des objectifs.

## Etat reel
Collecte, nettoyage initial et premiere exploration realises dans Google Colab. Snapshot local controle : **3 476 matchs, 17 variables, 10 saisons (2016-2017 a 2025-2026)**, aucune valeur manquante. EDA approfondie, construction des variables historiques et classifications restent a poursuivre. Aucun resultat de modele disponible.

## Source et droits des donnees
Source : [Football-Data.co.uk, France](https://www.football-data.co.uk/francem.php).
Consulter la [politique d'utilisation](https://football-data.co.uk/contact.php) avant toute acquisition. Elle prevoit un usage personnel ou de recherche academique, un telechargement manuel ou une automatisation legere (au plus deux fois par semaine). La redistribution n'etant pas explicitement clarifiee, les CSV et la sauvegarde complete du notebook sont conserves localement et exclus de Git. Les sorties historiques du notebook sont conservees localement ; les extraits individuels ont ete retires du notebook partageable. La sauvegarde integrale est setup/backups/00_Dataset_Commun.original.ipynb, exclue de Git. Les graphiques et tableaux agreges sont conserves.

Pour obtenir les donnees, telecharger manuellement F1.csv pour chaque saison sur la page source et les placer dans data/raw/ avec un nom par saison. Les URL suivent https://www.football-data.co.uk/mmz4281/1617/F1.csv jusqu'a 2526/F1.csv. Le notebook 00 documente la collecte et le nettoyage ; une nouvelle collecte peut produire des donnees revisees et ne garantit pas un snapshot identique. Ne pas relancer la collecte automatiquement ou frequemment. Le CSV existant est protege contre l'ecrasement. Comparer tout nouveau snapshot avant de le substituer. Aucun CSV n'est fourni par Git.

## Structure
```text
00_Dataset_Commun.ipynb           Collecte, nettoyage et premiere exploration existants
01_Preprocessing.ipynb           EDA approfondie a poursuivre
02_Classification_Classique.ipynb Squelette R
03_Classification_Avancee.ipynb  Squelette R
04_Comparaison.ipynb             Squelette R
05_Prediction.ipynb              Squelette R
data/raw/                       Sources locales non versionnees
data/processed/clean_matches.csv Snapshot local non versionne
setup/check_environment.R       Diagnostic sans installation
setup/install_packages.R        Installation explicite apres accord
models/ figures/ results/ Rapport/ Livrables futurs
```

## Installation et VS Code
Installer R pour Windows depuis [CRAN](https://cran.r-project.org/bin/windows/base/). Ouvrir **ce dossier**, contenant les notebooks et README, dans VS Code (le workspace initial contient un niveau Projet_Ligue1 supplementaire).
Installer les extensions R (REditorSupport), Jupyter et Python. Python sert uniquement a l'infrastructure Jupyter, jamais aux analyses.

La configuration locale .vscode/settings.json pointe sur R 4.6.2 dans C:/Program Files/R/R-4.6.2/bin. Adapter ce chemin sur chaque ordinateur. Ouvrir un **nouveau terminal** apres ouverture de ce dossier. Le PATH du terminal est configure uniquement pour ce projet, sans modification globale de Windows.

```powershell
Rscript --version
Rscript --vanilla setup/check_environment.R
# Seulement apres lecture du diagnostic et accord sur l'installation :
Rscript --vanilla setup/install_packages.R --confirm
```

Dans une console R, apres installation d'IRkernel :
```r
IRkernel::installspec(user = TRUE)
```
Jupyter doit etre accessible depuis cette console (`jupyter kernelspec list`). Ouvrir un .ipynb, choisir **Select Kernel > Jupyter Kernel > R**, puis executer la cellule 1 + 1. Les notebooks portent le kernelspec ir. Aucun notebook n'est converti en Python.

Les packages utilises sont readr, dplyr, tidyr, ggplot2, scales, lubridate, zoo, slider, nnet, class, rpart, rpart.plot, ranger, xgboost, caret, yardstick et IRkernel. renv est recommande pour figer l'environnement une fois celui-ci valide. Un fichier renv.lock a ete cree a partir des 18 packages demandes et de leurs dependances, avec R 4.6.2. Les collaborateurs installeront renv puis utiliseront renv::restore(). La restauration dans une bibliotheque isolee n'a pas encore ete testee. L'activation automatique via .Rprofile n'est pas configuree.

## Reproduction et protocole scientifique
Executer le diagnostic depuis la racine, puis ouvrir 01_Preprocessing.ipynb pour charger le snapshot existant par chemin relatif. Le notebook 00 est la trace de collecte initiale ; son execution complete accede au reseau et ses cellules historiques d'installation peuvent modifier la bibliotheque R. Ne pas le relancer automatiquement.

Train : saisons 2016-2017 a 2022-2023. Validation : 2023-2024. Test reserve : 2024-2025 et 2025-2026. Aucune separation aleatoire des rencontres. Ajuster normalisation, imputation, encodage et selection de variables exclusivement sur le train. Calculer toute statistique glissante et Elo avec les matchs anterieurs, avant mise a jour par le resultat courant. Scores FTHG/FTAG et statistiques HS/AS/HST/AST/HC/AC/HY/AY/HR/AR du match courant sont interdits comme predicteurs. Conserver le test pour l'evaluation finale. Metriques et hyperparametres seront definis lors du travail scientifique ; aucun resultat fictif n'est presente.

## Collaboration GitHub
Depot prive propose : ligue1-match-prediction-r. Creation et premier push soumis a confirmation. GitHub CLI absent au diagnostic initial ; voir setup/GITHUB.md. Ne jamais ajouter de token, .env, .Renviron ou donnees dont la redistribution reste incertaine. Aucune licence n'a ete choisie.


## Ouverture directe et diagnostic final
Ouvrir Ligue1.code-workspace dans VS Code pour utiliser la bonne racine. Le terminal du projet retire les variables de locale C.UTF-8 incompatibles avec R sous Windows, sans modifier Windows globalement. Les kernels lances depuis un autre environnement peuvent encore afficher ces avertissements sans bloquer les calculs.

L'extension R 3.4.0 et les packages manquants ont ete installes apres accord. Le kernel ir est enregistre pour le compte Windows et une cellule R avec lecture readr du CSV a reussi. Voir setup/CONFIGURATION_REPORT.md pour les versions et limites des verifications.
