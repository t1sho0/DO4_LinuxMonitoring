#!/bin/bash

# Global variables sourced from argument_checking.sh and adding_logfile.sh:
# abcdir, len1 (len of abcdir)
# filename_base, len2 (len of filename_base), extension, len3 (len of extension)
# filesize_mb
# array (from find_catalog.sh)
# datestart, datestartscript

# Initialize folder counter (up to 100 folders)
folder_created_count=0
MAX_FOLDERS=100
MAX_FILES_PER_FOLDER=100 # Assuming a reasonable max, task says "случайное число"

# Function to generate name part (5-7 chars, order preserved)
# Takes the base string (e.g., abcdir or filename_base)
function generate_part_name() {
    local base_str="$1"
    local base_str_len=${#base_str}
    local min_part_len=5
    local max_part_len=7
    local generated_name_part=""
    local current_idx=0
    
    # Generate at least min_part_len characters
    for (( i=0; i < min_part_len; i++ )); do
        generated_name_part+=${base_str:current_idx:1}
        current_idx=$(( (current_idx + 1) % base_str_len ))
    done

    # Randomly add more characters up to max_part_len
    # Ensures character order by continuing the cycle
    local current_part_len=${#generated_name_part}
    while (( current_part_len < max_part_len )); do
        if (( RANDOM % 2 == 0 )); then # 50% chance to add another character
            generated_name_part+=${base_str:current_idx:1}
            current_idx=$(( (current_idx + 1) % base_str_len ))
            current_part_len=$((current_part_len + 1))
        else
            break # Stop adding characters
        fi
    done
    echo "$generated_name_part"
}


# Loop through the random URLs from find_catalog.sh
# Stop if 100 folders are created or disk space runs out
for url_path in $array
do
    # Stop if max folders reached
    if (( folder_created_count >= MAX_FOLDERS )); then
        echo "Maximum $MAX_FOLDERS folders created. Stopping." >> 02.log
        break
    fi

    # Check free space before creating next folder
    . check_free_space.sh # This script calls exit 1 if space is low

    # Generate unique folder name part (5-7 chars, order preserved)
    generated_folder_name=$(generate_part_name "$abcdir")
    
    current_date_folder=$(date +%d%m%y)
    log_date=$(date +%F) # Log date format
    
    FULL_FOLDER_PATH="$url_path/$generated_folder_name"_"$current_date_folder"

    # Create folder
    # mkdir -p: ensures parent directories exist if not already
    mkdir -p "$FULL_FOLDER_PATH" 2>> error.log
    if [ $? -ne 0 ]; then # Check if mkdir failed
        echo "Error creating directory: $FULL_FOLDER_PATH" >> error.log
        # Continue to the next URL if current directory couldn't be created
        continue # Use continue (not continue 2) as this is the outer loop here
    fi
    
    echo "$log_date    $FULL_FOLDER_PATH" >> 02.log
    ((folder_created_count++))

    # Generate random number of files for this folder (1 to MAX_FILES_PER_FOLDER)
    num_files_in_folder=$(( (RANDOM % MAX_FILES_PER_FOLDER) + 1 ))
    
    # Loop for creating files inside the current folder
    for (( j=0; j < num_files_in_folder; j++ ))
    do
        . check_free_space.sh # Check free space before creating each file

        # Generate unique file name part (5-7 chars, order preserved)
        generated_file_name=$(generate_part_name "$filename_base")
        
        current_date_file=$(date +%d%m%y)
        
        FULL_FILE_PATH="$FULL_FOLDER_PATH/$generated_file_name"_"$current_date_file"."$extension"

        # Create empty file
        touch "$FULL_FILE_PATH" 2>> error.log
        if [ $? -ne 0 ]; then
            echo "Error creating file (touch): $FULL_FILE_PATH" >> error.log
            continue # Skip to next file if touch failed
        fi

        # Allocate space for the file
        fallocate -l "${filesize_mb}M" "$FULL_FILE_PATH" 2>> error.log
        if [ $? -ne 0 ]; then
            echo "Error allocating space for file: $FULL_FILE_PATH (size: ${filesize_mb}M)" >> error.log
            # Attempt to delete partial file if fallocate failed
            rm -f "$FULL_FILE_PATH" 2>/dev/null
            continue # Skip to next file if fallocate failed
        fi
        
        echo "$log_date    $FULL_FILE_PATH    ${filesize_mb}MB" >> 02.log
    done
done

# Record and display script completion time
dateend=$(date +%s)
datetotal=$((dateend-datestart))
echo "Completion-$(date +"%D-%T"). The script's running time is $datetotal seconds." >> 02.log
echo "Start-$datestartscript. Completion-$(date +"%D-%T"). The script's running time is $datetotal seconds."

exit 0 # Ensure script exits successfully if it finishes naturally