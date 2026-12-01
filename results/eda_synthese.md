### Synthèse calculée de l'EDA

- **Buts et terrain.** 9483 buts sur 3476 matchs (2,73 par match). La moyenne à domicile est de 1,51 contre 1,21 à l'extérieur ; les taux H/D/A sont respectivement 44,0 %, 25,2 % et 30,8 %. Ces constats décrivent un avantage observé, sans en établir la cause.
- **Profils des équipes.** Parmi les 28 clubs ayant au moins 68 matchs, Paris SG a la plus forte moyenne de buts marqués et Paris SG la plus faible moyenne de buts encaissés. Les effectifs et les périodes de participation restent différents ; les classements sont descriptifs.
- **Associations sportives.** La plus forte corrélation positive est AS–AST (r = 0,67) ; la plus négative est HS–AS (r = -0,29). Elles concernent des événements du match déjà joué, sans causalité ni validation prédictive.
- **Variations temporelles.** Les moyennes de buts varient entre 2,52 et 2,98 selon la saison. Les formats du championnat et la saison interrompue limitent les comparaisons de totaux.

### Limites et prochaine étape

L'EDA regroupe toutes les rencontres ; le niveau des adversaires, les calendriers, les changements d'effectif et l'évolution des clubs ne sont pas ajustés. Aucun intervalle d'incertitude ou test causal n'est revendiqué. La répétition des équipes et la dépendance temporelle devront être prises en compte dans le protocole prédictif. Le test a été vu descriptivement : ne pas utiliser ses particularités pour orienter les choix de modèles.

Ces résultats motivent l'examen futur de la **forme sur cinq matchs**, des **moyennes offensives et défensives historiques**, des **taux de victoire selon le lieu**, des **différences de performance** et d'**Elo chronologique**. Aucun de ces indicateurs n'est implémenté ici. Chaque valeur future devra être calculée strictement avant la rencontre : décalage temporel avant les agrégations et mise à jour d'Elo après le résultat. Les transformations statistiques seront ajustées sur le train seulement.

Le découpage prévu reste : train 2016–2017 à 2022–2023 ; validation 2023–2024 ; test 2024–2025 à 2025–2026. **Fin de l'EDA : aucun Feature Engineering ni entraînement de classification.**
