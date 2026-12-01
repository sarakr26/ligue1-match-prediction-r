# Variables pré-match : fonctions pures, sans export ni apprentissage.
# Conventions : fenêtre de 5 matchs, dates strictement antérieures,
# continuité entre saisons, Elo 1500 / K=20 / échelle 400 / bonus domicile=0.

fe_source_columns <- c("Season","Date","HomeTeam","AwayTeam","FTHG","FTAG","FTR",
                       "HS","AS","HST","AST","HC","AC","HY","AY","HR","AR")
fe_current_stats <- c("FTHG","FTAG","HS","AS","HST","AST","HC","AC","HY","AY","HR","AR")
fe_history_metrics <- c("Form_5","Win_Rate_5","Wins_5","Draws_5","Losses_5",
  "Avg_Goals_Scored_5","Avg_Shots_5","Avg_ShotsOnTarget_5","Shot_Accuracy_5",
  "Avg_Goals_Conceded_5","Clean_Sheet_Rate_5")
fe_history_counts <- c("History_Count","Window_Count_5","Venue_History_Count","Venue_Window_Count_5")
fe_identifiers <- c("Match_ID","Season","Date","HomeTeam","AwayTeam")
fe_ratio <- function(numerator, denominator) ifelse(denominator > 0, numerator / denominator, NA_real_)

fe_load_clean <- function(path = "data/processed/clean_matches.csv") {
  stopifnot(file.exists(path))
  x <- readr::read_csv(path, show_col_types = FALSE, col_types = readr::cols(
    .default = readr::col_double(), Season = readr::col_character(), Date = readr::col_date("%Y-%m-%d"),
    HomeTeam = readr::col_character(), AwayTeam = readr::col_character(), FTR = readr::col_character()))
  stopifnot(nrow(readr::problems(x)) == 0L)
  fe_validate_source(x)
  x
}

fe_validate_source <- function(x) {
  stopifnot(identical(names(x), fe_source_columns), nrow(x) > 0L, inherits(x$Date,"Date"), !anyNA(x))
  stopifnot(all(vapply(x[c("Season","HomeTeam","AwayTeam","FTR")],
    function(v) all(nzchar(trimws(v)) & v == trimws(v)), logical(1))))
  stopifnot(all(x$HomeTeam != x$AwayTeam), !anyDuplicated(x[c("Season","Date","HomeTeam","AwayTeam")]))
  stopifnot(all(vapply(x[fe_current_stats],function(v) is.numeric(v) && all(is.finite(v) & v>=0 & v%%1==0),logical(1))))
  stopifnot(all(x$HST<=x$HS),all(x$AST<=x$AS),all(x$FTR %in% c("H","D","A")))
  stopifnot(all(x$FTR == ifelse(x$FTHG>x$FTAG,"H",ifelse(x$FTHG<x$FTAG,"A","D"))))
  stopifnot(all(x$Season %in% paste0(2016:2025,"-",2017:2026)))
  starts <- as.integer(substr(x$Season,1,4))
  stopifnot(all(x$Date>=as.Date(paste0(starts,"-07-01"))), all(x$Date<=as.Date(paste0(starts+1L,"-06-30"))))
  invisible(TRUE)
}

# Encodage UTF-8 hexadécimal réversible, sans collision de séparateurs.
fe_team_key <- function(v) vapply(v,function(s) paste(sprintf("%02x",as.integer(charToRaw(enc2utf8(s)))),collapse=""),character(1),USE.NAMES=FALSE)
fe_match_ids <- function(x) paste(x$Season,format(x$Date,"%Y-%m-%d"),fe_team_key(x$HomeTeam),fe_team_key(x$AwayTeam),sep="_")

fe_team_table <- function(x) {
  home <- dplyr::transmute(x,Match_ID,Season,Date,Team=HomeTeam,Opponent=AwayTeam,Venue="Home",
    GoalsScored=FTHG,GoalsConceded=FTAG,Shots=HS,ShotsOnTarget=HST,Corners=HC,YellowCards=HY,RedCards=HR,
    Result=ifelse(FTR=="H","W",ifelse(FTR=="D","D","L")))
  away <- dplyr::transmute(x,Match_ID,Season,Date,Team=AwayTeam,Opponent=HomeTeam,Venue="Away",
    GoalsScored=FTAG,GoalsConceded=FTHG,Shots=AS,ShotsOnTarget=AST,Corners=AC,YellowCards=AY,RedCards=AR,
    Result=ifelse(FTR=="A","W",ifelse(FTR=="D","D","L")))
  dplyr::bind_rows(home,away) |>
    dplyr::mutate(Points=ifelse(Result=="W",3,ifelse(Result=="D",1,0))) |>
    dplyr::arrange(Date,Match_ID,Venue)
}

fe_rolling_history <- function(team_matches) {
  tm <- team_matches
  indices <- split(seq_len(nrow(tm)),tm$Team)
  columns <- c(fe_history_counts,fe_history_metrics,"Venue_WinRate_5")
  values <- matrix(NA_real_,nrow=nrow(tm),ncol=length(columns),dimnames=list(NULL,columns))
  history_ids <- venue_ids <- character(nrow(tm))
  last_date <- venue_last_date <- rep(as.Date(NA),nrow(tm))
  for (i in seq_len(nrow(tm))) {
    own <- indices[[tm$Team[i]]]
    prior <- own[tm$Date[own] < tm$Date[i]]
    # tm est triée par Date puis Match_ID : départage stable d'une date antérieure.
    recent <- tail(prior,5L)
    venue_prior <- prior[tm$Venue[prior] == tm$Venue[i]]
    venue_recent <- tail(venue_prior,5L)
    values[i,fe_history_counts] <- c(length(prior),length(recent),length(venue_prior),length(venue_recent))
    history_ids[i] <- paste(tm$Match_ID[recent],collapse=";")
    venue_ids[i] <- paste(tm$Match_ID[venue_recent],collapse=";")
    if (length(recent)) last_date[i] <- max(tm$Date[recent])
    if (length(venue_recent)) venue_last_date[i] <- max(tm$Date[venue_recent])
    if (length(recent)==5L) {
      r <- tm[recent,]
      values[i,fe_history_metrics] <- c(sum(r$Points),mean(r$Result=="W"),sum(r$Result=="W"),
        sum(r$Result=="D"),sum(r$Result=="L"),mean(r$GoalsScored),mean(r$Shots),
        mean(r$ShotsOnTarget),fe_ratio(sum(r$ShotsOnTarget),sum(r$Shots)),
        mean(r$GoalsConceded),mean(r$GoalsConceded==0))
    }
    if (length(venue_recent)==5L) values[i,"Venue_WinRate_5"] <- mean(tm$Result[venue_recent]=="W")
  }
  features <- dplyr::bind_cols(tm[c("Match_ID","Team","Venue")],tibble::as_tibble(values))
  audit <- dplyr::bind_cols(tm[c("Match_ID","Date","Team","Venue")],
    features[fe_history_counts],tibble::tibble(Previous_Match_IDs=history_ids,Previous_Last_Date=last_date,
      Venue_Previous_Match_IDs=venue_ids,Venue_Previous_Last_Date=venue_last_date))
  list(features=features,audit=audit)
}

fe_elo <- function(x,initial=1500,K=20,scale=400) {
  stopifnot(is.finite(initial),K>0,is.finite(K),scale>0,is.finite(scale))
  teams <- sort(unique(c(x$HomeTeam,x$AwayTeam)))
  ratings <- stats::setNames(rep(initial,length(teams)),teams)
  pre_home <- pre_away <- expected <- actual <- delta <- numeric(nrow(x))
  history <- vector("list",length(unique(x$Date)))
  days <- sort(unique(x$Date))
  for (d in seq_along(days)) {
    rows <- which(x$Date==days[d])
    # Figer TOUS les états pré-match de la date, sans connaître ses résultats.
    pre_home[rows] <- ratings[x$HomeTeam[rows]]
    pre_away[rows] <- ratings[x$AwayTeam[rows]]
    expected[rows] <- 1/(1+10^((pre_away[rows]-pre_home[rows])/scale))
    actual[rows] <- ifelse(x$FTR[rows]=="H",1,ifelse(x$FTR[rows]=="D",.5,0))
    delta[rows] <- K*(actual[rows]-expected[rows])
    changes <- tapply(c(delta[rows],-delta[rows]),c(x$HomeTeam[rows],x$AwayTeam[rows]),sum)
    changes <- stats::setNames(as.numeric(changes),names(changes))
    active <- names(changes)
    before <- ratings[active]
    ratings[active] <- ratings[active]+changes
    history[[d]] <- tibble::tibble(Date=days[d],Team=active,Elo_Pre=unname(before),
      Elo_Post=unname(ratings[active]),Delta=unname(changes),
      Matches_On_Date=as.integer(table(factor(c(x$HomeTeam[rows],x$AwayTeam[rows]),levels=active))))
  }
  list(features=tibble::tibble(Match_ID=x$Match_ID,Home_Elo=pre_home,Away_Elo=pre_away),
    audit=tibble::tibble(Match_ID=x$Match_ID,Date=x$Date,HomeTeam=x$HomeTeam,AwayTeam=x$AwayTeam,
      Home_Elo=pre_home,Away_Elo=pre_away,Expected_Home=expected,Actual_Home=actual,Delta_Home=delta),
    history=dplyr::bind_rows(history),parameters=c(initial=initial,K=K,scale=scale,home_advantage=0))
}

build_match_features <- function(source,initial=1500,K=20,scale=400) {
  fe_validate_source(source)
  x <- source
  x$Match_ID <- fe_match_ids(x)
  x <- dplyr::arrange(x,Date,Match_ID)
  stopifnot(!anyDuplicated(x$Match_ID))
  tm <- fe_team_table(x)
  history <- fe_rolling_history(tm)
  home <- history$features |> dplyr::filter(Venue=="Home") |> dplyr::select(-Team,-Venue)
  away <- history$features |> dplyr::filter(Venue=="Away") |> dplyr::select(-Team,-Venue)
  names(home)[-1] <- paste0("Home_",names(home)[-1])
  names(away)[-1] <- paste0("Away_",names(away)[-1])
  names(home)[names(home)=="Home_Venue_WinRate_5"] <- "Home_HomeWinRate_5"
  names(away)[names(away)=="Away_Venue_WinRate_5"] <- "Away_AwayWinRate_5"
  elo <- fe_elo(x,initial,K,scale)
  dataset <- x |> dplyr::select(dplyr::all_of(fe_identifiers),FTR) |>
    dplyr::left_join(home,by="Match_ID") |> dplyr::left_join(away,by="Match_ID") |>
    dplyr::left_join(elo$features,by="Match_ID") |>
    dplyr::mutate(Elo_Difference=Home_Elo-Away_Elo,
      Form_Difference=Home_Form_5-Away_Form_5,
      Win_Rate_Difference=Home_Win_Rate_5-Away_Win_Rate_5,
      Attack_Difference=Home_Avg_Goals_Scored_5-Away_Avg_Goals_Scored_5,
      # Positif = défense domicile plus solide (moins de buts encaissés).
      Defence_Difference=Away_Avg_Goals_Conceded_5-Home_Avg_Goals_Conceded_5,
      Dataset_Split=dplyr::case_when(Season %in% paste0(2016:2022,"-",2017:2023)~"Train",
        Season=="2023-2024"~"Validation",Season %in% c("2024-2025","2025-2026")~"Test",TRUE~NA_character_)) |>
    dplyr::relocate(FTR,Dataset_Split,.after=dplyr::last_col())
  predictors <- setdiff(names(dataset),c(fe_identifiers,"FTR","Dataset_Split"))
  stopifnot(nrow(dataset)==nrow(x),!anyNA(dataset$Dataset_Split),!anyDuplicated(dataset$Match_ID))
  list(dataset=dataset,team_matches=tm,team_features=history$features,history_audit=history$audit,
    elo_audit=elo$audit,elo_history=elo$history,elo_parameters=elo$parameters,predictors=predictors,
    original=source)
}


fe_feature_dictionary <- function(result) {
  definitions <- list(
    History_Count=c("Historique","matchs","Nombre total de matchs antérieurs de l'équipe, tous lieux et saisons.","nombre(Date_historique < Date_match)"),
    Window_Count_5=c("Historique","matchs [0,5]","Nombre de rencontres disponibles dans la fenêtre générale.","min(5, History_Count)"),
    Venue_History_Count=c("Historique lieu","matchs","Nombre de matchs antérieurs au même lieu que le match courant.","nombre(Date_historique < Date_match et même Venue)"),
    Venue_Window_Count_5=c("Historique lieu","matchs [0,5]","Nombre de rencontres disponibles dans la fenêtre du même lieu.","min(5, Venue_History_Count)"),
    Form_5=c("Forme","points [0,15]","Points des cinq rencontres précédentes.","3 * Wins_5 + Draws_5"),
    Win_Rate_5=c("Forme","proportion [0,1]","Proportion de victoires sur les cinq rencontres précédentes.","Wins_5 / 5"),
    Wins_5=c("Forme","matchs [0,5]","Nombre de victoires sur les cinq rencontres précédentes.","somme(Result == W)"),
    Draws_5=c("Forme","matchs [0,5]","Nombre de nuls sur les cinq rencontres précédentes.","somme(Result == D)"),
    Losses_5=c("Forme","matchs [0,5]","Nombre de défaites sur les cinq rencontres précédentes.","somme(Result == L)"),
    Avg_Goals_Scored_5=c("Attaque","buts/match","Buts marqués moyens sur les cinq rencontres précédentes.","somme(GoalsScored) / 5"),
    Avg_Shots_5=c("Attaque","tirs/match","Tirs moyens sur les cinq rencontres précédentes.","somme(Shots) / 5"),
    Avg_ShotsOnTarget_5=c("Attaque","tirs cadrés/match","Tirs cadrés moyens sur les cinq rencontres précédentes.","somme(ShotsOnTarget) / 5"),
    Shot_Accuracy_5=c("Attaque","proportion [0,1]","Précision pondérée sur les cinq rencontres précédentes.","somme(ShotsOnTarget) / somme(Shots)"),
    Avg_Goals_Conceded_5=c("Défense","buts/match","Buts encaissés moyens sur les cinq rencontres précédentes.","somme(GoalsConceded) / 5"),
    Clean_Sheet_Rate_5=c("Défense","proportion [0,1]","Proportion de matchs sans but encaissé sur les cinq précédents.","somme(GoalsConceded == 0) / 5"))
  rows <- lapply(names(result$dataset),function(name) {
    role <- if(name=="FTR") "Target" else if(name=="Dataset_Split") "Split" else if(name %in% fe_identifiers) "Identifier" else "Predictor"
    base <- sub("^(Home|Away)_","",name)
    team <- if(startsWith(name,"Home_")) "Équipe à domicile. " else if(startsWith(name,"Away_")) "Équipe visiteuse. " else ""
    category <- "Traçabilité"; unit <- "texte"; definition <- ""; formula <- "Copie de la métadonnée source."
    temporal <- "Métadonnée conservée pour la traçabilité, exclue des prédicteurs."
    missing <- "Aucune valeur manquante attendue."
    if(base %in% names(definitions)) {
      entry <- definitions[[base]]
      category <- entry[1];unit <- entry[2];definition <- paste0(team,entry[3]);formula <- entry[4]
      temporal <- "Dates strictement antérieures ; continuité entre saisons ; aucun match de la même date."
      if(base %in% fe_history_metrics) missing <- "NA si moins de cinq rencontres antérieures."
      if(base=="Shot_Accuracy_5") missing <- "NA si fenêtre incomplète ou somme des tirs égale à zéro."
    } else if(name %in% c("Home_HomeWinRate_5","Away_AwayWinRate_5")) {
      category <- "Forme selon lieu";unit <- "proportion [0,1]"
      definition <- paste0(team,"Taux de victoire sur les cinq précédents matchs à ce même lieu.")
      formula <- "somme(victoires dans les cinq matchs antérieurs au même lieu) / 5"
      temporal <- "Fenêtre distincte : Home seulement pour le domicile, Away seulement pour le visiteur. Dates strictement antérieures."
      missing <- "NA si moins de cinq matchs antérieurs à ce lieu."
    } else if(name %in% c("Home_Elo","Away_Elo")) {
      category <- "Elo";unit <- "points Elo";definition <- paste0(team,"Force Elo figée avant tous les matchs de la date.")
      formula <- "Initial=1500 ; E_H=1/(1+10^((Elo_A-Elo_H)/400)) ; delta=20*(S_H-E_H), après la date."
      temporal <- "État avant la date ; K=20 ; bonus domicile=0 ; pas de remise à zéro annuelle ; club jamais vu=1500."
    } else if(grepl("_Difference$",name)) {
      category <- "Comparaison";unit <- switch(name,Form_Difference="points",Elo_Difference="points Elo",Win_Rate_Difference="points de proportion", "buts/match")
      definition <- if(name=="Defence_Difference") "Positif : domicile ayant encaissé moins de buts historiquement, donc défense domicile plus solide." else "Positif : valeur historique plus élevée pour l'équipe à domicile."
      formula <- switch(name,Elo_Difference="Home_Elo - Away_Elo",Form_Difference="Home_Form_5 - Away_Form_5",Win_Rate_Difference="Home_Win_Rate_5 - Away_Win_Rate_5",Attack_Difference="Home_Avg_Goals_Scored_5 - Away_Avg_Goals_Scored_5",Defence_Difference="Away_Avg_Goals_Conceded_5 - Home_Avg_Goals_Conceded_5")
      temporal <- "Différence de deux valeurs pré-match uniquement."
      if(name!="Elo_Difference") missing <- "NA si l'une des deux fenêtres générales est incomplète."
    } else {
      definition <- switch(name,Match_ID="Identifiant déterministe de Season, Date et des noms des deux équipes en UTF-8 hexadécimal.",Season="Saison de Ligue 1.",Date="Date de la rencontre ; heure absente.",HomeTeam="Nom inchangé du club à domicile.",AwayTeam="Nom inchangé du club visiteur.",FTR="Cible : H victoire domicile, D nul, A victoire extérieur. Facteur H/D/A à créer dans les futurs pipelines.",Dataset_Split="Train 2016-2017 à 2022-2023 ; Validation 2023-2024 ; Test 2024-2025 à 2025-2026.")
      if(name=="Date") unit <- "date ISO 8601"
      if(name=="Match_ID") formula <- "Season_Date_hex(HomeTeam)_hex(AwayTeam)"
      if(name=="Dataset_Split") formula <- "Affectation fixe par saison, sans tirage aléatoire."
      if(name=="FTR") {category <- "Cible";temporal <- "Observé après le match. Jamais un prédicteur."}
    }
    tibble::tibble(Variable=name,Role=role,Category=category,Type=class(result$dataset[[name]])[1],Unit=unit,
      Definition=definition,Formula=formula,Temporal_Rule=temporal,Missing_Value_Rule=missing)
  })
  dplyr::bind_rows(rows)
}
