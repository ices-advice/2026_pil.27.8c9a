# Script information ------------------------------------------------------

# run retrospective analysis for pil.27.8c9a 

# Authors: Laura Wise (lwise@ipma.pt)

# Date: 2026

# Load packages -----------------------------------------------------------

library(r4ss)
library(icesTAF)
library(lubridate)

# Run retrospective analysis ----------------------------------------------

# copy files to the retro directory --

retro_dir <- "./model/retro"

r4ss::copy_SS_inputs(dir.old = "./model/run", dir.new = retro_dir,overwrite = TRUE) # copy over the stock synthesis model

# copy ss3 to the retro directory --

# Get model executable --
TAF::cp("boot/software/ss3.exe", "model/retro")

# do retros from the current year to -5 --
# this creates and runs all the retros

r4ss::retro(dir = retro_dir, oldsubdir = "", newsubdir = "", 
           years = 0:-5,exe = "ss3.exe")

# Set ass.yr
ass.yr <- year(Sys.Date())

# Change files of retros because automatic retro is not appropriate for our case --
# Were we have survey data until the interim year (y+1) and fishing mortality until the previous year (y).
# use function setRetros

source("boot/software/aux_functions.R")

setRetros(dir.retro = retro_dir,ass.yr = ass.yr,"retro-1")
setRetros(dir.retro = retro_dir,ass.yr = ass.yr,"retro-2")
setRetros(dir.retro = retro_dir,ass.yr = ass.yr,"retro-3")
setRetros(dir.retro = retro_dir,ass.yr = ass.yr,"retro-4")
setRetros(dir.retro = retro_dir,ass.yr = ass.yr,"retro-5")

# check converge of all retros

#read all retros
out_retro1 <-  r4ss::SS_output(dir = "model/retro/retro-1/", forecast=FALSE)
out_retro2 <-  r4ss::SS_output(dir = "model/retro/retro-2/", forecast=FALSE)
out_retro3 <-  r4ss::SS_output(dir = "model/retro/retro-3/", forecast=FALSE)
out_retro4 <-  r4ss::SS_output(dir = "model/retro/retro-4/", forecast=FALSE)
out_retro5 <-  r4ss::SS_output(dir = "model/retro/retro-5/", forecast=FALSE)

#maximum gradient must be very small, <1
ifelse(out_retro1$maximum_gradient_component <1,'ok','run setRetros function again')
ifelse(out_retro2$maximum_gradient_component <1,'ok','run setRetros function again')
ifelse(out_retro3$maximum_gradient_component <1,'ok','run setRetros function again')
ifelse(out_retro4$maximum_gradient_component <1,'ok','run setRetros function again')
ifelse(out_retro5$maximum_gradient_component <1,'ok','run setRetros function again')

# usually changing the number of iterations for tuning F in hybrid method is enough
# they recommend between 3 to 7. Tend to be lower values that higher to converge
# funtion setRetros already tries this modification but just once
# sometimes we need more runs.

# Session info ------------------------------------------------------------

sessionInfo()

# End of script -----------------------------------------------------------

rm(list=ls())

