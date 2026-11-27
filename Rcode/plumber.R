library(plumber)
library(dplyr)

# ✅ Chargement des données une seule fois au démarrage
load("data/confrontation.RData")

#* @apiTitle MKBet API

#* Activer le CORS
#* @filter cors
function(req, res) {
  res$setHeader("Access-Control-Allow-Origin", "*")
  res$setHeader("Access-Control-Allow-Methods", "GET, OPTIONS")
  res$setHeader("Access-Control-Allow-Headers", "Content-Type")
  if (req$REQUEST_METHOD == "OPTIONS") {
    res$status <- 200
    return(list())
  }
  plumber::forward()
}

#* Retourne la proba d'un participant
#* @get /proba
#* @param nom Le nom du participant
function(nom = "") {
  
  if (nom == "") {
    return(list(
      success = FALSE,
      message = "Paramètre 'nom' manquant"
    ))
  }
  
  if (!nom %in% confrontation_DF_per_C_mod_key$P1) {
    return(list(
      success = FALSE,
      message = paste("Participant", nom, "introuvable dans les données R")
    ))
  }
  
  proba <- confrontation_DF_per_C_mod_key %>%
    filter(P1 == nom) %>%
    group_by(P1) %>%
    summarise(p = max(W_Proba)) %>%
    pull(p)
  
  return(list(
    success     = TRUE,
    participant = nom,
    proba       = round(proba, 4),
    proba_pct   = paste0(round(proba * 100, 1), "%")
  ))
}
