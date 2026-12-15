#==============================================
# Program: 02_create_visualizations
# Purpose: Create adverse-event visualization
#==============================================

# Confirm Branch
system("git branch")
getwd()

#------------------------------------------------
# Install and Load Required Packages
#------------------------------------------------

require_packages <- c(
  "pharmaverseadam",
  "dplyr",
  "ggplot2"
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
library(ggplot2)


#------------------------------------------------
# READ INPUT DATASETS
#------------------------------------------------

adae <- pharmaverseadam::adae
adsl <- pharmaverseadam::adsl

# Check columns exist

#ADAE
required_adae_columns <- c("USUBJID", "ACTARM", "AESEV", "AETERM")
missing_adae_columns <- setdiff(required_adae_columns, names(adae))

if (length(missing_adae_columns) > 0) {
  stop(
    "The ADAE data is missing requires column(s): ",
    paste(missing_adae_columns, collapse = ", "),
    call. = FALSE
  )
}


#ADSL
required_adsl_columns <- c("USUBJID")
missing_adsl_columns <- setdiff(required_adsl_columns, names(adsl))

if (length(missing_adsl_columns) > 0) {
  stop(
    "The ADSL data is missing requires column(s): ",
    paste(missing_adsl_columns, collapse = ", "),
    call. = FALSE
  )
}


#------------------------------------------------
# PLOT AE SEVERITY BY TREATMENT
#------------------------------------------------

#Check levels
table(adae$AESEV)
table(adsl$ACTARM)

# Variable and  Dataset Preparation
severity_levels <- c("MILD", "MODERATE", "SEVERE")
treatment_levels <- c("Placebo", "Xanomeline High Dose", "Xanomeline Low Dose")

severity_counts <- adae |>
  filter(!is.na(ACTARM), !is.na(AESEV)) |>
  count(ACTARM, AESEV, name = "n_ae_records") |>
  mutate(
    ACTARM = factor(ACTARM, levels = treatment_levels),
    AESEV = factor(AESEV, levels = severity_levels)
  )


# Plot the distribution
# AE record counts by treatment, stacked by severity

# Load ggplot2 to attain less crowded code
library(ggplot2)

plot_severity <- ggplot(
  severity_counts,
  aes(x = ACTARM, y = n_ae_records, fill = AESEV)
) +
  geom_col(width = 0.75) +
  scale_x_discrete(
    labels = c(
      "Placebo" = "Placebo",
      "Xanomeline High Dose" = "High Dose",
      "Xanomeline Low Dose"  = "Low Dose"
      
    )
  ) +
  scale_fill_manual(
    values = c(
      MILD = "coral",
      MODERATE = "green",
      SEVERE = "blue"
    ),
    drop = FALSE
  ) + 
  labs(
    title = "AE Severity Distribution by Treatment",
    x = "Treatment Arm",
    y = "Count of AEs",
    fill = "Severity/Intensity"
  ) 
 
# Save Plot
ggsave(
  plot = plot_severity,
  filename = "question_3_tlg/ae_severity_by_treatment.png",
  width = 10,
  height = 6,
  units = "in",
  dpi = 300
)

#Check
print(plot_severity)

#------------------------------------------------
# PLOT TOP 10 AE's WITH 95% CIs - Forest Plot
#------------------------------------------------
# Count each subject once per reported term
# Clopper - Pearson intervals.
# Use ADSL subjects for N

total_subjects <- adsl |>
  summarise(n = n_distinct(USUBJID)) |>
  pull(n)

# Check for zero records in ADSL
if (total_subjects == 0) {
  stop("ADSL contains no subjects for the denominator.", call. = FALSE)
}


# Data Preparation - ADAE
top_ae <- adae |>
  filter(!is.na(USUBJID), !is.na(AETERM)) |>
  distinct(USUBJID, AETERM) |>
  count(AETERM, name = "n_subjects") |>
  arrange(desc(n_subjects), AETERM) |>
  slice_head(n=10)
  
# Check for zero results
if (nrow(top_ae) == 0) {
  stop("ADAE contains no non-missing AETERM values.", call. = FALSE)
}

# Calculate the CIs- Use Binomial distribution
ci_bounds <- t(vapply(
  top_ae$n_subjects,
  FUN = function(n_affected) {
    stats::binom.test(
      x = n_affected,
      n = total_subjects,
      conf.level = 0.95
    )$conf.int
  },
  FUN.VALUE = numeric(2)
))


top_ae <- top_ae |>
  mutate(
    percent = 100 * n_subjects/total_subjects,
    ci_low  = 100 * ci_bounds[, 1],
    ci_high = 100 * ci_bounds[, 2],
    AETERM = factor(AETERM, levels = AETERM[order(n_subjects)])
  )


# Forest Plot
plot_top_ae <- ggplot(top_ae, aes(y = AETERM)) + 
  geom_segment(
    aes(x = ci_low,  xend = ci_high, yend = AETERM), linewidth = 0.6
  ) + 
  geom_point(aes(x = percent), size = 2.5) +
  scale_x_continuous(
    labels = function(x) paste0(x, "%"),
    expand = expansion(mult = c(0.02, 0.08))
  ) +
  labs(
    title = "Top 10 Most Frequent Adverse Events",
    subtitle = paste0(
      "N = ", total_subjects,
      " subjects; 95% Clopper-Pearson confidence intervals"
    ),
    x = "Percentage of Patients (%)",
    y = NULL
  ) +
  theme(
    plot.title = element_text(face = "bold", size = 11),
    axis.text.y = element_text(size = 7),
    plot.subtitle = element_text(size = 7),
    panel.grid.minor = element_blank()
  )



# Save Plot
ggsave(
  plot = plot_top_ae,
  filename = "question_3_tlg/top_10_adverse_events.png",
  width = 10,
  height = 7,
  units = "in",
  dpi = 300
)

#Check
print(plot_top_ae)
