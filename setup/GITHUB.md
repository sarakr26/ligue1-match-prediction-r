# Creation du depot prive (apres confirmation)

Nom : ligue1-match-prediction-r

Description : Academic Data Mining project for predicting French Ligue 1 match outcomes using supervised Machine Learning techniques in R.

GitHub CLI non trouve dans le PATH ni aux emplacements usuels lors du diagnostic. Authentification non verifiee. Aucun depot distant cree.

Apres accord pour installer gh, l'installer depuis https://cli.github.com/, puis :
```powershell
gh auth login
gh auth status
gh repo create ligue1-match-prediction-r --private --source . --remote origin --description "Academic Data Mining project for predicting French Ligue 1 match outcomes using supervised Machine Learning techniques in R."
git push -u origin main
```
Executer creation et push uniquement apres confirmation explicite, depuis le dossier contenant README.md. Verifier ensuite `gh repo view --json url,isPrivate` et la liste des fichiers distants.

Alternative manuelle : creer sur github.com un depot prive vide portant ce nom (sans README, licence ni gitignore), copier son URL puis, apres confirmation :
```powershell
git remote add origin https://github.com/VOTRE_COMPTE/ligue1-match-prediction-r.git
git push -u origin main
```
Ne jamais placer de token dans une URL ou un fichier. Ne pas modifier la configuration Git globale.
