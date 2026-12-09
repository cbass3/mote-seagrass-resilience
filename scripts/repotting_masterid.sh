#!/usr/bin/env bash

# Script to generate a master ID for each seedling from the input CSV file
# This script should be run from the main repository folder.
#
# Master ID format:
# CollectionSite_TreatmentGroup_Raceway#_Pot#_Seedling#
#
# Input:
# Mote_Repotting_Data.csv
#
# Outputs: 
# 1. saves the master id as a column on the input CSV
# 2. creates a separate CSV containing the master ID list
# 3. saves a backup version of the original CSV file before modifications

# File locations
INPUT_FILE="data/raw/Mote_Repotting_Data.csv"
BACKUP_FILE="data/backup/Mote_Repotting_Data_bckup.csv"
TEMP_FILE="data/raw/Mote_Repotting_Data_temp.csv"
MASTER_ID_FILE="output/Mote_Repotting_Data_master_ids.csv" 

# Stop the script if the file DNE
if [ ! -f "$INPUT_FILE" ]; then
	echo "Error: cannot find $INPUT_FILE"
	exit 1
fi

# Make backup copt of original CSV before editing it
cp "$INPUT_FILE" "$BACKUP_FILE"

# Add header to master ID file
echo "Master_ID" > "$MASTER_ID_FILE"

FIRST_LINE=true

# Read the input CSV file one line at a time
while IFS= read -r LINE || [ -n "$LINE" ]; do

	# Clean input line
	LINE="${LINE//$'\r'/}"

	# If it's the header row, add the "master_id" header
	if [ "$FIRST_LINE" = true ]; then
	    echo "$LINE,Master_ID" > "$TEMP_FILE"
	    FIRST_LINE=false
	    continue
	fi

	# Split the CSV row into columns 
	IFS=',' read -r -a COLS <<< "$LINE"

	COLLECTION_SITE="${COLS[1]}"
	POT="${COLS[5]}"
	SEEDLING="${COLS[8]}"
	RACEWAY="${COLS[10]}"
	TREATMENT_GROUP="${COLS[11]}"

	# Remove spaces from each part of the ID
	COLLECTION_SITE="${COLLECTION_SITE// /}"
	POT="${POT// /}"
	SEEDLING="${SEEDLING// /}"
	RACEWAY="${RACEWAY// /}"
	TREATMENT_GROUP="${TREATMENT_GROUP// /}"
 
	# Create the master ID
	MASTER_ID="${COLLECTION_SITE}_${TREATMENT_GROUP}_${RACEWAY}_${POT}_${SEEDLING}"

	# Add the master ID to the end of the current row
	echo "$LINE,$MASTER_ID" >> "$TEMP_FILE"

	# Add the master ID to the master_ID list file
	echo "$MASTER_ID" >> "$MASTER_ID_FILE"

done < "$INPUT_FILE"

# Replace the original CSV with the updated CSV
mv "$TEMP_FILE" "$INPUT_FILE"

# Print completion message
echo "Updated CSV: $INPUT_FILE"
echo "Backup saved as: $BACKUP_FILE"
echo "Master ID list saved as: $MASTER_ID_FILE"
