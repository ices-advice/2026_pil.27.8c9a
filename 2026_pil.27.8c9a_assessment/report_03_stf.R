# Script information ------------------------------------------------------

# generate the tabs & figs for the report for ane.27.8 

# Authors: Leire Citores (lcitores@azti.es), Leire Ibaibarriaga (libaibarriaga@azti.es)

# Date: 2026/11/24

# Load packages -----------------------------------------------------------

library(icesTAF)
library(r4ss)
library(reshape2)
library(ss3diags)
library(tidyverse)
library(FLCore)
library(gt)

# Load data ---------------------------------------------------------------

load("output/stf/out_stf.RData")

# HCR rule plot -----------------------------------------------------------
# use in the presentation

biomass <- seq(0,600000, by = 1000)

#Specify the biomass and fishing mortality trigger points of the HCRs
B1 <- 112943
F1 <- 0.064
Ftarget <- 0.15
B2 <- 252523
B3 <- 446331

Brefs <- c(B1,B2,B3)

b.pos <- findInterval(biomass, Brefs)
Fs   <- ifelse(b.pos==0,0,ifelse(b.pos == 1,(0-F1)*B1/(B2-B1) + (F1/(B2-B1))*biomass,
                                  ifelse(b.pos == 2,(F1-(Ftarget-F1)*B2/(B3-B2)) + 
                                           ((Ftarget-F1)/(B3-B2))*biomass,Ftarget)))

Fs

data.frame(biomass = biomass, F = Fs)%>%
  ggplot(aes(x=biomass, y = F))+
  geom_line()+
  geom_vline(xintercept = round(Table_fmult$`B1+2027`[1],0),linetype="dashed")+
  annotate("text", x = round(Table_fmult$`B1+2027`[1],0), y = 0, label = "B1+ in interim year + 1")+
  geom_hline(yintercept = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.12"],4),linetype="dashed")+
  annotate("text", y = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.12"],4)+0.005, x = 1.0e+5, label = "Ftg_0.12 in interim year + 1")+
geom_hline(yintercept = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.13"],4),linetype="dashed")+
  annotate("text", y = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.13"],4)+0.005, x = 1.0e+5, label = "Ftg_0.13 in interim year + 1")+
geom_hline(yintercept = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.14"],4),linetype="dashed")+
  annotate("text", y = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.14"],4)+0.005, x = 1.0e+5, label = "Ftg_0.14 in interim year + 1")+
geom_hline(yintercept = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.15"],4),linetype="dashed")+
  annotate("text", y = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.15"],4)+0.005, x = 1.0e+5, label = "Ftg_0.15 in interim year + 1")+
geom_hline(yintercept = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.16"],4),linetype="dashed")+
  annotate("text", y = round(Final_table$`Fbar[2-5]2027`[Final_table$name=="F[2-5]2027 = Ftg_0.16"],4)+0.005, x = 1.0e+5, label = "Ftg_0.16 in interim year + 1")
ggsave("report/stf/HCR_MP.png",width = 6, height = 4)

# Starting year of the STF-------------------------------------------------
load("./output/toFLR/pilStock.RData")

# table for report
tbl_stf_inputs <- bind_cols(Age=c(0:6),
                            Numbers=as.vector(pil.stock@stock.n[,ac(forecastSummary$endyrs[1])]),
                            'Stock weights'=as.vector(pil.stock@stock.wt[,ac(forecastSummary$endyrs[1])]),
                            'Catch weights'=as.vector(pil.stock@catch.wt[,ac(forecastSummary$endyrs[1])]),
                            Maturity=round(as.vector(pil.stock@mat[,ac(forecastSummary$endyrs[1])]),3),
                            M=as.vector(pil.stock@m[,ac(forecastSummary$endyrs[1])]),
                            F=round(as.vector(pil.stock@harvest[,ac(forecastSummary$endyrs[1])]),3))%>%
  gt::gt()%>%
  gt::tab_header(
    title = paste0('Year = ',forecastSummary$endyrs[1]))%>%
  gt::tab_source_note(
    source_note = paste0("Recruitment in ",forecastSummary$endyrs[1]+1," = ",c(Recr%>%filter(Yr==forecastSummary$endyrs[1]+1))[1]))%>%
  gt::tab_source_note(
    source_note = paste0("Stock weights, catch weights, maturity and mortality are the same as in ", forecastSummary$endyrs[1]))
  

# STF plot ----------------------------------------------------------------

ggplot(Table_fmult,aes(Fmult,pBpa2028))+
  geom_point()+
  geom_line()+
  #xlim(0,2)+ylim(0,0.005)+
  theme_bw()+
  ylab("p(B1+2028<Bpa)")

ggplot(Table_fmult,aes(Fmult,pBlim2028))+
  geom_point()+
  geom_line()+
  #xlim(0,2)+ylim(0,0.005)+
  theme_bw()+geom_hline(yintercept = 1)+
  ylab("p(B1+2027<Blim)")

ggplot(Table_fmult,aes(`Fbar[2-5]2027`,`B1+2028`))+
  geom_line()+
  theme_bw()+
  geom_ribbon(aes(ymin=`B1+Lower2028`,ymax=`B1+Upper2028`),alpha=0.3,col=NA)
# +
#   geom_hline(yintercept = pil278c9a_ref.pts$Blim, linetype = 'dashed')+
#   geom_hline(yintercept = pil278c9a_ref.pts$Bpa, linetype = 'dashed')
ggsave("report/stf/B1plusVersusFbar.png",width = 6, height = 4)              


bio1plus   <- as.data.frame(forecastSummary[["SmryBio"]])

#plot SSB
bio1plus_long<-filter(bio1plus,Yr<=endyear+2 & Yr>=startyear) %>%
  select(-Label)%>%
  pivot_longer(cols = starts_with("FMult"), names_to = "Fmult", values_to = "B1+")

ggplot(bio1plus_long%>%filter(Yr > 2010),
       aes(Yr,`B1+`,col=Fmult))+
  geom_line()+
  geom_point()+
  theme(legend.position = "none")
ggsave("report/stf/fbarScenarios.png",width = 6, height = 4)


tbl_stf_outputs <- subset(Final_table, 
                          name != c("F[2-5]2027 = Flim"))[,c("name","Catches2027", "Fbar[2-5]2027", "B1+2028","SSBchange","TACchange","ADVchange","pBlim2028")]%>%
  gt::gt()%>%
  gt::tab_header(
    title= "B1+ 2027 = 426 194 tonnes; Catch 2026 = 50 582 tonnes ; F 2026 = 0.133")%>%
  gt::cols_label(
    `Fbar[2-5]2027` = gt::html("F (2027)"),
    Catches2027 = gt::html("Catch (2027)"),
    `B1+2028` = gt::html("Biomass 1+ (2028)"),
    SSBchange = gt::html("% Biomass 1+ change"),
    TACchange = gt::html("% Quota change"),
    ADVchange = gt::html("% Advice change"),
    pBlim2028 = gt::html("Probability of B1+ falling below Blim in 2028")
  )%>%
  gt::tab_footnote(
    footnote = gt::md("Biomass 1+ in 2028 relative to Biomass 1+ in 2027 (426 194 tonnes)."),
    locations = gt::cells_column_labels(
      columns = SSBchange))%>%
  gt::tab_footnote(
    footnote = gt::md("Advised catches in 2027 compared to sum quotas in SP+PT in 2026 (50 294 tonnes)"),
    locations = gt::cells_column_labels(
      columns = TACchange))%>%
  gt::tab_footnote(
    footnote = gt::md("Advised catches in 2027 compared to advised catches in 2026 (38 978 tonnes)"),
    locations = gt::cells_column_labels(
      columns = ADVchange))%>%
    gt::tab_footnote(
      footnote = gt::md("The probability of B1+ being below Blim in 2028. This probability relates to the short-term probability of B1+ < Blim and is not comparable
to the long-term probability of B1+ < Blim tested in simulations when estimating fishing mortality reference points."),
      locations = gt::cells_column_labels(
        columns = pBlim2028))%>%
  gt::fmt_number(columns = starts_with(c("S","T","A","F")),decimals = 3,use_seps = F)%>%
  gt::fmt_number(columns = starts_with("P"),decimals = 5,use_seps = F)%>%
  gt::fmt_number(columns = starts_with("C"),decimals = 0,use_seps = F)

tbl_stf_outputs%>%gtsave(filename = "./report/stf/tbl_outputs_stf.png", expand = 10)

############################################
### STILL HAVE TO UPDATE THIS SECTION ######
############################################

# # For new sub-section of STF section in report ---------------------------------
# 
# inputForecastNew <- as.data.frame(tbl_stf_inputs[["_data"]]) %>% mutate(Year = endyear)
# 
# tables_template <- new.env()
# load("D:/GitHUB/ices-taf/2025_pil27.8c9a_assessment/report/stf/tablesSTF_2026.RData")
# 
# inputForecastOld <- with(tables_template,as.data.frame(tbl_stf_inputs[["_data"]]))
# inputForecastOld$Year <- endyear-1
# 
# # Table and Figure that compares forecast inputs of previous year and this year
# inputs <-
#   bind_rows(inputForecastNew,inputForecastOld) %>%
#   mutate_all(as.numeric) %>%
#   mutate(Numbers = as.numeric(Numbers)/1e6)%>%
#   pivot_longer(cols= 2:7,names_to = 'Variable',values_to = 'Value')%>%
#   filter(Variable !='M')%>%
#   mutate(Year = as.factor(Year),
#          Variable = factor(Variable,levels=c('Numbers','Stock weights','Catch weights','Maturity','F')))
# 
# inputs%>%ggplot(aes(x=Age,y=Value,group=Year,colour=Year))+
#   geom_line()+
#   facet_grid(Variable ~ ., scales = 'free_y')+
#   theme_bw()
# ggsave('./report/stf/compareForecastInputs.png')
# 
# load("D:/GitHUB/ices-taf/2025_pil27.8c9a_assessment/output/stf/out_stf.RData", envir = tables_template)
# load("D:/GitHUB/ices-taf/2025_pil27.8c9a_assessment/output/toFLR/pilStock.RData", envir = tables_template)

# # Table and Figure that compares forecast of previous year natage in TAC year with
# # this year assessment natage in intermediate year (final year of assessment)
# 
# stf_inputs_Old <- with(tables_template,tbl_stf_outputs[["_data"]])
# pil.stockOld <- with(tables_template, pil.stock)
# natage <- data.frame(Age = 0:6,Assessment = inputForecastNew$Numbers,Forecast= stf_inputs_Old$Numbers)
# 
# natage%>%
#   gt::gt()%>%gt::gtsave("./report/stf/tab_NageAssessment_Forecast.rtf")
# 
# natage%>%
#   mutate_all(as.numeric) %>%
#   pivot_longer(cols=-1,names_to = 'Type',values_to = 'Numbers')%>%
#   mutate(Numbers = as.numeric(Numbers)/1e6)%>%
#   ggplot(aes(Age,Numbers,colour=Type)) + geom_line()+
#   theme_bw()
# ggsave('./report/stf/compareNatage.png')
# 
# 
# stfOld <- with(tables_template,Final_table)
# 
# tribble(
#   ~Variable, ~Year, ~LastYear, ~ThisYear,
#   "Recruitment", "Intermediate", as.numeric(stock.n(pil.stockOld)[1,ac(endyear-1)]), as.numeric(stock.n(pil.stock)[1,ac(endyear)]),
#   "Recruitment", "TAC", as.numeric(stock.n(pil.stockOld)[1,ac(endyear)]), forecastModels[[1]]$natage$`0`[forecastModels[[1]]$natage$Yr==endyear+1 & forecastModels[[1]]$natage$`Beg/Mid`=="B"],
#   "Catch", "Intermediate", round(as.numeric(catch(pil.stockOld)[1,ac(endyear-1)]),0), round(as.numeric(catch(pil.stock)[1,ac(endyear)]),0),
#   "Catch", "TAC", round(stfOld$Catch_2025[stfOld$F==pil278c9a_ref.pts$Fpa][1],0), round(Final_table$Catches2026[Final_table$`Fbar[2-5]2026`==pil278c9a_ref.pts$Fpa],0),
#   "F target", "Intermediate", as.numeric(icesAdvice::icesRound(fbar(pil.stockOld)[,ac(endyear-1)])), Final_table$`Fbar[2-5]2026`[Final_table$name=="Fsq x 1"],
#   "F target", "TAC", pil278c9a_ref.pts$Fpa, pil278c9a_ref.pts$Fpa
# )%>%
#   gt::gt()%>%gt::gtsave("./report/stf/tab_compareRecCatchF.rtf")
# 
# # Table comparing natage from old assessment and new assessment
# nbrs <- as.data.frame(round(drop(stock.n(pil.stock)[,ac((endyear-3):(endyear-1))]/stock.n(pil.stockOld)[,ac((endyear-3):(endyear-1))]),2))
# bio <- as.data.frame(round(drop((stock.n(pil.stock)[,ac((endyear-3):(endyear-1))]*stock.wt(pil.stock)[,ac((endyear-3):(endyear-1))])/(stock.n(pil.stockOld)[,ac((endyear-3):(endyear-1))]*stock.wt(pil.stockOld)[,ac((endyear-3):(endyear-1))])),2))
# 
# nbrs$variable <- "numbers"
# bio$variable <- "biomass"
# 
# bind_rows(nbrs,bio)%>%
#   gt::gt()%>%gt::gtsave("./report/stf/tab_newOldAssessment.rtf")
# 
# save(tbl_stf_inputs, tbl_stf_outputs, Final_table, inputs, natage, file="report/stf/tablesSTF_2026.RData")

# Session info ------------------------------------------------------------

sessionInfo()

# End of script -----------------------------------------------------------

rm(list = ls())




