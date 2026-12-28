------------------------------------------------------------------------

editor_options: markdown: wrap: 72 ---

# Coding Assessment

## Project Overview

This repository contains solutions to a Clinical Statistical Programming coding assessment implemented using R, Python, Pharmaverse packages, and Pandas.

The assessment covers:

1.  SDTM dataset creation.
2.  ADaM dataset derivation.
3.  Clinical trial tables and visualisations.
4.  Development of a Generative AI Clinical Data Assistant.

The solutions demonstrate clinical data programming, reproducible analysis, validation, documentation and Git-based version control.

## Repository Structure

| Folder            | Description                                         |
|-------------------|-----------------------------------------------------|
| question_1_sdtm   | Question 1: SDTM Disposition domain creation        |
| question_2_adam   | Question 2: ADaM ADSL dataset creation              |
| question_3_tlg    | Question 3: Adverse event tables and visualisations |
| question_4_python | Question 4: GenAI Clinical Data Assistant           |
| comments          | Development logs and technical documentation        |

Each assessment question is developed using a dedicated Git feature branch.

## Development Environment

### R Development

- Posit Cloud
- R and RStudio
- Pharmaverse packages
- Tidyverse

### Python Development

- Python
- Jupyter Notebook
- Miniconda
- Pandas 3.1.2

### Version Control

- Git
- GitHub

------------------------------------------------------------------------

## Question 1 - SDTM DS Domain Creation

## Objective

Create the SDTM Disposition (DS) domain using R and the Pharmaverse sdtm.oak package.

The implementation follows SDTMIG v3.4, the supplied annotated CRF and study controlled terminology.

## Input Data

| Dataset                | Source                               |
|------------------------|--------------------------------------|
| Raw disposition data   | pharmaverseraw::ds_raw               |
| Demographics           | pharmaversesdtm::dm                  |
| Controlled terminology | question_1_sdtm/metadata/sdtm_ct.csv |

## Programming Approach

The implementation follows the Pharmaverse AE reference example and the supplied annotated CRF.

SDTM.OAK algorithms are used for:

- Direct variable mapping.
- Controlled terminology standardisation.
- Date conversion.
- Study day derivation.
- Sequence number generation.

Additional study-specific logic is implemented for disposition terms, unscheduled visits and collection datetime derivations.

## Development Activities

- Imported raw DS and SDTM DM datasets.
- Explored DS raw data: 850 rows and 13 variables.
- Explored DM data: 306 rows and 28 variables.
- Generated OAK identifier variables.
- Imported study controlled terminology.
- Derived the 12 required SDTM DS variables.
- Performed dataset quality checks.
- Exported the final DS dataset.
- Generated a batch execution log.

## Required Packages

- sdtm.oak
- pharmaverseraw
- pharmaversesdtm
- dplyr
- tibble

Missing packages are installed automatically during program initialisation.

## Technical Considerations

The implementation includes:

- Explicit OAK identifier variables.
- Controlled terminology alignment.
- Preservation of original collected values.
- Study-specific disposition terminology.
- Dynamic handling of unscheduled visits.
- ISO 8601 date and datetime derivations.
- Reproducible batch execution.

Detailed development activities are documented in:

`comments/development_log.md`

------------------------------------------------------------------------

## Question 2 - ADaM ADSL Dataset Creation

## Objective

Create an ADaM Subject-Level Analysis Dataset using SDTM source datasets, the admiral package and tidyverse programming tools, following the Roche assessment specification.

## Input Datasets

- pharmaversesdtm::dm
- pharmaversesdtm::ex
- pharmaversesdtm::vs
- pharmaversesdtm::ae
- pharmaversesdtm::ds

## Development Activities

- Created a dedicated ADaM feature branch.
- Implemented automated package installation.
- Imported the five required SDTM datasets.
- Converted blank character values to missing.
- Initialised ADSL using DM, excluding DOMAIN.
- Derived the required analysis variables.
- Retained one record per participant.
- Selected the necessary final analysis variables.

## Adaptations to the Pharmaverse Reference

The Pharmaverse Admiral ADSL example was used as the primary programming reference.

Several adaptations were made to improve code clarity and satisfy the assessment requirements.

### 1. Explicit Package Namespaces

Explicit admiral:: prefixes were introduced during development, including:

- admiral::exprs()
- admiral::derive_vars_cat()
- admiral::derive_vars_dtm()
- admiral::derive_vars_merged()
- admiral::derive_vars_dt()
- admiral::derive_vars_extreme_event()
- admiral::event()

Explicit dplyr:: and stringr:: namespaces were also used where applicable.

This improves function traceability and reduces potential package namespace conflicts.

### 2. Native R Pipe Operator

The Pharmaverse example uses the magrittr pipe operator (%\>%).

This implementation uses the native R pipe operator (\|\>) for consistency with Question 1 and modern R programming practices.

### 3. Automated Dependency Management

Missing packages are identified and installed during program initialisation to facilitate reproducible execution.

## Variable Derivations

### AGEGR9 and AGEGR9N

Used admiral::derive_vars_cat() with a study-specific lookup definition.

Age categories:

- Age \< 18: Numeric group 1
- Age 18–50: Numeric group 2
- Age \> 50: Numeric group 3

Missing age values are retained as missing.

### ITTFL

Derived directly from DM.ARM.

- Y when ARM is populated.
- N when ARM is missing.

Blank values were converted to missing before deriving the population flag.

### TRTSDTM and TRTSTMF

Used admiral::derive_vars_dtm() to prepare exposure datetimes and imputation flags.

Used admiral::derive_vars_merged() to select the earliest qualifying exposure record.

The implemented valid-dose condition includes:

- EXDOSE greater than zero.
- EXDOSE equal to zero for placebo treatment.

Incomplete dates were not imputed.

Missing time components were imputed to zero. Seconds-only imputation does not populate the treatment start time imputation flag.

### TRTEDTM

Derived the latest qualifying exposure datetime using admiral::derive_vars_merged().

Missing end time components were imputed to the latest possible time, following the Pharmaverse reference approach.

This variable supports the derivation of the last known alive date.

### LSTAVLDT

Used admiral::derive_vars_extreme_event() to identify the latest qualifying date across the following sources:

- VS: Complete vital signs assessment dates with at least one valid standardised result.
- AE: Complete adverse event onset dates.
- DS: Complete disposition dates.
- ADSL: Last valid treatment administration date.

Incomplete source dates were not imputed.

The maximum qualifying date was selected for each participant.

The variable name LSTAVLDT follows the Roche specification rather than LSTALVDT used in the Pharmaverse reference example.

## Technical Challenges and Solutions

### 1. Datetime Display in R

Treatment start datetimes appeared as dates without visible time components.

Explicit datetime formatting was used to confirm midnight time imputation.

Numeric POSIXct datetime classes and UTC timezone representation were retained.

### 2. Function Argument Compatibility

The temporary event-number argument used in the reference implementation produced an unused-argument error during development.

The argument was removed and an alternative ordering approach was implemented.

### 3. Duplicate Event Ordering Warning

Multiple source records could have identical dates for the same participant.

Additional source priority and sequence variables were introduced as deterministic tie-breakers.

These ordering variables resolve ambiguity without changing the maximum selected date.

### 4. Final Variable Selection

Intermediate variables and non-required treatment end imputation flags were excluded from the final analysis dataset.

Original DM variables were retained, excluding DOMAIN.

## Final Dataset Structure

Expected number of participants: 306

Expected number of variables: 34

Additional analysis variables:

- AGEGR9
- AGEGR9N
- TRTSDTM
- TRTSTMF
- ITTFL
- TRTEDTM
- LSTAVLDT

## Quality Control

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

## References

- Pharmaverse Admiral ADSL reference example: <https://pharmaverse.github.io/admiral/cran-release/articles/adsl.html>

- Admiral package documentation: <https://pharmaverse.github.io/admiral/>

- Question 2 assessment specification.

Detailed development activities are documented in:

## `comments/development_log.md`

## Question 3 - TLG Adverse Event Reporting

## Objective

Create a treatment-emergent adverse-event summary table and two visualisations using the Pharmaverse ADAE and ADSL datasets.

The outputs follow the Roche assessment specification.

## Input Datasets

- pharmaverseadam::adae
- pharmaverseadam::adsl

ADAE provides adverse-event terms, severity, treatment information and treatment-emergent flags.

ADSL provides subject-level treatment information and denominators for incidence calculations.

## Development Activities

- Created a dedicated Question 3 feature branch.
- Added automated checks for required R packages.
- Loaded ADAE and ADSL datasets.
- Developed the adverse-event summary-table program.
- Developed the visualisation program.
- Adjusted plot text sizes and labels.
- Prepared the programs to generate output files.

## Summary Table

The summary table uses ADAE records with:

`TRTEMFL = "Y"`

The table includes:

- Hierarchical rows by AESOC and AETERM.
- Treatment columns based on ACTARM.
- Unique subject counts and percentages.
- ADSL treatment-group denominators.
- An overall treatment-emergent AE row.
- A total column for all subjects.

Rows are sorted by descending event frequency.

The output is generated in HTML format.

## Visualisations

### Plot 1: AE Severity by Treatment

A stacked bar chart showing adverse-event record counts by treatment group and severity.

Variables:

- ACTARM: Treatment group.
- AESEV: Adverse event severity.

Severity categories:

- MILD
- MODERATE
- SEVERE

Distinct colours are used for severity categories.

Treatment labels are shortened for presentation where necessary, while the original ACTARM values remain unchanged.

The plot uses ADAE records as supplied, without additional TRTEMFL or SAFFL filtering.

### Plot 2: Top 10 Adverse Events

A plot displaying the ten most frequent reported adverse-event terms.

The implementation uses:

- AETERM for reported adverse-event terms.
- Unique subject counts for incidence.
- ADSL subject counts as denominators.
- 95% Clopper-Pearson confidence intervals.

Each subject is counted once per adverse-event term.

## Programming Decisions

- Used unique subject counts for incidence calculations.
- Applied ADSL denominators.
- Preserved original treatment values.
- Adjusted plot text and labels for readability.
- Used distinct severity colours.
- Prepared reproducible output generation.

## Code Files

| File                         | Description                 |
|------------------------------|-----------------------------|
| 01_create_ae_summary_table.R | AE summary-table generation |
| 02_create_visualizations.R   | AE visualisation generation |

## Deliverables

| Output | Description |
|------------------------------------|------------------------------------|
| output/ae_summary_table.html | Treatment-emergent AE summary table |
| output/ae_severity_by_treatment.png | AE severity by treatment |
| output/top_10_adverse_events.png | Top 10 AE terms with confidence intervals |

## Quality Control

The following checks are used to assess the
accuracy and completeness of the TLG outputs:

- Verify treatment-emergent AE filtering.
- Confirm unique subject counts and percentages.
- Validate treatment-group denominators.
- Check the summary-table hierarchy.
- Confirm the expected severity categories.
- Verify the ten most frequent adverse-event terms.
- Review the 95% confidence interval calculations.
- Confirm the generated output files can be opened.

Detailed development activities are documented in:

`comments/development_log.md`

------------------------------------------------------------------------

## Question 4 - GenAI Clinical Data Assistant

## Objective

Develop a Python-based Generative AI Clinical Data Assistant that translates natural-language questions about adverse events into structured Pandas queries.

The solution demonstrates schema-driven query interpretation, JSON response processing, dynamic filtering and unique subject identification.

## Input Dataset

The implementation uses the SDTM adverse event dataset from `pharmaversesdtm::ae`, exported as `adae.csv`.

Relevant variables include:

| Variable | Description                 |
|----------|-----------------------------|
| USUBJID  | Unique subject identifier   |
| AESEV    | Adverse event severity      |
| AETERM   | Reported adverse event term |
| AESOC    | System organ class          |

## Development Environment

- Python
- Jupyter Notebook
- Miniconda
- Pandas 3.1.2
- Git and GitHub

## Programming Approach

The implementation follows a structured Prompt → Parse → Execute workflow.

1.  Import the adverse event dataset.
2.  Extract unique values dynamically.
3.  Define a dataset schema describing the relevant variables.
4.  Construct a natural-language prompt using the schema.
5.  Generate structured JSON through a mocked LLM.
6.  Parse and validate the JSON response.
7.  Execute the corresponding Pandas filter.
8.  Return unique subject counts and matching identifiers.

## Mock LLM Implementation

A mocked LLM is used, as permitted by the assessment specification.

The mock provides predefined structured responses for three demonstration questions involving:

- Adverse event severity.
- Adverse event terms.
- System organ classes.

The mock simulates the LLM response rather than performing independent natural-language interpretation.

The implementation separates the mock response generation from the query execution logic, allowing the LLM component to be replaced without changing the Pandas filtering code.

## Python Files

| File | Description |
|------------------------------------|------------------------------------|
| clinical_data_assistant.ipynb | Final assessment notebook |
| clinical_data_assistant_development.ipynb | Development and exploratory notebook |
| clinical_data_agent.py | Prompt construction, mock LLM and agent implementation |
| adae.csv | Adverse event input dataset |
| requirements.txt | Python dependencies |

## Required Packages

- pandas==3.1.2

The Python standard library provides the JSON functionality.

## Running the Solution

1.  Clone the GitHub repository.

2.  Navigate to the `question_4_python` directory.

3.  Install the required dependencies:

    ``` bash
    pip install -r requirements.txt
    ```

4.  Launch Jupyter Notebook:

    ``` bash
    jupyter notebook
    ```

5.  Open `clinical_data_assistant.ipynb`.

6.  Execute all cells.

## Testing and Validation

Three demonstration queries were executed successfully.

The queries covered:

1.  Moderate adverse event severity.
2.  Nausea adverse events.
3.  Cardiac disorders.

For each query, independent Pandas filtering was used to verify the returned unique subject identifiers and corresponding subject counts.

Additional tests evaluated:

- Unsupported questions.
- Invalid filtering values.
- Invalid dataset variables.

## Limitations

The mocked LLM supports only the three predefined demonstration questions.

The implementation does not perform genuine natural-language interpretation without a real LLM.

The current query execution supports single-variable, exact-match filtering.

------------------------------------------------------------------------

## Development Log

Detailed development activities are documented in:

`comments/development_log.md`


# Version Control

Git feature branches are used to separate development work for individual assessment questions. Each question is developed and validated independently.
