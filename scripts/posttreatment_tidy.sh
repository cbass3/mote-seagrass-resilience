#!/usr/bin/env bash

# This script splits Post_Treatment_Data.csv into smaller tidy data files.
# This script should be run from the main repository folder.
#
# Input:
#   data/raw/Post_Treatment_Data.csv
#
# Outputs:
#   data/tidy/post_treatment_seedling_mortality.csv
#   data/tidy/post_treatment_leaf_measurements.csv
#   data/tidy/post_treatment_pinhole_growth.csv
#   data/tidy/post_treatment_pam_measurements.csv
#   data/tidy/post_treatment_omics_samples.csv
#
# Note:
# This script assumes the important fields do not contain extra commas inside quoted text.

# File locations
INPUT_FILE="data/raw/Post_Treatment_Data.csv"

SEEDLING_FILE="data/tidy/post_treatment_seedling_mortality.csv"
LEAF_FILE="data/tidy/post_treatment_leaf_measurements.csv"
PINHOLE_FILE="data/tidy/post_treatment_pinhole_growth.csv"
PAM_FILE="data/tidy/post_treatment_pam_measurements.csv"
OMICS_FILE="data/tidy/post_treatment_omics_samples.csv"

# Check that the input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: cannot find $INPUT_FILE"
    exit 1
fi

# Create output files and write headers

# 1. Seedling mortality / shoot and leaf count data
echo "Master_ID,Shoots_Total,Shoots_Dead,Leaves_Total,Leaves_Shoot_A,Leaves_Shoot_B,Leaves_Shoot_C,Leaves_Shoot_D,Leaves_Shoot_E" > "$SEEDLING_FILE"

# 2. Leaf measurements
# This is in long/tidy format: one row per Master_ID per leaf number.
echo "Master_ID,Leaf_Number,Leaf_Length,Leaf_Width,Leaf_Condition" > "$LEAF_FILE"

# 3. Pinhole growth measurements
# This is in long/tidy format: one row per Master_ID per leaf number.
echo "Master_ID,Leaf_Number,Leaf_Extension" > "$PINHOLE_FILE"

# 4. PAM measurements
echo "Master_ID,YII_Light,Time_for_PAM,PAM_Date" > "$PAM_FILE"

# 5. Omics samples
echo "Master_ID,Omics_Taken_YN,Omics_Date" > "$OMICS_FILE"


# Read through the input CSV one line at a time

FIRST_LINE=true

while IFS= read -r LINE || [ -n "$LINE" ]; do

    # Remove Windows carriage returns if present
    LINE="${LINE//$'\r'/}"

    # Skip the header row
    if [ "$FIRST_LINE" = true ]; then
        FIRST_LINE=false
        continue
    fi

    # Split the row into columns using commas
    IFS=',' read -r -a COLS <<< "$LINE"


    # Get the Master_ID
    # The input file has duplicate Master_ID columns at the end.
    # This uses the final column in the row as the Master_ID.

    LAST_COL_INDEX=$((${#COLS[@]} - 1))
    MASTER_ID="${COLS[$LAST_COL_INDEX]}"

    # Remove quotation marks and spaces around Master_ID if present
    MASTER_ID="${MASTER_ID//\"/}"
    MASTER_ID="${MASTER_ID//[[:space:]]/}"

    # 1. Seedling mortality data
    # Input columns:
    # 9  = # of Shoots (Total)   -> COLS[8]
    # 10 = # of Shoots (Dead)    -> COLS[9]
    # 11 = # of Leaves (Total)   -> COLS[10]
    # 12 = # of Leaves (Shoot A) -> COLS[11]
    # 13 = # of Leaves (Shoot B) -> COLS[12]
    # 14 = # of Leaves (Shoot C) -> COLS[13]
    # 15 = # of Leaves (Shoot D) -> COLS[14]
    # 16 = # of Leaves (Shoot E) -> COLS[15]

    SHOOTS_TOTAL="${COLS[8]}"
    SHOOTS_DEAD="${COLS[9]}"
    LEAVES_TOTAL="${COLS[10]}"
    LEAVES_A="${COLS[11]}"
    LEAVES_B="${COLS[12]}"
    LEAVES_C="${COLS[13]}"
    LEAVES_D="${COLS[14]}"
    LEAVES_E="${COLS[15]}"

    echo "$MASTER_ID,$SHOOTS_TOTAL,$SHOOTS_DEAD,$LEAVES_TOTAL,$LEAVES_A,$LEAVES_B,$LEAVES_C,$LEAVES_D,$LEAVES_E" >> "$SEEDLING_FILE"

    # 2. Leaf measurements
    # The leaf measurement columns repeat for leaves 1 through 9.
    # This loop writes one row per leaf.
    #
    # For each leaf:
    #   Leaf_Length
    #   Leaf_Width
    #   Leaf_Condition

    for LEAF_NUM in 1 2 3 4 5 6 7 8 9; do

        # Calculate column positions.
        # Leaf 1 length starts at COLS[17].
        # Each leaf group has 4 columns:
        #   Leaf ext., Leaf Length, Leaf width, Leaf condition
        BASE_INDEX=$((16 + (LEAF_NUM - 1) * 4))

        LENGTH_INDEX=$((BASE_INDEX + 1))
        WIDTH_INDEX=$((BASE_INDEX + 2))
        CONDITION_INDEX=$((BASE_INDEX + 3))

        LEAF_LENGTH="${COLS[$LENGTH_INDEX]}"
        LEAF_WIDTH="${COLS[$WIDTH_INDEX]}"
        LEAF_CONDITION="${COLS[$CONDITION_INDEX]}"

        # Only write a row if at least one measurement exists
        if [ -n "$LEAF_LENGTH" ] || [ -n "$LEAF_WIDTH" ] || [ -n "$LEAF_CONDITION" ]; then
            echo "$MASTER_ID,$LEAF_NUM,$LEAF_LENGTH,$LEAF_WIDTH,$LEAF_CONDITION" >> "$LEAF_FILE"
        fi

    done

    # 3. Pinhole growth measurements
    # The Leaf ext. columns are used for pinhole growth.
    # This loop writes one row per leaf extension value.

    for LEAF_NUM in 1 2 3 4 5 6 7 8 9; do

        # Leaf ext. 1 starts at COLS[16].
        # Each leaf group has 4 columns.
        EXT_INDEX=$((16 + (LEAF_NUM - 1) * 4))

        LEAF_EXT="${COLS[$EXT_INDEX]}"

        # Only write a row if a leaf extension value exists
        if [ -n "$LEAF_EXT" ]; then
            echo "$MASTER_ID,$LEAF_NUM,$LEAF_EXT" >> "$PINHOLE_FILE"
        fi

    done

    # 4. PAM measurements
    # Input columns:
    # 54 = Y(II) Light  -> COLS[53]
    # 55 = Time for PAM -> COLS[54]
    # 56 = PAM date     -> COLS[55]

    YII_LIGHT="${COLS[53]}"
    TIME_FOR_PAM="${COLS[54]}"
    PAM_DATE="${COLS[55]}"

    echo "$MASTER_ID,$YII_LIGHT,$TIME_FOR_PAM,$PAM_DATE" >> "$PAM_FILE"

    # 5. Omics samples
    # Input columns:
    # 58 = -Omics Taken (Y/N) -> COLS[57]
    # 59 = -omics date        -> COLS[58]

    OMICS_TAKEN="${COLS[57]}"
    OMICS_DATE="${COLS[58]}"

    echo "$MASTER_ID,$OMICS_TAKEN,$OMICS_DATE" >> "$OMICS_FILE"

done < "$INPUT_FILE"

# Print a completion message
echo "Created tidy files in $OUTPUT_DIR:"
echo "  $SEEDLING_FILE"
echo "  $LEAF_FILE"
echo "  $PINHOLE_FILE"
echo "  $PAM_FILE"
echo "  $OMICS_FILE"
