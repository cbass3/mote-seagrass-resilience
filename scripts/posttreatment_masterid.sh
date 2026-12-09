#!/usr/bin/env bash
#
# Generate a Master_ID for each seedling from a CSV file.
# This script should be run from the main repository folder.
#
# Master ID format:
# CollectionSite_TreatmentGroup_Raceway#_Pot#_Seedling#
#
# Input:
# Post_Treatment_Data.csv
#
# Outputs:
# 1. Updates the input CSV by adding a Master_ID column
# 2. Saves a separate Master_ID list CSV
# 3. Saves a  backup version of the original CSV file before modifications

# File locations
INPUT_FILE="data/raw/Post_Treatment_Data.csv"
BACKUP_FILE="data/backup/Post_Treatment_Data_backup.csv"
TEMP_FILE="data/raw/Post_Treatment_Data_temp.csv"
MASTER_ID_FILE="output/Post_Treatment_Data_master_ids.csv"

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

# Read the input CSV file one line at a time
while IFS= read -r LINE || [ -n "$LINE" ]; do

    # Clean the CSV file
    LINE="${LINE//$'\r'/}"

    # If this is the header row, add Master_ID as a new column
    if [ "$FIRST_LINE" = true ]; then
        echo "$LINE,Master_ID" > "$TEMP_FILE"
        FIRST_LINE=false
        continue
    fi

    # Split the current CSV row into columns using commas
    IFS=',' read -r -a COLS <<< "$LINE"

    # Pull out the columns needed for the Master_ID
    TREATMENT_GROUP="${COLS[0]}"
    RACEWAY="${COLS[2]}"
    POT_FIELD="${COLS[3]}"
    SEEDLING="${COLS[6]}"

    # Get Collection Site and Pot #
    # Example:
    # POT_FIELD="CISD 4"
    #
    # COLLECTION_SITE should become "CISD"
    # POT should become "CISD4"

    COLLECTION_SITE="$POT_FIELD"

    # Keep only the part before the first number
    COLLECTION_SITE="${COLLECTION_SITE%%[0-9]*}"

    # Remove spaces from collection site
    COLLECTION_SITE="${COLLECTION_SITE//[[:space:]]/}"

    # Use the full Pot #, but remove spaces
    POT="$POT_FIELD"
    POT="${POT//[[:space:]]/}"

    # Clean the other ID parts
    TREATMENT_GROUP="${TREATMENT_GROUP//[[:space:]]/}"
    RACEWAY="${RACEWAY//[[:space:]]/}"
    SEEDLING="${SEEDLING//[[:space:]]/}"

    # Create the Master_ID
    MASTER_ID="${COLLECTION_SITE}_${TREATMENT_GROUP}_${RACEWAY}_${POT}_${SEEDLING}"

    # Add the Master_ID to the updated CSV
    echo "$LINE,$MASTER_ID" >> "$TEMP_FILE"

    # Add the Master_ID to the separate Master_ID list file
    echo "$MASTER_ID" >> "$MASTER_ID_FILE"

done < "$INPUT_FILE"

# Replace original file with updated file
mv "$TEMP_FILE" "$INPUT_FILE"

# Completion message
echo "Updated CSV: $INPUT_FILE"
echo "Backup saved as: $BACKUP_FILE"
echo "Master ID list saved as: $MASTER_ID_FILE"
