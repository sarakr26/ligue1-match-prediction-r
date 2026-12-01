# Tests scientifiques indépendants de l'affichage du notebook.
# Aucun package de test supplémentaire ; aucun export ni entraînement.

fe_reference_window <- function(source,team,date,venue=NULL) {
  keep <- source$Date < date & (source$HomeTeam==team | source$AwayTeam==team)
  if (!is.null(venue)) keep <- keep & if (venue=="Home") source$HomeTeam==team else source$AwayTeam==team
  r <- source[keep,]
  r <- r[order(r$Date,fe_match_ids(r)),]
  r <- tail(r,5L)
  home <- r$HomeTeam==team
  result <- ifelse(r$FTR=="D","D",ifelse((home & r$FTR=="H") | (!home & r$FTR=="A"),"W","L"))
  tibble::tibble(Historical_Match_ID=fe_match_ids(r),Historical_Date=r$Date,Team=team,
    Historical_Venue=ifelse(home,"Home","Away"),Result=result,
    Points=ifelse(result=="W",3,ifelse(result=="D",1,0)),
    GoalsScored=ifelse(home,r$FTHG,r$FTAG),GoalsConceded=ifelse(home,r$FTAG,r$FTHG),
    Shots=ifelse(home,r$HS,r$AS),ShotsOnTarget=ifelse(home,r$HST,r$AST))
}

fe_manual_examples <- function(source,result) {
  d <- result$dataset
  selected <- lapply(c("Train","Validation","Test"),function(s) {
    available <- which(d$Dataset_Split==s & d$Home_Window_Count_5==5 & d$Away_Window_Count_5==5 &
      d$Home_Venue_Window_Count_5==5 & d$Away_Venue_Window_Count_5==5)
    if (!length(available)) stop("Aucun exemple complet dans ",s)
    available[1]
  })
  details <- list(); k <- 0L
  for (i in unlist(selected)) for (venue in c("Home","Away")) for (kind in c("All","Venue")) {
    team <- if (venue=="Home") d$HomeTeam[i] else d$AwayTeam[i]
    w <- fe_reference_window(source,team,d$Date[i],if(kind=="Venue") venue else NULL)
    k <- k+1L
    details[[k]] <- dplyr::mutate(w,Current_Match_ID=d$Match_ID[i],Current_Date=d$Date[i],
      Current_Venue=venue,Window=kind,Dataset_Split=d$Dataset_Split[i],.before=1)
  }
  dplyr::bind_rows(details)
}

run_feature_validation <- function(source,result) {
  rows <- list()
  check <- function(name,expr) {
    message <- tryCatch({force(expr); NULL},error=function(e) conditionMessage(e))
    rows[[length(rows)+1L]] <<- tibble::tibble(Control=name,Status=if(is.null(message)) "Réussi" else "Échoué",
      Details=if(is.null(message)) "Contrôle exécuté sans anomalie." else message)
  }
  d <- result$dataset; tm <- result$team_matches; tf <- result$team_features; audit <- result$history_audit
  predictors <- result$predictors
  check("Dimensions, schéma et conservation des rencontres",{
    stopifnot(nrow(source)==3476L,ncol(source)==17L,nrow(d)==3476L,nrow(tm)==6952L)
    stopifnot(!anyDuplicated(d$Match_ID),setequal(d$Match_ID,fe_match_ids(source)))
    stopifnot(identical(result$original,source),!is.unsorted(d$Date))
  })
  check("Identifiants stables et sans collision",{
    stopifnot(!anyDuplicated(fe_match_ids(source)),identical(fe_match_ids(source),rev(fe_match_ids(source[nrow(source):1,]))))
    weird <- source[rep(1,2),]; weird$HomeTeam <- c("A_B","A"); weird$AwayTeam <- c("C","B_C")
    stopifnot(length(unique(fe_match_ids(weird)))==2L)
  })
  check("Deux lignes par match, buts et points cohérents",{
    counts <- table(tm$Match_ID,tm$Venue)
    stopifnot(all(counts==1L),sum(tm$GoalsScored)==sum(tm$GoalsConceded))
    stopifnot(all(tm$Points==ifelse(tm$Result=="W",3,ifelse(tm$Result=="D",1,0))))
    totals <- tapply(tm$Points,tm$Match_ID,sum)
    stopifnot(all(unname(totals[d$Match_ID])==ifelse(d$FTR=="D",2,3)))
  })
  check("Historique strictement antérieur et cinq derniers identifiants exacts",{
    for (i in seq_len(nrow(tm))) {
      eligible <- which(tm$Team==tm$Team[i] & tm$Date<tm$Date[i])
      prior <- tail(eligible,5L)
      at_venue <- tail(eligible[tm$Venue[eligible]==tm$Venue[i]],5L)
      stopifnot(audit$Previous_Match_IDs[i]==paste(tm$Match_ID[prior],collapse=";"))
      stopifnot(audit$Venue_Previous_Match_IDs[i]==paste(tm$Match_ID[at_venue],collapse=";"))
      stopifnot(tf$History_Count[i]==length(eligible),tf$Window_Count_5[i]==length(prior))
    }
    stopifnot(all(is.na(audit$Previous_Last_Date) | audit$Previous_Last_Date<audit$Date))
    stopifnot(all(is.na(audit$Venue_Previous_Last_Date) | audit$Venue_Previous_Last_Date<audit$Date))
  })
  check("Fenêtres incomplètes conservées manquantes, sans suppression",{
    incomplete <- tf$Window_Count_5<5
    stopifnot(all(is.na(as.matrix(tf[incomplete,fe_history_metrics]))))
    stopifnot(all(is.na(tf$Venue_WinRate_5[tf$Venue_Window_Count_5<5])))
    stopifnot(all(!is.na(tf$Form_5[!incomplete])),nrow(d)==nrow(source))
  })
  check("Comptage des résultats, forme et bornes des taux",{
    full <- tf$Window_Count_5==5
    stopifnot(all(tf$Wins_5[full]+tf$Draws_5[full]+tf$Losses_5[full]==5))
    stopifnot(all(tf$Form_5[full]==3*tf$Wins_5[full]+tf$Draws_5[full]))
    stopifnot(all(tf$Form_5[full]>=0 & tf$Form_5[full]<=15))
    for (name in c("Win_Rate_5","Shot_Accuracy_5","Clean_Sheet_Rate_5","Venue_WinRate_5")) {
      v <- tf[[name]]; stopifnot(all(is.na(v) | (is.finite(v)&v>=0&v<=1)))
    }
    stopifnot(is.na(fe_ratio(0,0)),fe_ratio(3,5)==.6)
  })
  check("Vérification indépendante des valeurs sur des matchs réels",{
    candidates <- unique(c(1:12,seq(100,nrow(d),length.out=30),nrow(d)))
    for (i in as.integer(candidates)) for (venue in c("Home","Away")) {
      team <- if(venue=="Home") d$HomeTeam[i] else d$AwayTeam[i]
      w <- fe_reference_window(source,team,d$Date[i])
      f <- tf[tf$Match_ID==d$Match_ID[i] & tf$Venue==venue,]
      stopifnot(nrow(f)==1L)
      if (nrow(w)==5L) {
        expected <- c(sum(w$Points),mean(w$Result=="W"),sum(w$Result=="W"),sum(w$Result=="D"),sum(w$Result=="L"),
          mean(w$GoalsScored),mean(w$Shots),mean(w$ShotsOnTarget),fe_ratio(sum(w$ShotsOnTarget),sum(w$Shots)),
          mean(w$GoalsConceded),mean(w$GoalsConceded==0))
        stopifnot(isTRUE(all.equal(unname(unlist(f[fe_history_metrics])),expected,tolerance=1e-12)))
      }
      venue_w <- fe_reference_window(source,team,d$Date[i],venue)
      expected_rate <- if(nrow(venue_w)==5L) mean(venue_w$Result=="W") else NA_real_
      stopifnot(isTRUE(all.equal(f$Venue_WinRate_5,expected_rate)))
    }
  })
  check("Continuité des historiques entre saisons et nouveaux clubs",{
    for (team in unique(tm$Team)) {
      t <- tm[tm$Team==team,]
      first_rows <- which(!duplicated(t$Season))
      for (j in first_rows) {
        f <- tf[tf$Match_ID==t$Match_ID[j] & tf$Team==team,]
        stopifnot(f$History_Count==sum(t$Date<t$Date[j]))
      }
    }
    first_team_row <- !duplicated(tm$Team)
    stopifnot(all(tf$History_Count[first_team_row]==0))
  })
  check("Elo enregistré avant actualisation, formule et conservation",{
    e <- result$elo_audit; h <- result$elo_history
    stopifnot(all(vapply(h,function(v) is.atomic(v) && is.null(dim(v)),logical(1))))
    stopifnot(all(abs(e$Expected_Home-1/(1+10^((e$Away_Elo-e$Home_Elo)/400)))<1e-12))
    stopifnot(all(abs(e$Delta_Home-20*(e$Actual_Home-e$Expected_Home))<1e-12))
    stopifnot(all(abs(tapply(h$Delta,h$Date,sum))<1e-10))
    for(team in unique(h$Team)) {
      series <- h[h$Team==team,]; series <- series[order(series$Date),]
      stopifnot(series$Elo_Pre[1]==1500)
      if(nrow(series)>1L) stopifnot(all(abs(series$Elo_Pre[-1]-head(series$Elo_Post,-1))<1e-10))
    }
    home_state <- match(paste(e$Date,e$HomeTeam),paste(h$Date,h$Team))
    away_state <- match(paste(e$Date,e$AwayTeam),paste(h$Date,h$Team))
    stopifnot(all(e$Home_Elo==h$Elo_Pre[home_state]),all(e$Away_Elo==h$Elo_Pre[away_state]))
    stopifnot(all(e$Home_Elo[e$Date==min(e$Date)]==1500),all(e$Away_Elo[e$Date==min(e$Date)]==1500))
  })
  check("Même date : Elo figé et aucun résultat contemporain utilisé",{
    fixture <- source[rep(1,3),]
    fixture$Date <- as.Date(c("2016-08-01","2016-08-01","2016-08-02"))
    fixture$HomeTeam <- c("Alpha","Alpha","Alpha"); fixture$AwayTeam <- c("Beta","Gamma","Beta")
    fixture$FTHG <- c(2,0,1); fixture$FTAG <- c(0,1,1); fixture$FTR <- c("H","A","D")
    simulation <- build_match_features(fixture)
    first_day <- simulation$dataset$Date==min(fixture$Date)
    stopifnot(all(simulation$dataset$Home_Elo[first_day]==1500),all(simulation$dataset$Away_Elo[first_day]==1500))
    stopifnot(all(simulation$dataset$Home_History_Count[first_day]==0))
    stopifnot(simulation$dataset$Home_Elo[!first_day]==1500,simulation$dataset$Home_History_Count[!first_day]==2)
  })
  check("Mutation du résultat courant : attributs courants et antérieurs inchangés",{
    changed <- source
    i <- which(source$Season=="2023-2024")[1]
    if(changed$FTR[i]=="H") {changed$FTHG[i]<-0;changed$FTAG[i]<-2;changed$FTR[i]<-"A"} else {
      changed$FTHG[i]<-3;changed$FTAG[i]<-0;changed$FTR[i]<-"H"}
    changed$HS[i] <- changed$HS[i]+7;changed$HST[i] <- changed$HST[i]+3
    changed$HC[i] <- changed$HC[i]+1;changed$HY[i] <- changed$HY[i]+1
    modified <- build_match_features(changed)$dataset
    same_or_before <- d$Date<=source$Date[i]
    stopifnot(identical(d[same_or_before,predictors],modified[same_or_before,predictors]))
    after <- d$Date>source$Date[i]
    stopifnot(!identical(d[after,predictors],modified[after,predictors]))
  })
  check("Invariance au futur : troncature du calendrier",{
    cutoff <- max(source$Date[source$Season=="2022-2023"])
    prefix <- build_match_features(source[source$Date<=cutoff,])$dataset
    stopifnot(identical(prefix,d[d$Date<=cutoff,]))
  })
  check("Reproductibilité et invariance à l'ordre initial des lignes",{
    repeated <- build_match_features(source)$dataset
    reversed <- build_match_features(source[nrow(source):1,])$dataset
    stopifnot(identical(d,repeated),identical(d,reversed))
    stopifnot(identical(readr::format_csv(d),readr::format_csv(repeated)))
  })
  check("Différences entre équipes et absence de variables interdites",{
    expected <- list(Elo_Difference=d$Home_Elo-d$Away_Elo,Form_Difference=d$Home_Form_5-d$Away_Form_5,
      Win_Rate_Difference=d$Home_Win_Rate_5-d$Away_Win_Rate_5,
      Attack_Difference=d$Home_Avg_Goals_Scored_5-d$Away_Avg_Goals_Scored_5,
      Defence_Difference=d$Away_Avg_Goals_Conceded_5-d$Home_Avg_Goals_Conceded_5)
    for(name in names(expected)) stopifnot(isTRUE(all.equal(d[[name]],expected[[name]])))
    stopifnot(!any(c(fe_current_stats,"FTR",fe_identifiers,"Dataset_Split") %in% predictors))
    stopifnot(identical(levels(factor(d$FTR,levels=c("H","D","A"))),c("H","D","A")))
  })
  check("Protocole chronologique exact et ensembles ordonnés",{
    stopifnot(sum(d$Dataset_Split=="Train")==2558L,sum(d$Dataset_Split=="Validation")==306L,sum(d$Dataset_Split=="Test")==612L)
    stopifnot(max(d$Date[d$Dataset_Split=="Train"])<min(d$Date[d$Dataset_Split=="Validation"]))
    stopifnot(max(d$Date[d$Dataset_Split=="Validation"])<min(d$Date[d$Dataset_Split=="Test"]))
    for(s in unique(d$Dataset_Split)) stopifnot(!is.unsorted(d$Date[d$Dataset_Split==s]))
  })
  check("Aucune imputation ni normalisation ; raisons des NA identifiées",{
    for(venue in c("Home","Away")) {
      for(metric in setdiff(fe_history_metrics,"Shot_Accuracy_5")) {
        stopifnot(identical(is.na(d[[paste0(venue,"_",metric)]]),d[[paste0(venue,"_Window_Count_5")]]<5))
      }
      rate <- if(venue=="Home") "Home_HomeWinRate_5" else "Away_AwayWinRate_5"
      stopifnot(identical(is.na(d[[rate]]),d[[paste0(venue,"_Venue_Window_Count_5")]]<5))
    }
    stopifnot(!anyNA(d[c(fe_identifiers,"Home_Elo","Away_Elo","Elo_Difference","FTR","Dataset_Split")]))
  })
  check("Exemples réels : dates, effectifs et attribution des points",{
    examples <- fe_manual_examples(source,result)
    stopifnot(all(examples$Historical_Date<examples$Current_Date))
    groups <- table(examples$Current_Match_ID,examples$Current_Venue,examples$Window)
    stopifnot(all(groups==5L))
    stopifnot(all(examples$Points==ifelse(examples$Result=="W",3,ifelse(examples$Result=="D",1,0))))
  })
  check("Cas contrôlé : cinq matchs sans aucun tir",{
    fixture <- source[rep(1,6),]
    fixture$Date <- as.Date("2016-08-01")+0:5
    fixture$HomeTeam <- "Alpha"; fixture$AwayTeam <- "Beta"
    fixture$FTHG <- 0;fixture$FTAG <- 0;fixture$FTR <- "D"
    fixture$HS <- 0;fixture$AS <- 0;fixture$HST <- 0;fixture$AST <- 0
    sample <- build_match_features(fixture)$dataset
    stopifnot(all(is.na(sample$Home_Form_5[1:5])),sample$Home_Form_5[6]==5)
    stopifnot(is.na(sample$Home_Shot_Accuracy_5[6]),sample$Home_Avg_Shots_5[6]==0)
    stopifnot(sample$Home_HomeWinRate_5[6]==0,sample$Home_Clean_Sheet_Rate_5[6]==1)
  })
  dplyr::bind_rows(rows)
}
