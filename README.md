# Mote Seagrass Resilience Project Data Cleaning and Analysis

This repository was created as the final project for MARB 6360 (Fall 2026).

## Project Overview

This repositiory contains data cleaning, tidying, documentation, and analysis scripts for a seagrass resilience experiment conducted at the Mote Aquaculture Research Park in Sarasota, Florida using _Thalassia testudinum_ seedlings.

The project uses seeds collected by Florida Fish and Wildlife from eight sites along Florida's Gulf Coast. The seeds were grown at Mote Aquaculture Research Park, then split into four treatment groups and exposed to a stressor pulse. The seedlings were sampled across multiple timepoints.

The main goals of this project are to:

1. Create a consistent unique identifier for each seedling.
2. Clean and organize raw CSV files.
3. Convert wide-format data into tidy datasets.
4. Document the data processing workflow.
5. Generate plots showing seedling-level shoot change by collection site and treatment group.

--- 

## Repository Structure

```text
mote-seagrass-resilience/
|-- R
|   `-- shoot_comparison_plots.R
|-- README.md
|-- data
|   |-- backup
|   |-- metadata
|   |   `-- project_metadata.txt
|   |-- raw
|   |   |-- Mote_Mortality_Data.csv
|   |   |-- Mote_Repotting_Data.csv
|   |   `-- Post_Treatment_Data.csv
|   `-- tidy
|-- docs
|   |-- R
|   |   `-- shoot_comparison_plots_doc.txt
|   `-- bash
|       |-- mortality_masterid_doc.txt
|       |-- posttreatment_masterid_doc.txt
|       |-- posttreatment_tidy_doc.txt
|       |-- repotting_masterid_doc.txt
|       `-- repotting_tidy_doc.txt
|-- output
|   `-- shoot_difference_plots
`-- scripts
    |-- mortality_masterid.sh
    |-- posttreatment_masterid.sh
    |-- posttreatment_tidy.sh
    |-- repotting_masterid.sh
    `-- repotting_tidy.sh
```

### Folder Descriptions

|FOLDER|DESCRIPTION|
|---|---|
|R/|R scripts used for analysis|
|data/backup/|Backup copies of raw files before modifications|
|data/metadata/|Text files containing metadata related to CSV files|
|data/raw/|Original raw CSV files|
|data/tidy/|Cleaned and tidied CSV files created by scripts|
|docs/R/|R script explanations and development notes|
|docs/bash/|Bash script explanations and development notes|
|output/|Master ID lists, plots, and other script outputs|
|output/shoot\_difference\_plots/|Plots generated from the `shoot_comparison_plots.R` script|
|scripts/|Bash scripts used for cleaning and tidying| 

## Data Description

The study includes 887 _Thalassia testudinum_ seedlings.

Seeds were collected in 2024 from sites along the Gulf coast of Florida and were housed/grown at the Mote Aquaculture Research Park in Sarasota, FL.

Seedlings were kept separated by collection site. They were planted in pots, with each pot containing three to six seedlings.

Each pot was assigned a unique pot ID made from the collection site code and a number, such as `LP4`. Each seedling was also tagged with a unique six-digit number.

Pots from each collection site were distributed evenly among 12 raceways. The 12 raceways were then assigned to four treatment groups.

### Collection Sites

Collection sites include:

|CODE|SITE|
|---|---|
|BD|Beach Drive|
|CH|Curry Hammock|
|CIS|City Island Sarasota|
|FH|Fred Howard|
|LK|Long Key|
|LP|Lassing Park|
|SJB|St. Joe Bay Buffer|
|VM|Veteran's Memorial|

At Long Key (LK) and City Island Sarasota (CIS), both wet and dry seeds were collected, resulting in the following subpopulations:

|CODE|SUBPOPULATION|
|---|---|
|LKD|Long Key - Dry|
|LKW|Long Key - Wet|
|CISD|City Island Sarasota - Dry|
|CISW|City Island Sarasota - Wet|

Seeds at all other sites were collected wet.

### Treatment Groups

Treatment groups were assigned by raceway:

|TREATMENT GROUP|ROW|RACEWAYS|
|---|---|---|
|Control|Row 2|4, 5, 6|
|Shade|Row 3|7, 8, 9|
|Heat|Row 4|10, 11, 12|
|Shade & Heat|Row 5|13, 14, 15|

Additional project metadata are stored in:

```text
data/metadata/project_metadata.txt
```

## Master ID Format

A major part of this project is creating a consistent `Master_ID` for each seedling.

The `Master_ID` format is:
```text
CollectionSite_TreatmentGroup_Raceway#_Pot#_Seedling#
```

Example:
```text
CISD_Control_4_CISD4_317807
```

This ID allows seedlings to be matched across all datasets.

## Workflow Summary

The general workflow is:
```text
raw data -> Master_ID creation -> tidy data -> analysis plots
```

The workflow follows these steps:

1. Save backup copies of raw data files.
2. Create `Master_ID` for each seedling in raw datasets.
3. Add `Master_ID` as a column to raw datasets.
4. Save separate Master ID lists.
5. Split large raw datasets into tidy datasets.
6. Join tidy datasets by `Master_ID`.
7. Analyze seedling shoot difference from repotting to post-treatment.
8. Generate plots by collection site and treatment group.

## Scripts

`repotting_masterid.sh`

Creates a `Master_ID` column for:
```text
data/raw/Mote_Repotting_Data.csv
```

The script uses:
```text
Collection_Site
New_Treatment_Group
New_Raceway_#
New_Pot_ID
New_Plant_ID
```

Outputs:
```text
data/backup/Mote_Repotting_Data_backup.csv
output/Mote_Repotting_Data_master_ids.csv
```

<details>
<summary>repotting_masterid.sh flowchart</summary>

```mermaid
flowchart TD

    A[Start with input CSV file] --> B[Save backup copy of original file]

    B --> C[Backup saved in data/backup/]

    C --> D[Read CSV file line by line]

    D --> E{Is this the first line?}

    E -- Yes --> F[Treat as header row]
    F --> G[Add new column called Master_ID]
    G --> H[Write updated header to temporary CSV]
    H --> D

    E -- No --> I[Split data row into columns using commas]

    I --> J[Extract columns needed for Master_ID]

    J --> K[Clean extracted values]

    K --> L[Build Master_ID]

    L --> M[Append Master_ID to data row]

    L --> N[Add Master_ID to separate Master_ID list]

    M --> O[Write updated row to temporary CSV]
    N --> P[Write Master_ID to list file in output/]

    O --> Q{More rows?}
    P --> Q

    Q -- Yes --> D

    Q -- No --> R[Replace original CSV in data/raw/ with updated CSV]

    R --> S[Save separate Master_ID list in output/]

    S --> T[End]
```

</details>

`posttreatment_masterid.sh`

Creates a `Master_ID` column for:
```text
data/raw/Post_Treatment_Data.csv
```

The script uses:
```text
Treatment Group
Raceway
Pot #
Tag #
```
The collection site is extracted from the beginning of the Pot # value.

Example:
```text
Pot # = CISD 4
CollectionSite = CISD
Pot# = CISD4
```
Outputs:
```text
data/backup/Post_Treatment_Data_backup.csv
output/Post_Treatment_Data_master_ids.csv
```

<details>
<summary>posttreatment_masterid.sh flowchart</summary>

```mermaid
flowchart TD

    A[Start with Post_Treatment_Data.csv] --> B[Save backup file in data/backup/]

    B --> C[Read CSV file line by line]

    C --> D{Is this the first row?}

    D -- Yes --> E[Treat as header row]
    E --> F[Add Master_ID column to header]
    F --> C

    D -- No --> G[Split data row into columns using commas]

    G --> H[Extract needed fields]

    H --> I[Treatment Group]
    H --> J[Raceway]
    H --> K[Pot #]
    H --> L[Tag #]

    K --> M[Extract CollectionSite from letters at beginning of Pot #]
    M --> N[Example: CISD 4 gives CollectionSite = CISD]

    K --> O[Remove spaces from Pot #]
    O --> P[Example: CISD 4 becomes CISD4]

    L --> Q[Use Tag # as Seedling #]

    I --> R[Clean spaces from fields]
    J --> R
    N --> R
    P --> R
    Q --> R

    R --> S[Build Master_ID]

    S --> T[Format: CollectionSite_TreatmentGroup_Raceway#_Pot#_Seedling#]

    T --> U[Example: CISD_Control_4_CISD4_317807]

    U --> V[Append Master_ID to data row]
    U --> W[Add Master_ID to separate list]

    V --> X{More rows?}
    W --> X

    X -- Yes --> C
    X -- No --> Y[Save updated CSV with Master_ID column]

    Y --> Z[Save separate Master_ID list in output/]

    Z --> AA[End]
```

</details>

`mortality_masterid.sh`

Creates a `Master_ID` column for:
```text
data/raw/Mote_Mortality_Data.csv
```
The script uses:
```text
Row_#
Raceway
Collection_Site
Pot ID
Tag #
```

Because this file does not contain a treatment group column, treatment group is inferred from raceway:
```text
Raceways 4, 5, 6     = Control
Raceways 7, 8, 9     = Shade
Raceways 10, 11, 12  = Heat
Raceways 13, 14, 15  = Shade&Heat
```

Outputs:
```text
data/backup/Mote_Mortality_Data_backup.csv
output/Mote_Mortality_Data_master_ids.csv
```

<details>
<summary>mortality_masterid.sh flowchart</summary>

```mermaid
flowchart TD

    A[Start with raw CSV file] --> B[Save backup copy of raw data]

    B --> C[Read file line by line]

    C --> D{Is this the header row?}

    D -- Yes --> E[Add Master_ID to header row]
    E --> C

    D -- No --> F[Extract needed columns]

    F --> G[Collection_Site]
    F --> H[Raceway]
    F --> I[Pot #]
    F --> J[Tag #]

    H --> K[Use Raceway to assign Treatment Group]

    I --> L[Remove spaces from Pot #]
    L --> M[Example: CISD 4 becomes CISD4]

    G --> N[Create Master_ID]
    K --> N
    M --> N
    J --> N

    N --> O[Append Master_ID to data row]
    N --> P[Add Master_ID to separate Master ID list]

    O --> Q{More rows?}
    P --> Q

    Q -- Yes --> C
    Q -- No --> R[Save updated CSV with Master_ID column]

    R --> S[Save separate Master ID list as CSV]

    S --> T[End]
```

</details>

`repotting_tidy.sh`

Splits the repotting data into tidy datasets.

Input:
```text
data/raw/Mote_Repotting_Data.csv
```

Outputs:
```text
data/tidy/repotting_seedling_mortality.csv
data/tidy/repotting_leaf_measurements.csv
data/tidy/repotting_below_ground_biomass.csv
data/tidy/repotting_data.csv
```

<details>
<summary>repotting_tidy.sh flowchart</summary>

```mermaid
flowchart TD

    A[Start tidy_repotting.sh] --> B[Define input file]

    B --> C[data/raw/Mote_Repotting_Data.csv]

    C --> D[Define output directory]

    D --> E[data/tidy/]

    E --> F[Create four output CSV files]

    F --> G[Write header row to each output file]

    G --> H[Read input CSV line by line]

    H --> I{Is this the first line?}

    I -- Yes --> J[Treat as header row]
    J --> K[Skip header row]
    K --> H

    I -- No --> L[Process data row]

    L --> M[Remove Windows carriage returns if present]

    M --> N[Split row into columns using commas]

    N --> O[Find Master_ID from final column]

    O --> P[Extract fields for seedling mortality file]
    P --> Q[Write values to seedling mortality CSV]

    O --> R[Extract fields for below ground biomass file]
    R --> S[Write values to below ground biomass CSV]

    O --> T[Extract fields for repotting data file]
    T --> U[Write values to repotting data CSV]

    O --> V[Process leaf measurements]

    V --> W[Loop through leaf numbers 1 to 12]

    W --> X[Calculate columns for leaf length and leaf width]

    X --> Y{Does length or width value exist?}

    Y -- Yes --> Z[Write one row to leaf measurement CSV]

    Y -- No --> AA[Skip that leaf]

    Z --> AB{More leaves?}
    AA --> AB

    AB -- Yes --> W
    AB -- No --> AC{More data rows?}

    Q --> AC
    S --> AC
    U --> AC

    AC -- Yes --> H

    AC -- No --> AD[Finish writing tidy files]

    AD --> AE[End]
```

</details>

`posttreatment_tidy.sh`

Splits the post-treatment data into tidy datasets.

Input:
```text
data/raw/Post_Treatment_Data.csv
```

Outputs:
```text
data/tidy/post_treatment_seedling_mortality.csv
data/tidy/post_treatment_leaf_measurements.csv
data/tidy/post_treatment_pinhole_growth.csv
data/tidy/post_treatment_pam_measurements.csv
data/tidy/post_treatment_omics_samples.csv
```

<details>
<summary>posttreatment_tidy.sh flowchart</summary>

```mermaid
flowchart TD

    A[Start with Post_Treatment_Data.csv] --> B[Read input file from data/raw/]

    B --> C[Create output folder: data/tidy/]

    C --> D[Read CSV file line by line]

    D --> E{Is this the header row?}

    E -- Yes --> F[Skip header row]
    F --> D

    E -- No --> G[Get Master_ID from end of row]

    G --> H[Extract seedling mortality fields]
    H --> I[Save to post_treatment_seedling_mortality.csv]
    I --> I1[Mostly wide format: one row per seedling]

    G --> J[Extract leaf measurement fields]
    J --> K[Convert leaf measurements to long format]
    K --> L[Add Leaf_Number column]
    L --> M[Save to post_treatment_leaf_measurements.csv]

    G --> N[Extract Leaf ext. fields]
    N --> O[Convert pinhole growth data to long format]
    O --> P[Add Leaf_Number column]
    P --> Q[Save to post_treatment_pinhole_growth.csv]

    G --> R[Extract PAM fields]
    R --> S[Save to post_treatment_pam_measurements.csv]
    S --> S1[One row per seedling]

    G --> T[Extract omics fields]
    T --> U[Save to post_treatment_omics_samples.csv]
    U --> U1[One row per seedling]

    I1 --> V{More rows?}
    M --> V
    Q --> V
    S1 --> V
    U1 --> V

    V -- Yes --> D
    V -- No --> W[Finish writing tidy CSV files]

    W --> X[Each output file starts with Master_ID]

    X --> Y[End]
```

</details>

`shoot_comparison_plots.R`

Uses the tidy repotting and post-treatment seedling mortality data to calculate shoot difference for each seedling.

Input files:
```text
data/tidy/repotting_seedling_mortality.csv
data/tidy/post_treatment_seedling_mortality.csv
```

The seedling difference is calculated as:
```text
Shoot_Difference = Shoots_Post_Treatment - Shoots_Repotting
```

Outputs are saved in:
```text
output/shoot_difference_plots/
```

<details>
<summary>shoot_comparison_plots.R flowchart</summary>

```mermaid
flowchart TD

    A[Start shoot_comparison_plots.R] --> B[Load tidyverse package]

    B --> C[Define input file paths]

    C --> D[repotting_seedling_mortality.csv]
    C --> E[post_treatment_seedling_mortality.csv]

    B --> F[Define output folder]
    F --> G[output/shoot_difference_plots/]

    G --> H[Create output folder if it does not exist]

    H --> I[Read the two input CSV files]

    I --> J[Rename shoot columns]

    J --> K[Num_of_Shoots becomes Shoots_Repotting]
    J --> L[Shoots_Total becomes Shoots_Post_Treatment]

    K --> M[Join datasets by Master_ID]
    L --> M

    M --> N[Separate Master_ID into parts]

    N --> O[Collection_Site]
    N --> P[Treatment_Group]
    N --> Q[Raceway]
    N --> R[Pot]
    N --> S[Seedling]

    O --> T[Convert shoot columns to numeric]
    P --> T
    Q --> T
    R --> T
    S --> T

    T --> U[Calculate Shoot_Difference]

    U --> V[Shoot_Difference = Shoots_Post_Treatment - Shoots_Repotting]

    V --> W[Loop through each collection site and treatment group]

    W --> X[Create one graph for each site and treatment combination]

    X --> Y[Save each graph as a PNG file]

    Y --> Z[End]
```

</details>

## How to Run the Workflow

Run scripts from the main repository folder.

1. Create Master IDs
```bash
1 ./scripts/repotting_masterid.sh
2 ./scripts/posttreatment_masterid.sh
3 ./scripts/mortality_masterid.sh
```

2. Create tidy datasets
```bash
1 ./scripts/repotting_tidy.sh
2 ./scripts/posttreatment_tidy.sh
```

3. Run the R analysis script
```bash
1 Rscript R/shoot_comparison_plots.R
```

## Outputs

### Master ID Lists
Saved in:
```text
output/
```
Example:
```text
output/Mote_Repotting_Data_master_ids.csv
```

### Tidy Data Files
Saved in:
```text
data/tidy/
```
Example:
```text
data/tidy/post_treatment_pam_measurements.csv
```

### Plots
Saved in:
```text
output/shoot_difference_plots/
```

Each plot shows seedling shoot difference by collection site and treatment group.

Positive values mean seedlings gained shoots.

Negative values mean seedlings lost shoots.

Zero means no change.

## Example Analysis Plots

The plots below show the difference in shoot number between repotting and post-treatment for individual seedlings.

Shoot difference was calculated as:
```text
Post-treatment shoots - Repotting shoots
```

Positive values indicate seedlings that gained shoots, while negative values indicate seedlings that lost shoots.

### VM Control
<img src="output/shoot_difference_plots/VM_Control_shoot_difference.png" width="600">

### VM Shade
<img src="output/shoot_difference_plots/VM_Shade_shoot_difference.png" width="600">

### VM Heat
<img src="output/shoot_difference_plots/VM_Heat_shoot_difference.png" width="600">

### VM Shade & Heat
<img src="output/shoot_difference_plots/VM_ShadeandHeat_shoot_difference.png" width="600">

Based on these plots, all seedlings from the Veteran's Memorial site lost shoots during the stressor pulse regardless of their treatment group.

## Documentation

Additional documentation is stored in:
```text
docs/
data/metadata/
```
Important documentation files include:
```text
data/metadata/project_metadata.txt
docs/R/shoot_comparison_plots_doc.txt
docs/bash/mortality_masterid_doc.txt
docs/bash/posttreatment_masterid_doc.txt
docs/bash/posttreatment_tidy_doc.txt
docs/bash/repotting_masterid_doc.txt
docs/bash/repotting_tidy_doc.txt
```

## Important Notes and Assumptions

The Bash scripts assume that the input CSV files do not contain extra commas inside quoted text.

The scripts also assume that the expected columns are in the same order as the original raw files.

All scripts should be run from the main repository folder.

## Software Requirements

This project uses:
- Bash/Unix shell
- R
- R package: `tidyverse`

## Author / Contact
Project created by: Courtney Bass

Affiliation: Moore Lab | Texas A&M University - Corpus Christi

Contact: cbass3@islander.tamucc.edu
