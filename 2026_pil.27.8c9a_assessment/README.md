# 2026_pil.27.8c9a_assessment - Sardine (*Sardina pilchardus*) in Divisions 8.c and 9.a (Cantabrian Sea and Atlantic Iberian waters) - WGHANSA (ADGHANSA)

The assessment model is structured according to the Transparent Assessment Framework (TAF) 
and is executed following the settings defined in the stock annex 
(ICES, 2023.[https://doi.org/10.17895/ices.pub.24772089](https://doi.org/10.17895/ices.pub.24772089)).

All input data and software are provided in the `/boot/initial` directory. 
The main directory contains several R scripts used to produce all analyses 
(see **Structure of the code** section below for details).

There is also a file in the main directory that generates the presentation of the assessment for the Working Group meeting

---

### Getting Started

Clone the repository to your local workspace.

1. Use `runTAF.R` to run the assessment and produce the outputs.

---

### Structure of the Code

Four main scripts are used — `data.R`, `model.R`, `output.R`, and `report.R` — which sequentially source several sub-scripts:

#### `data.R`
Prepares the data to run the assessment, saved in the `/data` folder.

#### `model.R`
- `model_01_run.R`: Runs the assessment using Stock Synthesis (SS) with the input data and settings from the stock annex and `/data/ss3ModelStructure.csv`.
- `model_02_retro.R`: Runs retrospective analyses using the final data and configuration.
- `model_03_stf.R`: Generates stochastic forecasts and outputs a summary table (`STFSummary_all multipliers.csv`) in this folder.

#### `output.R`
- `output_01_run.R`: Compiles standard outputs from SS.
- `output_02_retro.R`: Compiles retrospective outputs and figures for reporting. Estimates Mohn’s rho.
- `output_03_toFLR.R`: Generates FLStock objects from SS outputs.  
- `output_04_stf.R`: Generates stochastic forecasts.  

#### `report.R`
- `report_01_run.R`: Generates summary tables and figures in `/report`.
- `report_02_retro.R`: Generates retrospective diagnostic figures.
- `report_03_stf.R`: Compiles stochastic forecast tables.
- `report_04_sag.R`: Generates xml file to upload to SAG
> *Note: This script creates the xml file but it does not work properly to upload directly to SAG.*

---

### Output Structure

All files generated when running `data.R`, `model.R`, `output.R` and `report.R` are saved in folders with the same name — `/data`, `/model`, `/output`, and `/report`, respectively.  
The `/model`, `/output` and `/report` folders contain several sub folders to facilitate visualization.

---

R version 4.5.3 (2026-03-11 ucrt)
Platform: x86_64-w64-mingw32/x64
Running under: Windows 11 x64 (build 26300)

Matrix products: default
  LAPACK version 3.12.1

locale:
[1] LC_COLLATE=Portuguese_Portugal.utf8  LC_CTYPE=Portuguese_Portugal.utf8   
[3] LC_MONETARY=Portuguese_Portugal.utf8 LC_NUMERIC=C                        
[5] LC_TIME=Portuguese_Portugal.utf8    

time zone: Europe/Lisbon
tzcode source: internal

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base     

other attached packages:
 [1] openxlsx_4.2.9   icesSAG_1.6.2    gt_1.3.0         ss3diags_2.2.2   ss3om_0.5.7     
 [6] FLCore_2.6.28    iterators_1.0.14 lattice_0.22-9   reshape_0.8.10   icesAdvice_2.1.1
[11] forcats_1.0.1    stringr_1.6.0    dplyr_1.2.0      purrr_1.2.1      readr_2.2.0     
[16] tidyr_1.3.2      tibble_3.3.1     ggplot2_4.0.2    tidyverse_2.0.0  lubridate_1.9.5 
[21] r4ss_1.52.1      icesTAF_4.3.0    TAF_4.3.1       

loaded via a namespace (and not attached):
 [1] tidyselect_1.2.1    viridisLite_0.4.3   farver_2.1.2        bitops_1.0-9       
 [5] viridis_0.6.5       S7_0.2.1-1          fastmap_1.2.0       ggplotFL_2.7.2     
 [9] gh_1.5.0            FLFishery_0.4.0     digest_0.6.39       timechange_0.4.0   
[13] lifecycle_1.0.5     magrittr_2.0.4      compiler_4.5.3      rlang_1.2.0        
[17] tools_4.5.3         data.table_1.18.2.1 knitr_1.51          askpass_1.2.1      
[21] plyr_1.8.9          xml2_1.5.2          RColorBrewer_1.1-3  KernSmooth_2.23-26 
[25] withr_3.0.3         icesVocab_1.3.2     grid_4.5.3          stats4_4.5.3       
[29] caTools_1.18.3      future_1.70.0       progressr_0.19.0    gtools_3.9.5       
[33] globals_0.19.1      scales_1.4.0        MASS_7.3-65         mvtnorm_1.4-2      
[37] mse_2.4.8           cli_3.6.6           rmarkdown_2.30      generics_0.1.4     
[41] otel_0.2.0          icesConnect_1.1.4   future.apply_1.20.2 rstudioapi_0.18.0  
[45] FLasher_0.7.3       httr_1.4.8          tzdb_0.5.0          cachem_1.1.0       
[49] parallel_4.5.3      base64enc_0.1-6     vctrs_0.7.3         Matrix_1.7-5       
[53] jsonlite_2.0.0      hms_1.1.4           patchwork_1.3.2     ggrepel_0.9.8      
[57] listenv_0.10.1      systemfonts_1.3.2   foreach_1.5.2       glue_1.8.1         
[61] parallelly_1.46.1   codetools_0.2-20    cowplot_1.2.0       stringi_1.8.7      
[65] gtable_0.3.6        FLBRP_2.5.9.9051    doFuture_1.2.1      furrr_0.3.1        
[69] pillar_1.11.1       gplots_3.3.0        htmltools_0.5.9     R6_2.6.1           
[73] textshaping_1.0.5   evaluate_1.0.5      kableExtra_1.4.0    memoise_2.0.1      
[77] corpcor_1.6.10      zip_2.3.3           Rcpp_1.1.1-1        svglite_2.2.2      
[81] coda_0.19-4.1       gridExtra_2.3       icesDatsu_1.2.1     xfun_0.57          
[85] fs_2.0.1            pkgconfig_2.0.3     