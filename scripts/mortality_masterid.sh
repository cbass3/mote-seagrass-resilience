#!/usr/bin/env bash

# Generate a Master_ID for each seedling from a CSV file.
# This script should be run from the main repository folder.
#
# Master ID format:
# CollectionSite_TreatmentGroup_Raceway#_Pot#_Seedling#
#
# Input default:
# Mote_Mortality_Data.csv
#
# Outputs:
# 1. Updates the input CSV by adding a Master_ID column
# 2. Saves a separate Master_ID list CSV
# 3. Saves a backup version of the original raw CSV file before modifications

# File locations
INPUT_FILE="data/raw/Mote_Mortality_Data.csv"
BACKUP_FILE="data/backup/Mote_Mortality_Data_backup.csv"
TEMP_FILE="data/raw/Mote_Mortality_Data_temp.csv"
MASTER_ID_FILE="output/Mote_Mortality_Data_master_ids.csv"

# Check that input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: cannot find $INPUT_FILE"
    exit 1
fi

# Make a backup of the original file
cp "$INPUT_FILE" "$BACKUP_FILE"

# Create the Master_ID list file
echo "Master_ID" > "$MASTER_ID_FILE"

FIRST_LINE=true

# Read the CSV file one line at a time
while IFS= read -r LINE || [ -n "$LINE" ]; do

    # Clean CSV file
    LINE="${LINE//$'\r'/}"

    # Add Master_ID to the header row
    if [ "$FIRST_LINE" = true ]; then
        echo "$LINE,Master_ID" > "$TEMP_FILE"
        FIRST_LINE=false
        continue
    fi

    # Split the row into columns using commas
    IFS=',' read -r -a COLS <<< "$LINE"

    # Extract columns needed for the Master_ID
    RACEWAY="${COLS[1]}"
    COLLECTION_SITE="${COLS[2]}"
    POT_FIELD="${COLS[3]}"
    SEEDLING="${COLS[7]}"

    # Remove quotation marks if they exist
    RACEWAY="${RACEWAY//\"/}"
    COLLECTION_SITE="${COLLECTION_SITE//\"/}"
    POT_FIELD="${POT_FIELD//\"/}"
    SEEDLING="${SEEDLING//\"/}"

    # Remove spaces from Raceway before checking its value
    RACEWAY="${RACEWAY//[[:space:]]/}"

    # Assign Treatment Group
    # Raceway 4, 5, or 6     = Control
    # Raceway 7, 8, or 9     = Shade
    # Raceway 10, 11, or 12  = Heat
    # Raceway 13, 14, or 15  = Shade&Heat

    if [ "$RACEWAY" = "4" ] || [ "$RACEWAY" = "5" ] || [ "$RACEWAY" = "6" ]; then
        TREATMENT_GROUP="Control"

    elif [ "$RACEWAY" = "7" ] || [ "$RACEWAY" = "8" ] || [ "$RACEWAY" = "9" ]; then
        TREATMENT_GROUP="Shade"

    elif [ "$RACEWAY" = "10" ] || [ "$RACEWAY" = "11" ] || [ "$RACEWAY" = "12" ]; then
        TREATMENT_GROUP="Heat"

    elif [ "$RACEWAY" = "13" ] || [ "$RACEWAY" = "14" ] || [ "$RACEWAY" = "15" ]; then
        TREATMENT_GROUP="Shade&Heat"

    else
        TREATMENT_GROUP="Unknown"
    fi

    # Format the Pot #
    # Example:
    # POT_FIELD="CISD 4"
    #
    # POT should become "CISD4"

    POT="$POT_FIELD"

    # Clean spaces from ID parts
    COLLECTION_SITE="${COLLECTION_SITE//[[:space:]]/}"
    POT="${POT//[[:space:]]/}"
    SEEDLING="${SEEDLING//[[:space:]]/}"

    # Create the Master_ID
    MASTER_ID="${COLLECTION_SITE}_${TREATMENT_GROUP}_${RACEWAY}_${POT}_${SEEDLING}"

    # Add the Master_ID to the updated CSV
    echo "$LINE,$MASTER_ID" >> "$TEMP_FILE"

    # Add the Master_ID to the separate Master_ID list
    echo "$MASTER_ID" >> "$MASTER_ID_FILE"

done < "$INPUT_FILE"

# Replace original file with updated file
mv "$TEMP_FILE" "$INPUT_FILE"

# Completion message
echo "Updated CSV: $INPUT_FILE"
echo "Backup saved as: $BACKUP_FILE"
echo "Master ID list saved as: $MASTER_ID_FILE"
