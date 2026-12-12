#==============================================
# Program: 01_create_ds_domain
# Purpose: Create SDTM Disposition (DS) domain
#==============================================

# Verify branch and directory
getwd()
system("git branch")


#------------------------------------------------
# Install and Load Required Packages
#------------------------------------------------
install.packages(
  c(
    "sdtm.oak",
    "pharmaverseraw",
    "pharmaversesdtm",
    "dplyr",
    "tidyr",
    "stringr",
    "testthat"
  )
)

library(sdtm.oak)
library(dplyr)
library(pharmaversesdtm)


#---------------------------------------------
# Read input datasets, CT  and Raw Data Exploration
#---------------------------------------------

# Read and explore data 
ds_raw <- pharmaverseraw::ds_raw
dm <- pharmaversesdtm::dm

study_ct <- read.csv(
  "question_1_sdtm/metadata/sdtm_ct.csv"
)

# View raw/dm data
#View(ds_raw)
#View(dm)

# Dataset dimensions
dim(ds_raw)
dim(dm)

# Variable names
names(ds_raw)
names(dm)
names(study_ct)

# Dataset structure
dplyr::glimpse(ds_raw) # All character variables

unique(ds_raw$STUDY)
unique(ds_raw$PATNUM)
unique(ds_raw$SITENM)
unique(ds_raw$INSTANCE)
unique(ds_raw$IT.DSTERM)
unique(ds_raw$FORM)
unique(ds_raw$FORML)
unique(ds_raw$IT.DSDECOD)
unique(ds_raw$OTHERSP)
unique(ds_raw$DSDTCOL)
unique(ds_raw$DSTMCOL)
unique(ds_raw$IT.DSSTDAT)
unique(ds_raw$DEATHDT)


#------------------------------------------------------
# Generate OAK IDENTIFIER VARIABLES
#------------------------------------------------------

ds_raw<- ds_raw |>
  sdtm.oak::generate_oak_id_vars(
    pat_var = "PATNUM",
    raw_src = "ds_raw"
  )

# Verify
dim(ds_raw)
head(ds_raw[, sdtm.oak::oak_id_vars()])


# Confirm Subject identifiers for reference dates in DM
head(dm$USUBJID)
head(dm$SUBJID)
head(dm$RFSTDTC)
head(dm$RFXSTDTC)


#---------------------------------------------------
# PREPARE RAW DISPOSITION TERMS 
#---------------------------------------------------
# Conditional source variables

ds_raw <- ds_raw |> 
  dplyr::mutate(
    DSTERM_RAW = dplyr::if_else(
      !is.na(OTHERSP),
      OTHERSP,
      IT.DSTERM
    ),
    
    DSDECOD_RAW = dplyr::if_else(
      !is.na(OTHERSP),
      OTHERSP,
      IT.DSDECOD
    )
  )


#---------------------------------------------
# MAP TOPIC VARIABLE DSTERMS
#----------------------------------------------

# Reusable oakids
oak_ids = c(
  "oak_id",
  "raw_source",
  "patient_number"
)


ds <- sdtm.oak::assign_no_ct(
  raw_dat = ds_raw,
  raw_var = "DSTERM_RAW",
  tgt_var = "DSTERM",
  id_vars = oak_ids
)



#---------------------------------------------------
# PREPARE DISPOSITION CATEGORY 
#---------------------------------------------------

ds_raw <- ds_raw |>
  dplyr::mutate(
    DSCAT_RAW = dplyr::case_when(
      !is.na(OTHERSP) ~
        "Other Event",
      
      toupper(trimws(IT.DSDECOD)) == "RANDOMIZED" ~ 
        "Protocol Milestone",
      
      TRUE ~ "Disposition Event"
    )
  )


# Verify
table(ds_raw$DSCAT_RAW, useNA = "ifany")


#---------------------------------------------------
# MAP DSCAT USING SDTM.OAK 
#---------------------------------------------------

# Verify CT
dim(study_ct)
names(study_ct)

#Check Disposition codelist - Visually



ds <- ds |>
    sdtm.oak::assign_ct(
      raw_dat = ds_raw,
      raw_var = "DSCAT_RAW",
      tgt_var = "DSCAT",
      ct_spec = study_ct,
      ct_clst = "C74558",
      id_vars = oak_ids
    )

#Verify
table(ds$DSCAT, useNA = "ifany")




#---------------------------------------------------
# MAP DSDECODE USING SDTM.OAK - Part 1
#---------------------------------------------------


# Rename variable values to match Study city (Collected)
ds_raw <- ds_raw |>
  dplyr::mutate(
    DSDECOD_CT = dplyr::case_when(
      DSDECOD_RAW == "Completed" ~ "Complete",
      
      DSDECOD_RAW == "Study Terminated by Sponsor" ~
        "Study Terminated By Sponsor",
      
      DSDECOD_RAW == "Screen Failure" ~
        "Trial Screen Failure",
      
      DSDECOD_RAW == "Lost to Follow-Up" ~
        "Lost To Follow-Up",
      
      TRUE ~ DSDECOD_RAW
      
      
    )
  )


ds <- ds |>
  sdtm.oak::assign_ct(
    raw_dat = ds_raw,
    raw_var = "DSDECOD_CT",
    tgt_var = "DSDECOD",
    ct_spec = study_ct,
    ct_clst = "C66727",
    id_vars = oak_ids
  )



#---------------------------------------------------
# EXTEND STUDY CONTROLLED TERMINOLOGY , OTHER and Randomized(CDISC)
#---------------------------------------------------


#RANDOMIZED - C114118
study_ct_add <- tibble::tibble(
  codelist_code = c(
    "C114118",
    "DS_OTHER",
    "DS_OTHER"
  ),
  
  term_code = c(
    "C11429",
    "DS_OTHER",
    "DS_OTHER"
  ),
  
  term_value = c(
    "RANDOMIZED",
    "FINAL LAB VISIT",
    "FINAL RETRIEVAL VISIT"
  ),
  
  collected_value = c(
    "Randomized",
    "Final Lab Visit",
    "Final Retrieval Visit"
  ),
  
  term_preferred_term = c(
    "Randomized",
    "Final Lab Visit",
    "Final Retrieval Visit"
  ),
  term_synonyms = NA_character_
)


#---------------------------------------------------
# APPLY CT TO Randomized(CDISC)
#---------------------------------------------------
ds <- ds |>
  sdtm.oak::assign_ct(
    raw_dat = ds_raw |> 
      dplyr::filter(DSDECOD_CT=="Randomized"),
    raw_var = "DSDECOD_CT",
    tgt_var = "DSDECOD_MILE",
    ct_spec = study_ct_add,
    ct_clst = "C114118",
    id_vars = oak_ids
  )

#Verify
"DSDECOD_MILE"%in% names(ds)
table(ds$DSDECOD_MILE, useNA = "ifany")


#---------------------------------------------------
# APPLY CT TO Other - Extended
#---------------------------------------------------
ds <- ds |>
  sdtm.oak::assign_no_ct(
    raw_dat = ds_raw |> 
      dplyr::filter(
        DSDECOD_CT %in% c(
          "Final Lab Visit",
          "Final Retrieval Visit"
        )
        ),
    
    raw_var = "DSDECOD_CT",
    tgt_var = "DSDECOD_OTHER",
    id_vars = oak_ids
  )


#---------------------------------------------------
# Consolidate DSDECODE
#---------------------------------------------------

ds <- ds |>
  dplyr::mutate(
    DSDECOD == dplyr::coalesce(
      DSDECOD,
      DSDECOD_MILE,
      DSDECOD_OTHER
    )
  ) |>
  dplyr::select(
    -DSDECOD_MILE,
    -DSDECOD_OTHER
  )

#Verify
table(ds$DSDECOD, useNA = "ifany")
table(ds$DSCAT,ds$DSDECOD)



#---------------------------------------------------
# DERIVE STUDYID, DOMAIN and USUBJID DSDECODE
#---------------------------------------------------

ds <-ds |> 
  dplyr::mutate(
    STUDYID = ds_raw$STUDY[
      match(oak_id, ds_raw$oak_id)
    ],
    
    DOMAIN = "DS",
    USUBJID = paste0("01-", patient_number)
  )

# Verify
head(ds[, c("STUDYID", "DOMAIN", "USUBJID")])
setdiff(unique(ds$USUBJID), dm$USUBJID)
dim(ds)


#---------------------------------------------------
# DERIVE VISIT and VISITNUM
#---------------------------------------------------

# Rename variable values not matching CT
ds_raw <- ds_raw |>
  dplyr::mutate(
    INSTANCE_CT = dplyr::case_when(
      INSTANCE == "Ambul Ecg Removal" ~ "Ambul ECG Removal",
      TRUE ~ INSTANCE
    )
  )

# Extend CT for Unscheduled Visits
unscheduled_visits <- ds_raw |>
  dplyr::filter(
    grepl("^Unscheduled ", INSTANCE_CT)
  ) |>
  dplyr::distinct(INSTANCE_CT) |>
  dplyr::pull(INSTANCE_CT)

missing_visits <- setdiff(
  unscheduled_visits,
  study_ct$collected_value[
    study_ct$codelist_code == "VISIT"
  ]
)

visit_ct_add <- dplyr::bind_rows(
  
  # VISIT terminology
  tibble::tibble(
    codelist_code = "VISIT",
    term_code = "VISIT",
    term_value = toupper(missing_visits),
    collected_value = missing_visits,
    term_preferred_term = NA_character_,
    term_synonyms = NA_character_
  ),
  
  # VISITNUM terminology
  tibble::tibble(
    codelist_code = "VISITNUM",
    term_code = "VISITNUM",
    term_value = sub("^Unscheduled ", "", missing_visits),
    collected_value = missing_visits,
    term_preferred_term = NA_character_,
    term_synonyms = NA_character_
  ) 
)

# Estend Working Study CT
study_ct <- dplyr::bind_rows(
  study_ct,
  visit_ct_add
) |>
  dplyr::distinct()

#View(study_ct)

# Assign VISIT and VISITNUM
ds <- ds |>
  sdtm.oak::assign_ct(
    raw_dat = ds_raw,
    raw_var = "INSTANCE_CT",
    tgt_var = "VISIT",
    ct_spec = study_ct,
    ct_clst = "VISIT",
    id_vars = oak_ids
  ) |>
  
  sdtm.oak::assign_ct(
    raw_dat = ds_raw,
    raw_var = "INSTANCE_CT",
    tgt_var = "VISITNUM",
    ct_spec = study_ct,
    ct_clst = "VISITNUM",
    id_vars = oak_ids
  ) 


#---------------------------------------------------
# DERIVE DATES AND TIME VARIABLES
#---------------------------------------------------

ds <- ds |>
  sdtm.oak::assign_datetime(
    raw_dat = ds_raw,
    raw_var = "IT.DSSTDAT",
    tgt_var = "DSSTDTC",
    raw_fmt = "m-d-y",
    id_vars = oak_ids
  )

# Prepare Collection Date and Times
ds_raw <- ds_raw |>
  dplyr::mutate(
    DSDTC_RAW = dplyr::if_else(
      !is.na(DSTMCOL) & trimws(DSTMCOL) != "",
      paste(DSDTCOL, DSTMCOL),
      DSDTCOL
    )
  )


ds <- ds |>
  sdtm.oak::assign_datetime(
    raw_dat = ds_raw,
    raw_var = "DSDTCOL",
    tgt_var = "DSDTC",
    raw_fmt = "m-d-y",
    id_vars = oak_ids
  ) |>
  sdtm.oak::assign_no_ct(
    raw_dat = ds_raw,
    raw_var = "DSTMCOL",
    tgt_var = "DSTIM",
    id_vars = oak_ids
  ) 
  
  ds <- ds |>
  dplyr::mutate(
    DSDTC = as.character(DSDTC),
    DSDTC = dplyr::if_else(
      !is.na(DSDTC) &
        !is.na(DSTIM) & trimws(DSTIM) != "",
      paste0(DSDTC, "T", trimws(DSTIM)),
      DSDTC
    )
  ) |>
    dplyr::select(-DSTIM)

 # Verify
head(ds$DSDTC)
sum(is.na(ds$DSDTC))  
class(ds$DSDTC)

#---------------------------------------------------
# DERIVE STUDY DAY
#---------------------------------------------------
ds<- ds |>
  sdtm.oak::derive_study_day(
    dm_domain = dm,
    tgdt = "DSSTDTC",
    refdt = "RFSTDTC",
    study_day_var = "DSSTDY"
  )

#Verify
summary(ds$DSSTDY)
#---------------------------------------------------
# DERIVE SEQUENCE NUMBER
#---------------------------------------------------

ds <- ds |>
  sdtm.oak::derive_seq(
    tgt_var = "DSSEQ",
    rec_vars = c("USUBJID", "DSSTDTC", "DSTERM")
  )

#---------------------------------------------------
# FINALIZE  DS DATASET
#---------------------------------------------------

ds <- ds |>
  dplyr::select(
    STUDYID,
    DOMAIN,
    USUBJID,
    DSSEQ,
    DSTERM,
    DSDECOD,
    DSCAT,
    VISITNUM,
    VISIT,
    DSDTC,
    DSSTDTC,
    DSSTDY
  ) |>
  dplyr::arrange(USUBJID, DSSEQ)
  
# Final Checks
dim(ds) #12 vars 850 obs

dplyr::glimpse(ds)

#View(ds)


#---------------------------------------------------
# EXPORT  DS DATASET
#---------------------------------------------------
write.csv(
  ds,
  file = "question_1_sdtm/ds.csv",
  row.names = FALSE,
  na = ""
)

# Check
file.exists("question_1_sdtm/ds.csv")
file.info("question_1_sdtm/ds.csv")$size
