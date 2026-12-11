# Script information ------------------------------------------------------

# generate the tabs & figs for the report for pil.27.8c9a 

# Authors: Laura Wise (lwise@ipma.pt)

# Date: 2026

# Load packages -----------------------------------------------------------

library(icesTAF)
library(r4ss)
library(tidyverse)
library(lubridate)

# working directory

wd <- getwd()

# load image with assessment outputs -------------------------------------------
load("output/run/2026_pil_27.8c9a_run_outputs.RData")

# Figures -----------------------------------------------------------

# Age composition

fleets <- c("1" = "Purse seine catches","2" = "Spring acoustic survey")

inputs$dat$agecomp%>%
  pivot_longer(cols = starts_with("a",ignore.case = F), names_to = "Age", values_to = "Number")%>%
  dplyr::filter(fleet %in% c(1,2),Age != 'ageerr')%>%
  ggplot()+
  geom_bar(aes(x=year,y=Number/sum(Number),fill=Age,group=year),position = "fill", stat = "identity",colour=NA)+
  scale_fill_viridis_d(direction=-1) +
  labs(x="Year",y = "Proportion",title="Age composition",fill="Age") + 
  facet_grid(fleet~., labeller = labeller(fleet = fleets))
ggsave("AgeComposition.png",path = "./report/run")


# Model fit to Spring Acoustic Survey

file.copy(from="output/run/plots/index2_cpuefit_Acoustic_survey.png",
          to="report/run/index2_cpuefit_Acoustic_survey.png", 
          overwrite=T)

# Model fit to DEPM Survey

file.copy(from="output/run/plots/index2_cpuefit_DEPM_survey.png",
          to="report/run/index2_cpuefit_DEPM_survey.png", 
          overwrite=T)

# Model fit to Juvenile Survey

file.copy(from="output/run/plots/index2_cpuefit_Rec_survey.png",
          to="report/run/index2_cpuefit_Rec_survey.png", 
          overwrite=T)

  file.copy(from="output/run/plots/index5_logcpuefit_Rec_survey.png",
          to="report/run/index5_logcpuefit_Rec_survey.png", 
          overwrite=T)
  
# Age composition fit
  
  file.copy(from="output/run/plots/comp_agefit__multi-fleet_comparison.png",
            to="report/run/comp_agefit__multi-fleet_comparison.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit__aggregated_across_time.png",
            to="report/run/comp_agefit__aggregated_across_time.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit_flt2mkt0_page1.png",
            to="report/run/comp_agefit_flt2mkt0.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit_flt2mkt0_page2.png",
            to="report/run/comp_agefit_flt2mkt0.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit_residsflt2mkt0_page2.png",
            to="report/run/comp_agefit_residsflt2mkt0_page2.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit_residsflt1mkt0_page2.png",
            to="report/run/comp_agefit_residsflt1mkt0_page2.png", 
            overwrite=T)
  
  
  file.copy(from="output/run/plots/comp_agefit_flt1mkt0_page2.png",
            to="report/run/comp_agefit_flt1mkt0_page2.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit_flt2mkt0_page2.png",
            to="report/run/comp_agefit_flt2mkt0_page2.png", 
            overwrite=T)
  
  file.copy(from="output/run/plots/comp_agefit_flt2mkt0_page1.png",
            to="report/run/comp_agefit_flt2mkt0_page1.png", 
            overwrite=T)
  
# Selectivity blocks
  
  file.copy(from="output/run/plots/sel11_timevary_surf_flt1sex1.png",
            to="report/run/sel11_timevary_surf_flt1sex1.png", 
            overwrite=T)
  
# SRR 
  
  
  file.copy(from="output/run/plots/SR_curve2.png",
            to="report/run/SR_curve2.png", 
            overwrite=T)


# Comparison between last year and this year's assessment -----------------


# read last year's assessments
  dirLastYear <- "boot/initial/data/run_prev_year"
  
  years<-(ass.yr-1):ass.yr
  F.all<-Fbar.all<-sel.all<-c()
  
  mods_comp <- r4ss::SSgetoutput(dirvec = c(dir.out,dirLastYear), verbose = F)
  
  names(mods_comp) <- c(paste(ass.yr),paste(ass.yr-1))
  
  modsSummary <- r4ss::SSsummarize(mods_comp, verbose = F)
  
  #read outputs and create database for ggplots
  for(i in 1:2){
    
    out.ss3 <- mods_comp[[i]]
    
    selectivity<-subset(out.ss3$ageselex[out.ss3$ageselex$Fleet==1 & out.ss3$ageselex$Factor=="Asel2" & out.ss3$ageselex$Yr %in% c(out.ss3$startyr:(out.ss3$endyr)),c("Yr","0","1","2","3","4","5","6") ])
    
    colnames(selectivity)[1]<-"year"
    
    sel<-reshape::melt(selectivity,id.vars='year')

    sel.all<-rbind(sel.all,cbind(sel,run=i))

    sel_bar<-rowMeans(selectivity[,4:7])
    
    startyr <- out.ss3$startyr
    endyr <- out.ss3$endyr
    aux <- out.ss3$derived_quants
    idx <- match(paste("F_",startyr:endyr,sep=""), aux[,1])
    aux <- aux[idx, ]
    
    F.dat <- data.frame(Year=startyr:endyr,
                        Value=aux$Value,
                        CV=aux$StdDev/aux$Value,
                        Lower=aux$Value-qnorm(0.975)*aux$StdDev,
                        Upper=aux$Value+qnorm(0.975)*aux$StdDev,
                        param="f apic")
    
    F.all<-rbind(F.all,cbind(F.dat,run=out.ss3$endyr))
    
    Fbar.dat <- data.frame(Year=startyr:endyr,
                           Value=aux$Value*sel_bar,
                           CV=aux$StdDev/aux$Value*sel_bar,
                           Lower=(aux$Value*sel_bar)-qnorm(0.975)*aux$StdDev,
                           Upper=(aux$Value*sel_bar)+qnorm(0.975)*aux$StdDev,
                           param="f bar")
    
    Fbar.all<-rbind(Fbar.all,cbind(Fbar.dat,run=out.ss3$endyr))
    
    rm(aux,F.dat,Fbar.dat,sel,selectivity,endyr,i,idx,out.ss3,sel_bar,startyr)
  }
  
  rec <- bind_rows(modsSummary$recruits%>%mutate(variable = 'rec'),
                   modsSummary$recruitsSD%>%mutate(variable = 'rec sd'),
                   modsSummary$recruitsLower%>%mutate(variable = 'rec lower'),
                   modsSummary$recruitsUpper%>%mutate(variable = 'rec upper'))%>%
    filter(Yr %in% c(modsSummary$startyrs[1]:modsSummary$endyrs[1]))%>%
    select(-'Label')%>%
    pivot_longer(cols = c(paste(ass.yr),paste(ass.yr-1)), names_to = 'replist')%>%
    pivot_wider(names_from = variable)%>%
    mutate(cv = `rec sd`/rec)%>%
    filter(Yr <= as.numeric(replist))
  
  
  bio <- bind_rows(modsSummary$SmryBio%>%mutate(variable = 'bio'),
                   modsSummary$SpawnBioSD%>%mutate(variable = 'bio sd'))%>%
    filter(Yr %in% c(modsSummary$startyrs[1]:modsSummary$endyrs[1]))%>%
    select(-'Label')%>%
    pivot_longer(cols = c(paste(ass.yr),paste(ass.yr-1)), names_to = 'replist')%>%
    pivot_wider(names_from = variable)%>%
    mutate('bio lower' = bio - qnorm(0.975) * `bio sd`,
           'bio upper' = bio + qnorm(0.975) * `bio sd`,
           cv = `bio sd`/bio)%>%
    filter(Yr <= as.numeric(replist))

# plots


  ggplot(bio, aes(x = Yr,y=bio/1000000)) +
    geom_pointrange(aes(ymin = `bio lower`/1000000, ymax = `bio upper`/1000000,
                        shape = as.factor(replist), linetype = as.factor(replist)),
                    position = position_dodge(width=.5) ) +
    scale_shape_manual(values = c(1, 16)) +
    scale_linetype_manual(values = c(2, 1)) +
    theme(text = element_text(size = 14),
          plot.background =	element_rect(colour = NA, fill = NA),
          axis.text.x=element_text(size=14),
          axis.text.y=element_text(size=14),
          panel.grid.minor.x = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.minor.y = element_blank(),
          legend.position = c(0.9,0.875)) +
    labs(x="Year", y="Biomass 1+, million tonnes",shape="Assessment", linetype="Assessment")
  ggsave("report/run/timeseries_biomass.png",width=12,height = 8)
  
  # FISHING MORTALITY
  
  
  ggplot(Fbar.all, aes(x = Year,y=Value)) +
    geom_pointrange(aes(ymin = Lower, ymax = Upper,
                        shape = as.factor(run), linetype = as.factor(run)),
                    position = position_dodge(width=.5)) +
    scale_shape_manual(values = c(1, 16)) +
    scale_linetype_manual(values = c(2, 1)) +
    theme(text = element_text(size = 14),
          plot.background =	element_rect(colour = NA, fill = NA),
          axis.text.x=element_text(size=14),
          axis.text.y=element_text(size=14),
          panel.grid.minor.x = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.minor.y = element_blank(),
          legend.position = c(0.9,0.875)) +
    labs(x="Year",y=latex2exp::TeX('$Fbar_{2-5}$'),shape="Assessment", linetype="Assessment")
  ggsave("report/run/timeseries_fbar.png",width=12,height = 8)
  
  # RECRUITMENT
  
  ggplot(rec, aes(x = Yr,y=rec/1000000)) +
    geom_pointrange(aes(ymin = `rec lower`/1000000, ymax = `rec upper`/1000000,
                        shape = as.factor(replist), linetype = as.factor(replist)),
                    position = position_dodge(width=.5)) +
    scale_shape_manual(values = c(1, 16)) +
    scale_linetype_manual(values = c(2, 1)) +
    theme(text = element_text(size = 14),
          plot.background =	element_rect(colour = NA, fill = NA),
          axis.text.x=element_text(size=14),
          axis.text.y=element_text(size=14),
          panel.grid.minor.x = element_blank(),
          panel.grid.major.x = element_blank(),
          panel.grid.minor.y = element_blank(),
          legend.position = c(0.9,0.875)) +
    labs(x="Year",y="Age 0 recruits billions",shape="Assessment", linetype="Assessment")
  ggsave("report/run/timeseries_Recruits.png",width=12,height = 8)
  
# Tables  -------------------------------------------------------


  # Natural mortality

tbl_natmort <- out$Natural_Mortality[1,13:19]%>%
    dplyr::mutate(label = "M (year<sup>-1</sup>)") %>%
    dplyr::select(8, 1:7) %>%
    gt::gt()%>%
    gt::cols_label('6' = "6+", "label" = "")%>%
    gt::tab_spanner(
      label = "Age",
      columns = 2:8,
    ) %>%
    gt::fmt_passthrough(columns = 1, escape = F)
    
# Reference points

  load("./boot/initial/data/pil278c9a_refPoints_updated2026.RData")
  
  ref.pts <- t(data.frame(pil278c9a_ref.pts))
  ref.pts <- ref.pts[c(6,5,10,1,7,1),]
basis <- c("Blim = Hockey-stick change point","Bpa = Blim * exp(1.645 * σ),
σ = 0.165 (ICES, 2026)","Btrigger = Bpa","Fp.05; the F that leads to SSB ≥ Blim with 
95% probability (MSE).","Median Ftarget which maximizes yield 
without Btrigger (MSE)
","If Fpa < FMSY then FMSY = Fpa")

tbl_ref.pts <- tibble(BRP = names(ref.pts), Value = ref.pts, basis = basis)%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = Value,
    drop_trailing_zeros = T,
    decimals = 3,
    sep_mark = " "
  )


# Parameters table
tbl_params <- out$parameters%>%
  dplyr::filter(!is.na(Active_Cnt))%>%
  dplyr::select(Label,Value,Parm_StDev,Phase,Min,Max,Init)%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = c(2:3,7),
    decimals = 3
  )


# F-at-age (Fbar 2-5 years) table

selectivity <- out$ageselex%>%
  dplyr::filter(Fleet == 1 & Factor == "Asel2" & Yr %in% out$startyr:out$endyr)%>%
  dplyr::select("Yr",matches("[0-9]+"))

f.apical <- out$derived_quants%>%
  dplyr::filter(grepl("F_\\d", Label))%>%
  dplyr::select(Label,Value)%>%
  tidyr::separate(Label, into = c("Variable","Yr"),sep = "_",remove = TRUE,extra="drop")%>%
  filter(Yr <= ass.yr)

f.table2rep <- f.apical$Value*selectivity[,c("0","1","2","3","4","5","6")]%>%
  dplyr::mutate(refF = rowMeans(dplyr::select(.,"2","3","4","5")))
f.table2rep$Year <- f.apical$Yr

tbl_fatage <- f.table2rep%>%
  dplyr::rename_with(~paste0("Age ", .), grep("[0-9]+", names(.)))%>%
  dplyr::select(Year, refF, starts_with("Age"))%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = -Year,
    decimals = 3
  )%>%
  gt::tab_footnote(
    footnote = gt::md("refF is equal to Fbar(2-5), the reference fishing mortality, corresponding to the average F of ages 2 to 5 years."),
    locations = gt::cells_column_labels(
      columns = refF))

# N-at-age table

tbl_natage <- out$natage%>%
  dplyr::filter(Era=="TIME" & `Beg/Mid`=="B") %>%
  dplyr::select("Yr",matches("[0-9]+"))%>%
  dplyr::rename(Year = Yr)%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = -Year,
    decimals = 0,
    use_seps = FALSE
  )%>%
  gt::cols_label('6' = "6+")%>%
  gt::tab_spanner(
    label = "Age",
    columns = 2:8,
  ) 

# Catch-at-age

tbl_catage <- inputs$dat$agecomp%>%
  dplyr::filter(fleet == 1)%>%
  dplyr::select(year,matches("[0-9]+"))%>%
  dplyr::rename_with(~ gsub("^a", "", .x))%>%
  gt::gt()%>%
  gt::cols_label(year = "Year", '6' = "6+")%>%
  gt::tab_spanner(
    label = "Age",
    columns = 2:8 ) 

# Weights-at-age in the catch

tbl_weca <- out$wtatage%>%
  dplyr::filter(fleet == 1 & year<out$endyr)%>%
  dplyr::select(year,matches("[0-9]+"))%>%
  gt::gt()%>%
  gt::cols_label(year = "Year", '6' = "6+")%>%
  gt::tab_spanner(
    label = "Age",
    columns = 2:8 ) 


# Weights-at-age in the stock

tbl_west <- out$wtatage%>%
  dplyr::filter(fleet == 3)%>%
  dplyr::select(year,matches("[0-9]+"))%>%
  filter(year <= ass.yr)%>%
  gt::gt()%>%
  gt::cols_label(year = "Year", '6' = "6+")%>%
  gt::tab_spanner(
    label = "Age",
    columns = 2:8 ) 

# Maturity-at-age in the stock

mat <- out$wtatage%>%
  dplyr::filter(fleet == -2)%>%
  dplyr::filter(year <= ass.yr)%>%
  dplyr::select(matches("[0-9]+"))/out$wtatage%>%
  dplyr::filter(fleet == 3)%>%
  filter(year <= ass.yr)%>%
  dplyr::select(matches("[0-9]+"))

mat$Year <- out$startyr:out$endyr
mat$`0` <- 0

tbl_mat <- mat%>%
  dplyr::select(Year,matches("[0-9]+"))%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = 3:4,
    decimals = 3
  )%>%
  gt::cols_label('6' = "6+")%>%
  gt::tab_spanner(
    label = "Age",
    columns = 2:8
  )

# 
# #  Sardine in 8c and 9a: Summary table of the WGHANSA ass.yr assessment. 
# # CVs are presented for SSB, recruitment and Apical F (maximum F-at-age by year); 
# # biomass and landings in t, recruits in thousands of individuals, F in year -1
# 

tabSummary <- cbind(
  rec%>%
    filter(replist == paste(ass.yr))%>%
    select(Year = Yr,Recruits = rec,'CV recruits' = cv),
  bio%>%
    filter(replist == paste(ass.yr))%>%
    select('Biomass 1+' = bio, 'CV SSB' = cv),
  subset(Fbar.all, run == ass.yr)%>%
    select('F(2-5)' = Value,'CV FApical' = CV),
  Catch = out$catch[out$catch$Yr>=out$startyr,c("Obs")]
)%>%
  left_join(out$timeseries %>%
              select(Yr, SSB = SpawnBio),by = c(Year = "Yr"))%>%
  left_join(f.apical %>% 
              select(FApical = Value, Yr) %>% 
              mutate_at("Yr", as.integer),
            by = c(Year = "Yr"))%>%
  relocate(SSB, .before = `CV SSB`)%>%
  relocate(FApical, .before = `CV FApical`)


tabSummary%>%
  gt::gt()%>%
  gt::fmt_number(
    columns = starts_with("CV"),
    decimals = 3
  )%>%
  gt::gtsave("./report/run/tab_report.rtf")

# Save tables in RData file

save(tbl_catage,tbl_fatage,tbl_mat,tbl_natage,tbl_natmort,tbl_params,
     tbl_ref.pts,tabSummary,tbl_weca,tbl_west,rec, bio, Fbar.all, file="report/run/tablesReport.RData")

save.image(file = "report/run/reportData.RData")


# Session info ------------------------------------------------------------

sessionInfo()

# End of script -----------------------------------------------------------

rm(list = ls())
