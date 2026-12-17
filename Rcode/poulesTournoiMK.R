library(dplyr)
console=1:3
liste=c(1,1,1,1,2,2,2,2,3,3,3,3)
sample(liste)
tournoi=matrix(0,ncol=12,nrow=3)
mat=tournoi
##
compterJournees=function(mat){
	compterJournees=all(apply(mat,2,sd)==sd(c(1,2,3)))
	return(compterJournees)
}

tournoi[1,]=sample(liste)

try=0
while(!compterJournees(tournoi)){
for (i in 2:3){
	tournoi[i,]=sample(liste)
}
try=try+1
print(try)
}

#9! x 72^2 x 2^7 x 27'704'267'971 = factorial(9)*72^2*2^7*27704267971

tournoiPart3=tournoi
tournoiPart1
tournoiPart2

tournoi=rbind(tournoiPart1,tournoiPart2,tournoiPart3)

melangerLignes=function(tournoi){
  ordre=sample(length(tournoi[,1]))
  tournoiDef=tournoi
  tournoiDef[ordre,]=tournoi
  melangerLignes=tournoiDef
  return(melangerLignes)
}

tournoiDef=melangerLignes(tournoi)

plot(tournoiDef)

t(tournoiDef)

###########
## Sudoku
###########
generateSudoku <- function(Nblank=50, print.it=FALSE) {
  z <- c(1:9,4:9,1:3,7:9,1:6,2:9,1,5:9,1:4,8:9,1:7,3:9,1:2,6:9,1:5,9,1:8)
  z <- matrix(sample(9)[z], 9,9)
  for (i in 1:5) z <- z[replicate(3, sample(3)) + 3*rep(sample(0:2), each=3),
                        replicate(3, sample(3)) + 3*rep(sample(0:2), each=3)]
  for (bi in seq(0,6,3)) for (bj in seq(0,6,3)) {
    idx <- data.matrix(expand.grid(bi + 1:3, bj + 1:3))
    z[idx[sample(1:9, Nblank%/%9), ]] <- 0
  }
  ## Depopulate (if we had a test for uniqueness, we'd put it here):
  while (sum(!z) < Nblank) z[matrix(sample(9,2), 1)] <- 0
  if (print.it) printSudoku(z)
  z
}

generateSudoku12 <- function(Nblank=50, print.it=FALSE) {
  z <- c(1:12,2:12,1,3:12,1:2,4:12,1:3,5:12,1:4,6:12,1:5,7:12,1:6,8:12,1:7,9:12,1:8,10:12,1:9,11:12,1:10,12,1:11)
  z <- matrix(sample(12)[z], 12,12)
   for (i in 1:5) z <- z[replicate(4, sample(3)) + 3*rep(sample(0:3), each=3),
                         replicate(4, sample(3)) + 3*rep(sample(0:3), each=3)]
  # for (bi in seq(0,6,3)) for (bj in seq(0,6,3)) {
  #   idx <- data.matrix(expand.grid(bi + 1:3, bj + 1:3))
  #   z[idx[sample(1:12, Nblank%/%12), ]] <- 0
  # }
  # ## Depopulate (if we had a test for uniqueness, we'd put it here):
  # while (sum(!z) < Nblank) z[matrix(sample(9,2), 1)] <- 0
  # if (print.it) printSudoku(z)
  z
}

tournoi=generateSudoku(Nblank=0, print.it=FALSE)
transfoSudokuTournoi=function(table){
  table[table%in%c(1,2,3)]=1
  table[table%in%c(4,5,6)]=2
  table[table%in%c(7,8,9)]=3
  transfoSudokuTournoi=table
}
tournoiDef=transfoSudokuTournoi(tournoi)

tournoi=generateSudoku12(Nblank=0, print.it=FALSE)

transfoSudokuTournoi4Consoles=function(table){
  table[table%in%c(1,2,3)]=1
  table[table%in%c(4,5,6)]=2
  table[table%in%c(7,8,9)]=3
  table[table%in%c(10,11,12)]=4
  transfoSudokuTournoi=table
}

generateSudoku13 <- function(Nblank=50, print.it=FALSE) {
  z <- c(1:13,2:13,1,3:13,1:2,4:13,1:3,5:13,1:4,6:13,1:5,7:13,1:6,8:13,1:7,9:13,1:8,10:13,1:9,11:13,1:10,12:13,1:11)
  z <- matrix(sample(13)[z], 13,12)
  for (i in 1:5) z <- z[,
                        replicate(4, sample(3)) + 3*rep(sample(0:3), each=3)]
  #replicate(3, sample(4)) + 3*rep(sample(0:3), each=3)
  # for (bi in seq(0,6,3)) for (bj in seq(0,6,3)) {
  #   idx <- data.matrix(expand.grid(bi + 1:3, bj + 1:3))
  #   z[idx[sample(1:12, Nblank%/%12), ]] <- 0
  # }
  # ## Depopulate (if we had a test for uniqueness, we'd put it here):
  # while (sum(!z) < Nblank) z[matrix(sample(9,2), 1)] <- 0
  # if (print.it) printSudoku(z)
  z
}

transfoSudokuTournoi13=function(table){
  table[table%in%c(1,2,3)]=1
  table[table%in%c(4,5,6)]=2
  table[table%in%c(7,8,9)]=3
  table[table%in%c(10,11,12)]=4
  for (l in 1:nrow(table)){
    if (13 %in% table[l,]){
      table[l,which(table[l,]==13)]<-30-sum(table[l,-which(table[l,]==13)])
    }
  }
  transfoSudokuTournoi=table
}
check_repartition=function(tournoi){
  repartition_matrix=matrix(0,ncol=nrow(tournoi),nrow=nrow(tournoi))
  for (i in 1:nrow(tournoi)){
    for (j in 1:ncol(tournoi)){ 
      groupe_i=tournoi[i,j]
      ind_same_group=which(tournoi[,j]==groupe_i)
      repartition_matrix[i,ind_same_group]=repartition_matrix[i,ind_same_group]+1
    }
  }
  
  check_repartition=list(repartition_matrix=repartition_matrix,mean=mean(repartition_matrix[upper.tri(repartition_matrix)]),sd=sd(repartition_matrix[upper.tri(repartition_matrix)]),
                         min=min(repartition_matrix[upper.tri(repartition_matrix)]),max=max(repartition_matrix[upper.tri(repartition_matrix)]))
  return(check_repartition)
}

check_repartition(tournoiDef)

check_stays=function(tournoi){
  test=FALSE
  for (i in 1:nrow(tournoi)){
    #Pas plus de 2 fois
    test=grepl(paste(c(0,0),collapse=";"),paste(diff(tournoi[i,]),collapse=";"))
    #test<-c(0) %in% diff(tournoi[i,])
    if (test==TRUE){
      break
    }
  }
  check_stays=test
  return(test)
}

add_players=function(tournoiDef,nb_player_to_be_added){
  liste=c(1,1,1,2,2,2,3,3,3)
  p1=sample(liste)
  tournoiDef=rbind(tournoiDef,p1)
  if(nb_player_to_be_added>1){
    p2=sample(liste)
    while(any(p2==p1)){
      p2=sample(liste)
      #try=try+1
      #print(try)
    }
    tournoiDef=rbind(tournoiDef,p2)
    if(nb_player_to_be_added==3){
      p3=6-apply(rbind(p1,p2),2,sum)
      tournoiDef=rbind(tournoiDef,p3)
    }
  }
  return(tournoiDef)
}

add_journees=function(tournoiDef,nb_journees_to_be_added){
  liste=rep(1:3,nrow(tournoiDef)/3)
  p1=sample(liste)
  tournoiDef=cbind(tournoiDef,p1)
  if(nb_journees_to_be_added>1){
    p2=sample(liste)
    while(any(p2==p1)){
      p2=sample(liste)
      #try=try+1
      #print(try)
    }
    tournoiDef=cbind(tournoiDef,p2)
    if(nb_journees_to_be_added==3){
      p3=6-apply(rbind(p1,p2),2,sum)
      tournoiDef=cbind(tournoiDef,p3)
    }
  }
  return(tournoiDef)
}

#si 9 participants
table_tournoi=array(dim = c(9,9,100))
table_tournoi_result=data.frame(it=1:100,mean=0,sd=0,min=0,max=0,stays=TRUE)
for (k in 1:1000){  
  tournoi=generateSudoku(Nblank=0, print.it=FALSE)
  tournoiDef=transfoSudokuTournoi(tournoi)
  table_tournoi[,,k]=tournoiDef
  results=check_repartition(table_tournoi[,,k])
  table_tournoi_result[k,c(2,3,4,5)]=results[-1]
  table_tournoi_result[k,6]=check_stays(table_tournoi[,,k])
}

id=sample(which(table_tournoi_result$sd==min(table_tournoi_result$sd)&table_tournoi_result$stays==FALSE),1)
tournoiDef=table_tournoi[,,id]
tournoiDef
check_repartition(tournoiDef)

X11()
image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:9,y=1:9,axes=FALSE)
axis(side=1,at=1:9,labels = 1:9,tick=FALSE)
legend("topright",legend=c("N64","GC","Wii"),col=c("red","orange","beige"),lty=c(1,1,1),lwd=4,cex=1.8)

# si 10 participants 
table_tournoi=array(dim = c(10,9,100))
table_tournoi_result=data.frame(it=1:100,mean=0,sd=0,min=0,max=0,stays=TRUE)
for (k in 1:1000){  
  tournoi=generateSudoku(Nblank=0, print.it=FALSE)
  tournoiDef=transfoSudokuTournoi(tournoi)
  tournoiDef=add_players(tournoiDef,1)
  table_tournoi[,,k]=tournoiDef
  results=check_repartition(table_tournoi[,,k])
  table_tournoi_result[k,c(2,3,4,5)]=results[-1]
  table_tournoi_result[k,6]=check_stays(table_tournoi[,,k])
}

id=sample(which(table_tournoi_result$sd==min(table_tournoi_result$sd)&&table_tournoi_result$stays==FALSE),1)
id=sample(which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max)),1)
tournoiDef=table_tournoi[,,id]
tournoiDef
check_repartition(tournoiDef)

X11()
image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:9,y=1:10,axes=FALSE)
axis(side=1,at=1:9,labels = 1:9,tick=FALSE)
legend("topright",legend=c("N64","GC","Wii"),col=c("red","orange","beige"),lty=c(1,1,1),lwd=4,cex=1.8)

# si 11 participants 
table_tournoi=array(dim = c(11,9,1000))
table_tournoi_result=data.frame(it=1:1000,mean=0,sd=0,min=0,max=0,stays=TRUE)
for (k in 1:1000){  
  tournoi=generateSudoku(Nblank=0, print.it=FALSE)
  tournoiDef=transfoSudokuTournoi(tournoi)
  tournoiDef=add_players(tournoiDef,2)
  table_tournoi[,,k]=tournoiDef
  results=check_repartition(table_tournoi[,,k])
  table_tournoi_result[k,c(2,3,4,5)]=results[-1]
  table_tournoi_result[k,6]=check_stays(table_tournoi[,,k])
}

id=sample(which(table_tournoi_result$sd==min(table_tournoi_result$sd[table_tournoi_result$stays==FALSE])&table_tournoi_result$stays==FALSE),1)
id=sample(which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max)),1)
tournoiDef=table_tournoi[,,id]
check_stays(tournoiDef)
check_repartition(tournoiDef)

X11()
image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:9,y=1:11,axes=FALSE)
axis(side=1,at=1:9,labels = 1:9,tick=FALSE)
legend("topright",legend=c("N64","GC","Wii"),col=c("red","orange","beige"),lty=c(1,1,1),lwd=4,cex=1.8)

# si 12 participants 
# si 12 joueurs
table_tournoi=array(dim = c(12,12,1000))
table_tournoi_result=data.frame(it=1:1000,mean=0,sd=0,min=0,max=0,stays=TRUE)
for (k in 1:1000){  
  tournoi=generateSudoku(Nblank=0, print.it=FALSE)
  tournoiDef=transfoSudokuTournoi(tournoi)
  tournoiDef=add_players(tournoiDef,3)
  # si 12 joueurs
  tournoiDef=add_journees(tournoiDef,3)
  table_tournoi[,,k]=tournoiDef
  results=check_repartition(table_tournoi[,,k])
  table_tournoi_result[k,c(2,3,4,5)]=results[-1]
  table_tournoi_result[k,6]=check_stays(table_tournoi[,,k])
}
print(paste0("MIN=", max(table_tournoi_result$min)))
print(paste0("MAX=", min(table_tournoi_result$max)))

#Contrainte Min et Max
id=which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max))[1]
#Contrainte Min et Max+1 et Stay
id=which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max)&table_tournoi_result$stays==FALSE)[1]
#Contrainte Min Max Stay SD
id=which(table_tournoi_result$sd==min(table_tournoi_result$sd[table_tournoi_result$stays==FALSE])&table_tournoi_result$stays==FALSE&
                  table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max))[1]

tournoiDef=table_tournoi[,,id]
tournoiDef
check_repartition(tournoiDef)

X11()
image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:12,y=1:12,axes=FALSE,col = c("red","orange","beige"))
axis(side=1,at=1:12,labels = 1:12,tick=FALSE)
legend("topright",legend=c("N64","GC","Wii"),col=c("red","orange","beige"),lty=c(1,1,1),lwd=4,cex=1.8)


#4 consoles ----
##12 joueurs ----

table_tournoi=array(dim = c(12,12,1000))
table_tournoi_result=data.frame(it=1:1000,mean=0,sd=0,min=0,max=0,stays=TRUE)
for (k in 1:1000){  
  tournoi=generateSudoku12(Nblank=0, print.it=FALSE)
  tournoiDef=transfoSudokuTournoi4Consoles(tournoi)
  table_tournoi[,,k]=tournoiDef
  results=check_repartition(table_tournoi[,,k])
  table_tournoi_result[k,c(2,3,4,5)]=results[-1]
  table_tournoi_result[k,6]=check_stays(table_tournoi[,,k])
}

print(paste0("MIN=", max(table_tournoi_result$min)))
print(paste0("MAX=", min(table_tournoi_result$max)))


#Contrainte Min et Max
id=which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max))[1]
#Contrainte Min et Max et Stay
id=which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max)&table_tournoi_result$stays==FALSE)[1]
#Contrainte Min Max Stay SD
id=which(table_tournoi_result$sd==min(table_tournoi_result$sd[table_tournoi_result$stays==FALSE])&table_tournoi_result$stays==FALSE&
                  table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max))[1]


tournoiDef=table_tournoi[,,id]
tournoiDef
check_repartition(tournoiDef)

X11()
image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:12,y=1:12,axes=FALSE,col = c("red","orange","beige","purple"))
axis(side=1,at=1:12,labels = 1:12,tick=FALSE)
legend("topright",legend=c("N64","GC","DS","Wii"),col=c("red","orange","purple","beige"),lty=c(1,1,1),lwd=4,cex=1.8)


##13 joueurs ----

table_tournoi=array(dim = c(13,12,1000))
table_tournoi_result=data.frame(it=1:1000,mean=0,sd=0,min=0,max=0,stays=TRUE,DS_number=0)
for (k in 1:1000){  
  tournoi=generateSudoku13(Nblank=0, print.it=FALSE)
  tournoiDef=transfoSudokuTournoi13(tournoi)
  nb_1<-tournoiDef %>% as.data.frame() %>%  summarise(across(everything(),~sum(.x==1)))
  nb_2<-tournoiDef %>% as.data.frame() %>%  summarise(across(everything(),~sum(.x==2)))
  nb_3<-tournoiDef %>% as.data.frame() %>%  summarise(across(everything(),~sum(.x==3)))
  nb_4<-tournoiDef %>% as.data.frame() %>%  summarise(across(everything(),~sum(.x==4)))
  DS_number<-0
  if (all(nb_1==3)){
    DS_number<-1
  }else if (all(nb_2==3)){
    DS_number<-2
  }else if (all(nb_3==3)){
    DS_number<-3
  }else if (all(nb_4==3)){
    DS_number<-4
  }
  table_tournoi[,,k]=tournoiDef
  results=check_repartition(table_tournoi[,,k])
  table_tournoi_result[k,c(2,3,4,5)]=results[-1]
  table_tournoi_result[k,6]=check_stays(table_tournoi[,,k])
  table_tournoi_result[k,7]=DS_number
}

print(paste0("MIN=", max(table_tournoi_result$min)))
print(paste0("MAX=", min(table_tournoi_result$max)))


#Contrainte Min et Max
id=which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max))[1]
#Contrainte Min et Max et Stay
id=which(table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max)&table_tournoi_result$stays==FALSE)[1]
#Contrainte Min Max Stay SD
id=which(table_tournoi_result$sd==min(table_tournoi_result$sd[table_tournoi_result$stays==FALSE])&table_tournoi_result$stays==FALSE&
           table_tournoi_result$min>0&table_tournoi_result$max==min(table_tournoi_result$max))[1]


tournoiDef=table_tournoi[,,id]
# Import fichier optim
Optim13joueurs <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/Optim13joueurs.txt", quote="\"", comment.char="")
tournoiDef<-as.matrix(Optim13joueurs)

check_repartition(tournoiDef)

X11()
image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:12,y=1:13,axes=FALSE,col = c("purple","red","orange","beige"))
axis(side=1,at=1:12,labels = 1:12,tick=FALSE)
legend("topright",legend=c("N64","GC","DS","Wii"),col=c("red","orange","purple","beige"),lty=c(1,1,1),lwd=4,cex=1.8)

# Générer tableau ----

nb_players=13
nb_J<-12

if (nb_players==7){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim7joueurs_4consoles_12journee_4_6_3_3_nb_confront_same_c_3_obj_stay_8_nb_four_on_same_console_2_no_same_nb_4_5_7.txt", quote="\"", comment.char="")
}else if (nb_players==8){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim8joueurs_4consoles_12journee_4_6_3_3_nb_confront_same_c_2_obj_stay_8.txt", quote="\"", comment.char="")
}else if(nb_players==9){
  if (nb_J==9){
    planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim9joueurs_4consoles_9journee_2_3_2_3_nb_confront_same_c_1_obj_stay_4.txt", quote="\"", comment.char="")
  }else if (nb_J==12){
    planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim9joueurs_4consoles_12journee_2_4_3_3_nb_confront_same_c_2_obj_stay_0.txt", quote="\"", comment.char="")
  }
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
}else if (nb_players==13){
  nb_J<-12
  planning <- read.table("~/Divers/Mario Kart/Mario Kart/Planning/DEF/Optim13joueurs_4consoles_12journee_1_4_3_3_nb_confront_same_c_2_obj_stay_6_nb_four_on_same_console_2_no_same_nb_4_3_5.txt", quote="\"", comment.char="")
}

tournoiDef<-as.matrix(planning)


# check_repartition(tournoiDef)

# X11()
# image(z=t(tournoiDef),xlab = "Journées",ylab="Joueurs",x=1:nb_J,y=1:nb_players,axes=FALSE,col = c("purple","red","orange","beige"))
# axis(side=1,at=1:nb_J,labels = 1:nb_J,tick=FALSE)
# legend("topright",legend=c("N64","GC","DS","Wii"),col=c("red","orange","purple","beige"),lty=c(1,1,1),lwd=4,cex=1.8)

# Ouvrir le périphérique PNG
png(filename = str_c("C:/xampp/htdocs/mk/planning/Planning_",nb_players,"joueurs_",nb_J,"journées.png"), 
    width = 1200, 
    height = 1000, 
    res = 150)
par(mar = c(5, 4, 4, 10))

image(z = t(tournoiDef), 
      xlab = "Journées", 
      ylab = "Joueurs", 
      x = 1:nb_J, 
      y = 1:nb_players, 
      axes = FALSE, 
      col = c("purple", "red", "orange", "beige"))

axis(side = 1, at = 1:nb_J, labels = 1:nb_J, tick = FALSE)

# Ajouter le quadrillage
grid(nx = nb_J, ny = nb_players, col = "black", lty = 1, lwd = 0.5)

# Ajouter le cadre autour du graphique
box(lwd = 3, col = "black")  # lwd contrôle l'épaisseur du cadre

par(xpd = TRUE)
legend("topright", 
       inset = c(-0.33, 0),
       legend = c("N64", "GC", "DS", "Wii"),
       col = c("red", "orange", "purple", "beige"),
       lty = c(1, 1, 1, 1),
       lwd = 4,
       cex = 1.2,        # Diminuer la taille de la police 
       box.lwd = 3)      # Augmenter l'épaisseur du cadre de la boîte

# Fermer le périphérique (important !)
dev.off()
# 
# 
# ##########################
# ## Plot ##################
# ##########################
# X11()
# image(tournoiDef,xlab = "Journ?es",ylab="Joueurs",x=1:9,y=1:12,axes=FALSE)
# legend("topright",legend=c("N64","GC","Wii"),col=c("red","orange","beige"),lty=c(1,1,1),lwd=4,cex=1.8)
# 
# ?image
# # ----- Define a function for plotting a matrix ----- #
# myImagePlot <- function(x, ...){
#   min <- min(x)
#   max <- max(x)
#   yLabels <- rownames(x)
#   xLabels <- colnames(x)
#   title <-c()
#   # check for additional function arguments
#   if( length(list(...)) ){
#     Lst <- list(...)
#     if( !is.null(Lst$zlim) ){
#       min <- Lst$zlim[1]
#       max <- Lst$zlim[2]
#     }
#     if( !is.null(Lst$yLabels) ){
#       yLabels <- c(Lst$yLabels)
#     }
#     if( !is.null(Lst$xLabels) ){
#       xLabels <- c(Lst$xLabels)
#     }
#     if( !is.null(Lst$title) ){
#       title <- Lst$title
#     }
#   }
#   # check for null values
#   if( is.null(xLabels) ){
#     xLabels <- c(1:ncol(x))
#   }
#   if( is.null(yLabels) ){
#     yLabels <- c(1:nrow(x))
#   }
#   
#   layout(matrix(data=c(1,2), nrow=1, ncol=2), widths=c(4,1), heights=c(1,1))
#   
#   # Red and green range from 0 to 1 while Blue ranges from 1 to 0
#   ColorRamp <- rgb( seq(0,1,length=256),  # Red
#                     seq(0,1,length=256),  # Green
#                     seq(1,0,length=256))  # Blue
#   ColorLevels <- seq(min, max, length=length(ColorRamp))
#   
#   # Reverse Y axis
#   reverse <- nrow(x) : 1
#   yLabels <- yLabels[reverse]
#   x <- x[reverse,]
#   
#   # Data Map
#   par(mar = c(3,5,2.5,2))
#   image(1:length(xLabels), 1:length(yLabels), t(x), col=ColorRamp, xlab="",
#         ylab="", axes=FALSE, zlim=c(min,max))
#   if( !is.null(title) ){
#     title(main=title)
#   }
#   axis(BELOW<-1, at=1:length(xLabels), labels=xLabels, cex.axis=0.7)
#   axis(LEFT <-2, at=1:length(yLabels), labels=yLabels, las= HORIZONTAL<-1,
#        cex.axis=0.7)
#   
#   # Color Scale
#   par(mar = c(3,2.5,2.5,2))
#   image(1, ColorLevels,
#         matrix(data=ColorLevels, ncol=length(ColorLevels),nrow=1),
#         col=ColorRamp,
#         xlab="",ylab="",
#         xaxt="n")
#   
#   layout(1)
# }
# 
# # ----- END plot function ----- #
# 
# myImagePlot(tournoiDef,xlabels, ylabels, zlim, title=c("MK14"))
#  title=c("my title")

