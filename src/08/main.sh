#!/bin/bash

# --- Global Variables ---
# (These will be populated after argument parsing)
abcdir=""
filename_base=""
extension=""
filesize_mb=""
datestart="" # Start timestamp for total script execution
error_log="error.log"
output_log="02.log" # Main log for created files/folders

# --- Constants ---
MIN_FOLDER_NAME_LEN=2
MAX_FOLDER_NAME_LEN=7
MAX_EXTENSION_LEN=3
MAX_FILE_SIZE_MB=100
MIN_FILE_SIZE_MB=1
MIN_FREE_SPACE_GB=1 # Minimum 1 GB free space required for / partition
MAX_FOLDERS_TO_CREATE=100
MAX_FILES_PER_FOLDER_TO_CREATE=100 # Random number up to 100

# --- Functions ---

# Function to check and validate arguments
validate_arguments() {
    if [[ $# -ne 3 ]]; then
        echo "Error: You must enter exactly 3 arguments."
        echo "Usage: $0 <folder_chars_2-7_unique> <filename.extension> <file_size_mb>"
        echo "Example: $0 abcdefg my_file.txt 10mb"
        exit 1
    fi

    abcdir=$1
    local len1=${#abcdir}

    if [[ ! "$abcdir" =~ ^[A-Za-z]+$ ]]; then
        echo "Error in 1st argument: You must enter English letters only for folder names!"
        exit 1
    fi

    if [ $len1 -lt $MIN_FOLDER_NAME_LEN ] || [ $len1 -gt $MAX_FOLDER_NAME_LEN ]; then
        echo "Error in 1st argument: Folder name characters must be $MIN_FOLDER_NAME_LEN-$MAX_FOLDER_NAME_LEN characters long!"
        exit 1
    fi

    # Check for duplicate characters in folder name characters
    for (( w=0; w<len1; w++ )); do
        z=$((w+1))
        for (( ; z<len1; z++ )); do
            first=${abcdir:$w:1}
            second=${abcdir:$z:1}
            if [[ "$first" == "$second" ]]; then
                echo "Error in 1st argument: Duplicate characters are not allowed in folder name characters!"
                exit 1
            fi
        done
    done

    local abcfile_full=$2
    filename_base=$(echo "$abcfile_full" | awk -F'.' '{print $1}')
    extension=$(echo "$abcfile_full" | awk -F'.' '{print $2}')
    local len2=${#filename_base}
    local len3=${#extension}

    if [ $len2 -lt $MIN_FOLDER_NAME_LEN ] || [ $len2 -gt $MAX_FOLDER_NAME_LEN ]; then
        echo "Error in 2nd argument: Filename (before extension) must be $MIN_FOLDER_NAME_LEN-$MAX_FOLDER_NAME_LEN characters long!"
        exit 1
    fi
    if [ $len3 -eq 0 ] || [ $len3 -gt $MAX_EXTENSION_LEN ]; then
        echo "Error in 2nd argument: Extension must be 1-$MAX_EXTENSION_LEN characters long!"
        exit 1
    fi

    if [[ ! "$filename_base" =~ ^[A-Za-z]+$ ]]; then
        echo "Error in 2nd argument: Filename (before extension) must contain English letters only!"
        exit 1
    fi
    if [[ ! "$extension" =~ ^[A-Za-z]+$ ]]; then
        echo "Error in 2nd argument: Extension must contain English letters only!"
        exit 1
    fi
        
    local size_arg=$3
    filesize_mb=${size_arg%mb}
    local suffix=${size_arg: -2}

    # FIX: Corrected logical error with '||'
    if [[ "$suffix" != "mb" && "$suffix" != "Mb" ]]; then
        echo "Error in 3rd argument: You must enter the size of the files in megabytes (e.g., 10mb, 5.5mb)!"
        exit 1
    fi

    if [[ ! "$filesize_mb" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
        echo "Error in 3rd argument: File size must be a number (e.g., 10, 5.5)!"
        exit 1
    fi

    if (( $(echo "$filesize_mb > $MAX_FILE_SIZE_MB" | bc -l) )); then
        echo "Error in 3rd argument: File size must be no more than ${MAX_FILE_SIZE_MB}mb!"
        exit 1
    fi
    if (( $(echo "$filesize_mb < $MIN_FILE_SIZE_MB" | bc -l) )); then
        echo "Error in 3rd argument: File size must be at least ${MIN_FILE_SIZE_MB}mb!"
        exit 1
    fi
}

# Function to check free space on / partition
check_free_space() {
    local free_kb=$(df -k / | awk 'NR==2 {print $4}')
    local free_gb=$((free_kb / 1024 / 1024))
    if [[ $free_gb -le $MIN_FREE_SPACE_GB ]]; then
        echo "The / partition has ${free_gb} GB free, which is less than or equal to ${MIN_FREE_SPACE_GB} GB. Script stopped!" | tee -a "$error_log"
        log_completion_time
        exit 1
    fi
}

# Function to find eligible directories
find_eligible_directories() {
    # Find directories with at least 4 levels deep, writable by group or user
    # Exclude common system directories. Shuf to pick random 1500 writable paths
    find / -mindepth 4 -maxdepth 4 -type d -writable 2> /dev/null | grep -v -E "/(bin|sbin|sys|snap|var/lib|run|dev)/" | shuf -n 1500
}

# Function to generate a random alphanumeric string of a given length
generate_random_string() {
    local len=$1
    head /dev/urandom | tr -dc A-Za-z0-9 | head -c "$len"
}

# Function to log script completion time
log_completion_time() {
    local dateend=$(date +%s)
    local datetotal=$((dateend - datestart))
    echo "Completion-$(date +"%D-%T"). The script's running time is $datetotal seconds." | tee -a "$output_log"
}

# --- Main Script Logic ---
# FIX: Temporarily commenting out set -e for easier debugging
# set -e # Exit immediately if a command exits with a non-zero status.
IFS=$'\n' # Handle spaces in file paths for `find` output

# FIX: Removed clearing of logs to allow for appending for debugging
# > "$error_log"
# > "$output_log"

# 1. Validate arguments
validate_arguments "$@"

# 2. Initialize log file and start time
datestart=$(date +%s)
echo "Start-$(date +"%D-%T")" >> "$output_log"
echo "Creating folders with prefix '$abcdir', files with '$filename_base.$extension' and size '${filesize_mb}mb'" >> "$output_log"

# 3. Find eligible directories (only once)
mapfile -t eligible_dirs < <(find_eligible_directories)
num_eligible_dirs=${#eligible_dirs[@]}

if [[ "$num_eligible_dirs" -eq 0 ]]; then
    echo "No eligible directories found to create folders. Script stopped." | tee -a "$error_log"
    log_completion_time
    exit 1
fi

echo "Found $num_eligible_dirs eligible directories." >> "$output_log"

# 4. Create folders and files
folder_created_count=0
for target_dir in "${eligible_dirs[@]}"; do
    if [[ "$folder_created_count" -ge "$MAX_FOLDERS_TO_CREATE" ]]; then
        echo "Maximum folder count ($MAX_FOLDERS_TO_CREATE) reached. Stopping folder creation." | tee -a "$output_log"
        break
    fi

    # FIX: Removed 'local' from variable declarations outside of functions
    # Generate folder name (random 5-7 chars from abcdir)
    folder_name_part_len=$(( RANDOM % (MAX_FOLDER_NAME_LEN - MIN_FOLDER_NAME_LEN + 1) + MIN_FOLDER_NAME_LEN ))
    generated_folder_name=""
    for (( i=0; i<folder_name_part_len; i++ )); do
        generated_folder_name+=${abcdir:$(( RANDOM % ${#abcdir} )):1}
    done
    current_date_folder=$(date +%d%m%y)
    FULL_FOLDER_PATH="$target_dir/$generated_folder_name"_"$current_date_folder"

    # Create folder
    mkdir -p "$FULL_FOLDER_PATH" 2>> "$error_log"
    if [ $? -ne 0 ]; then
        echo "Error creating folder: $FULL_FOLDER_PATH" >> "$error_log"
        continue
    fi
    echo "Created folder: $FULL_FOLDER_PATH" >> "$output_log"
    ((folder_created_count++))

    # Create files within the folder
    num_files_to_create=$(( RANDOM % MAX_FILES_PER_FOLDER_TO_CREATE + 1 )) # Random 1 to 100 files
    echo "  Creating $num_files_to_create files in $FULL_FOLDER_PATH" >> "$output_log"

    for (( file_idx=0; file_idx<num_files_to_create; file_idx++ )); do
        check_free_space # Check free space before creating each file

        # FIX: Removed 'local' from variable declarations outside of functions
        # Generate unique file name part (random 5-7 chars from filename_base)
        generated_file_name_part_len=$(( RANDOM % (MAX_FOLDER_NAME_LEN - MIN_FOLDER_NAME_LEN + 1) + MIN_FOLDER_NAME_LEN ))
        generated_file_name=""
        for (( i=0; i<generated_file_name_part_len; i++ )); do
            generated_file_name+=${filename_base:$(( RANDOM % ${#filename_base} )):1}
        done
        current_date_file=$(date +%d%m%y)
        FULL_FILE_PATH="$FULL_FOLDER_PATH/$generated_file_name"_"$current_date_file"."$extension"

        # Create empty file
        touch "$FULL_FILE_PATH" 2>> "$error_log"
        if [ $? -ne 0 ]; then
            echo "Error creating file (touch): $FULL_FILE_PATH" >> "$error_log"
            continue
        fi

        # Allocate space for the file
        fallocate -l "${filesize_mb}M" "$FULL_FILE_PATH" 2>> "$error_log"
        if [ $? -ne 0 ]; then
            echo "Error allocating space for file: $FULL_FILE_PATH (size: ${filesize_mb}M)" >> "$error_log"
            rm -f "$FULL_FILE_PATH" 2>/dev/null # Attempt to delete partial file
            continue
        fi
        
        echo "$(date +"%Y-%m-%d %H:%M:%S")    $FULL_FILE_PATH    ${filesize_mb}MB" >> "$output_log"
    done
done

# 5. Record and display script completion time
log_completion_time

exit 0

# #!/bin/bash

# # --- Global Variables ---
# # (These will be populated after argument parsing)
# abcdir=""
# filename_base=""
# extension=""
# filesize_mb=""
# datestart="" # Start timestamp for total script execution
# error_log="error.log"
# output_log="02.log" # Main log for created files/folders

# # --- Constants ---
# MIN_FOLDER_NAME_LEN=2
# MAX_FOLDER_NAME_LEN=7
# MAX_EXTENSION_LEN=3
# MAX_FILE_SIZE_MB=100
# MIN_FILE_SIZE_MB=1
# MIN_FREE_SPACE_GB=1 # Minimum 1 GB free space required for / partition
# MAX_FOLDERS_TO_CREATE=100
# MAX_FILES_PER_FOLDER_TO_CREATE=100 # Random number up to 100

# # --- Functions ---

# # Function to check and validate arguments
# validate_arguments() {
#     if [[ $# -ne 3 ]]; then
#         echo "Error: You must enter exactly 3 arguments."
#         echo "Usage: $0 <folder_chars_5-7_unique> <filename_extension> <file_size_mb>"
#         echo "Example: $0 abcdefg my_file.txt 10mb"
#         exit 1
#     fi

#     abcdir=$1
#     local len1=${#abcdir}

#     if [[ ! "$abcdir" =~ ^[A-Za-z]+$ ]]; then
#         echo "Error in 1st argument: You must enter English letters only for folder names!"
#         exit 1
#     fi

#     if [ $len1 -lt $MIN_FOLDER_NAME_LEN ] || [ $len1 -gt $MAX_FOLDER_NAME_LEN ]; then
#         echo "Error in 1st argument: Folder name characters must be $MIN_FOLDER_NAME_LEN-$MAX_FOLDER_NAME_LEN characters long!"
#         exit 1
#     fi

#     # Check for duplicate characters in folder name characters
#     for (( w=0; w<len1; w++ )); do
#         z=$((w+1))
#         for (( ; z<len1; z++ )); do
#             first=${abcdir:$w:1}
#             second=${abcdir:$z:1}
#             if [[ "$first" == "$second" ]]; then
#                 echo "Error in 1st argument: Duplicate characters are not allowed in folder name characters!"
#                 exit 1
#             fi
#         done
#     done

#     local abcfile_full=$2
#     filename_base=$(echo "$abcfile_full" | awk -F'.' '{print $1}')
#     extension=$(echo "$abcfile_full" | awk -F'.' '{print $2}')
#     local len2=${#filename_base}
#     local len3=${#extension}

#     if [ $len2 -lt $MIN_FOLDER_NAME_LEN ] || [ $len2 -gt $MAX_FOLDER_NAME_LEN ]; then
#         echo "Error in 2nd argument: Filename (before extension) must be $MIN_FOLDER_NAME_LEN-$MAX_FOLDER_NAME_LEN characters long!"
#         exit 1
#     fi
#     if [ $len3 -eq 0 ] || [ $len3 -gt $MAX_EXTENSION_LEN ]; then
#         echo "Error in 2nd argument: Extension must be 1-$MAX_EXTENSION_LEN characters long!"
#         exit 1
#     fi

#     if [[ ! "$filename_base" =~ ^[A-Za-z]+$ ]]; then
#         echo "Error in 2nd argument: Filename (before extension) must contain English letters only!"
#         exit 1
#     fi
#     if [[ ! "$extension" =~ ^[A-Za-z]+$ ]]; then
#         echo "Error in 2nd argument: Extension must contain English letters only!"
#         exit 1
#     fi
        
#     local size_arg=$3
#     filesize_mb=${size_arg%mb}
#     local suffix=${size_arg: -2}

#     if [[ ! "$suffix" =~ ^[Mm]b$ ]]; then
#     echo "Error in 3rd argument: You must enter the size of the files in megabytes (e.g., 10mb, 5.5mb)!"
#     exit 1
#     fi

#     if [[ ! "$filesize_mb" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
#         echo "Error in 3rd argument: File size must be a number (e.g., 10, 5.5)!"
#         exit 1
#     fi

#     if (( $(echo "$filesize_mb > $MAX_FILE_SIZE_MB" | bc -l) )); then
#         echo "Error in 3rd argument: File size must be no more than ${MAX_FILE_SIZE_MB}mb!"
#         exit 1
#     fi
#     if (( $(echo "$filesize_mb < $MIN_FILE_SIZE_MB" | bc -l) )); then
#         echo "Error in 3rd argument: File size must be at least ${MIN_FILE_SIZE_MB}mb!"
#         exit 1
#     fi
# }

# # Function to check free space on / partition
# check_free_space() {
#     local free_kb=$(df -k / | awk 'NR==2 {print $4}')
#     local free_gb=$((free_kb / 1024 / 1024))
#     if [[ $free_gb -le $MIN_FREE_SPACE_GB ]]; then
#         echo "The / partition has ${free_gb} GB free, which is less than or equal to ${MIN_FREE_SPACE_GB} GB. Script stopped!" | tee -a "$error_log"
#         log_completion_time
#         exit 1
#     fi
# }

# # Function to find eligible directories
# find_eligible_directories() {
#     # Find directories with at least 4 levels deep, writable by group or user
#     # Exclude common system directories. Shuf to pick random 1500 writable paths
#     find / -mindepth 4 -maxdepth 4 -type d -writable 2> /dev/null | grep -v -E "/(bin|sbin|sys|snap|var/lib|run|dev)/" | shuf -n 1500
# }

# # Function to generate a random alphanumeric string of a given length
# generate_random_string() {
#     local len=$1
#     head /dev/urandom | tr -dc A-Za-z0-9 | head -c "$len"
# }

# # Function to log script completion time
# log_completion_time() {
#     local dateend=$(date +%s)
#     local datetotal=$((dateend - datestart))
#     echo "Completion-$(date +"%D-%T"). The script's running time is $datetotal seconds." | tee -a "$output_log"
# }

# # --- Main Script Logic ---
# set -e # Exit immediately if a command exits with a non-zero status.
# IFS=$'\\n' # Handle spaces in file paths for `find` output

# # Clear logs at the start
# > "$error_log"
# > "$output_log"

# # 1. Validate arguments
# validate_arguments "$@"

# # 2. Initialize log file and start time
# datestart=$(date +%s)
# echo "Start-$(date +"%D-%T")" >> "$output_log"
# echo "Creating folders with prefix '$abcdir', files with '$filename_base.$extension' and size '${filesize_mb}mb'" >> "$output_log"

# # 3. Find eligible directories (only once)
# # Using 'mapfile' for robust handling of paths with spaces/newlines if IFS is set.
# # But since IFS is set to newline, direct assignment should work too.
# mapfile -t eligible_dirs < <(find_eligible_directories)
# num_eligible_dirs=${#eligible_dirs[@]}

# if [[ "$num_eligible_dirs" -eq 0 ]]; then
#     echo "No eligible directories found to create folders. Script stopped." | tee -a "$error_log"
#     log_completion_time
#     exit 1
# fi

# echo "Found $num_eligible_dirs eligible directories." >> "$output_log"

# # 4. Create folders and files
# folder_created_count=0
# for target_dir in "${eligible_dirs[@]}"; do
#     if [[ "$folder_created_count" -ge "$MAX_FOLDERS_TO_CREATE" ]]; then
#         echo "Maximum folder count ($MAX_FOLDERS_TO_CREATE) reached. Stopping folder creation." | tee -a "$output_log"
#         break
#     fi

#     # folder_name_part_len=$(( RANDOM % (MAX_FOLDER_NAME_LEN - MIN_FOLDER_NAME_LEN + 1) + MIN_FOLDER_NAME_LEN ))
#     # generated_folder_name=""
#     # current_date_folder=$(date +%d%m%y)
#     # FULL_FOLDER_PATH="$target_dir/$generated_folder_name"_"$current_date_folder"

#     # generated_file_name_part_len=$(( RANDOM % (MAX_FOLDER_NAME_LEN - MIN_FOLDER_NAME_LEN + 1) + MIN_FOLDER_NAME_LEN ))
#     # generated_file_name=""
#     # current_date_file=$(date +%d%m%y)
#     # FULL_FILE_PATH="$FULL_FOLDER_PATH/$generated_file_name"_"$current_date_file"."$extension"

#     # Generate folder name (random 5-7 chars from abcdir)
#     folder_name_part_len=$(( RANDOM % (MAX_FOLDER_NAME_LEN - MIN_FOLDER_NAME_LEN + 1) + MIN_FOLDER_NAME_LEN ))
#     generated_folder_name=""
#     for (( i=0; i<folder_name_part_len; i++ )); do
#         generated_folder_name+=${abcdir:$(( RANDOM % ${#abcdir} )):1}
#     done
#     current_date_folder=$(date +%d%m%y)
#     FULL_FOLDER_PATH="$target_dir/$generated_folder_name"_"$current_date_folder"

#     # Create folder
#     mkdir -p "$FULL_FOLDER_PATH" 2>> "$error_log"
#     if [ $? -ne 0 ]; then
#         echo "Error creating folder: $FULL_FOLDER_PATH" >> "$error_log"
#         continue
#     fi
#     echo "Created folder: $FULL_FOLDER_PATH" >> "$output_log"
#     ((folder_created_count++))

#     # Create files within the folder
#     num_files_to_create=$(( RANDOM % MAX_FILES_PER_FOLDER_TO_CREATE + 1 )) # Random 1 to 100 files
#     echo "  Creating $num_files_to_create files in $FULL_FOLDER_PATH" >> "$output_log"

#     echo "Step 1: Starting file creation loop" >> "$output_log"

#     for (( file_idx=0; file_idx<num_files_to_create; file_idx++ )); do

#         echo "Step 2: Inside file creation loop, checking free space..." >> "$output_log"

#         check_free_space # Check free space before creating each file

#         echo "Step 3: Generating file name parts..." >> "$output_log"
    
#         # Generate unique file name part (random 5-7 chars from filename_base)
#         generated_file_name_part_len=$(( RANDOM % (MAX_FOLDER_NAME_LEN - MIN_FOLDER_NAME_LEN + 1) + MIN_FOLDER_NAME_LEN ))
#         generated_file_name=""
#         for (( i=0; i<generated_file_name_part_len; i++ )); do
#             generated_file_name+=${filename_base:$(( RANDOM % ${#filename_base} )):1}
#         done
#         current_date_file=$(date +%d%m%y)
#         FULL_FILE_PATH="$FULL_FOLDER_PATH/$generated_file_name"_"$current_date_file"."$extension"

#         echo "Step 4: Creating file via touch..." >> "$output_log"

#         # Create empty file
#         touch "$FULL_FILE_PATH" 2>> "$error_log"
#         if [ $? -ne 0 ]; then
#             echo "Error creating file (touch): $FULL_FILE_PATH" >> "$error_log"
#             continue
#         fi

#         echo "Step 5: Allocating space with fallocate..." >> "$output_log"

#         # Allocate space for the file
#         fallocate -l "${filesize_mb}M" "$FULL_FILE_PATH" 2>> "$error_log"
#         if [ $? -ne 0 ]; then
#             echo "Error allocating space for file: $FULL_FILE_PATH (size: ${filesize_mb}M)" >> "$error_log"
#             rm -f "$FULL_FILE_PATH" 2>/dev/null # Attempt to delete partial file
#             continue
#         fi
        
#         echo "Step 6: Successfully created file. Logging..." >> "$output_log"
#         echo "$(date +"%Y-%m-%d %H:%M:%S")    $FULL_FILE_PATH    ${filesize_mb}MB" >> "$output_log"
#     done
# done

# # 5. Record and display script completion time
# log_completion_time

# exit 0
