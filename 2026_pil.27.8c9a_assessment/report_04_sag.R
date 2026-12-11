################################################################################
#  WGHANSA pil.27.8c9a - Standard Graphs table                                 #
#------------------------------------------------------------------------------#
#   created by: Sonia Sanchez (AZTI-Tecnalia) for nothern hake                 #
#             09/05/2023; modified by Leire Citores for Bay of Biscay          #
#   adapted by Laura Wise for sardine in the Iberian Coast                     #
################################################################################

# filling Standard Graphs table and saving it in ICES repository


# Copyright: AZTI, 2023
# Author: Sonia Sanchez (AZTI) (<ssanchez@azti.es>)
#
# Distributed under the terms of the GNU GPLv3

# Based on code from Hans Gerritsen

rm(list = ls())

#==============================================================================
# LIBRARIES                                                                ----
#==============================================================================

library(icesSAG)
library(openxlsx)


#==============================================================================
# LOAD data and assessment output                                          ----
#==============================================================================

# load("data/inputData.RData") 
# 
# load("report/run/tablesReport.RData")
# 
# load("output/run/2025_pil_27.8c9a_run_outputs.RData")

load("report/run/reportData.RData")

#==============================================================================
# TOKEN                                                                    ----
#==============================================================================

# You can generate a token like this:
# first log in on  https://standardgraphs.ices.dk/manage
# then go to sg.ices.dk/manage/CreateToken.aspx
# paste the token below after SG_PAT=

cat("# Standard Graphs personal access token",
    "SG_PAT=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJhdWQiOiJodHRwOi8vdGFmLmljZXMuZGsiLCJpc3MiOiJodHRwOi8vdGFmLmljZXMuZGsiLCJleHAiOjE3NjQyNTU5NzEsImlhdCI6MTc2NDE2OTU3MSwibmJmIjoxNzY0MTY5NTcxLCJodHRwOi8vc2NoZW1hcy54bWxzb2FwLm9yZy93cy8yMDA1LzA1L2lkZW50aXR5L2NsYWltcy9uYW1lIjoibHdpc2VAaXBtYS5wdCIsImp0aSI6IjBjMzM0ZTA0LTVhZDYtNDExYy05YTZmLWM2NmZmYWY0OGIxOCIsImh0dHA6Ly9zY2hlbWFzLnhtbHNvYXAub3JnL3dzLzIwMDUvMDUvaWRlbnRpdHkvY2xhaW1zL2VtYWlsYWRkcmVzcyI6Imx3aXNlQGlwbWEucHQiLCJVc2VyRW1haWwiOiJsd2lzZUBpcG1hLnB0IiwiRW1haWwiOiJsd2lzZUBpcG1hLnB0In0.gDrofkLC2dJVilws7rfGZR9DSlLPzpzO-5RbgTlGPyk", # replace with your own token
    sep = "\n",
    file = "~/.Renviron_SG")
options(icesSAG.use_token = TRUE)



#==============================================================================
# DATA  needed                                                                   ----
#==============================================================================

stockcode <- 'pil.27.8c9a'

summ_out<-SSsummarize(list(out,out))

startyear <- out$startyr

SSB <- filter(summ_out$SmryBio,Yr %in% startyear:ass.yr)[,1]
SSBupper <- filter(summ_out$SmryBio,Yr %in% startyear:ass.yr)[,1]
SSBlower <- filter(summ_out$SpawnBioLower,Yr %in% startyear:ass.yr)[,1]

Rec <- filter(summ_out$recruits,Yr %in% startyear:ass.yr)[,1]
Recupper <- filter(summ_out$recruitsUpper,Yr %in% startyear:ass.yr)[,1]
Reclower <- filter(summ_out$recruitsLower,Yr %in% startyear:ass.yr)[,1]

Fvalue <- filter(summ_out$Fvalue,Yr %in% startyear:ass.yr)[,c(1,4)]
Fvalueupper <- filter(summ_out$FvalueUpper,Yr %in% startyear:ass.yr)[,c(1,4)]
Fvaluelower <- filter(summ_out$FvalueLower,Yr %in% startyear:ass.yr)[,c(1,4)]

Catches <- out$catch%>%filter(Fleet == 1)%>% select(Yr, Obs) %>% filter(Yr %in% startyear:ass.yr)

Catch_F <- Catches %>%
  left_join(Fvaluelower, by='Yr')%>%
  left_join(Fvalue, by='Yr') %>%
  left_join(Fvalueupper, by='Yr') 

names(Catch_F)<-c("Year","Catches","Fvaluelower","Fvalue","Fvalueupper")

# 
# tab_sag<-cbind(Catch_F,Reclower,Rec,Recupper,SSBlower,SSB,SSBupper)
# 
# tab_for_sag<-write.csv(tab_sag,"report/tab_sag.csv")

# STOCK INFORMATION
Blim <- pil278c9a_ref.pts$Blim
Bpa <- pil278c9a_ref.pts$Bpa


# icesSAG:::validNames("stockInfo")


info <- stockInfo( StockCode = 'pil.27.8c9a',           # grep("pil", icesVocab::getCodeList("ICES_StockCode")$Key, value = TRUE)
                   AssessmentYear = ass.yr, 
                   ContactPerson = 'lwise@ipma.pt', 
                   StockCategory = 1.0, 
                   ModelType = 'AL',                         # icesVocab::getCodeList("AssessmentModelType") 
                   ModelName = 'SS3',                        # icesVocab::getCodeList("AssessmentModelName") 
                   Blim = Blim, Bpa = Bpa,
                   Fage='Fbar[2-5]', RecruitmentAge = 0, 
                   CatchesLandingsUnits = 't', 
                   ConfidenceIntervalDefinition = '95%', 
                   RecruitmentUnits = 'NE3', 
                   StockSizeUnits = 't', 
                   StockSizeDescription = 'Other', # icesVocab::getCodeList("StockSizeIndicator") 
                   Purpose = 'Advice'
)

info$StockCategory <- 1 

# icesSAG:::validNames("stockFishdata")

fishdata <- stockFishdata( Year = out$startyr:out$endyr, 
                           Low_Recruitment = rec$`rec lower`[rec$replist == ass.yr],
                           Recruitment = rec$rec[rec$replist == ass.yr],
                           High_Recruitment = rec$`rec upper`[rec$replist == ass.yr], 
                           Low_StockSize = bio$`bio lower`[bio$replist == ass.yr],
                           StockSize = bio$bio[bio$replist == ass.yr],
                           High_StockSize = bio$`bio upper`[bio$replist == ass.yr],
                           Catches=out$catch[out$catch$Yr>=out$startyr,c("Obs")],
                           Landings = out$catch[out$catch$Yr>=out$startyr,c("Obs")],
                           Low_FishingPressure = Fbar.all$Lower[Fbar.all$run == ass.yr], FishingPressure = Fbar.all$Value[Fbar.all$run == ass.yr], High_FishingPressure = Fbar.all$Upper[Fbar.all$run == ass.yr]
)

fishdata$Low_FishingPressure[fishdata$Year == ass.yr] <- NA
fishdata$High_FishingPressure[fishdata$Year == ass.yr] <- NA

write.csv(fishdata,"report/tab_sag.csv")


#==============================================================================
# UPLOAD                                                                   ----
#==============================================================================

key <- icesSAG::uploadStock(info, fishdata)

xmlfile <-icesSAG::createSAGxml(info, fishdata)

cat(xmlfile,  file= "output/myxmlfile.xml")

fileSAG <- readSAGxml(xmlfile)

sag_use_token(TRUE)
findAssessmentKey('pil.27.8c9a', 2026, full = TRUE)

