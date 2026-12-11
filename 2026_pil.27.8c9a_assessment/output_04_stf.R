# Script information ------------------------------------------------------

# outputs of the short-term forecast in SS for ane.27.8 

# based on code for the two hake stocks and southern horsr mackerel

# Authors: Leire Citores (lcitores@azti.es), Leire Ibaibarriaga (libaibarriaga@azti.es)

# Date: 2026/11/24

# Load libraries --------------------------------------------------------------
library(r4ss)
library(tidyverse)
library(gridExtra)
library(flextable)
library(icesAdvice) # for ICES rounding


# Get STF outputs ---------------------------------------------------------

stf.dir   <- file.path("model","stf_SS3","stf")

load(file.path(stf.dir,"Fmult.Rdata"))

forecastModels <- SSgetoutput(dirvec=file.path(stf.dir, FMult_names), getcovar=F)
names(forecastModels) <- FMult_names

save(forecastModels, file=file.path(stf.dir, "forecast.RData"))

# Summarise outputs -------------------------------------------------------

forecastSummary <- SSsummarize(forecastModels)

endyear<-forecastSummary$endyrs[1]
startyear <- forecastSummary$startyrs[1]

#plot selectivities
ggplot(subset(forecastSummary$agesel,Fleet == 1 & Yr > startyear)%>%
         pivot_longer(cols = grep("[0-9]+", names(.)),names_to = "age",values_to = "value"),
       aes(Yr,value,col=name))+
  facet_grid(age ~. )+
  geom_point()+
  geom_line()+
  theme(legend.position="none")

# Initialise tables for results -------------------------------------------

Table_fmult <- setNames(data.frame(matrix(0,ncol=14,nrow=length(FMult_names))), 
                        c("Fmult", 
                          paste0("Rec",endyear),
                          paste0("Rec",endyear+1),
                          paste0("B1+",endyear+1),
                          paste0("B1+",endyear+2),
                          paste0("B1+ sd",endyear+1),
                          paste0("B1+ sd",endyear+2),
                          paste0("pBlim", endyear+1),
                          paste0("pBlim", endyear+2),
                          paste0("pBpa", endyear+1),
                          paste0("pBpa", endyear+2),
                          paste0("Fbar[2-5]",endyear+1),
                          paste0("Catches",endyear+1),
                          paste0("Fbar[2-5]",endyear+2)))

Table_fmult$Fmult <- round(FMult,4)

# Fill-in tables with SSB -------------------------------------------------

bio1plus   <- as.data.frame(forecastSummary[["SmryBio"]])

Table_fmult[,paste0("B1+",endyear+1)] <- bio1plus %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("B1+",endyear+2)] <- bio1plus %>% filter(Yr == endyear+2) %>% select(-Label, -Yr) %>% unlist()

#plot SSB
bio1plus_long<-filter(bio1plus,Yr<=endyear+2 & Yr>=startyear) %>%
  select(-Label)%>%
  pivot_longer(cols = starts_with("FMult"), names_to = "Fmult", values_to = "B1+")

ggplot(bio1plus_long%>%filter(Yr > 2010),
       aes(Yr,`B1+`,col=Fmult))+
  geom_line()+
  geom_point()+
  theme(legend.position = "none")

# Fill-in tables with SSBsd -----------------------------------------------

SSBsd <- as.data.frame(forecastSummary[["SpawnBioSD"]])

Table_fmult[,paste0("B1+ sd",endyear+1)] <- SSBsd %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("B1+ sd",endyear+2)] <- SSBsd %>% filter(Yr == endyear+2) %>% select(-Label, -Yr) %>% unlist()

#plot SSBsd
SSBsd_long<-filter(SSBsd,Yr<=endyear+2 & Yr>=startyear)  %>%
  pivot_longer(cols = starts_with("FMult"), names_to = "Fmult", values_to = "B1+ sd")
ggplot(SSBsd_long,aes(Yr,`B1+ sd`,col=Fmult))+geom_line()+geom_point()+theme(legend.position = "none")

SSBsd_long$CV<-SSBsd_long$`B1+ sd`/bio1plus_long$`B1+`
ggplot(SSBsd_long,aes(Yr,CV,col=Fmult))+
  geom_line()+
  geom_point()+
  theme(legend.position = "none")


# Fill-in tables with Bio1plusLower ---------------------------------------

# check what assumption lognormal or normal is closer

SSBLower <- as.data.frame(forecastSummary[["SmryBio"]]%>%select(-Label, -Yr))-2*as.data.frame(forecastSummary[["SpawnBioSD"]]%>% filter(Yr %in% startyear:(endyear+2))%>% select(-Label, -Yr))
SSBLower$Label <- 'B1+Lower'
SSBLower$Yr <- forecastSummary[["SmryBio"]]$Yr

Table_fmult[,paste0("B1+Lower",endyear+1)] <- SSBLower %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("B1+Lower",endyear+2)] <- SSBLower %>% filter(Yr == endyear+2) %>% select(-Label, -Yr) %>% unlist()

# Fill-in tables with Bio1plusUpper ---------------------------------------

# check what assumption lognormal or normal is closer

SSBUpper <- as.data.frame(forecastSummary[["SmryBio"]]%>%select(-Label, -Yr))+2*as.data.frame(forecastSummary[["SpawnBioSD"]]%>% filter(Yr %in% startyear:(endyear+2))%>% select(-Label, -Yr))
SSBUpper$Label <- 'B1+Upper'
SSBUpper$Yr <- forecastSummary[["SmryBio"]]$Yr

Table_fmult[,paste0("B1+Upper",endyear+1)] <- SSBUpper %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("B1+Upper",endyear+2)] <- SSBUpper %>% filter(Yr == endyear+2) %>% select(-Label, -Yr) %>% unlist()

# Fill in tables with P(SSB<Blim) -----------------------------------------

# # load reference points
load("./boot/data/pil278c9a_refPoints_updated2026.RData")

Blim <- pil278c9a_ref.pts$Blim
Bpa <- pil278c9a_ref.pts$Bpa
Fpa <- Fmsy <- pil278c9a_ref.pts$Fpa


# # - normal distribution
# 

SSBly<- bio1plus %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
SSBly.sd<- SSBsd %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("pBlim",endyear+1)]  <- pnorm(Blim, mean = SSBly, sd = SSBly.sd)
Table_fmult[,paste0("pBpa",endyear+1)]  <- pnorm(Bpa, mean = SSBly, sd = SSBly.sd)

# - lognormal distribution

logSSBly.mu    <- log(SSBly^2 / sqrt(SSBly^2 + SSBly.sd^2))
logSSBly.sigma <- sqrt(log(1 + SSBly.sd^2/SSBly^2))
Table_fmult[,paste0("pBlim_LN_",endyear+1)] <- plnorm(Blim, mean = logSSBly.mu, sd = logSSBly.sigma)

#endyear+2
SSBly<- bio1plus %>% filter(Yr == endyear+2) %>% select(-Label, -Yr) %>% unlist()
SSBly.sd<- SSBsd %>% filter(Yr == endyear+2) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("pBlim",endyear+2)]  <- pnorm(Blim, mean = SSBly, sd = SSBly.sd)
Table_fmult[,paste0("pBpa",endyear+2)]  <- pnorm(Bpa, mean = SSBly, sd = SSBly.sd)


logSSBly.mu    <- log(SSBly^2 / sqrt(SSBly^2 + SSBly.sd^2))
logSSBly.sigma <- sqrt(log(1 + SSBly.sd^2/SSBly^2))
Table_fmult[,paste0("pBlim_LN_",endyear+2)] <- plnorm(Blim, mean = logSSBly.mu, sd = logSSBly.sigma)


# Fill in tables with F's -------------------------------------------------

## --  F apical and FBAR(2-5) in each scenario
result_list <- list()

for (i in 1:length(FMult_names)){
  replist_name = forecastSummary$modelnames[i]
  # selectivity
  selectivity <- forecastModels[[replist_name]]$ageselex %>%
    dplyr::filter(Fleet == 1 & Factor == "Asel2" & Yr %in% forecastModels[[replist_name]]$startyr:(forecastModels[[replist_name]]$endyr + 2)) %>% 
    dplyr::select("Yr", matches("[0-9]+")) 
  
  # f.apical
  f.apical <- forecastModels[[replist_name]]$derived_quants %>%
    dplyr::filter(grepl("F_\\d", Label)) %>%
    dplyr::select(Label, Value) %>%
    tidyr::separate(Label, into = c("Variable", "Yr"), sep = "_", remove = TRUE, extra = "drop")
  
  # fbar (2-5)
  harvest <- f.apical$Value * selectivity[,-1] %>%
    dplyr::mutate(refF = rowMeans(dplyr::select(., "2", "3", "4", "5"), na.rm = TRUE))
  harvest$Year <- f.apical$Yr
  
  # Extract Fbar and Year
  result_list[[replist_name]] <- list(
    refF = harvest$refF
  )
}

Fbar <- as.data.frame(result_list)
Fbar$Yr <- forecastSummary[["Fvalue"]]$Yr
colnames(Fbar) <- c(forecastSummary$modelnames,'Yr')

Table_fmult[,paste0("Fbar[2-5]",endyear+1)] <- Fbar %>% filter(Yr == endyear+1) %>% select(-Yr) %>% unlist()
Table_fmult[,paste0("Fbar[2-5]",endyear+2)] <- Fbar %>% filter(Yr == endyear+2) %>% select(-Yr) %>% unlist()

FvalueSD <- as.data.frame(forecastSummary[["FvalueSD"]])
FvalueSD

# Fill in tables with R's -------------------------------------------------

Recr <- as.data.frame(forecastSummary[["recruits"]])

Table_fmult[,paste0("Rec",endyear)]   <- Recr %>% filter(Yr == endyear) %>% select(-Label, -Yr) %>% unlist()
Table_fmult[,paste0("Rec",endyear+1)] <- Recr %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()

Recr_long<-filter(Recr, Yr<=endyear+2 & Yr>=startyear) %>%
  pivot_longer(cols = starts_with("FMult"), names_to = "Fmult", values_to = "Recr")

ggplot(Recr_long,aes(Yr,Recr,col=Fmult))+
  geom_line()+
  geom_point()+
  theme(legend.position = "none")

# Fill in table with Rsd's ------------------------------------------------

recruitsSD <- as.data.frame(forecastSummary[["recruitsSD"]])
recruitsSD

# Fill in tables with catches ---------------------------------------------

for (i in 1:length(FMult_names)){
  output = forecastModels[[i]]
  fltnms <- setNames(output$definitions$Fleet_name, output$fleet_ID)
  
  catch <- output$timeseries %>% 
    filter(Era == "FORE") %>% 
    select("Yr", "Seas", starts_with("dead(B)")) 
  names(catch) <- c('year', 'season', fltnms[1])
  
  catch <- catch %>%  
    tidyr::pivot_longer(cols = -c("year","season"), names_to = 'fleet', values_to = 'value') %>% 
    select('year', 'season', 'fleet', 'value') %>% 
    mutate(year = as.factor(year))%>%
    filter(year == endyear+1)
  
  Table_fmult[i, paste0("Catches",endyear+1)] <- catch$value

}

# Save output table -------------------------------------------------------


write.csv(Table_fmult, file.path("output/stf", "table_Fmult.csv"), row.names = FALSE)


# Interpolation -------------------------------------------------------------

#plot values to be interpolated
ggplot(Table_fmult,aes(Fmult,pBlim2028))+geom_point()+geom_line()+
  geom_hline(yintercept=0.05,linetype=2)
ggplot(Table_fmult,aes(Fmult,pBpa2028))+geom_point()+geom_line()+
  geom_hline(yintercept=0.05,linetype=2)
ggplot(Table_fmult,aes(Fmult,`B1+2028`))+geom_point()+geom_line()+
  geom_hline(yintercept=c(Blim,Bpa),linetype=2)
ggplot(Table_fmult,aes(Fmult,`Fbar[2-5]2027`))+geom_point()+geom_line()+
  geom_hline(yintercept=c(Fpa),linetype=2)
ggplot(Table_fmult,aes(Fmult,`Catches2027`)) + geom_point() + geom_line()+
  geom_hline(yintercept = c(50000,55000,60000,65000), linetype = 2)

#B1+ at the beginning of the management year
b.datyr <- forecastSummary$SmryBio[forecastSummary$SmryBio$Yr == endyear+1,1]

#Specify the biomass and fishing mortality trigger points of the HCR
Bloss_hcr <- 112943
Flow_hcr <- 0.064
Ftarget_hcr_0.12 <- 0.12
Ftarget_hcr_0.13 <- 0.13
Ftarget_hcr_0.14 <- 0.14
Ftarget_hcr_0.15 <- 0.15
Ftarget_hcr_0.16 <- 0.16
Bmsy_hcr <- 252523
Bpa_hcr <- 446331

Brefs <- c(Bloss_hcr,Bmsy_hcr,Bpa_hcr)

# Find where the SSB (Age structured) OR Biomass (Aggregated) in relation to Btrig points (for HCR of the MP)
b.pos <- findInterval(b.datyr, Brefs)

Ftg_0.12   <- drop(ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-Flow_hcr)*Bloss_hcr/(Bmsy_hcr-Bloss_hcr) + 
                                         (Flow_hcr/(Bmsy_hcr-Bloss_hcr))*b.datyr,
                                       ifelse(b.pos == 2,(Flow_hcr-(Ftarget_hcr_0.12-Flow_hcr)*Bmsy_hcr/(Bpa_hcr-Bmsy_hcr)) +
                                                ((Ftarget_hcr_0.12-Flow_hcr)/(Bpa_hcr-Bmsy_hcr))*b.datyr,Ftarget_hcr_0.12))))

Ftg_0.13   <- drop(ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-Flow_hcr)*Bloss_hcr/(Bmsy_hcr-Bloss_hcr) + 
                                              (Flow_hcr/(Bmsy_hcr-Bloss_hcr))*b.datyr,
                                            ifelse(b.pos == 2,(Flow_hcr-(Ftarget_hcr_0.13-Flow_hcr)*Bmsy_hcr/(Bpa_hcr-Bmsy_hcr)) +
                                                     ((Ftarget_hcr_0.13-Flow_hcr)/(Bpa_hcr-Bmsy_hcr))*b.datyr,Ftarget_hcr_0.13))))

Ftg_0.14   <- drop(ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-Flow_hcr)*Bloss_hcr/(Bmsy_hcr-Bloss_hcr) + 
                                              (Flow_hcr/(Bmsy_hcr-Bloss_hcr))*b.datyr,
                                            ifelse(b.pos == 2,(Flow_hcr-(Ftarget_hcr_0.14-Flow_hcr)*Bmsy_hcr/(Bpa_hcr-Bmsy_hcr)) +
                                                     ((Ftarget_hcr_0.14-Flow_hcr)/(Bpa_hcr-Bmsy_hcr))*b.datyr,Ftarget_hcr_0.14))))

Ftg_0.15   <- drop(ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-Flow_hcr)*Bloss_hcr/(Bmsy_hcr-Bloss_hcr) + 
                                              (Flow_hcr/(Bmsy_hcr-Bloss_hcr))*b.datyr,
                                            ifelse(b.pos == 2,(Flow_hcr-(Ftarget_hcr_0.15-Flow_hcr)*Bmsy_hcr/(Bpa_hcr-Bmsy_hcr)) +
                                                     ((Ftarget_hcr_0.15-Flow_hcr)/(Bpa_hcr-Bmsy_hcr))*b.datyr,Ftarget_hcr_0.15))))

Ftg_0.16   <- drop(ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-Flow_hcr)*Bloss_hcr/(Bmsy_hcr-Bloss_hcr) + 
                                              (Flow_hcr/(Bmsy_hcr-Bloss_hcr))*b.datyr,
                                            ifelse(b.pos == 2,(Flow_hcr-(Ftarget_hcr_0.16-Flow_hcr)*Bmsy_hcr/(Bpa_hcr-Bmsy_hcr)) +
                                                     ((Ftarget_hcr_0.16-Flow_hcr)/(Bpa_hcr-Bmsy_hcr))*b.datyr,Ftarget_hcr_0.16))))

Ftg_0.12
Ftg_0.13
Ftg_0.14
Ftg_0.15
Ftg_0.16


#Specify for the ICES Advice Rule
Brefs_ICES <- c(Blim,Bpa)

# Find where the SSB (Age structured) OR Biomass (Aggregated) in relation to Btrig points (for ICES Advice HCR)
b.pos <- findInterval(b.datyr, Brefs_ICES)
Faprox   <- drop(ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-Fpa)*Blim/(Bpa-Blim) + 
                                         (Fpa/(Bpa-Blim))*b.datyr,Fpa)))
Faprox

#compute interpolated multipiers to run again stf with this values
FmulBlim_interp<-approx(Table_fmult$`B1+2028`,Table_fmult$Fmult,Blim)
FmulBpa_interp<-approx(Table_fmult$`B1+2028`,Table_fmult$Fmult,Bpa)
FmulpBlim005_interp<-approx(Table_fmult$pBlim2028,Table_fmult$Fmult,0.05)
FmulpBpa005_interp<-approx(Table_fmult$pBpa2028,Table_fmult$Fmult,0.05)#This year this scenario is not possible
FmultFmsy_interp <- approx(Table_fmult$`Fbar[2-5]2027`,Table_fmult$Fmult,Fmsy)
FmultFtg0.12_interp <- approx(Table_fmult$`Fbar[2-5]2027`,Table_fmult$Fmult,Ftg_0.12)
FmultFtg0.13_interp <- approx(Table_fmult$`Fbar[2-5]2027`,Table_fmult$Fmult,Ftg_0.13)
FmultFtg0.14_interp <- approx(Table_fmult$`Fbar[2-5]2027`,Table_fmult$Fmult,Ftg_0.14)
FmultFtg0.15_interp <- approx(Table_fmult$`Fbar[2-5]2027`,Table_fmult$Fmult,Ftg_0.15)
FmultFtg0.16_interp <- approx(Table_fmult$`Fbar[2-5]2027`,Table_fmult$Fmult,Ftg_0.16)
Fmult_c50<-approx(Table_fmult$Catches2027,Table_fmult$Fmult,50000)


interpolated_Fmults<-c(FmulBlim_interp$y,FmulBpa_interp$y,
                       FmulpBlim005_interp$y,FmulpBpa005_interp$y,
                       FmultFmsy_interp$y,
                       FmultFtg0.12_interp$y, FmultFtg0.13_interp$y,FmultFtg0.14_interp$y,FmultFtg0.15_interp$y,FmultFtg0.16_interp$y,
                       Fmult_c50$y)

# run again model_03_stf-R with interpolated multipliers -------------------------------------------------------------

source("model_03_stf.R")

#run this script again (only until write.csv(...))

x <- scan("output_04_stf.R", what = character(),
          sep = '\n', skip = 0,
          encoding = 'UTF-8', quiet = TRUE) 
x<-x[1:grep("write.csv",x)]

eval.parent(parse(text=x))

# Final table ----------------------------------------------------------------

#give names to computed options
Table_fmult$name<- c(paste("Fsq x",Table_fmult$Fmult[1:74]),
                     "B1+2028=Blim","B1+2028=Bpa",
                     "p(SSB2028<Blim)=0.05",#"p(SSB2028<Bpa)=0.2",
                     "F[2-5]2027 = Fmsy",
                     "F[2-5]2027 = Ftg_0.12","F[2-5]2027 = Ftg_0.13","F[2-5]2027 = Ftg_0.14","F[2-5]2027 = Ftg_0.15","F[2-5]2027 = Ftg_0.16",
                     "Catch2027=50000")

#compute change %

Table_fmult$ADV_prev <- 38978 # ICES MSY precautionary approach
Table_fmult$TAC_prev <- 50294 # PT and SP regulation for 2026
Table_fmult[,paste0("B1+",endyear+1)] <- bio1plus %>% filter(Yr == endyear+1) %>% select(-Label, -Yr) %>% unlist()
Table_fmult$SSBchange<-100*(Table_fmult$`B1+2028`-Table_fmult$`B1+2027`)/Table_fmult$`B1+2027`
Table_fmult$TACchange<-100*(Table_fmult$Catches2027-Table_fmult$TAC_prev)/Table_fmult$TAC_prev
Table_fmult$ADVchange<-100*(Table_fmult$Catches2027-Table_fmult$ADV_prev)/Table_fmult$ADV_prev


#work on this script from here
Final_table <- subset(Table_fmult, 
                      name %in% c("F[2-5]2027 = Fmsy","Fsq x 1",
                                  "F[2-5]2027 = Ftg_0.12","F[2-5]2027 = Ftg_0.13","F[2-5]2027 = Ftg_0.14","F[2-5]2027 = Ftg_0.15",
                                  "Catch2027=50000","F[2-5]2027 = Ftg_0.16",
                                  "B1+2028=Blim","B1+2028=Bpa","p(SSB2028<Blim)=0.05"))[,c("name","Fmult","Fbar[2-5]2027",
                                                             "Catches2027","B1+2028","pBlim2028",
                                                             "SSBchange","TACchange","ADVchange")]


# ices rounding

Final_table[,-1] <- Final_table[,-1] %>% 
  mutate(across(starts_with("F") , ~ as.numeric(icesRound(.x))), 
         across(starts_with("p"), ~ as.numeric(icesRound(.x))),
         across(starts_with("S"), ~ as.numeric(icesRound(.x))),
         across(starts_with("T"), ~ as.numeric(icesRound(.x))),
         across(starts_with("A"), ~ as.numeric(icesRound(.x))),
         across(starts_with("C"), ~as.numeric(round(.x,0))))

#Final_table[grepl("^C", Final_table$name), ] <- Final_table[grepl("^C", Final_table$name), ]%>%
#  mutate(across(starts_with("C"), ~ as.numeric(icesRound(.x))))

flextable(Final_table[c(5,1:3,6:9,11,10),c(1,4,5,3,7:9,6)]) %>% save_as_docx( path = "output/stf/stf_final_table.docx")

save.image(file="output/stf/out_stf.RData")

# Session info ------------------------------------------------------------

sessionInfo()

# End of script -----------------------------------------------------------

rm(list = ls())


