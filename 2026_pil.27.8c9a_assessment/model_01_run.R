# Script information ------------------------------------------------------

# run stock assessment for pil.27.8c9a 
# settings: spaly

# Authors: Laura Wise (lwise@ipma.pt)

# Date: 2026

# Load packages -----------------------------------------------------------
library(icesTAF)
library(r4ss)

# Get input files --------------------------------------------------------

cp("boot/data/sardine.dat", "model/run")
cp("boot/data/sardine.ctl", "model/run")
cp("boot/data/forecast.ss", "model/run")
cp("boot/data/starter.ss", "model/run")
cp("boot/data/wtatage.ss", "model/run")

# Get model executable ----------------------------------------------------
cp("boot/software/ss3.exe", "model/run")

# Run SS

r4ss::run(dir = "model/run", exe = "ss3", skipfinished = FALSE)

# Fit bias ramp
out <- r4ss::SS_output(dir = "model/run", forecast=FALSE)

SS_fitbiasramp(out, newctl="model/run/sardine_new.ctl", oldctl="model/run/sardine.ctl")

starter <- r4ss::SS_readstarter(file='model/run/starter.ss',verbose = TRUE)

starter$ctlfile <- "sardine_new.ctl"

r4ss::SS_writestarter(starter, dir = "model/run", overwrite = TRUE)

r4ss::run(dir = "model/run", exe = "ss3", skipfinished = FALSE)

# Session info ------------------------------------------------------------

sessionInfo()

# End of script -----------------------------------------------------------

rm(list=ls())

