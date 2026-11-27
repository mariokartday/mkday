library(dplyr)
library(tidyr)
library(readxl)
library(stringr)
library(ggplot2)
library(tidyverse)

options(dplyr.summarise.inform = FALSE)

players_input<-c("Aurélien","Scal","Sro","Ludo","Courtot","Hamdoune", "Clément","Heddy","Mathieu", "NouveauJoueur","Bao","Stéphane")
nb_players<-length(players_input)

load("~/Divers/Mario Kart/Mario Kart/Rcode/data/confrontation.RData")

confrontation_DF_per_C_mod_key_short<-confrontation_DF_per_C_mod_key %>% 
  filter(P1 %in% players_input) %>% 
  filter(P2 %in% players_input)

## Lire tableau ----
#planning <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2024.xlsx", sheet = "Planning"))
# A VERIFIER !
if(nb_players==10){
  nb_J<-10
  #list_of_permutation_players<-permutations(n=length(players_input), r=length(players_input), v=players_input) 
  #nb_possible_permut<-nrow(list_of_permutation_players)
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/Optim10joueurs_4consoles_10journee_1_4_2_3_no_confront_same_c_2_maxstay_2_obj_stay_4_nb_four_on_same_console_2_same_nb_4.txt", quote="\"", comment.char="")
}else if(nb_players==9){
  nb_J<-9
  #list_of_permutation_players<-permutations(n=length(players_input), r=length(players_input), v=players_input) 
  #nb_possible_permut<-nrow(list_of_permutation_players)
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/Optim9joueurs_4consoles_9journee_1_3_2_3_no_confront_same_c_maxstay_1_obj_stay_6.txt", quote="\"", comment.char="")
}else if (nb_players==11){
  nb_J<-11
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/Optim11joueurs_4consoles_11journee_2_5_2_4_no_confront_same_c_2_maxstay_2_obj_stay_5_nb_three_on_same_console_2_same_nb_3.txt", quote="\"", comment.char="")
}else if (nb_players==12){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/Optim12joueurs_4consoles_12journee_2_5_3_3_no_confront_same_c_2_maxstay_2_obj_stay_1.txt", quote="\"", comment.char="")
}
planning<-cbind(data.frame(Player=players_input),as.data.frame(planning)[1:nb_players,]) %>% mutate(across(everything(),~str_replace_all(.x,pattern = "1","N"))) %>% 
  mutate(across(everything(),~str_replace_all(.x,pattern = "2","G"))) %>% 
  mutate(across(everything(),~str_replace_all(.x,pattern = "3","D"))) %>% 
  mutate(across(everything(),~str_replace_all(.x,pattern = "4","W"))) 
names(planning)<-str_replace(names(planning),"V","J")


## Simulation ----
cote_scenario<-data.frame(Player=NA,IT=NA,Rank=NA) %>% drop_na()
nb_simulations=500
#scenario_drawn<-round(runif(nb_simulations,1,nb_possible_permut))
#scenario_drawn<-sample(1:nb_possible_permut,nb_simulations,replace = TRUE)

Vix_first_total<-0
Courtot_only_first_W<-0
Carlino_only_first_N<-0
Bao_above_scal<-0
useless_last_J<-0

for (s in 1:nb_simulations){
  #print(str_c("Scenario ",s))
  # if (nb_players<11){
  #   planning<-planning %>% mutate(Player=list_of_permutation_players[scenario_drawn[s],])
  # }else{
  planning<-planning %>% mutate(Player=sample(players_input))
  # }
  
  results<-planning %>% 
    mutate(across(starts_with("J"),~0))
  planning_longer<-planning %>%pivot_longer(J1:str_c("J",nb_players),values_to = "Console", names_to = "J") %>% 
    mutate(J=as.numeric(str_replace(J,"J","")))
  planning_confrontation<-left_join(planning_longer,planning_longer,by=c("J","Console")) %>% 
    rename(P1=Player.x,P2=Player.y) %>% 
    filter(P1!=P2)
  # 
  # confrontation_DF_per_C_mod_temp<-v %>% 
  #   select(-nb) %>% rowwise() %>% 
  #   mutate(W_realise=rbinom(1,1,prob=W_Proba))
  
  #planning_confrontation<-left_join(planning_confrontation,confrontation_DF_per_C_mod,by=c("P1","P2","Console")) %>%rowwise() %>% mutate(Pts=rbinom(1,1,prob=W_Proba)) ATTENTION, MATCH PAS SYNCHRO
  planning_confrontation<-left_join(planning_confrontation,confrontation_DF_per_C_mod_key_short,by=c("J","P1","P2","Console")) %>% 
    select(J,confront_key,everything())
  results_temp<-planning_confrontation %>% group_by(confront_key) %>% mutate(rownumber=row_number()) %>% mutate(Pts=ifelse(rownumber==1,rbinom(1,1,prob=W_Proba),NA)) %>% 
    mutate(Pts=ifelse(is.na(Pts),1-lag(Pts),Pts)) %>% select(-rownumber)
  
  direct_confront<-results_temp %>% group_by(P1,P2) %>% 
    summarise(percentage_victory=sum(Pts/n()),.groups = "drop")
  
  Courtot_only_first_W<-Courtot_only_first_W+sum(all(results_temp %>% filter(P1=="Courtot",Console=="W") %>% pull(Pts)>0.9))
  
  Carlino_only_first_N<-Carlino_only_first_N+sum(all(results_temp %>% filter(P1=="Carlino",Console=="N") %>% pull(Pts)>0.9))
  
  results_def<-results_temp %>% group_by(P1,J) %>% summarise(Total=sum(Pts),nb_player=n(),nb_first=(Total==n()),.groups = "drop")%>% arrange(desc(Total)) %>% 
    mutate(Total=ifelse(nb_player==2,Total+1,Total))
  
  ####
  # Vix_first<-results_def %>% 
  #   filter(P1=="Vix") %>% 
  #   filter(Total==3) %>% nrow()
  # 
  # Vix_first_total<-Vix_first_total+min(Vix_first,1)
  ####
  
  ####
  results_def_without_last_J <-results_def%>% filter(J<nb_J) %>% 
    group_by(P1) %>% 
    summarise(Total=sum(Total))%>% arrange(desc(Total))
  useless_last_J<-useless_last_J+sum((results_def_without_last_J$Total[1]-results_def_without_last_J$Total[2])>2) # a compléter
  ####
  
  results_def<-results_def %>% 
    group_by(P1) %>% 
    summarise(Total=sum(Total),nb_first=sum(nb_first))%>% arrange(desc(Total),desc(nb_first))
  
  ####
  Vix_first_total<-Vix_first_total+min(results_def %>% filter(P1=="Vix") %>% pull(nb_first),1)
  ####
  
  # régler les matchs nuls pour top 1
  nb_winners<-results_def %>% filter(Total==max(Total)) %>% nrow()
  if (nb_winners==2){ # FAIRE à 3
    winners<- results_def %>% filter(Total==max(Total)) %>% pull(P1)
    P_1<-winners[1]
    P_2<-winners[2]
    proba_P1<-confrontation_DF_per_C_mod %>% filter(P1==P_1&P2==P_2&Console!="D") %>% pull(W_Proba)
    TB_results<-sum(rbinom(n = 3,size=1,prob = proba_P1))
    line1<-results_def[1,]
    line2<-results_def[2,]
    if (TB_results<2){
      results_def[1,]<-line2
      results_def[2,]<-line1
    }
  }
  
  ####
  Bao_above_scal<-Bao_above_scal+sum(which(results_def$P1=="Bao")<which(results_def$P1=="Scal"))
  ####
  
  #print(results%>% arrange(desc(Total))  %>% select(P1, Total)%>% top_n(8))
  results_fin<-results_def %>% mutate(Rank=rank(Total,ties.method = "last"))# gérer les ties avec le nombre de premières places
  results_fin<-left_join(data.frame(P1=players_input),results_fin,by="P1")
  
  #print(sum(results_fin$Total))
  
  results<-results_fin %>% select(-Total,-nb_first) %>% mutate(IT=str_c("IT",s)) %>% select(P1,IT,Rank) %>% mutate(Rank=nrow(results_fin)+1-Rank) %>% rename(Player=P1)
  cote_scenario<- rbind(cote_scenario,results)
  
  
  
  if (floor(s/100)==s/100){
    print(str_c("Scenario ",s," ###################"))
    gc()
    cote_scenario_summary<-data.frame(Player=players_input)
    
    for (nb in 1:(nb_players)){
      cote_scenario_summary <-cote_scenario_summary %>% mutate("Nb{nb}" :=0)
    }
    
    for (i in 1:nrow(cote_scenario_summary)){
      cote_scenario_summary_per_player<-cote_scenario %>% filter(Player==players_input[i]) %>% 
        group_by(Rank) %>% 
        summarise(nb=n())
      for (j in 1:nrow(cote_scenario_summary_per_player)){
        cote_scenario_summary[i,cote_scenario_summary_per_player$Rank[j]+1]<-cote_scenario_summary_per_player$nb[j]
      }
    }
    
    nb_simu<-s
    cote_scenario_summary_percentage<-cote_scenario_summary %>% mutate(across(starts_with("Nb"),~round(.x/nb_simu*100,2)))
    
    #print(cote_scenario_summary)
    print(cote_scenario_summary_percentage)
    if (floor(s/1000)==s/1000){
      save(cote_scenario,cote_scenario_summary,cote_scenario_summary_percentage,file=str_c("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Planning/cote_scenario_nb_players_",length(players_list),"nb_simu_",nb_simulations,".RDATA"))
    }
  }
}  

# CORRIGER CERTAINES COTE?
# Multi varié pour classement d'un groupe
# Ajout 

# Générer les paris
# Vainqueur
cote_winner<-cote_scenario_summary_percentage %>% select(Player,Nb1) %>% mutate(Top1_cote=round(100/Nb1,2)) %>% select(Player,Top1_cote) %>% mutate(Top1_cote=ifelse(Top1_cote==Inf,nb_simulations,Top1_cote)) %>% arrange(Top1_cote)
# Top 3
cote_top3<-cote_scenario_summary_percentage %>% select(Player,Nb1:Nb3) %>% mutate(Top3_cote=round(100/(Nb1+Nb2+Nb3),2))%>% select(Player,Top3_cote)%>% mutate(Top3_cote=ifelse(Top3_cote==Inf,nb_simulations,Top3_cote))%>% arrange(Top3_cote)
# Bottom 3
cote_bottom3<-cote_scenario_summary_percentage %>% select(Player,str_c("Nb",nb_players-2):str_c("Nb",nb_players)) %>% mutate(Bottom3_cote=round(100/(!!as.name(str_c("Nb",nb_players))+!!as.name(str_c("Nb",nb_players-1))+!!as.name(str_c("Nb",nb_players-2))),2))%>% select(Player,Bottom3_cote)%>% mutate(Bottom3_cote=ifelse(Bottom3_cote==Inf,nb_simulations,Bottom3_cote))%>% arrange(Bottom3_cote)
# Dernier
cote_loser<-cote_scenario_summary_percentage %>% select(Player,str_c("Nb",nb_players)) %>% mutate(Loser_cote=round(100/!!as.name(str_c("Nb",nb_players)),2)) %>% select(Player,Loser_cote)%>% mutate(Loser_cote=ifelse(Loser_cote==Inf,nb_simulations,Loser_cote))%>% arrange(Loser_cote)

# Rigolo : Machin de dépassera pas 10pts/Machin aura 2x plus de points que machin
# Nouveau gagnant 
cote_new_winner<-cote_scenario_summary_percentage %>% select(Player,Nb1) %>% filter(!(Player %in% c("Aurélien", "Scal", "Sro", "Ludo", "Bao", "Clément"))) %>% summarise(cote=100/sum(Nb1))
# Nouveau looser 
cote_new_loser<-cote_scenario_summary_percentage %>% select(Player,str_c("Nb",nb_players)) %>% filter(!(Player %in% c("Heddy", "Johnny", "Yvan", "Hamdoune", "Benoit", "Alej","Courtot","Mathieu"))) %>% summarise(cote=100/sum(!!sym(str_c("Nb",nb_players))))
# Vix a remporté une journée
Vix_cot<-1/(Vix_first_total/nb_simulations)
# Heddy a marqué un point (autre que ceux)
# Bao finira devant Scal
Bao_above_scal_cote<-1/(Bao_above_scal/nb_simulations)
# Courtot ne perdra aucun point sur Wii
Courtot_cot<-1/(Courtot_only_first_W/nb_simulations)
# Carlino ne perdra aucun point sur N64
Carlino_cot<-1/(Carlino_only_first_N/nb_simulations)
# La decima pour Auré
cote_decima<-cote_scenario_summary_percentage %>% select(Player,Nb1) %>% mutate(Top1_cote=round(100/Nb1,2)) %>% select(Player,Top1_cote) %>% filter(Player=="Aurélien")
#Derniere journée inutile
cote_useless_last_J<-1/(useless_last_J/nb_simulations)

# Classement attendu
#greedy
cote_scenario_summary_percentage_to_find<-cote_scenario_summary_percentage
final_ranking<-data_frame(player=NA, rank=0)
for (joueur in 1:nb_players){
  pivot_temp<-pivot_longer(cote_scenario_summary_percentage_to_find, cols=starts_with("Nb"),names_to = "rank",values_to = "score") %>% 
    group_by(rank) %>%mutate(max_Score = max(score)) %>% 
    ungroup() %>%
    filter(max_Score == score)%>% arrange(desc(max_Score))
  
  final_ranking<-rbind(final_ranking,data_frame(player=as.character(pivot_temp[1,1]), rank=as.numeric(str_sub(pivot_temp[1,2],3,-1))))
  #print(pivot_temp[1,])
  cote_scenario_summary_percentage_to_find<-cote_scenario_summary_percentage_to_find %>% filter(Player!=as.character(pivot_temp[1,1])) %>% select(-as.character(pivot_temp[1,2]))
}
final_ranking<-final_ranking %>% drop_na()%>% rename(expected_rank=rank,Player=player) %>% arrange(expected_rank)

correct_match_cote<-left_join(cote_scenario,final_ranking ,by="Player") %>% 
  mutate(correct_match=(Rank==expected_rank)) %>% 
  group_by(IT) %>% summarise(correct_match=sum(correct_match)) %>% group_by(correct_match) %>% summarise(nb_correct_match=n()) %>%
  mutate(cote=1/(nb_correct_match/nb_simulations)) %>% select(-nb_correct_match)