# Script information ------------------------------------------------------

# run stochastic short-term forecast in SS for pil.27.8c9a 

# based on code for the two hake stocks and southern horse mackerel

# Authors: Leire Citores (lcitores@azti.es), Leire Ibaibarriaga (libaibarriaga@azti.es)

# Modified by Laura Wise: 2026/11/19

# Load libraries --------------------------------------------------------------

library(r4ss)
library(tidyverse)
library(icesAdvice) # for ICES rounding

# Set directories ---------------------------------------------------------

getwd()

# directory of the SS3 run

run.dir <- "model/run/"

# directories for STF

stf.dir   <- file.path("model","stf_SS3","stf")
stf_files.dir <- file.path(stf.dir, "stf_files")

# Load basic objects ------------------------------------------------------

# # load reference points
load("./boot/data/pil278c9a_refPoints_updated2026.RData")

Blim <- pil278c9a_ref.pts$Blim
Fpa <- Fmsy <- pil278c9a_ref.pts$Fpa # our Fmsy is equal to Fpa


# copy forecast file
file.copy(file.path(run.dir, "forecast.ss"), file.path(stf_files.dir, "forecast.ss"),overwrite = TRUE)

# read in the forecast file
fore <- r4ss::SS_readforecast(file = file.path(stf_files.dir, "forecast.ss"),verbose = FALSE)
fore

fore$Nforeca

# Number of forecast years
Nfor <- fore$Nforecastyrs 
Nfor # 2

# read in assessment output
replist <- SS_output(dir = run.dir, verbose=TRUE, printstats=TRUE) ## read

# Intermediate year -------------------------------------------------------

# number of years (-1) over which to average F's for the interim year
Naver <- 0  # note that in this case there is no interim year

# exploitation by fleet. note this includes the forecast years
dat <- replist$exploitation
# keep year, seas and fleets
dat <- dat %>% select(-Seas_dur, -F_std, -annual_F, -annual_M)
head(dat) 
tail(dat) #values for endyr+1 and endyr+2 are around 0.6, why so high?

# define start and end years
startyear <- max(dat$Yr)-Nfor-Naver # assessment year
endyear   <- max(dat$Yr)-Nfor # assessment year
# interyear <- endyear # In our case there is no intermediate year. it is the assessment year
  
# average of the last (Naver+1) years across seasons and fleets

data_int <- dat %>% 
  filter(Yr>=startyear & Yr<=endyear) %>% 
  select(-Yr)
data_int

# plot aver
ggplot(subset(dat, Yr <= endyear), aes(Yr, purse_seine))+
  geom_point()+
  geom_line()+
  geom_hline(data=data_int, aes(yintercept=purse_seine), col=2)+
  geom_vline(xintercept=c(startyear, endyear), lty=2)+
  #facet_grid(~Seas)+
  ggtitle("Exploitation (F)")

## input for intermediate year data. In this case, it is the last year

Year  <- endyear+1
fore_dat_int       <- data.frame(Year)
fore_dat_int$Seas  <- data_int$Seas
fore_dat_int$Fleet <- 1
fore_dat_int$F     <- as.vector(as.matrix(subset(data_int, select=-Seas)))
fore_dat_int

# F status quo ------------------------------------------------------------

# # Fsq is the last year F

datmul <- replist$exploitation %>%
  filter(Yr == endyear) 
Fsq <- datmul$F_std
Fsq

# F multipliers -----------------------------------------------------------

# Final values multipliers
FMult <- c(seq(0,3,by=0.05),seq(4,10,by=0.5))
if(exists("interpolated_Fmults")){ #for when this script needs to run the second time for interpolated values
  FMult<-c(FMult,na.omit(interpolated_Fmults))
}

FMult_names <- paste0("FMult",FMult)
l_FMult <- length(FMult)

save(FMult, FMult_names,#nfleet,
     file = file.path(stf.dir, "FMult.RData"))

# Recruitment assumption --------------------------------------------------

# Get assessment outputs for geomean recruitment
ass.sum <- SSsummarize(SSgetoutput(dirvec=run.dir))
hist.rec <- as.data.frame(ass.sum$recruits) %>% 
  filter(Yr %in% (ass.sum$startyrs):(ass.sum$endyrs)) %>% .[,1]  # all series
virg.rec <- as.data.frame(ass.sum$recruits) %>% 
  filter(Label == "Recr_Virgin") %>% .[,1]

# GM recruitment
gmrec <- exp(mean(log(as.data.frame(ass.sum$recruits)%>%
                        filter(Yr %in% (ass.sum$endyrs-4):ass.sum$endyrs) %>%
                        .[,1])))
gmrec

# Create forecast file for default SR model -------------------------------

## create data for following forecast years using Fmult
# note that there is no interim year
aux=fore_dat_int
for (i in 1:length(FMult)) {
  fore_dat <- NULL
  aux_fore <- fore_dat_int
  # Forecast year (alternative Fs based on multipliers for all years)
  for(j in 1:Nfor){
    aux_fore$Year <- endyear+j  # CHECK THESE   
    aux_fore$F    <- FMult[i]*aux$F
    fore_dat <- rbind(fore_dat, aux_fore)
  }

  # input 
  fore$InputBasis <- 99 # options: 99 for F, 2 for Catch
  fore$ForeCatch  <- fore_dat # input ForeCatch(orF) data

  # IF WE WANT TO CHANGE THE R SCENARIO, UNCOMMENT 
  #   # Mean of historical recruitments 
  #   # fore$fcast_rec_option <- 3 # Mean of last x years (set in Fcast_years)
  #   # fore$Fcast_years[c(5:6)] <- c(-999,0) # whole series (i.e. not excluding latest year) - as it is currently
  #   # as we want the geometric mean, we calculate value relative to virgin rec
     fore$fcast_rec_option <- 2 #= value*(virgin recruitment)
     fore$fcast_rec_val <- gmrec/virg.rec # geomean / virgin rec
  
  # write all forecast files/scenarios
  r4ss::SS_writeforecast(fore, dir = stf_files.dir, file = paste0("forecast_",FMult_names[i], ".ss"), 
                         overwrite = TRUE, verbose = FALSE)
    
}



# Prepare folders for STF -------------------------------------------------

# create forecast folder and subfolders

for (i in 1:length(FMult)){
  # create subfolders for each Fmult scenario  
  dir.Fmult <- file.path(stf.dir, FMult_names[i])
  
  if (dir.exists(dir.Fmult)) { warning("The scenario for ", FMult_names[i], " has already been run"); next() }
  
  dir.create(path = dir.Fmult, showWarnings = F, recursive = T)

  # copy the SS base files in every TAC subfolder 
  file.copy(file.path(run.dir, "starter.ss"), file.path(dir.Fmult, "starter.ss"),overwrite = T)
  file.copy(paste(run.dir, "sardine_new.ctl", sep="/"), paste(dir.Fmult, "sardine_new.ctl", sep="/"),overwrite = T)
  file.copy(paste(run.dir, "sardine.dat", sep="/"), paste(dir.Fmult, "sardine.dat", sep="/"),overwrite = T)	
  #file.copy(paste(run.dir, "ss3.par", sep="/"), paste(dir.Fmult, "ss3.par", sep="/"),overwrite = T) # is this NEEDED???
  file.copy(paste(run.dir, "ss3.exe", sep="/"), paste(dir.Fmult, "ss3.exe", sep="/"),overwrite = T)
  file.copy(paste(run.dir, "wtatage.ss", sep="/"), paste(dir.Fmult, "wtatage.ss", sep="/"),overwrite = T)
  
  #copy the forecast file
  file.copy(paste(stf_files.dir, paste0("forecast_",FMult_names[i],".ss") , sep="/"),
            paste(dir.Fmult, "forecast.ss", sep="/"),overwrite = T)

  # Edit "starter.ss" 
  starter <- SS_readstarter(file.path(dir.Fmult, "starter.ss"), verbose = FALSE)
  # - use ss.par estimates (0=use init values in control file; 1=use ss.par)
  starter$init_values_src <- 0 # to use the parameters estimates 
  # - turn off estimation for parameters entering after this phase
  #starter$last_estimation_phase <- 0
  # # Range of years for SD report (set to projection period)
  # starter$minyr_sdreport <- dtyr+1
  # starter$maxyr_sdreport <- dtyr+3
  # Save file
  SS_writestarter(starter, dir = dir.Fmult, verbose = FALSE, overwrite = TRUE)
  

}


# Run STF -----------------------------------------------------------------

# run in a loop 
for (i in 1:length(FMult)) {
  print(paste("Running scenario", FMult[i]))
  r4ss::run(dir = file.path(stf.dir, paste0("FMult",FMult[i])),
            exe = "ss3.exe",
            #extras="-nohess",
            skipfinished = FALSE)
}

# Session info ------------------------------------------------------------

sessionInfo()

# End of script -----------------------------------------------------------

rm(list=ls())
