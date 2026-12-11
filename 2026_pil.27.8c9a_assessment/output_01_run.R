# Script information ------------------------------------------------------

# generate the outputs from stock assessment for pil.27.8c9a 

# Authors: Laura Wise (lwise@ipma.pt)

# Date: 2026

# Load packages -----------------------------------------------------------

library(icesTAF)
library(r4ss)
library(tidyverse)
library(lubridate)

# Setup and read in files -----------------------------------------------------

# set assessment year (interim year)

ass.yr <- lubridate::year(Sys.Date())

# directory with output files

dir.out <- file.path("model/run")

# directory to save plots and tables

res.plots <- file.path("output/run")

# read in ss3 files 

inputs <- r4ss::SS_read(dir = dir.out, verbose = TRUE)

# Create the standard ss3 plots -----------------------------------------------

out <- r4ss::SS_output(dir = dir.out,forecast=FALSE)

r4ss::SS_plots(replist = out, dir = res.plots, maxyr = ass.yr)

# Save input files and output --------------------------------------------------

save.image(file = paste0("output/run/", ass.yr, "_pil_27.8c9a_run_outputs.RData"))

# End of script -----------------------------------------------------------

rm(list=ls())




