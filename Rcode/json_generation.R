library(jsonlite)
library(dplyr)
library(stringr)

load("data/confrontation.RData")

# Export confrontation principale
write_json(confrontation_DF_per_C_mod_key, "data/confrontation_key.json", pretty=FALSE)
write_json(confrontation_DF_per_C_mod, "data/confrontation.json", pretty=FALSE)

# Export des plannings
for (nb in c(9,10,11,12)){
  
  if(nb==10) fichier <- "~/Divers/Mario Kart/Mario Kart/Planning/Optim10joueurs_4consoles_10journee_1_4_2_3_no_confront_same_c_2_maxstay_2_obj_stay_4_nb_four_on_same_console_2_same_nb_4.txt"
  if(nb==9)  fichier <- "~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim9joueurs_4consoles_9journee_2_3_2_3_nb_confront_same_c_1_obj_stay_4.txt.txt"
  if(nb==11) fichier <- "~/Divers/Mario Kart/Mario Kart/Planning/Optim11joueurs_4consoles_11journee_2_5_2_4_no_confront_same_c_2_maxstay_2_obj_stay_5_nb_three_on_same_console_2_same_nb_3.txt"
  if(nb==12) fichier <- "~/Divers/Mario Kart/Mario Kart/Planning/Optim12joueurs_4consoles_12journee_2_5_3_3_no_confront_same_c_2_maxstay_2_obj_stay_1.txt"
  
  planning_raw <- read.table(fichier, quote="\"", comment.char="")
  
  # Applique les remplacements 1->N, 2->G, 3->D, 4->W
  planning_raw <- planning_raw %>%
    mutate(across(everything(), ~str_replace_all(.x, "1","N"))) %>%
    mutate(across(everything(), ~str_replace_all(.x, "2","G"))) %>%
    mutate(across(everything(), ~str_replace_all(.x, "3","D"))) %>%
    mutate(across(everything(), ~str_replace_all(.x, "4","W")))
  
  write_json(planning_raw, str_c("data/planning_",nb,".json"), pretty=FALSE)
}
