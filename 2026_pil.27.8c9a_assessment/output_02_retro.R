# Script information ------------------------------------------------------

# generate outputs from retrospective analysis for pil.27.8c9a (WGHANSA)

# Authors: Laura Wise (lwise@ipma.pt)
# Date: 2026

# load libraries ----------------------------------------------------------

library(icesTAF)
library(icesAdvice)
library(tidyverse)
library(reshape)

# retro's directories

retro_dir <- "model/retro"
plot_dir <- "output/retro"

# set assessment year (interim year)

ass.yr <- lubridate::year(Sys.Date())

# Compile results from assessment (retro0) and retros ----------------------

retro_mods <- r4ss::SSgetoutput(
  dirvec = file.path(retro_dir, paste0("retro", seq(0, -5, by = -1))), verbose = F)

names(retro_mods) <- seq(ass.yr,-5,by=-1)[1:6]


retroSummary <- r4ss::SSsummarize(retro_mods, verbose = F)

# For B1+ and Recruits we can use functions from r4ss (SSmohnsrho), 
# ss3diags (SSplotRetro) or icesAdvice (mohn).
# For Fbar we have to estimate it ourselves

#--With r4ss
#This function output is the sum of the relative bias in each peel instead of
#the mean of the relative bias
#therefore I adapted it to be the mean
source("boot/software/aux_functions.R")
SSmohnsrho2(retroSummary, verbose = TRUE,endyrvec = retroSummary$endyrs)

#--With ss3diags
##there was an issue with this function, corrected it myself
SSplotRetro2(retroSummary, subplots = "SSB",forecast = F,add = T, 
             forecastrho = F, endyrvec = retroSummary$endyrs)

SSplotRetro2(retroSummary, subplots = "F",forecast = F,add = T, 
             forecastrho = F, endyrvec = retroSummary$endyrs-1)

#--With icesAdvice
icesAdvice::mohn(subset(retroSummary$SmryBio,Yr %in% c(retroSummary$startyrs[1]:retroSummary$endyrs[1])))
icesAdvice::mohn(subset(retroSummary$recruits,Yr %in% c(retroSummary$startyrs[1]:retroSummary$endyrs[1])))

#--For Fbar

retro_years<-(ass.yr-5):ass.yr

F.all<-Fbar.all<-sel.all<-c()

#read ouputs and create database for ggplots

for(i in 0:-5){
  
  mydir <- paste(retro_dir,"/retro",i,sep="")
  
  out.ss3<-SS_output(mydir,forecast = FALSE)
  
  selectivity<-subset(out.ss3$ageselex[out.ss3$ageselex$Fleet==1 & out.ss3$ageselex$Factor=="Asel2" & out.ss3$ageselex$Yr %in% c(out.ss3$startyr:(out.ss3$endyr)),c("Yr","0","1","2","3","4","5","6") ])
  
  colnames(selectivity)[1]<-"year"
  
  sel<-melt(selectivity,id.vars='year')
  
  sel.all<-rbind(sel.all,cbind(sel,retro_run=ass.yr + i))
  
  sel_bar<-rowMeans(selectivity[,4:7])
  
  startyr <- out.ss3$startyr
  endyr <- out.ss3$endyr
  aux <- out.ss3$derived_quants
  idx <- match(paste("F_",startyr:(endyr-1),sep=""), aux[,1])
  aux <- aux[idx, ]
  
  F.dat <- data.frame(Year=startyr:(endyr-1),
                      Value=aux$Value,
                      CV=aux$StdDev/aux$Value,
                      Lower=aux$Value-1.9599639*aux$StdDev,
                      Upper=aux$Value+1.9599639*aux$StdDev,
                      param="f apic")
  
  F.all<-rbind(F.all,cbind(F.dat,retro_run=ass.yr + i))
  
  Fbar.dat <- data.frame(Year=startyr:(endyr-1),
                         Value=aux$Value*sel_bar[-length(sel_bar)],
                         CV=aux$StdDev/aux$Value*sel_bar[-length(sel_bar)],
                         Lower=(aux$Value*sel_bar[-length(sel_bar)])-1.9599639*aux$StdDev,
                         Upper=(aux$Value*sel_bar[-length(sel_bar)])+1.9599639*aux$StdDev,
                         param="f bar")
  
  Fbar.all<-rbind(Fbar.all,cbind(Fbar.dat,retro_run=ass.yr + i))
  
 
  rm(aux,bio.dat,cv,F.dat,Fbar.dat,sel,selectivity,endyr,i,idx,mydir,out.ss3,sel_bar,startyr)
}

# Compute Mohn's rho ------------------------------------------------------

bio <- icesAdvice::mohn(subset(retroSummary$SmryBio,Yr %in% c(retroSummary$startyrs[1]:retroSummary$endyrs[1])))
rec <- icesAdvice::mohn(subset(retroSummary$recruits,Yr %in% c(retroSummary$startyrs[1]:retroSummary$endyrs[1])))
F25 <- icesAdvice::mohn(Fbar.all[,c(1,2,7)]%>%tidyr::spread(retro_run, Value)%>%relocate(`2026`,`2025`,`2024`,`2023`,`2022`,`2021`,Year))

rho <- data.frame(Label=c("B1+","Recruits","Fbar2-5"),Rho=c(bio,rec,F25))

tbl_rho <- rho%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = 2,
    decimals = 3
  )

# check the Mohn's rho values
# Hurtado-Ferro et al. (2015)
# Rule of thumb for significant retrospective pattern:
# Short-lived stocks: Mohn's rho higher than 0.3 or lower than -0.22
# https://www.ices.dk/sites/pub/Publication%20Reports/Expert%20Group%20Report/Fisheries%20Resources%20Steering%20Group/2020/WKFORBIAS_2019.pdf?ID=36532

if (any(rho$Rho > 0.3 | rho$Rho < -0.22)){
  print("Be careful! too high Mohn's rho value(s)")
} 

# Save output objects -----------------------------------------------------

save(F.all, Fbar.all, retro_mods, retroSummary, rho, tbl_rho, ass.yr, file="output/retro/retrospective.RData")

# End of script -----------------------------------------------------------

rm(list=ls())
