# Executer uniquement apres accord sur les installations.
if (!'--confirm' %in% commandArgs(trailingOnly=TRUE)) stop('Lire la liste puis relancer avec --confirm pour autoriser les installations.')
packages <- c('readr','dplyr','tidyr','ggplot2','scales','lubridate','zoo','slider','nnet','class','rpart','rpart.plot','ranger','xgboost','caret','yardstick','IRkernel','renv')
missing <- setdiff(packages,rownames(installed.packages()))
print(missing)
if (length(missing)) install.packages(missing, repos='https://cloud.r-project.org', type='binary')
# Enregistrer ensuite le kernel explicitement: IRkernel::installspec(user=TRUE)
# renv est optionnel; ne pas initialiser automatiquement un environnement incomplet.
