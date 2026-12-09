#!/usr/bin/env bash

# This script splits Mote_Repotting_Data.csv into smaller tidy data files.
# This script should be run from the main repository folder.
#
# Input:
#   data/raw/Mote_Repotting_Data.csv
#
# Outputs:
#   data/tidy/repotting_seedling_mortality.csv
#   data/tidy/repotting_leaf_measurements.csv
#   data/tidy/repotting_below_ground_biomass.csv
#   data/tidy/repotting_data.csv
#
# The first column in each output file is Master_ID.

# File locations
INPUT_FILE="data/raw/Mote_Repotting_Data.csv"

SEEDLING_FILE="data/tidy/repotting_seedling_mortality.csv"
LEAF_FILE="data/tidy/repotting_leaf_measurements.csv"
BIOMASS_FILE="data/tidy/repotting_below_ground_biomass.csv"
REPOTTING_FILE="data/tidy/repotting_data.csv"

# Check that the input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: cannot find $INPUT_FILE"
    exit 1
fi

# Create output files and write headers
# 1. Seedling mortality / seedling count data
echo "Master_ID,Num_of_Shoots,Num_of_Leaves" > "$SEEDLING_FILE"

# 2. Leaf measurements
# This file is in long/tidy format:
# one row per Master_ID per leaf number.
echo "Master_ID,Leaf_Number,Leaf_Length,Leaf_Width" > "$LEAF_FILE"

# 3. Below ground biomass data
echo "Master_ID,Num_of_Apice,Rhizome_Length_cm" > "$BIOMASS_FILE"

# 4. Repotting data
echo "Master_ID,Old_Pot_ID" > "$REPOTTING_FILE"

# Read through the input CSV line by line
FIRST_LINE=true

while IFS= read -r LINE || [ -n "$LINE" ]; do

    # Clean the CSV
    LINE="${LINE//$'\r'/}"

    # Skip empty lines
    if [ -z "$LINE" ]; then
        continue
    fi

    # Skip the header row
    if [ "$FIRST_LINE" = true ]; then
        FIRST_LINE=false
        continue
    fi

    # Split the current CSV row into columns using commas
    IFS=',' read -r -a COLS <<< "$LINE"

    # Get the Master_ID
    # Master_ID is the last column in the input file.

    LAST_COL_INDEX=$((${#COLS[@]} - 1))
    MASTER_ID="${COLS[$LAST_COL_INDEX]}"

    # Remove quotation marks and spaces from Master_ID if present
    MASTER_ID="${MASTER_ID//\"/}"
    MASTER_ID="${MASTER_ID//[[:space:]]/}"

    # 1. Seedling mortality data
    # Input columns:
    # 15 = Num_of_Shoots -> COLS[14]
    # 16 = Num_of_Leaves -> COLS[15]

    NUM_OF_SHOOTS="${COLS[14]}"
    NUM_OF_LEAVES="${COLS[15]}"

    echo "$MASTER_ID,$NUM_OF_SHOOTS,$NUM_OF_LEAVES" >> "$SEEDLING_FILE"

    # 2. Leaf measurements
    # The input has Leaf_Length_1 through Leaf_Length_12
    # and Leaf_Width_1 through Leaf_Width_12.
    #
    # This section converts those wide columns into long/tidy format.
    #
    # Output columns:
    # Master_ID
    # Leaf_Number
    # Leaf_Length
    # Leaf_Width

    for LEAF_NUM in 1 2 3 4 5 6 7 8 9 10 11 12; do

        # Leaf_Length_1 starts at COLS[16]
        # Leaf_Width_1 starts at COLS[17]
        #
        # Each leaf uses two columns:
        # Leaf_Length_n, Leaf_Width_n

        LENGTH_INDEX=$((16 + (LEAF_NUM - 1) * 2))
        WIDTH_INDEX=$((17 + (LEAF_NUM - 1) * 2))

        LEAF_LENGTH="${COLS[$LENGTH_INDEX]}"
        LEAF_WIDTH="${COLS[$WIDTH_INDEX]}"

        # Only write a row if at least one value exists
        if [ -n "$LEAF_LENGTH" ] || [ -n "$LEAF_WIDTH" ]; then
            echo "$MASTER_ID,$LEAF_NUM,$LEAF_LENGTH,$LEAF_WIDTH" >> "$LEAF_FILE"
        fi

    done

    # 3. Below ground biomass data
    # Input columns:
    # 13 = Num_of_Apice       -> COLS[12]
    # 14 = Rhizome_Length_cm  -> COLS[13]

    NUM_OF_APICE="${COLS[12]}"
    RHIZOME_LENGTH="${COLS[13]}"

    echo "$MASTER_ID,$NUM_OF_APICE,$RHIZOME_LENGTH" >> "$BIOMASS_FILE"

    # 4. Repotting data
    # Input column:
    # 4 = Old_Pot_ID -> COLS[3]

    OLD_POT_ID="${COLS[3]}"

    echo "$MASTER_ID,$OLD_POT_ID" >> "$REPOTTING_FILE"

done < "$INPUT_FILE"

# Completion message
echo "Created tidy files in $OUTPUT_DIR:"
echo "  $SEEDLING_FILE"
echo "  $LEAF_FILE"
echo "  $BIOMASS_FILE"
echo "  $REPOTTING_FILE"
