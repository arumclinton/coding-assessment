# Coding Assessment - Development Log

## Overview

This document records the development activities, programming
decisions, technical challenges, solutions and validation
activities undertaken during the Roche Clinical Statistical
Programming coding assessment.

The assessment consists of four questions:

1. SDTM DS domain creation using R and sdtm.oak.
2. ADaM ADSL dataset creation using R and admiral.
3. Adverse-event tables and visualisations using R.
4. Development of a GenAI Clinical Data Assistant using Python.

Development was performed using R, Python, Pharmaverse
packages, Pandas, Git and GitHub.

Each assessment question was developed using a dedicated
Git feature branch.

---

## Question 1 - SDTM DS Domain Creation

### Objective

Create the SDTM Disposition (DS) domain using R and the
Pharmaverse sdtm.oak package.

The implementation follows SDTMIG v3.4, the supplied
annotated CRF, study controlled terminology and the
Pharmaverse AE reference example.

### Input Data

| Dataset | Source |
|---|---|
| Raw disposition data | pharmaverseraw::ds_raw |
| Demographics | pharmaversesdtm::dm |
| Controlled terminology | question_1_sdtm/metadata/sdtm_ct.csv |

### Required Packages

- sdtm.oak
- pharmaverseraw
- pharmaversesdtm
- dplyr
- tibble

Missing packages are installed automatically during
program initialisation.

### Programming Approach

The implementation follows the Pharmaverse AE reference
example and the supplied annotated CRF.

SDTM.OAK algorithms were used for:

- Direct variable mapping.
- Controlled terminology standardisation.
- Date conversion.
- Study day derivation.
- Sequence number generation.

Additional study-specific logic was implemented for
disposition terms, unscheduled visits and collection
datetime derivations.

### Development Activities

- Created a dedicated Git feature branch.
- Automated installation of missing R packages.
- Imported raw DS and SDTM DM datasets.
- Explored DS raw data: 850 rows and 13 variables.
- Explored DM data: 306 rows and 28 variables.
- Generated OAK identifier variables.
- Imported study controlled terminology.
- Derived all 12 required SDTM DS variables.
- Performed dataset quality checks.
- Exported the final DS dataset.
- Generated a batch execution log.

### Technical Challenges and Solutions

#### 1. OAK Identifier Compatibility

Explicitly specified OAK identifier variables to
ensure compatibility with the source datasets.

#### 2. Controlled Terminology Discrepancies

Created DSDECOD_CT to align collected values with
controlled terminology while preserving original
raw values.

#### 3. Missing RANDOMIZED Terminology

Added CDISC codelist C114118 and term C114209
to address missing RANDOMIZED terminology.

#### 4. Other Disposition Events

Applied direct mapping and uppercase
standardisation for additional disposition events.

#### 5. Missing Unscheduled Visits

Dynamically extended VISIT and VISITNUM terminology
using the existing Unscheduled 3.1 convention.

#### 6. Visit Capitalisation Differences

Created INSTANCE_CT while preserving the original
INSTANCE variable.

#### 7. Date and Time Conversion

Converted dates to ISO 8601 and appended available
collection times without imputing missing times.

#### 8. Data Type Incompatibility

Converted ISO 8601 objects to character before
combining dates and times.

#### 9. Batch Execution

Removed interactive View() commands to support
automated execution through Rscript.

### Modern Programming Practices

- Native R pipe operator (`|>`).
- Explicit package namespaces.
- Metadata-driven programming.
- Preservation of raw collected values.
- Automated dependency management.
- Git feature branching.
- Reproducible batch execution.

### Quality Control

Development activities included:

- Checking source dataset dimensions.
- Reviewing required SDTM DS variables.
- Reviewing controlled terminology mappings.
- Checking date and datetime derivations.
- Reviewing unscheduled visit handling.
- Performing dataset quality checks.
- Generating an execution log.

### Status

SDTM DS programming, dataset export and
execution-log generation completed.

Final Git integration status requires confirmation.

---

## Question 2 - ADaM ADSL Dataset Creation

### Objective

Create an ADaM Subject-Level Analysis Dataset
using SDTM source datasets, the admiral package
and tidyverse programming tools, following the
Roche assessment specification.

### Input Datasets

- pharmaversesdtm::dm
- pharmaversesdtm::ex
- pharmaversesdtm::vs
- pharmaversesdtm::ae
- pharmaversesdtm::ds

### Development Activities

- Created a dedicated ADaM feature branch.
- Implemented automated package installation.
- Imported the five required SDTM datasets.
- Converted blank character values to missing.
- Initialised ADSL using DM, excluding DOMAIN.
- Derived the required analysis variables.
- Retained one record per participant.
- Selected the necessary final analysis variables.
- Prepared the program for reproducible batch execution.

### Adaptations to the Pharmaverse Reference

The Pharmaverse Admiral ADSL example was used
as the primary programming reference.

Several adaptations were made to improve code
clarity and satisfy the assessment requirements.

#### 1. Explicit Package Namespaces

The reference example uses several admiral
functions without explicit package namespaces.

Explicit `admiral::` prefixes were introduced
during development, including:

- `admiral::exprs()`
- `admiral::derive_vars_cat()`
- `admiral::derive_vars_dtm()`
- `admiral::derive_vars_merged()`
- `admiral::derive_vars_dt()`
- `admiral::derive_vars_extreme_event()`
- `admiral::event()`

Explicit `dplyr::` and `stringr::` namespaces
were also used where applicable.

This improves function traceability and reduces
potential package namespace conflicts.

#### 2. Native R Pipe Operator

The Pharmaverse example uses the magrittr
pipe operator (`%>%`).

This implementation uses the native R pipe
operator (`|>`) for consistency with Question 1
and modern R programming practices.

#### 3. Automated Dependency Management

Missing packages are identified and installed
during program initialisation to facilitate
reproducible execution.

### Variable Derivations

#### AGEGR9 and AGEGR9N

Used `admiral::derive_vars_cat()` with a
study-specific lookup definition.

Age categories:

- Age below 18: Numeric group 1.
- Age 18–50: Numeric group 2.
- Age above 50: Numeric group 3.

Missing age values are retained as missing.

#### ITTFL

Derived directly from DM.ARM.

- Y when ARM is populated.
- N when ARM is missing.

Blank values were converted to missing before
deriving the population flag.

#### TRTSDTM and TRTSTMF

Used `admiral::derive_vars_dtm()` to prepare
exposure datetimes and imputation flags.

Used `admiral::derive_vars_merged()` to select
the earliest qualifying exposure record.

The implemented valid-dose condition includes:

- EXDOSE greater than zero.
- EXDOSE equal to zero for placebo treatment.

Incomplete dates were not imputed.

Missing time components were imputed to zero.

Seconds-only imputation does not populate
the treatment start time imputation flag.

#### TRTEDTM

Derived the latest qualifying exposure datetime
using `admiral::derive_vars_merged()`.

Missing end-time components were imputed to
the latest possible time, following the
Pharmaverse reference approach.

This variable supports the derivation of
the last known alive date.

#### LSTAVLDT

Used `admiral::derive_vars_extreme_event()`
to identify the latest qualifying date across
the following sources:

- VS: Complete vital signs assessment dates
  with at least one valid standardised result.
- AE: Complete adverse event onset dates.
- DS: Complete disposition dates.
- ADSL: Last valid treatment administration date.

Incomplete source dates were not imputed.

The maximum qualifying date was selected
for each participant.

The variable name LSTAVLDT follows the Roche
specification rather than LSTALVDT used in
the Pharmaverse reference example.

### Technical Challenges and Solutions

#### 1. Datetime Display in R

Treatment start datetimes appeared as dates
without visible time components.

Explicit datetime formatting was used to
confirm midnight time imputation.

POSIXct datetime classes and UTC timezone
representation were retained.

#### 2. Function Argument Compatibility

The temporary event-number argument used
in the reference implementation produced
an unused-argument error during development.

The argument was removed and an alternative
ordering approach was implemented.

#### 3. Duplicate Event Ordering Warning

Multiple source records could have identical
dates for the same participant.

Additional source priority and sequence
variables were introduced as deterministic
tie-breakers.

These ordering variables resolve ambiguity
without changing the maximum selected date.

#### 4. Final Variable Selection

Intermediate variables and non-required
treatment end imputation flags were excluded
from the final analysis dataset.

Original DM variables were retained,
excluding DOMAIN.

### Final Dataset Structure

Expected number of participants: 306.

Expected number of variables: 34.

Additional analysis variables:

- AGEGR9
- AGEGR9N
- TRTSDTM
- TRTSTMF
- ITTFL
- TRTEDTM
- LSTAVLDT

### Quality Control

Planned final checks include:

- Subject-level record uniqueness.
- Subject identifier consistency with DM.
- Age group and numeric category consistency.
- ITTFL population flag consistency.
- Treatment datetime and imputation flags.
- Treatment start and end date consistency.
- Last known alive date consistency.
- Missing value assessment.
- Final dataset structure.
- Reproducible batch execution.

### References

- Pharmaverse Admiral ADSL reference example:
  https://pharmaverse.github.io/admiral/cran-release/articles/adsl.html

- Admiral package documentation:
  https://pharmaverse.github.io/admiral/

- Question 2 assessment specification.

### Status

ADaM ADSL implementation documented.

Final execution date, dataset location,
quality-control results and execution-log
location require confirmation.

---

## Question 3 - TLG Adverse Event Reporting

### Objective

Create a treatment-emergent adverse-event
summary table and two visualisations using
the Pharmaverse ADAE and ADSL datasets,
following the Roche assessment specification.

### Input Datasets

- pharmaverseadam::adae
- pharmaverseadam::adsl

ADAE provides adverse-event terms, severity,
treatment and treatment-emergent flags.

ADSL provides subject-level treatment information
and the subject denominator.

### Development Activities

- Created a dedicated feature branch for Question 3.
- Added automated checks for required R packages.
- Loaded ADAE and ADSL from pharmaverseadam.
- Developed a summary-table program.
- Developed a visualisation program for the two requested plots.
- Adjusted plot text sizes and display labels for readability.
- Prepared the programs to write deliverables to the output directory.

### Summary Table

The summary table uses ADAE records with:

`TRTEMFL = "Y"`

The table includes:

- Hierarchical rows by AESOC and AETERM.
- Treatment columns based on ACTARM.
- Subject counts and percentages based on USUBJID.
- ADSL treatment-group denominators.
- An overall treatment-emergent AE row.
- A total column for all subjects.

Rows are sorted by descending event frequency.

The output format is HTML.

### Visualisations

#### Plot 1: AE Severity by Treatment

Created a stacked bar chart showing AE record
counts by treatment group and severity.

Variables:

- ACTARM: Treatment group.
- AESEV: Adverse-event severity.

Severity categories:

- MILD.
- MODERATE.
- SEVERE.

Treatment labels were shortened for presentation
where necessary.

Original ACTARM values remain unchanged.

The plot uses ADAE records as supplied,
without additional TRTEMFL or SAFFL filtering.

#### Plot 2: Top 10 Adverse Events

Created a plot of the ten most frequent
reported adverse-event terms.

The implementation uses:

- AETERM for reported adverse-event terms.
- Unique subject counts for incidence.
- ADSL subject counts as denominators.
- 95% Clopper-Pearson confidence intervals.

Each subject is counted once per AE term.

### Presentation Decisions

- Reduced AE label size to improve readability.
- Adjusted title and subtitle sizes to avoid overlap.
- Shortened treatment labels while preserving source values.
- Used distinct colours for severity categories.
- Prepared reproducible output generation.

### Code Files

- `question_3_tlg/01_create_ae_summary_table.R`
- `question_3_tlg/02_create_visualizations.R`

### Expected Deliverables

- `output/ae_summary_table.html`
- `output/ae_severity_by_treatment.png`
- `output/top_10_adverse_events.png`
- Execution log or text evidence of successful execution.

### Quality Control

Final checks should confirm:

- Required table hierarchy and treatment columns.
- Correct counts, percentages and denominators.
- Expected treatment and severity groups.
- Ten reported terms in Plot 2.
- Correct confidence interval calculations.
- All expected files exist and can be opened.
- Both R programs execute successfully.

### Status

The summary-table program generated:

`output/ae_summary_table.html`

Final execution results for both visualisations,
quality-control findings and execution-log
location require confirmation.

---

## Question 4 - GenAI Clinical Data Assistant

### Objective

Develop a Python-based clinical data assistant
capable of translating natural-language
adverse-event questions into structured
Pandas queries.

The implementation uses a mocked LLM to
demonstrate the Prompt → Parse → Execute workflow.

### Input Dataset

The implementation uses the SDTM AE dataset
from `pharmaversesdtm::ae`, exported as `adae.csv`.

Relevant variables include:

| Variable | Description |
|---|---|
| USUBJID | Unique subject identifier |
| AESEV | Adverse-event severity |
| AETERM | Reported adverse-event term |
| AESOC | System organ class |

### Development Environment

- Python
- Jupyter Notebook
- Miniconda
- Pandas 3.1.2
- Git and GitHub

### Development Activities

- Created a dedicated Git feature branch.
- Established the Python assessment directory.
- Configured Jupyter Notebook using Miniconda.
- Imported the SDTM AE dataset from CSV.
- Explored the dataset structure and relevant variables.
- Extracted unique values dynamically.
- Defined the AE dataset schema.
- Developed the LLM prompt construction function.
- Implemented the ClinicalTrialDataAgent class.
- Implemented JSON parsing and validation.
- Developed a mocked LLM for three demonstration questions.
- Implemented dynamic Pandas filtering.
- Returned unique subject counts and identifiers.
- Performed independent validation.
- Tested unsupported questions and invalid filtering parameters.
- Separated reusable Python code from the final notebook.

### Programming Approach

The implementation follows a structured
Prompt → Parse → Execute workflow.

1. Import the adverse-event dataset.
2. Extract unique values dynamically.
3. Define a dataset schema.
4. Construct a natural-language prompt using the schema.
5. Generate structured JSON through a mocked LLM.
6. Parse and validate the JSON response.
7. Execute the corresponding Pandas filter.
8. Return unique subject counts and identifiers.

### Mock LLM Implementation

A mocked LLM was implemented as permitted
by the assessment specification.

The mock provides predefined responses
for three demonstration questions:

1. Moderate adverse-event severity.
2. Nausea adverse events.
3. Cardiac disorders.

The mock simulates the LLM response rather
than performing independent natural-language
interpretation.

### Technical Challenges and Solutions

#### 1. Python Working Directory Configuration

Jupyter initially opened in the default
user directory.

The working directory was configured to
access the assessment files correctly.

#### 2. Git Repository and Branch Organisation

The assessment was previously developed
using Posit Cloud and R.

The existing GitHub repository was cloned
locally, and a dedicated Python feature
branch was established.

#### 3. API Authentication

Initial attempts to connect to an OpenAI
model through LangChain produced
authentication errors.

The API credentials were corrected,
allowing the request to reach the API.

#### 4. API Credit Limitations

API requests could not complete because
the available API credit balance was exhausted.

A mocked LLM was implemented, as explicitly
permitted by the assessment instructions.

#### 5. Fixed Mock Responses

The initial mock returned the same response
regardless of the user's question.

The implementation was improved to provide
distinct predefined responses for three
demonstration questions.

#### 6. Dataset Schema Definition

The AE dataset contained multiple distinct
adverse-event terms and system organ classes.

Unique values were extracted dynamically
rather than manually hard-coded.

#### 7. Unique Subject Identification

Multiple adverse-event records could belong
to the same subject.

Pandas unique-value operations were used
to avoid counting subjects more than once.

#### 8. Python Module Organisation

The initial implementation was developed
interactively in Jupyter Notebook.

Reusable functions and the agent class
were moved into `clinical_data_agent.py`.

#### 9. Git Repository Housekeeping

During preparation for the GitHub commit,
automatically generated files were identified
in the Question 4 directory.

These included:

- `.ipynb_checkpoints/`
- `__pycache__/`
- `*.pyc`

The repository `.gitignore` was updated
to exclude these files.

Previously staged checkpoint and cache files
were removed from Git's index without deleting
the local copies.

This keeps the repository focused on the
assessment source code, input data and
documentation.

### Python Files

| File | Description |
|---|---|
| clinical_data_assistant.ipynb | Final assessment notebook |
| clinical_data_assistant_development.ipynb | Development and exploratory notebook |
| clinical_data_agent.py | Reusable agent implementation |
| adae.csv | Adverse-event input dataset |
| requirements.txt | Python dependencies |

### Modern Programming Practices

- Modular Python programming.
- Object-oriented programming.
- Dynamic schema definition.
- Structured JSON processing.
- Input validation.
- Separation of data processing and LLM interfaces.
- Independent result validation.
- Git feature branching.
- Reproducible notebook execution.

### Testing and Validation

Three demonstration queries were executed
successfully.

The queries covered:

1. Moderate adverse-event severity.
2. Nausea adverse events.
3. Cardiac disorders.

For each query, independent Pandas filtering
was used to verify the returned unique
subject identifiers and subject counts.

Additional tests evaluated:

- Unsupported questions.
- Invalid filtering values.
- Invalid dataset variables.

### Limitations

The mocked LLM supports only the three
predefined demonstration questions.

The implementation does not perform genuine
natural-language interpretation without
a real LLM.

The current query execution supports
single-variable, exact-match filtering.

### Status

Python implementation and validation completed.

Git staging was reviewed to exclude Jupyter
checkpoint and Python cache files.

Final repository commit and push status
should be confirmed using Git.

---

## Version Control and Repository Organisation

Git feature branches were used to separate
development activities for each assessment
question.

The repository contains:

- `question_1_sdtm`
- `question_2_adam`
- `question_3_tlg`
- `question_4_python`
- `comments`
- `README.md`
- `.gitignore`

The `.gitignore` configuration excludes
automatically generated Jupyter checkpoint
and Python cache files.

## Final Project Status

| Question | Development Status |
|---|---|
| Question 1 | SDTM DS programming and dataset export completed |
| Question 2 | ADaM ADSL implementation documented; final QC confirmation pending |
| Question 3 | AE summary table generated; final visualisation QC confirmation pending |
| Question 4 | Python implementation and validation completed |
