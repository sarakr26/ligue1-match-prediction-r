# Prediction des resultats des matchs de Ligue 1

Projet universitaire de Master 2 Informatique Decisionnelle : etude comparative des methodes de classification supervisee, entierement en **R**.

## Problematique et objectifs
Predire FTR (H : victoire domicile, D : nul, A : victoire exterieure) a partir des informations disponibles avant le match. Comparer baseline majoritaire, regression logistique multinomiale, KNN, CART, Random Forest et XGBoost. Elo sera une variable historique. Le clustering ne fait pas partie des objectifs.

## Etat reel
Collecte, nettoyage initial et premiere exploration realises dans Google Colab. Snapshot local controle : **3 476 matchs, 17 variables, 10 saisons (2016-2017 a 2025-2026)**, aucune valeur manquante. EDA approfondie et Feature Engineering terminés et exécutés sous R. Le dataset prédictif contient **3 476 rencontres, 46 colonnes et 39 attributs candidats**. Les 20 contrôles de validation passent. Les notebooks de classification, comparaison et prédiction ont été ajoutés avec leurs sorties enregistrées. Leur format et leur syntaxe R ont été vérifiés lors de la publication ; les modèles n’ont pas été réexécutés dans cet environnement.

## Source et droits des donnees
Source : [Football-Data.co.uk, France](https://www.football-data.co.uk/francem.php).
Consulter la [politique d'utilisation](https://football-data.co.uk/contact.php) avant toute acquisition. Elle prevoit un usage personnel ou de recherche academique, un telechargement manuel ou une automatisation legere (au plus deux fois par semaine). La redistribution n'etant pas explicitement clarifiee, les CSV sources, les datasets match par match et la sauvegarde complète du notebook sont conservés localement et exclus de Git. Les tableaux dérivés agrégés, dictionnaires et rapports de validation sont versionnés. Les sorties historiques du notebook sont conservees localement ; les extraits individuels ont ete retires du notebook partageable. La sauvegarde integrale est setup/backups/00_Dataset_Commun.original.ipynb, exclue de Git. Les graphiques et tableaux agreges sont conserves.

Pour obtenir les donnees, telecharger manuellement F1.csv pour chaque saison sur la page source et les placer dans data/raw/ avec un nom par saison. Les URL suivent https://www.football-data.co.uk/mmz4281/1617/F1.csv jusqu'a 2526/F1.csv. Le notebook 00 documente la collecte et le nettoyage ; une nouvelle collecte peut produire des donnees revisees et ne garantit pas un snapshot identique. Ne pas relancer la collecte automatiquement ou frequemment. Le CSV existant est protege contre l'ecrasement. Comparer tout nouveau snapshot avant de le substituer. Les CSV sources et datasets par match ne sont pas fournis par Git. Le fichier results/feature_history_examples.csv, qui reproduit des observations historiques individuelles, reste également local. Les sorties de notebooks contenant des observations brutes sont retirées uniquement de la version envoyée à Git ; les notebooks locaux restent complets.

## Structure
```text
00_Dataset_Commun.ipynb           Collecte, nettoyage et premiere exploration existants
01_Preprocessing.ipynb           EDA et Feature Engineering terminés
02_Classification_Classique_Generalisation.ipynb Notebook de modélisation fourni
03_Classification_Avancee_Complement_Final.ipynb  Notebook de modélisation fourni
04_Comparaison_Rapport_Visuels_Final.ipynb             Notebook de modélisation fourni
05_Prediction_Final.ipynb              Notebook de modélisation fourni
data/raw/                       Sources locales non versionnees
data/processed/clean_matches.csv Snapshot local non versionne
data/processed/dataset_matches.csv Dataset prédictif local non versionné
setup/build_features.R          Calculs historiques et Elo en R
setup/test_features.R           Tests temporels et anti-leakage
setup/check_environment.R       Diagnostic sans installation
setup/install_packages.R        Installation explicite apres accord
figures/ results/               Graphiques et tableaux EDA / Feature Engineering
models/ Rapport/                Livrables futurs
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

Train : saisons 2016-2017 a 2022-2023. Validation : 2023-2024. Test reserve : 2024-2025 et 2025-2026. Aucune separation aleatoire des rencontres. Ajuster normalisation, imputation, encodage et selection de variables exclusivement sur le train. Calculer toute statistique glissante et Elo avec les matchs anterieurs, avant mise a jour par le resultat courant. Scores FTHG/FTAG et statistiques HS/AS/HST/AST/HC/AC/HY/AY/HR/AR du match courant sont interdits comme predicteurs. Le test a été consulté descriptivement pendant l’EDA, ce qui doit être déclaré. Ne pas utiliser ses particularités pour sélectionner les attributs ou les hyperparamètres ; le réserver à l’évaluation finale des modèles. Metriques et hyperparametres seront definis lors du travail scientifique ; aucun resultat fictif n'est presente.

## Collaboration GitHub
Dépôt : https://github.com/sarakr26/ligue1-match-prediction-r. GitHub CLI est installé et le dépôt est connecté à origin. Les opérations de publication et de changement de visibilité nécessitent les autorisations du propriétaire. Ne jamais ajouter de token, .env, .Renviron ou donnees dont la redistribution reste incertaine. Aucune licence n'a ete choisie.


## Ouverture directe et diagnostic final
Ouvrir Ligue1.code-workspace dans VS Code pour utiliser la bonne racine. Le terminal du projet retire les variables de locale C.UTF-8 incompatibles avec R sous Windows, sans modifier Windows globalement. Les kernels lances depuis un autre environnement peuvent encore afficher ces avertissements sans bloquer les calculs.

L'extension R 3.4.0 et les packages manquants ont ete installes apres accord. Le kernel ir est enregistre pour le compte Windows et une cellule R avec lecture readr du CSV a reussi. Voir setup/CONFIGURATION_REPORT.md pour les versions et limites des verifications.


## Reproduire le Feature Engineering
Dans `01_Preprocessing.ipynb`, l'**ÉTAPE 4 — Feature Engineering et dataset prédictif** suit l'EDA. Exécuter les cellules R dans l'ordre après avoir acquis le snapshot nettoyé attendu. Les nouveaux exports portent le préfixe `feature_`.

Les fenêtres utilisent les cinq derniers matchs de dates **strictement antérieures**, avec continuité entre saisons. Les fenêtres du lieu sont distinctes des fenêtres générales. Elo : initial 1 500, K=20, échelle 400, bonus domicile=0 ; tous les états pré-match sont figés avant les mises à jour d'une même date. Aucun paramètre n'est optimisé.

Pour relancer seulement les calculs et tests dans une console R, depuis la racine :
```r
source("setup/build_features.R", encoding = "UTF-8")
source("setup/test_features.R", encoding = "UTF-8")
source_matches <- fe_load_clean()
features <- build_match_features(source_matches)
validation <- run_feature_validation(source_matches, features)
print(validation, n = Inf)
stopifnot(all(validation$Status == "Réussi"))
```
Ce diagnostic exécute 18 contrôles de calcul. Le notebook ajoute les contrôles d'intégrité du CSV source et d'export/relecture, soit **20 contrôles au total**. Les tests incluent mutation d'un résultat courant, retrait du futur, réordonnancement de l'entrée et recalcul indépendant sur des fenêtres réelles.

Le découpage est fixe : **2 558 train**, **306 validation**, **612 test**. Les 222 matchs ayant au moins un attribut manquant sont conservés. Aucune imputation, normalisation ou sélection apprise n'est effectuée à cette étape. Ajuster ces traitements sur le train seulement dans les futurs pipelines ; choisir les hyperparamètres avec le train et la validation.

Consulter `results/feature_dictionary.csv`, `results/feature_predictors.csv`, `results/feature_quality.csv` et `results/feature_validation.csv`. Les 18 graphiques EDA et Feature Engineering sont disponibles en PNG haute résolution dans `figures/`. Les calculs de Feature Engineering restent validés ; les nouvelles étapes de classification sont décrites ci-dessous.


## Nouvelle version des notebooks de modélisation
Les fichiers 02 à 05 remplacent les anciens squelettes et contiennent les travaux et sorties fournis : classification classique, complément Random Forest/XGBoost, comparaison finale et prédiction avant match. `figures.zip` archive les 18 figures EDA et Feature Engineering déjà présentes dans `figures/`.

**Limite actuelle de reproduction :** les nouveaux notebooks appellent `setup/classification.R`, `setup/comparaison.R` et `setup/prediction.R`, qui ne sont pas présents dans ce checkout. Ils référencent également des modèles RDS et des résultats de classification absents. Ces dépendances devront être ajoutées ou régénérées depuis les scripts d'origine avant de réexécuter la modélisation. Les sorties enregistrées des notebooks restent consultables ; aucun nouveau score de modèle n'a été calculé pendant cette publication.
