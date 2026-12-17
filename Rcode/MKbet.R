library(dplyr)
library(tidyr)
library(readxl)
library(stringr)
library(ggplot2)
library(tidyverse)
library(ggrepel)

options(dplyr.summarise.inform = FALSE)

# Cote simulation -----
## Historique ----
# 2023
planning23 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2023.xlsx", sheet = "Planning"))
results23 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2023.xlsx", sheet = "Resultats_Elo"))
graph23 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2023.xlsx", sheet = "Resultats"))

planning23<-planning23 %>%pivot_longer(J1:J12,values_to = "Console", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))
results23<-results23 %>%pivot_longer(J1:J12,values_to = "Pts", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))
graph23<-graph23 %>%pivot_longer(J1:J12,values_to = "Pts", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))

results_def23<-full_join(planning23,results23) %>% mutate(Year="2023")

graph23<-full_join(planning23,graph23) %>% mutate(Year="2023")

final_ranking<-data.frame(rank=1:13,Player=c("Bao","Clément","Aurélien","Courtot","Scal","La Touz","Ludo","Sro","Carlino","Vix","Weibel","Loïc","Heddy"))

ordre_joueurs <- final_ranking %>%
  arrange(rank) %>%
  pull(Player)

# Calcul des points cumulés et du rang à chaque journée
classement <- graph23 %>%
  mutate(Player = factor(Player, levels = ordre_joueurs)) %>%
  group_by(Player) %>%
  arrange(J, .by_group = TRUE) %>%
  mutate(Pts_cumules = cumsum(Pts)) %>%
  ungroup() %>%
  group_by(J) %>%
  mutate(Rang = min_rank(desc(Pts_cumules))) %>%
  ungroup()

classement <- classement %>%
  group_by(J, Rang) %>%
  arrange(Player, .by_group = TRUE) %>%
  mutate(
    decalage = (row_number() - (n() + 1) / 2) * 0.03,
    Rang_affiche = Rang + decalage
  ) %>%
  ungroup()

derniere_journee <- max(classement$J, na.rm = TRUE)
rang_max <- max(classement$Rang, na.rm = TRUE)

# Palette de couleurs bien espacées (13 couleurs distinctes)
couleurs <- c(
  "#FF6B6B", "#4ECDC4", "#45B7D1", "#FFA07A", "#98D8C8",
  "#F7DC6F", "#BB8FCE", "#85C1E2", "#F8B88B", "#52C9A0",
  "#E8A0BF", "#A8D5BA", "#FFB6C1"
)

etiquettes <- classement %>%
  filter(J == derniere_journee) %>%
  mutate(Player = factor(Player, levels = ordre_joueurs)) %>%
  left_join(
    final_ranking %>% mutate(priorite = row_number()),
    by = c("Player" = "Player")
  ) %>%
  arrange(Rang, priorite) %>%
  group_by(Rang) %>%
  mutate(
    Rang_affiche = Rang + (row_number() - 1) * 0.2
  ) %>%
  ungroup()

# Assigner les couleurs selon priorite
etiquettes <- etiquettes %>%
  mutate(couleur = couleurs[priorite])

classement <- classement %>%
  left_join(
    final_ranking %>% mutate(priorite = row_number()),
    by = c("Player" = "Player")
  ) %>%
  mutate(couleur = couleurs[priorite])

ggplot(classement, aes(x = J, y = Rang_affiche, colour = couleur, group = Player)) +
  geom_line(linewidth = 1) +
  geom_text_repel(
    data = etiquettes,
    aes(y = Rang_affiche, label = Player, colour = couleur),
    nudge_x = 0.5,
    direction = "y",
    hjust = 0,
    box.padding = 0.1,
    point.padding = 0.1,
    min.segment.length = 0,
    max.overlaps = Inf,
    seed = 23,
    show.legend = FALSE
  ) +
  scale_colour_identity() +
  scale_x_continuous(
    breaks = sort(unique(classement$J)),
    limits = c(min(classement$J, na.rm = TRUE), derniere_journee + 3),
    expand = expansion(mult = c(0.01, 0.01))
  ) +
  scale_y_reverse(
    breaks = seq_len(rang_max),
    limits = c(rang_max + 0.5, 0.5)
  ) +
  labs(x = "Journée", y = "Classement") +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank()
  )





# 2024
planning24 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2024.xlsx", sheet = "Planning"))
results24 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2024.xlsx", sheet = "Resultats_Elo"))
graph24 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2024.xlsx", sheet = "Resultats"))

planning24<-planning24 %>%pivot_longer(J1:J9,values_to = "Console", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))
results24<-results24 %>%pivot_longer(J1:J9,values_to = "Pts", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))
graph24<-graph24 %>%pivot_longer(J1:J9,values_to = "Pts", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))

results_def24<-full_join(planning24,results24)%>% mutate(Year="2024")

results_def<-rbind(results_def23,results_def24)

results_def24<-full_join(planning24,graph24)%>% mutate(Year="2024")
graph24<-full_join(planning24,graph24) %>% mutate(Year="2023")

final_ranking<-data.frame(rank=1:9,Player=c("Scal","Clément","Sro","La Touz", "Bao", "Ludo","Courtot", "Aurélien","Heddy"))

ordre_joueurs <- final_ranking %>%
  arrange(rank) %>%
  pull(Player)

# Calcul des points cumulés et du rang à chaque journée
classement <- graph24 %>%
  mutate(Player = factor(Player, levels = ordre_joueurs)) %>%
  group_by(Player) %>%
  arrange(J, .by_group = TRUE) %>%
  mutate(Pts_cumules = cumsum(Pts)) %>%
  ungroup() %>%
  group_by(J) %>%
  mutate(Rang = min_rank(desc(Pts_cumules))) %>%
  ungroup()

classement <- classement %>%
  group_by(J, Rang) %>%
  arrange(Player, .by_group = TRUE) %>%
  mutate(
    decalage = (row_number() - (n() + 1) / 2) * 0.03,
    Rang_affiche = Rang + decalage
  ) %>%
  ungroup()

derniere_journee <- max(classement$J, na.rm = TRUE)
rang_max <- max(classement$Rang, na.rm = TRUE)

# Palette de couleurs bien espacées (9 couleurs distinctes)
couleurs <- c(
  "#FF6B6B", "#45B7D1", "#FFA07A", "#98D8C8",
  "#F7DC6F", "#BB8FCE", "#F8B88B",  "#A8D5BA", "#FFB6C1"
)

etiquettes <- classement %>%
  filter(J == derniere_journee) %>%
  mutate(Player = factor(Player, levels = ordre_joueurs)) %>%
  left_join(
    final_ranking %>% mutate(priorite = row_number()),
    by = c("Player" = "Player")
  ) %>%
  arrange(Rang, priorite) %>%
  group_by(Rang) %>%
  mutate(
    Rang_affiche = Rang + (row_number() - 1) * 0.2
  ) %>%
  ungroup()

# Assigner les couleurs selon priorite
etiquettes <- etiquettes %>%
  mutate(couleur = couleurs[priorite])

classement <- classement %>%
  left_join(
    final_ranking %>% mutate(priorite = row_number()),
    by = c("Player" = "Player")
  ) %>%
  mutate(couleur = couleurs[priorite])

ggplot(classement, aes(x = J, y = Rang_affiche, colour = couleur, group = Player)) +
  geom_line(linewidth = 1) +
  geom_text_repel(
    data = etiquettes,
    aes(y = Rang_affiche, label = Player, colour = couleur),
    nudge_x = 0.5,
    direction = "y",
    hjust = 0,
    box.padding = 0.1,
    point.padding = 0.1,
    min.segment.length = 0,
    max.overlaps = Inf,
    seed = 23,
    show.legend = FALSE
  ) +
  scale_colour_identity() +
  scale_x_continuous(
    breaks = sort(unique(classement$J)),
    limits = c(min(classement$J, na.rm = TRUE), derniere_journee + 3),
    expand = expansion(mult = c(0.01, 0.01))
  ) +
  scale_y_reverse(
    breaks = seq_len(rang_max),
    limits = c(rang_max + 0.5, 0.5)
  ) +
  labs(x = "Journée", y = "Classement") +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank()
  )




# 2025
planning25 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2025.xlsx", sheet = "Planning"))
results25 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2025.xlsx", sheet = "Resultats"))
graph25 <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2025.xlsx", sheet = "Resultats"))

planning25<-planning25 %>%pivot_longer(J1:J11,values_to = "Console", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))
results25<-results25 %>%pivot_longer(J1:J11,values_to = "Pts", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))
graph25<-graph25 %>%pivot_longer(J1:J11,values_to = "Pts", names_to = "J") %>% 
  mutate(J=as.numeric(str_replace(J,"J","")))

results_def25<-full_join(planning25,results25)%>% mutate(Year="2025")

results_def<-rbind(results_def,results_def25)

graph25<-full_join(planning25,graph25) %>% mutate(Year="2025")

final_ranking<-data.frame(rank=1:11,Player=c("Clément","Sro","La Touz", "Courtot", "Carlino", "Aurélien","Ludo","Bao","Scal", "Vix", "Mathieu"))

ordre_joueurs <- final_ranking %>%
  arrange(rank) %>%
  pull(Player)

# Calcul des points cumulés et du rang à chaque journée
classement <- graph25 %>%
  mutate(Player = factor(Player, levels = ordre_joueurs)) %>%
  group_by(Player) %>%
  arrange(J, .by_group = TRUE) %>%
  mutate(Pts_cumules = cumsum(Pts)) %>%
  ungroup() %>%
  group_by(J) %>%
  mutate(Rang = min_rank(desc(Pts_cumules))) %>%
  ungroup()

classement <- classement %>%
  group_by(J, Rang) %>%
  arrange(Player, .by_group = TRUE) %>%
  mutate(
    decalage = (row_number() - (n() + 1) / 2) * 0.03,
    Rang_affiche = Rang + decalage
  ) %>%
  ungroup()

derniere_journee <- max(classement$J, na.rm = TRUE)
rang_max <- max(classement$Rang, na.rm = TRUE)

# Palette de couleurs bien espacées (11 couleurs distinctes)
couleurs <- c(
  "#FF6B6B", "#4ECDC4", "#45B7D1", "#FFA07A", "#98D8C8",
  "#F7DC6F", "#BB8FCE", "#F8B88B",
  "#E8A0BF", "#A8D5BA", "#FFB6C1"
)

etiquettes <- classement %>%
  filter(J == derniere_journee) %>%
  mutate(Player = factor(Player, levels = ordre_joueurs)) %>%
  left_join(
    final_ranking %>% mutate(priorite = row_number()),
    by = c("Player" = "Player")
  ) %>%
  arrange(Rang, priorite) %>%
  group_by(Rang) %>%
  mutate(
    Rang_affiche = Rang + (row_number() - 1) * 0.2
  ) %>%
  ungroup()

# Assigner les couleurs selon priorite
etiquettes <- etiquettes %>%
  mutate(couleur = couleurs[priorite])

classement <- classement %>%
  left_join(
    final_ranking %>% mutate(priorite = row_number()),
    by = c("Player" = "Player")
  ) %>%
  mutate(couleur = couleurs[priorite])

ggplot(classement, aes(x = J, y = Rang_affiche, colour = couleur, group = Player)) +
  geom_line(linewidth = 1) +
  geom_text_repel(
    data = etiquettes,
    aes(y = Rang_affiche, label = Player, colour = couleur),
    nudge_x = 0.5,
    direction = "y",
    hjust = 0,
    box.padding = 0.1,
    point.padding = 0.1,
    min.segment.length = 0,
    max.overlaps = Inf,
    seed = 23,
    show.legend = FALSE
  ) +
  scale_colour_identity() +
  scale_x_continuous(
    breaks = sort(unique(classement$J)),
    limits = c(min(classement$J, na.rm = TRUE), derniere_journee + 3),
    expand = expansion(mult = c(0.01, 0.01))
  ) +
  scale_y_reverse(
    breaks = seq_len(rang_max),
    limits = c(rang_max + 0.5, 0.5)
  ) +
  labs(x = "Journée", y = "Classement") +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank()
  )



## Win Probability --------
### Global ---
df_for_Win_P<-results_def %>% select(Year,Player,J,Console,Pts)
players_list<-unique(df_for_Win_P$Player)
confrontation_DF<-cbind(expand.grid(players_list,players_list),data.frame(W_Proba=NA)) %>% rename(P1=Var1,P2=Var2) %>% mutate(nb=0)

for (i in players_list){
  for (j in players_list){
    if (i!=j){
      df_temp_J1<-df_for_Win_P %>% filter(Player == i)
      df_temp_J2<-df_for_Win_P %>% filter(Player == j)
      df_commun<-inner_join(df_temp_J1,df_temp_J2,by=c("J","Console","Year")) %>% 
        mutate(results=ifelse(Pts.x>Pts.y,1,
                              ifelse(Pts.x<Pts.y,0,0.5)))
      confrontation_DF$W_Proba[which(confrontation_DF$P1==i&confrontation_DF$P2==j)]=mean(df_commun$results)
      confrontation_DF$nb[which(confrontation_DF$P1==i&confrontation_DF$P2==j)]=nrow(df_commun)
      # }else{
      #   confrontation_DF$W_Proba[which(confrontation_DF$P1==i&confrontation_DF$P2==j)]=NA
    }
  }
}
confrontation_Matrix<-confrontation_DF %>% select(-nb) %>% pivot_wider(names_from = P2,values_from = W_Proba)

## Per Console ----
df_for_Win_P<-results_def %>% select(Year,Player,J,Console,Pts)
players_list<-unique(df_for_Win_P$Player)
console_list<-unique(df_for_Win_P$Console)
confrontation_DF_per_C<-cbind(expand.grid(players_list,players_list,console_list),data.frame(W_Proba=NA)) %>% rename(P1=Var1,P2=Var2,Console=Var3)%>% mutate(nb=0)

for (i in players_list){
  for (j in players_list){
    if (i!=j){
      df_temp_J1<-df_for_Win_P %>% filter(Player == i)
      df_temp_J2<-df_for_Win_P %>% filter(Player == j)
      df_commun<-inner_join(df_temp_J1,df_temp_J2,by=c("J","Console","Year")) %>% 
        mutate(results=ifelse(Pts.x>Pts.y,1,
                              ifelse(Pts.x<Pts.y,0,0.5)))
      df_commun <-df_commun%>% group_by(Player.x,Player.y,Console) %>% summarise(results=mean(results),nb=n())
      for (k in 1:nrow(df_commun)){
        confrontation_DF_per_C$W_Proba[which(confrontation_DF_per_C$P1==i&confrontation_DF_per_C$P2==j&confrontation_DF_per_C$Console==df_commun$Console[k])]=df_commun$results[k]
        confrontation_DF_per_C$nb[which(confrontation_DF_per_C$P1==i&confrontation_DF_per_C$P2==j&confrontation_DF_per_C$Console==df_commun$Console[k])]=df_commun$nb[k]
      }
      
      # }else{
      #   confrontation_DF$W_Proba[which(confrontation_DF$P1==i&confrontation_DF$P2==j)]=NA
    }
  }
}
confrontation_Matrix_per_C<-confrontation_DF_per_C %>% select(-nb) %>% pivot_wider(names_from = P2,values_from = W_Proba)
mean_performance_per_C<-confrontation_Matrix_per_C %>%
  mutate(probMean = rowMeans(select(., -(P1:Console)), na.rm = TRUE)) %>% 
  select(P1,Console,probMean) #Moyenne de proportion : a améliorer?

# Ajout d'autres participants ----
## Calcul des performance pour les nouveaux arrivants sur une console

newN=rbind(data.frame(P1="Johnny",pts=3, ptsPossible=6),
           data.frame(P1="Clément",pts=8.5, ptsPossible=8.5),
           data.frame(P1="Benoit",pts=1, ptsPossible=9),
           data.frame(P1="Bimbos",pts=5, ptsPossible=8),
           data.frame(P1="Hamdoune",pts=2, ptsPossible=7),
           data.frame(P1="Aubin",pts=3, ptsPossible=8),
           data.frame(P1="Yvan",pts=2, ptsPossible=6),
           data.frame(P1="Vix",pts=4, ptsPossible=9),
           data.frame(P1="Weibel",pts=3, ptsPossible=9),
           data.frame(P1="Loic",pts=4, ptsPossible=12),
           data.frame(P1="Heddy",pts=1, ptsPossible=9),
           data.frame(P1="Mathieu",pts=0, ptsPossible=9)
            ) %>% 
  summarise(ratio=sum(pts)/sum(ptsPossible)) %>% as.numeric()

newG=rbind(data.frame(P1="Alex",pts=0, ptsPossible=6),
           data.frame(P1="Wanack",pts=4, ptsPossible=12),
           data.frame(P1="Johnny",pts=2, ptsPossible=6),
           data.frame(P1="Benoit",pts=1, ptsPossible=9),
           data.frame(P1="Bimbos",pts=1.5, ptsPossible=8.5),
           data.frame(P1="Hamdoune",pts=1.5, ptsPossible=7.5),
           data.frame(P1="Aubin",pts=6, ptsPossible=8),
           data.frame(P1="Yvan",pts=1, ptsPossible=6),
           data.frame(P1="Loic",pts=3, ptsPossible=6),
           data.frame(P1="Heddy",pts=1, ptsPossible=9),
           data.frame(P1="Mathieu",pts=2, ptsPossible=6)
) %>% 
  summarise(ratio=sum(pts)/sum(ptsPossible)) %>% as.numeric()

newD=data.frame(P1="Mathieu",pts=4, ptsPossible=9)%>% 
  summarise(ratio=sum(pts)/sum(ptsPossible)) %>% as.numeric()


newW=rbind(data.frame(P1="Johnny",pts=1, ptsPossible=6),
           data.frame(P1="Clément",pts=10.5, ptsPossible=11.5),
           data.frame(P1="Benoit",pts=5.5, ptsPossible=8.5),
           data.frame(P1="Bimbos",pts=4, ptsPossible=8),
           data.frame(P1="Hamdoune",pts=1, ptsPossible=8),
           data.frame(P1="Aubin",pts=6, ptsPossible=8),
           data.frame(P1="Yvan",pts=2, ptsPossible=6),
           data.frame(P1="Vix",pts=6, ptsPossible=12),
           data.frame(P1="Weibel",pts=3, ptsPossible=12),
           data.frame(P1="Loic",pts=4, ptsPossible=9),
           data.frame(P1="Heddy",pts=5, ptsPossible=9),
           data.frame(P1="Mathieu",pts=3, ptsPossible=9)
)%>% 
  summarise(ratio=sum(pts)/sum(ptsPossible)) %>% as.numeric()

# Inférence cote DS

codeDS_model_df<-rbind(data.frame(P1="Aurélien", N=75.1, G=70.8, D=77.3, W=70),
                       data.frame(P1="Sro", N=35.8, G=81.2, D=72.2, W=65.1),
                       data.frame(P1="Scal", N=34.3, G=71.9, D=52.4, W=52.4),
                       data.frame(P1="Bao", N=74.6, G=76.1, D=43.8, W=44.2),
                       data.frame(P1="La Touz", N=80.4, G=67.1, D=59.1, W=43.8),
                       data.frame(P1="Courtot", N=23.7, G=27.2, D=85.7, W=81),
                       data.frame(P1="Carlino", N=64.2, G=22.3, D=58.3, W=51.2),
                       data.frame(P1="Ludo", N=79.2, G=48.9, D=40.9, W=55.4),
                       data.frame(P1="Clément", N=71.1, G=74.4, D=78.9, W=92),
                       data.frame(P1="Vix", N=33.3, G=22.2, D=58.3, W=42.9),
                       data.frame(P1="Weibel", N=33.3, G=33.3, D=66.7, W=25),
                       data.frame(P1="Heddy", N=6.7, G=7.7, D=33.3, W=45.5),
                       data.frame(P1="Loic", N=33.3, G=50, D=33.3, W=44.4),
                       data.frame(P1="Mathieu", N=0, G=33.3, D=44.4, W=33.3)
)
model_ds_temp<-lm(D~0+N+G+W,data=codeDS_model_df)
step(model_ds_temp)
model_ds<-lm(D~0+W,data=codeDS_model_df)

# Nouvelle Côte
mean_performance_per_C<-rbind(mean_performance_per_C,
  data.frame(P1=rep("Johnny",4),Console=c("N","G","D","W"),probMean=c(0.351,0.287,model_ds$coefficients*0.307,0.307)),
  data.frame(P1=rep("Janssen",4),Console=c("N","G","D","W"),probMean=c(newN,0.54,newD,newW)),
  data.frame(P1=rep("La Cave",4),Console=c("N","G","D","W"),probMean=c(0.389,0.222,model_ds$coefficients*0.429,0.429)),
  data.frame(P1=rep("Alej",4),Console=c("N","G","D","W"),probMean=c(0.222,0.222,model_ds$coefficients*0.167,0.167)),
  data.frame(P1=rep("Hamdoune",4),Console=c("N","G","D","W"),probMean=c(0.161,0.125,model_ds$coefficients*0.152,0.152)),
  data.frame(P1=rep("Wanack",4),Console=c("N","G","D","W"),probMean=c(0.389,0.444,model_ds$coefficients*0.667,0.667)),
  data.frame(P1=rep("Alex",4),Console=c("N","G","D","W"),probMean=c(0.417,0,model_ds$coefficients*0.917,0.917)),
  data.frame(P1=rep("Stéphane",4),Console=c("N","G","D","W"),probMean=c(newN,newG,newD,newW)),
  data.frame(P1=rep("Yvan",4),Console=c("N","G","D","W"),probMean=c(0.333,0.167,model_ds$coefficients*0,0)),
  data.frame(P1=rep("Le Gold",4),Console=c("N","G","D","W"),probMean=c(newN,newG,newD,newW)),
  data.frame(P1=rep("Benoit",4),Console=c("N","G","D","W"),probMean=c(0.111,0.111,model_ds$coefficients*0.65,0.65)),
  data.frame(P1=rep("Aubin",4),Console=c("N","G","D","W"),probMean=c(0.375,0.75,model_ds$coefficients*0.75,0.75)),
  data.frame(P1=rep("Fab",4),Console=c("N","G","D","W"),probMean=c(newN,newG,newD,newW)),
  data.frame(P1=rep("Yann",4),Console=c("N","G","D","W"),probMean=c(newN,newG,newD,newW)),
  data.frame(P1=rep("NouveauJoueur",4),Console=c("N","G","D","W"),probMean=c(newN,newG,newD,newW))
)
# Ajout performance Gamecube pré 2012
mean_performance_per_C[mean_performance_per_C$P1=="Yann"&mean_performance_per_C$Console=="G",]['probMean']=(0+2+0+0+1+0+0+0+2+0)/20 #2011
mean_performance_per_C[mean_performance_per_C$P1=="Fab"&mean_performance_per_C$Console=="G",]['probMean']=(2+1+2+0+0.5+2+1+2+0+1)/21 #2012
# Ajout performance Gamecube 2009
#mean_performance_per_C[mean_performance_per_C$P1=="Le Gold"&mean_performance_per_C$Console=="G",]['probMean'] Dernier en 2009 donc moins bon mean que tous => apporte rien car > valeur défaut
mean_performance_per_C[mean_performance_per_C$P1=="Stéphane"&mean_performance_per_C$Console=="G",]['probMean']=mean(c((1+2+2+2+2+2+3+3+2+2)/28,
                               (1+0+0+1+0.5+1+0+0+1+2)/20))#mean (Perf Auré et Courtot) l'année d'après. Car il était entre Auré et Courtot en 2009

other_players_list<-anti_join(data.frame(P1=as.character(unique(mean_performance_per_C$P1))),data.frame(P1=players_list)) %>% pull(P1)
total_players_list<-c(as.character(players_list),other_players_list)

confrontation_DF_per_C_temp<-expand.grid(total_players_list,total_players_list,console_list) %>% rename(P1=Var1,P2=Var2,Console=Var3)

confrontation_DF_per_C_mod<-left_join(confrontation_DF_per_C_temp,confrontation_DF_per_C)
players_list<-unique(mean_performance_per_C$P1)
for (i in total_players_list){
  for (j in total_players_list){
    for (k in console_list){
      if (i!=j){
        if (is.na(confrontation_DF_per_C_mod$W_Proba[which(confrontation_DF_per_C_mod$P1==i&confrontation_DF_per_C_mod$P2==j&confrontation_DF_per_C_mod$Console==k)])){
          print("############################")
          print(str_c(i, " vs ",j," console=", k))
          print(str_c("confrontation_DF=",confrontation_DF$W_Proba[which(confrontation_DF$P1==i&confrontation_DF$P2==j)]))
          print(str_c("mean_performance_per_C_i=",mean_performance_per_C$probMean[which(mean_performance_per_C$P1==i&mean_performance_per_C$Console==k)]))
          print(str_c("mean_performance_per_C_j=",mean_performance_per_C$probMean[which(mean_performance_per_C$P1==j&mean_performance_per_C$Console==k)]))
          confrontation_DF_per_C_mod$W_Proba[which(confrontation_DF_per_C_mod$P1==i&confrontation_DF_per_C_mod$P2==j&confrontation_DF_per_C_mod$Console==k)]=# a travailler
            mean(c(confrontation_DF$W_Proba[which(confrontation_DF$P1==i&confrontation_DF$P2==j)],
                   mean_performance_per_C$probMean[which(mean_performance_per_C$P1==i&mean_performance_per_C$Console==k)]/(mean_performance_per_C$probMean[which(mean_performance_per_C$P1==i&mean_performance_per_C$Console==k)]+
                                                                                                                             mean_performance_per_C$probMean[which(mean_performance_per_C$P1==j&mean_performance_per_C$Console==k)])),na.rm=T)
          
          # On gère le cas ou les proba sont à 0 pour les deux sur la console 
          if (confrontation_DF_per_C_mod$W_Proba[which(confrontation_DF_per_C_mod$P1==i&confrontation_DF_per_C_mod$P2==j&confrontation_DF_per_C_mod$Console==k)]=="NaN"){
            confrontation_DF_per_C_mod$W_Proba[which(confrontation_DF_per_C_mod$P1==i&confrontation_DF_per_C_mod$P2==j&confrontation_DF_per_C_mod$Console==k)]=# a travailler
              mean(c(confrontation_DF$W_Proba[which(confrontation_DF$P1==i&confrontation_DF$P2==j)],
                     0.5))
            
          }
          print(str_c("Final_prob=",confrontation_DF_per_C_mod$W_Proba[which(confrontation_DF_per_C_mod$P1==i&confrontation_DF_per_C_mod$P2==j&confrontation_DF_per_C_mod$Console==k)]))
          print("############################")
        }
      }
    }
  }
}
confrontation_DF_per_C_mod<-confrontation_DF_per_C_mod %>% mutate(nb=ifelse(is.na(nb),0,nb))


confrontation_DF_per_C_mod<-confrontation_DF_per_C_mod %>% 
  drop_na() %>% 
  rowwise() %>% 
  mutate(W_Proba=min(0.9,W_Proba)) %>% # on évite les proba de 1 # METTRE IC PLUTOT ? binom.test(4,4) (pas assez de données) 
  mutate(W_Proba=max(0.1,W_Proba)) %>% # on évite les proba de 0
  mutate(confront_key=0) %>% select(-nb) %>% 
  select(confront_key, everything())

# Créer une liste de dataframes avec j de 1 à nb_J_max
nb_J_max=12
confrontation_DF_per_C_mod_key <- confrontation_DF_per_C_mod %>% mutate(J=1)

for (j in 2:nb_J_max){
  confrontation_DF_per_C_mod_key<-rbind(confrontation_DF_per_C_mod_key,confrontation_DF_per_C_mod %>% mutate(J=j))
}

confrontation_DF_per_C_mod_key<-confrontation_DF_per_C_mod_key %>% select(confront_key,J,everything())

confront_index<-1
for (line in 1:nrow(confrontation_DF_per_C_mod_key)){
  if (confrontation_DF_per_C_mod_key$confront_key[line]==0){
    P1<-confrontation_DF_per_C_mod_key$P1[line]
    P2<-confrontation_DF_per_C_mod_key$P2[line]
    Console<-confrontation_DF_per_C_mod_key$Console[line]
    J<-confrontation_DF_per_C_mod_key$J[line]
    index_same_confront<-which(confrontation_DF_per_C_mod_key$P1==P2&confrontation_DF_per_C_mod_key$P2==P1&confrontation_DF_per_C_mod_key$Console==Console&confrontation_DF_per_C_mod_key$J==J)
    confrontation_DF_per_C_mod_key$confront_key[line]=confront_index
    confrontation_DF_per_C_mod_key$confront_key[index_same_confront]=confront_index
    confront_index<-confront_index+1
  }
}

save(confrontation_DF_per_C_mod_key,confrontation_DF_per_C_mod, file="~/Divers/Mario Kart/Mario Kart/Rcode/data/confrontation.RData")

# Debut de l'appel ----
#library(gtools)
players_input<-c("Aurélien","Mathieu","Scal","La Touz","Ludo","Sro","Bao","Carlino","Clément","Hamdoune", "Stéphane","Courtot")# 
players_input<-sort(players_input)
nb_players<-length(players_input)

# confrontation_DF_per_C_mod %>% filter(P1=="Bao") %>% 
#   filter(P2 %in% players_input) %>% 
#   View()

load("~/Divers/Mario Kart/Mario Kart/Rcode/data/confrontation.RData")

confrontation_DF_per_C_mod_key_short<-confrontation_DF_per_C_mod_key %>% 
  filter(P1 %in% players_input) %>% 
  filter(P2 %in% players_input)

## Lire tableau ----
#planning <- as.data.frame(read_excel("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Resultats_complet_2024.xlsx", sheet = "Planning"))

if (nb_players==7){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim7joueurs_4consoles_12journee_4_6_3_3_nb_confront_same_c_3_obj_stay_8_nb_four_on_same_console_2_no_same_nb_4_5_7.txt", quote="\"", comment.char="")
}else if (nb_players==8){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim8joueurs_4consoles_12journee_4_6_3_3_nb_confront_same_c_2_obj_stay_8.txt", quote="\"", comment.char="")
}else if(nb_players==9){
  nb_J<-9
  #list_of_permutation_players<-permutations(n=length(players_input), r=length(players_input), v=players_input) 
  #nb_possible_permut<-nrow(list_of_permutation_players)
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim9joueurs_4consoles_9journee_2_3_2_3_nb_confront_same_c_1_obj_stay_4.txt", quote="\"", comment.char="")
}else if(nb_players==10){
  nb_J<-10
  #list_of_permutation_players<-permutations(n=length(players_input), r=length(players_input), v=players_input) 
  #nb_possible_permut<-nrow(list_of_permutation_players)
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim10joueurs_4consoles_10journee_1_4_2_3_nb_confront_same_c_2_obj_stay_3_nb_four_on_same_console_0_same_nb_4.txt", quote="\"", comment.char="")
}else if (nb_players==11){
  nb_J<-11
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim11joueurs_4consoles_11journee_1_5_2_3_nb_confront_same_c_2_obj_stay_4_nb_four_on_same_console_2_same_nb_3.txt", quote="\"", comment.char="")
}else if (nb_players==12){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim12joueurs_4consoles_12journee_2_5_3_3_nb_confront_same_c_2_obj_stay_2.txt", quote="\"", comment.char="")
}
planning<-cbind(data.frame(Player=players_input),as.data.frame(planning)[1:nb_players,]) %>% mutate(across(everything(),~str_replace_all(.x,pattern = "1","N"))) %>% 
  mutate(across(everything(),~str_replace_all(.x,pattern = "2","G"))) %>% 
  mutate(across(everything(),~str_replace_all(.x,pattern = "3","D"))) %>% 
  mutate(across(everything(),~str_replace_all(.x,pattern = "4","W"))) 
names(planning)<-str_replace(names(planning),"V","J")



## Simulation ----
#library(profvis)
#profvis({})
cote_scenario<-data.frame(Player=NA,IT=NA,Rank=NA) %>% drop_na()
nb_simulations=100000
#scenario_drawn<-round(runif(nb_simulations,1,nb_possible_permut))
#scenario_drawn<-sample(1:nb_possible_permut,nb_simulations,replace = TRUE)
liste_results <- vector("list", nb_simulations)

Vix_first_total<-0
Hamdoune_first_total<-0
Mathieu_first_total<-0
M_and_H_no_first_total<-0
Courtot_only_first_W<-0
Carlino_only_first_N<-0
Heddy_1pt<-0
Hamdoune_1pt<-0
Bao_above_scal<-0
useless_last_J<-0


t1=proc.time()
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
  
  if ("Courtot" %in% players_input){
    Courtot_only_first_W<-Courtot_only_first_W+sum(all(results_temp %>% filter(P1=="Courtot",Console=="W") %>% pull(Pts)>0.9))
  }
  
  if ("Carlino" %in% players_input){
    Carlino_only_first_N<-Carlino_only_first_N+sum(all(results_temp %>% filter(P1=="Carlino",Console=="N") %>% pull(Pts)>0.9))
  }
  if ("Heddy" %in% players_input){
    Heddy_1pt<-Heddy_1pt+sum(sum(results_temp %>% filter(P1=="Heddy") %>% pull(Pts)>0.9)>1)
  }
  if ("Hamdoune" %in% players_input){
    Hamdoune_1pt<-Hamdoune_1pt+sum(sum(results_temp %>% filter(P1=="Hamdoune") %>% pull(Pts)>0.9)>1)
  }
  
  results_def<-results_temp %>% group_by(P1,J) %>% summarise(Total=sum(Pts),nb_player=n(),nb_first=(Total==n()),.groups = "drop")%>% arrange(desc(Total)) %>% 
    mutate(Total=ifelse(nb_player==2,Total+1,Total))
  
  ####
  if ("Vix" %in% players_input){
    Vix_first<-results_def %>%
      filter(P1=="Vix") %>%
      filter(Total==3) %>% nrow()
    
    Vix_first_total<-Vix_first_total+min(Vix_first,1)
  }
  ####
  if ("Hamdoune" %in% players_input){
    Hamdoune_first<-results_def %>%
      filter(P1=="Hamdoune") %>%
      filter(Total==3) %>% nrow()
    
    Hamdoune_first_total<-Hamdoune_first_total+min(Hamdoune_first,1)
  }
  ####
  if ("Mathieu" %in% players_input){
    Mathieu_first<-results_def %>%
      filter(P1=="Mathieu") %>%
      filter(Total==3) %>% nrow()
    
    Mathieu_first_total<-Mathieu_first_total+min(Mathieu_first,1)
  }

  ####
  if ("Mathieu" %in% players_input&"Hamdoune" %in% players_input){
    M_and_H_no_first_total<-M_and_H_no_first_total+sum(Mathieu_first+Hamdoune_first<1)
  }
  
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
  # Vix_nb_first_total<-Vix_nb_first_total+min(results_def %>% filter(P1=="Vix") %>% pull(nb_first),1)
  # ####
  # Hamdoune_nb_first_total<-Hamdoune_nb_first_total+min(results_def %>% filter(P1=="Hamdoune") %>% pull(nb_first),1)
  # ####
  # Mathieu_nb_first_total<-Mathieu_nb_first_total+min(results_def %>% filter(P1=="Mathieu") %>% pull(nb_first),1)
  # ####
  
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
  if ("Bao" %in% players_input & "Scal" %in% players_input ){
    Bao_above_scal<-Bao_above_scal+sum(which(results_def$P1=="Bao")<which(results_def$P1=="Scal"))
  }
  ####
  
  #print(results%>% arrange(desc(Total))  %>% select(P1, Total)%>% top_n(8))
  results_fin<-results_def %>% mutate(Rank=rank(Total,ties.method = "last"))# gérer les ties avec le nombre de premières places
  results_fin<-left_join(data.frame(P1=players_input),results_fin,by="P1")
  
  #print(sum(results_fin$Total))
  
  results<-results_fin %>% select(-Total,-nb_first) %>% mutate(IT=str_c("IT",s)) %>% select(P1,IT,Rank) %>% mutate(Rank=nrow(results_fin)+1-Rank) %>% rename(Player=P1)
  #cote_scenario<- rbind(cote_scenario,results)
  liste_results[[s]] <- results # on remplace pour gagner du temps
  
  
  
  if (floor(s/1000)==s/1000){
    print(str_c("Scenario ",s," ###################"))
    gc()
    # cote_scenario_summary<-data.frame(Player=players_input)
    # 
    # for (nb in 1:(nb_players)){
    #   cote_scenario_summary <-cote_scenario_summary %>% mutate("Nb{nb}" :=0)
    # }
    # 
    # for (i in 1:nrow(cote_scenario_summary)){
    #   cote_scenario_summary_per_player<-cote_scenario %>% filter(Player==players_input[i]) %>% 
    #     group_by(Rank) %>% 
    #     summarise(nb=n())
    #   for (j in 1:nrow(cote_scenario_summary_per_player)){
    #     cote_scenario_summary[i,cote_scenario_summary_per_player$Rank[j]+1]<-cote_scenario_summary_per_player$nb[j]
    #   }
    # }
    cote_scenario_tmp <- bind_rows(liste_results[1:s])
    
    cote_scenario_summary <- cote_scenario_tmp %>%
      count(Player, Rank) %>%
      tidyr::pivot_wider(names_from = Rank, values_from = n,
                         names_prefix = "Nb", values_fill = 0)
    
    nb_simu<-s
    cote_scenario_summary_percentage<-cote_scenario_summary %>% mutate(across(starts_with("Nb"),~round(.x/nb_simu*100,2)))
    
    #print(cote_scenario_summary)
    print(cote_scenario_summary_percentage)
    
    t2<-proc.time()
    duration=(t2-t1)[3]
    print("###################################")
    print(str_c("Duration=", round(duration,2),"s"))
    print("###################################")
    t1<-proc.time()
    if (floor(s/10000)==s/10000){
      save(cote_scenario,cote_scenario_summary,cote_scenario_summary_percentage,file=str_c("C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/Planning/cote_scenario_nb_players_",nb_players,"nb_simu_",nb_simulations,".RDATA"))
    }
  }
}  
print("ON MERGE")
cote_scenario <- bind_rows(liste_results)

# CORRIGER CERTAINES COTE?
# Multi varié pour classement d'un groupe
# Ajout 

# Générer les paris
# Vainqueur
cote_winner<-cote_scenario_summary_percentage %>% select(Player,Nb1) %>% mutate(Top1_cote=round(100/Nb1,2)) %>% select(Player,Top1_cote) %>% mutate(Top1_cote=ifelse(Top1_cote==Inf,2*nb_simulations,Top1_cote)) %>% arrange(Top1_cote)
# Top 3
cote_top3<-cote_scenario_summary_percentage %>% select(Player,Nb1:Nb3) %>% mutate(Top3_cote=round(100/(Nb1+Nb2+Nb3),2))%>% select(Player,Top3_cote)%>% mutate(Top3_cote=ifelse(Top3_cote==Inf,2*nb_simulations,Top3_cote))%>% arrange(Top3_cote)
# Bottom 3
cote_bottom3<-cote_scenario_summary_percentage %>% select(Player,str_c("Nb",nb_players-2):str_c("Nb",nb_players)) %>% mutate(Bottom3_cote=round(100/(!!as.name(str_c("Nb",nb_players))+!!as.name(str_c("Nb",nb_players-1))+!!as.name(str_c("Nb",nb_players-2))),2))%>% select(Player,Bottom3_cote)%>% mutate(Bottom3_cote=ifelse(Bottom3_cote==Inf,2*nb_simulations,Bottom3_cote))%>% arrange(Bottom3_cote)
# Dernier
cote_loser<-cote_scenario_summary_percentage %>% select(Player,str_c("Nb",nb_players)) %>% mutate(Loser_cote=round(100/!!as.name(str_c("Nb",nb_players)),2)) %>% select(Player,Loser_cote)%>% mutate(Loser_cote=ifelse(Loser_cote==Inf,2*nb_simulations,Loser_cote))%>% arrange(Loser_cote)

## Rigolo : Machin de dépassera pas 10pts/Machin aura 2x plus de points que machin 
# Nouveau gagnant 
cote_new_winner<-cote_scenario_summary_percentage %>% select(Player,Nb1) %>% filter(!(Player %in% c("Aurélien", "Scal", "Sro", "Ludo", "Bao", "Clément","Janssen"))) %>% summarise(cote=100/sum(Nb1))
# Nouveau looser 
cote_new_loser<-cote_scenario_summary_percentage %>% select(Player,str_c("Nb",nb_players)) %>% filter(!(Player %in% c("Heddy", "Johnny", "Yvan", "Hamdoune", "Benoit", "Alej","Courtot","Mathieu","Vix", "Goutte", "Carlino", "Le Gold"))) %>% summarise(cote=100/sum(!!sym(str_c("Nb",nb_players))))
# Vix a remporté une journée
Vix_cot<-1/(Vix_first_total/nb_simulations)
# Hamdoune a remporté une journée
Hamdoune_cot<-1/(Hamdoune_first_total/nb_simulations)
# Mathieu a remporté une journée
Mathieu_cot<-1/(Mathieu_first_total/nb_simulations)
# Ni Hamdoune ni Mathieu n'a remporté une journée
M_and_H_cot<-1/(M_and_H_no_first_total/nb_simulations)
# Bao finira devant Scal
Bao_above_scal_cote<-1/(Bao_above_scal/nb_simulations)
# Courtot ne perdra aucun point sur Wii
Courtot_cot<-1/(Courtot_only_first_W/nb_simulations)
# Carlino ne perdra aucun point sur N64
Carlino_cot<-1/(Carlino_only_first_N/nb_simulations)
# Heddy marquera au moins un point
Heddy_1pt_cot<-1/(Heddy_1pt/nb_simulations)
# Hamdoune marquera au moins un point
Hamdoune_1pt_cot<-1/(Hamdoune_1pt/nb_simulations)
# La decima pour Auré
cote_decima<-cote_scenario_summary_percentage %>% select(Player,Nb1) %>% mutate(Top1_cote=round(100/Nb1,2)) %>% select(Player,Top1_cote) %>% filter(Player=="Aurélien")
#Derniere journée inutile
cote_useless_last_J<-1/(useless_last_J/nb_simulations)

## Classement attendu -----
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

#Empirique
classements_freq <- cote_scenario %>%
  arrange(IT, Rank) %>%
  group_by(IT) %>%
  summarise(Classement = paste(Player, collapse = ", "), .groups = "drop") %>%
  count(Classement, name = "N", sort = TRUE) %>%
  mutate(Pourcentage = round(100 * N / sum(N), 2))



correct_match_cote<-left_join(cote_scenario,final_ranking ,by="Player") %>% 
  mutate(correct_match=(Rank==expected_rank)) %>% 
  group_by(IT) %>% summarise(correct_match=sum(correct_match)) %>% group_by(correct_match) %>% summarise(nb_correct_match=n()) %>%
  mutate(cote=1/(nb_correct_match/nb_simulations)) %>% select(-nb_correct_match)
if (nrow(correct_match_cote)<nb_players+1){
  all_combination<-data.frame(correct_match=0:nb_players,cote=2*nb_simulations)
  all_combination_compl<-anti_join(all_combination,correct_match_cote,by="correct_match")
}
correct_match_cote<-rbind(correct_match_cote,all_combination_compl) %>% 
  mutate(cote=round(cote,2)) %>% 
  arrange(correct_match)

          
# New Podium
podium_historic<-rbind(data.frame(P1="Aurélien", P2="Sro", P3="Adao"),
                       data.frame(P1="Aurélien", P2="Janssen", P3="Sro"),
                       data.frame(P1="Clément", P2="Sro", P3="Aurélien"),
                       data.frame(P1="Janssen", P2="Sro", P3="Aurélien"),
                       data.frame(P1="Bao", P2="Sro", P3="Aurélien"),#2009
                       data.frame(P1="Sro", P2="Aurélien", P3="La Touz"),#2010
                       data.frame(P1="Sro", P2="Aurélien", P3="Scal"),
                       data.frame(P1="Aurélien", P2="Bao", P3="Ludo"),#2012
                       data.frame(P1="Aurélien", P2="La Touz", P3="Ludo"),#2013
                       data.frame(P1="Aurélien", P2="Clément", P3="Bao"),#2014
                       data.frame(P1="Ludo", P2="la Touz", P3="Clément"),#2015
                       data.frame(P1="Aurélien", P2="La Touz", P3="Scal"),#2016
                       data.frame(P1="Aurélien", P2="Sro", P3="Bao"),
                       data.frame(P1="Aurélien", P2="Ludo", P3="La Touz"),#2018
                       data.frame(P1="Scal", P2="Bao", P3="Ludo"),#2019
                       data.frame(P1="Bao", P2="Sro", P3="Aurélien"),#2022
                       data.frame(P1="Bao", P2="Clément", P3="Aurélien"),#2023
                       data.frame(P1="Scal", P2="Clément", P3="Sro"),#2024
                       data.frame(P1="Clément", P2="Sro", P3="La Touz") #2025
                       
)

# Générer les requetes sql ----
year<-2026
## TOP 1 ----
bet_id=1
# Ordre pour chaque joueur (par exemple, basé sur l'ordre dans le data frame)
cote_winner$ordre <- seq_len(nrow(cote_winner))
# Créer le texte SQL pour chaque option
sql_options <- sapply(1:nrow(cote_winner), function(i) {
  sprintf(str_c("(@pari",year,"_1_id, '%s', %.2f, FALSE, %d)"), 
          cote_winner$Player[i], 
          cote_winner$Top1_cote[i], 
          cote_winner$ordre[i])
})
# Construire la requête complète
sql_script <- c(
  "INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va remporter le tournoi ?', FALSE);",
  "SET @pari2026_1_id = LAST_INSERT_ID();",
  "",
  "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
  paste(sql_options, collapse = ",\n")
  ,";"
)
# Écrire le script SQL dans un fichier texte sans guillemets
writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_TOP1.txt")

## TOP 3 ----
bet_id=2
# Ordre pour chaque joueur (par exemple, basé sur l'ordre dans le data frame)
cote_top3$ordre <- seq_len(nrow(cote_top3))
# Créer le texte SQL pour chaque option
sql_options <- sapply(1:nrow(cote_top3), function(i) {
  sprintf(str_c("(@pari",year,"_",bet_id,"_id, '%s', %.2f, FALSE, %d)"), 
          cote_top3$Player[i], 
          cote_top3$Top3_cote[i], 
          cote_top3$ordre[i])
})
# Construire la requête complète
sql_script <- c(
  "INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va finir sur le podium ?', FALSE);",
  str_c("SET @pari",year,"_",bet_id,"_id = LAST_INSERT_ID();"),
  "",
  "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
  paste(sql_options, collapse = ",\n")
  ,";"
)
# Écrire le script SQL dans un fichier texte sans guillemets
writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_TOP3.txt")

## LAST  ----
bet_id=3
# Ordre pour chaque joueur (par exemple, basé sur l'ordre dans le data frame)
cote_loser$ordre <- seq_len(nrow(cote_loser))
# Créer le texte SQL pour chaque option
sql_options <- sapply(1:nrow(cote_loser), function(i) {
  sprintf(str_c("(@pari",year,"_",bet_id,"_id, '%s', %.2f, FALSE, %d)"), 
          cote_loser$Player[i], 
          cote_loser$Loser_cote[i], 
          cote_loser$ordre[i])
})
# Construire la requête complète
sql_script <- c(
  "INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va finir dernier ?', FALSE);",
  str_c("SET @pari",year,"_",bet_id,"_id = LAST_INSERT_ID();"),
  "",
  "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
  paste(sql_options, collapse = ",\n")
  ,";"
)
# Écrire le script SQL dans un fichier texte sans guillemets
writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_LAST.txt")

## BOTTOM 3  ----
bet_id=4
# Ordre pour chaque joueur (par exemple, basé sur l'ordre dans le data frame)
cote_bottom3$ordre <- seq_len(nrow(cote_bottom3))
# Créer le texte SQL pour chaque option
sql_options <- sapply(1:nrow(cote_loser), function(i) {
  sprintf(str_c("(@pari",year,"_",bet_id,"_id, '%s', %.2f, FALSE, %d)"), 
          cote_bottom3$Player[i], 
          cote_bottom3$Bottom3_cote[i], 
          cote_bottom3$ordre[i])
})
# Construire la requête complète
sql_script <- c(
  "INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Qui va finir bottom 3 ?', FALSE);",
  str_c("SET @pari",year,"_",bet_id,"_id = LAST_INSERT_ID();"),
  "",
  "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
  paste(sql_options, collapse = ",\n")
  ,";"
)
# Écrire le script SQL dans un fichier texte sans guillemets
writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_BOTTOM3.txt")

# ## Nouveau vainqueur  ----
# bet_id=5
# nouveaux_vainqueurs_qui_participent<-players_input[which(!players_input %in% c("Aurélien", "Scal", "Sro", "Ludo", "Bao", "Clément","Janssen"))]
# # Construire la requête complète
# sql_script <- c(
#   str_c("INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, Nouveau vainqueur (parmi ",str_c(nouveaux_vainqueurs_qui_participent, collapse = ", "),")), FALSE);"),
#   str_c("SET @pari",year,"_",bet_id,"_id = LAST_INSERT_ID();"),
#   "",
#   "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
#   str_c("(@pari",year,"_",bet_id,"_id, 'VRAI',",  round(cote_new_winner,2),", FALSE, 1)"),
#   str_c("(@pari",year,"_",bet_id,"_id, 'FAUX',",  round(1/(1-1/cote_new_winner),2),", FALSE, 2);")
# )
# writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_NewWinner.txt")
# 
# ## Nouveau loser  ----
# bet_id=6
# nouveaux_losers_qui_participent<-players_input[which(!players_input %in% c("Heddy", "Johnny", "Yvan", "Hamdoune", "Benoit", "Alej","Courtot","Mathieu","Vix", "Goutte", "Carlino", "Le Gold"))]
# # Construire la requête complète
# sql_script <- c(
#   str_c("INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, Nouveau loser (parmi ",str_c(nouveaux_losers_qui_participent, collapse = ", "),")), FALSE);"),
#   str_c("SET @pari",year,"_",bet_id,"_id = LAST_INSERT_ID();"),
#   "",
#   "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
#   str_c("(@pari",year,"_",bet_id,"_id, 'VRAI',",  round(cote_new_loser,2),", FALSE, 1)"),
#   str_c("(@pari",year,"_",bet_id,"_id, 'FAUX',",  round(1/(1-1/cote_new_loser),2),", FALSE, 2);")
# )
# writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_NewLoser.txt")


## Insolites  ----
bet_id=5
nouveaux_vainqueurs_qui_participent<-players_input[which(!players_input %in% c("Aurélien", "Scal", "Sro", "Ludo", "Bao", "Clément","Janssen"))]
nouveaux_losers_qui_participent<-players_input[which(!players_input %in% c("Heddy", "Johnny", "Yvan", "Hamdoune", "Benoit", "Alej","Courtot","Mathieu","Vix", "Goutte", "Carlino", "Le Gold"))]
# Construire la requête complète
sql_script <- c(
  "INSERT INTO mkbet_paris (annee, question, est_cloture) VALUES (2026, 'Paris insolites : que va-t-il se produire ?', FALSE);",
  str_c("SET @pari",year,"_",bet_id,"_id = LAST_INSERT_ID();"),
  "",
  "INSERT INTO mkbet_options (pari_id, texte_option, cote, est_gagnant, ordre) VALUES",
  str_c("(@pari",year,"_",bet_id,"_id, 'Le vainqueur sera désigné avant la dernière journée', ",  round(cote_useless_last_J,2),", FALSE, 1)"),
  "",
  str_c("(@pari",year,"_",bet_id,"_id, 'Nouveau vainqueur (parmi ",str_c(nouveaux_vainqueurs_qui_participent, collapse = ", "),")', ",  round(cote_new_winner,2),", FALSE, 2)"),
  "",
  str_c("(@pari",year,"_",bet_id,"_id, 'Nouveau loser (parmi ",str_c(nouveaux_losers_qui_participent, collapse = ", "),")', ",  round(cote_new_loser,2),", FALSE, 3)")
)

initial_order_inder<-length(sql_script)-6
order_index<-initial_order_inder
if ("Courtot" %in% players_input){
  order_index<-order_index+1
  sql_script<-c(sql_script,str_c("(@pari",year,"_",bet_id,"_id, 'Courtot ne perdra aucun point sur Wii', ",  round(Courtot_cot,2),", FALSE, ",order_index, "),"))
}
if ("Carlino" %in% players_input){
  order_index<-order_index+1
  sql_script<-c(sql_script,str_c("(@pari",year,"_",bet_id,"_id, 'Carlino ne perdra aucun point sur N64', ",  round(Carlino_cot,2),", FALSE, ",order_index, "),"))
}
if ("Vix" %in% players_input){
  order_index<-order_index+1
  sql_script<-c(sql_script,str_c("(@pari",year,"_",bet_id,"_id, 'Vix remportera au moins une journée', ", round(Vix_cot,2),", FALSE, ",order_index, "),"))
}
if ("Bao" %in% players_input & "Scal" %in% players_input){
  order_index<-order_index+1
  sql_script<-c(sql_script,str_c("(@pari",year,"_",bet_id,"_id, 'Bao finira devant Scal', ", round(Bao_above_scal_cote,2),", FALSE, ",order_index, "),"))
}
if ("Hamdoune" %in% players_input){
  order_index<-order_index+1
  sql_script<-c(sql_script,str_c("(@pari",year,"_",bet_id,"_id, 'Hamdoune remportera au moins une journée (parmi les ", nb_J," journées)',", round(Hamdoune_cot,2),", FALSE, ",order_index, "),"))
}
if ("Heddy" %in% players_input){
  order_index<-order_index+1
  sql_script<-c(sql_script,str_c("(@pari",year,"_",bet_id,"_id, 'Heddy ne marquera pas plus d'un point au total (hors pts garantis),", round(1/(1-1/Heddy_1pt_cot),2),", FALSE, ",order_index, "),"))
}

sql_script[length(sql_script)]<-sub(".$", ";", sql_script[length(sql_script)]) # remplacer le , par ;
#sql_script<-c(sql_script,";")

# Écrire le script SQL dans un fichier texte sans guillemets
writeLines(sql_script, "C:/Users/CMJX1156/OneDrive - orange.com/Documents/Divers/Mario Kart/Mario Kart/MkBet/paris_insolites.txt")

