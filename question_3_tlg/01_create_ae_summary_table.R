#==============================================
# Program: 01_create_ae_summary_table
# Purpose: Summarize Treatment-Emergent AE
#==============================================

# Confirm Branch
system("git branch")

#------------------------------------------------
# Install and Load Required Packages
#------------------------------------------------

require_packages <- c(
  "pharmaverseadam",
  "gtsummary",
  "gt",
  "dplyr",
  "tidyr",
  "stringr"
)


missing_packages <- setdiff(
  require_packages, rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  install.packages(
    missing_packages,
    repos = "https://cloud.r-project.org"
  )
}


# Load
library(dplyr)
library(gtsummary)

#------------------------------------------------
# READ INPUT DATASETS
#------------------------------------------------

adae <- pharmaverseadam::adae
adsl <- pharmaverseadam::adsl

dim(adae)
names(adae)

dim(adsl)
names(adsl)


#------------------------------------------------
# PREPARE TEAE DATASET
#------------------------------------------------

table(adae$TRTEMFL, useNA = "ifany") #Y=1122
table(adae$ACTARM, useNA = "ifany")
table(adsl$ACTARM, useNA = "ifany")

adae_teae <- adae |>
  dplyr::filter(TRTEMFL == "Y")

#Verify
dim(adae_teae)
adae_teae |>
  dplyr::group_by(ACTARM) |>
  dplyr::summarise(
    n_events = dplyr::n(),
    n_subjects = dplyr::n_distinct(USUBJID),
    .groups = "drop"
  )


#------------------------------------------------
# CREATE SUMMARY TABLE - HIERARCHICAL
#------------------------------------------------

tbl <- adae_teae |>
  gtsummary::tbl_hierarchical(
    variables = c(AESOC, AETERM),
    by = ACTARM,
    id = USUBJID,
    denominator = adsl,
    statistic = gtsummary::everything() ~ "{n} ({p}%)",
    overall_row = TRUE,
    label = list(
      AESOC = "Primary System Organ Class",
      AETERM = "Reported Term for the Adverse Event",
      ..ard_hierarchical_overall.. = "Treatment Emergent AEs"
    )
  )

View(tbl)

#Analysis result in ADT format
ard <- gtsummary::gather_ard(tbl)

#---------------------------------------------
# EXPORT TABLE
#----------------------------------------------

gt_table <- gtsummary::as_gt(tbl)
gt::gtsave(
  data = gt_table,
  filename = "question_3_tlg/ae_summary_table.html"
)

# Display
tbl
