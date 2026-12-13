#==============================================
# Program: create_adsl.R
# Purpose: Create ADaM Subject Level Analysis Dataset
#=====================================================

# Verify branch and directory
getwd()
system("git branch")




#------------------------------------------------
# Install and Load Required Packages
#------------------------------------------------
require_packages <- 
  c(
    "admiral",
    "pharmaversesdtm",
    "dplyr",
    "tidyr",
    "stringr",
    "testthat",
    "lubridate"
  )


missing_packages <- setdiff(
  require_packages,
  rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  install.packages(
    missing_packages,
    repos = "https://cloud.r-project.org"
  )
}

# Load Packages

library(admiral)
library(dplyr)
library(lubridate)
library(pharmaversesdtm)
library(stringr)



#--------------------------------------------------
# READ INPUT DATASETS
#---------------------------------------------------
dm <- pharmaversesdtm::dm
ex <- pharmaversesdtm::ex
vs <- pharmaversesdtm::vs
ae <- pharmaversesdtm::ae
ds <- pharmaversesdtm::ds

# Convert blank values to missing
dm <- convert_blanks_to_na(dm)
ex <- convert_blanks_to_na(ex)
vs <- convert_blanks_to_na(vs)
ae <- convert_blanks_to_na(ae)
ds <- convert_blanks_to_na(ds)

# Explore datasets
dim(dm)
dim(ex)
dim(vs)
dim(ae)
dim(ds)

names(dm)
names(ex)
names(vs)
names(ae)
names(ds)


#---------------------------------------------------
# INITIALIZE ADSL 
#---------------------------------------------------

adsl <- dm |>
  dplyr::select(-DOMAIN)

# Check ADSL
dim(adsl) # 306 vs 27
anyDuplicated(adsl$USUBJID)

#---------------------------------------------
#  DERIVE AGE GROUP VARIABLES
#---------------------------------------------

agegr9_lookup <- admiral::exprs(
  ~condition,          ~AGEGR9,       ~AGEGR9N,
  AGE < 18,             "<18",            1,
  between(AGE, 18, 50), "18 - 50",        2,
  AGE > 50,             ">50",            3,
  is.na(AGE),           NA_character_,    NA_real_
)

adsl <- adsl |>
  admiral::derive_vars_cat(
    definition = agegr9_lookup
  )

# Verify
table(adsl$AGEGR9, adsl$AGEGR9N, useNA = "ifany")
summary(adsl$AGE)
dim(adsl) # 306 vs 29


#---------------------------------------------
# DERIVE ITTFL FLAG
#----------------------------------------------

adsl <- adsl |>
  dplyr::mutate(
    ITTFL=dplyr::if_else(
      !is.na(ARM),
      "Y",
      "N"
    )
  )

#Verify
dim(adsl)
table(adsl$ITTFL, useNA = "ifany")
table(adsl$ITTFL, adsl$ARM, useNA = "ifany")


#---------------------------------------------
# DERIVE TREATMENT START AND END DATETIMES
#----------------------------------------------

# Check formats for   Exposure  dates
unique(ex$EXSTDTC)
unique(ex$EXENDTC)

#Impute the exposure dates

ex_ext <- ex |>
  admiral::derive_vars_dtm(
    dtc = EXSTDTC,
    new_vars_prefix = "EXST",
    highest_imputation = "h",
    time_imputation = "first",
    preserve = TRUE,
    ignore_seconds_flag = TRUE
  ) |>
  admiral::derive_vars_dtm(
    dtc = EXENDTC,
    new_vars_prefix = "EXEN",
    highest_imputation = "h",
    time_imputation = "last",
    preserve = TRUE,
    ignore_seconds_flag = TRUE
  )

#Verify
 unique(ex_ext$EXSTDTM)
#View(ex_ext) 
 head(
   format(
     ex_ext$EXSTDTM,
     "%Y-%m-%d %H:%M:%S"
   ),
   20
 )

 
 # Derive the Treatment dates
 adsl <- adsl |>
   admiral::derive_vars_merged(
     dataset_add = ex_ext,
     filter_add = (
       EXDOSE > 0 |
         (EXDOSE == 0 &
            stringr::str_detect(EXTRT, "PLACEBO"))
     ) & !is.na(EXSTDTM),
     
     new_vars = admiral::exprs(
       TRTSDTM = EXSTDTM,
       TRTSTMF = EXSTTMF
     ),
     
     order = admiral::exprs(EXSTDTM, EXSEQ),
     mode = "first",
     by_vars = admiral::exprs(STUDYID, USUBJID)
   ) |>
   admiral::derive_vars_merged(
     dataset_add = ex_ext,
     filter_add = (
       EXDOSE > 0 |
         (EXDOSE == 0 &
            stringr::str_detect(EXTRT, "PLACEBO"))
     ) & !is.na(EXENDTM),
     
     new_vars = admiral::exprs(
       TRTEDTM = EXENDTM,
       TRTETMF = EXENTMF
     ),
     
     order = admiral::exprs(EXENDTM, EXSEQ),
     mode = "last",
     by_vars = admiral::exprs(STUDYID, USUBJID)
   )

 
 # Verify/Validate
 dim(adsl)

 
 #---------------------------------------------------
 # DERIVE LSTAVLDT 
 #---------------------------------------------------
 
 # Prepare last know alive date sources
 vs_ext <- vs |>
   admiral::derive_vars_dt(
     dtc = VSDTC,
     new_vars_prefix = "VS",
     highest_imputation = "n"
   )

 ae_ext <- ae |>
   admiral::derive_vars_dt(
     dtc = AESTDTC,
     new_vars_prefix = "AEST",
     highest_imputation = "n"
   )
 
 ds_ext <- ds |>
   admiral::derive_vars_dt(
     dtc = DSSTDTC,
     new_vars_prefix = "DSST",
     highest_imputation = "n"
   )
 
 adsl <- adsl |>
   admiral::derive_vars_dtm_to_dt(
     source_vars = admiral::exprs(TRTSDTM)
   )
 
 # Actual derivation
 adsl <- adsl |>
   admiral::derive_vars_extreme_event(
     by_vars = admiral::exprs(STUDYID, USUBJID),
     
     events = list(
       
       # Vital signs assessment
       admiral::event(
         dataset_name = "vs",
         condition = !is.na(VSDT) &
           (!is.na(VSSTRESN) | !is.na(VSSTRESC)),
         set_values_to = admiral::exprs(
           LSTAVLDT = VSDT,
           SRCSEQ = VSSEQ,
           SRCPRI = 1L
         )
       ),
       
       
       # Adverse event onset date
       admiral::event(
         dataset_name = "ae",
         condition = !is.na(AESTDT), 
         set_values_to = admiral::exprs(
           LSTAVLDT = AESTDT,
           SRCSEQ = AESEQ,
           SRCPRI = 2L
         )
       ),
       
  # Disposition date
       admiral::event(
         dataset_name = "ds",
         condition = !is.na(DSSTDT), 
         set_values_to = admiral::exprs(
           LSTAVLDT = DSSTDT,
           SRCSEQ = DSSEQ,
           SRCPRI = 3L
         )
       ),

  
# Last treatment administration date
  admiral::event(
    dataset_name = "adsl",
    condition = !is.na(TRTEDTM), 
    set_values_to = admiral::exprs(
      LSTAVLDT = TRTEDTM,
      SRCSEQ = 0L,
      SRCPRI = 4L
    )
  )
),

source_datasets = list(
  vs = vs_ext,
  ae = ae_ext,
  ds = ds_ext,
  adsl =adsl
),

tmp_event_nr_var = event_nr,
order = admiral::exprs(LSTAVLDT, SRCPRI, SRCSEQ),
mode = "last",
new_vars = admiral::exprs(LSTAVLDT)
)
 
# Verify
 setdiff(names(adsl), names(dm))
 
 # Variable Labels
 
 attr(adsl$AGEGR9,"label") <- "Age Group 9"
 attr(adsl$AGEGR9N,"label") <- "Age Group 9 (N)"
 attr(adsl$ITTFL,"label") <- "Intent-To-Treat Population"
 attr(adsl$TRTSDTM,"label") <- "Datetime of First Exposure to Treat"
 attr(adsl$TRTSTMF,"label") <- "Treatment Start Time Imputation Flag"
 attr(adsl$TRTEDTM,"label") <- "Datetime of Last Exposure to Treatment"
 attr(adsl$LSTAVLDT,"label") <- "Last Known Alive Date"
 attr(adsl$AGEGR9N,"label") <- "Age Group 9 (N)"
 
 #---------------------------------------------
 # FINALIZE ADSL
 #----------------------------------------------
 
 adsl <- adsl |>
   dplyr::select(
     dplyr::all_of(setdiff(names(dm), "DOMAIN")),
     "AGEGR9",
     "AGEGR9N",
     "TRTSDTM",
     "TRTSTMF",
     "ITTFL",
     "TRTEDTM",
     "LSTAVLDT"
     
   ) |>
   dplyr::arrange(STUDYID, USUBJID)

 # Checks
 dim(adsl)
dplyr::glimpse(adsl) 
anyDuplicated(adsl$USUBJID)
setdiff(dm$USUBJID, adsl$USUBJID)
table(adsl$ITTFL, useNA = "ifany")
table(adsl$TRTSTMF, useNA = "ifany")
sum(adsl$TRTEDTM < adsl$TRTSDTM, na.rm = TRUE)
sum(adsl$LSTAVLDT < adsl$TRTEDTM, na.rm = TRUE)
colSums(is.na(adsl))

#Export dataset
saveRDS(
  adsl,
  "question_2_adam/adsl.rds"
)

write.csv(
  adsl,
  "question_2_adam/adsl.csv",
  row.names = FALSE,
  na = ""
)

