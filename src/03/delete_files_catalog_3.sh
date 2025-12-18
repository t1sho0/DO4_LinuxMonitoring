#!/bin/bash

if [[ "$logfile" -eq 3 ]]; then
    echo -n "Enter name mask (e.g., myfolder_DDMMYY or myfile_DDMMYY.ext): "
    read maskname;
	if [[ -z "$maskname" ]]; then
        echo "Empty value, script completed!"
		exit 1
    fi
	echo "The mask is on! The script is running."

    # Check for valid mask format
    # Must contain exactly one underscore for the date separator
    # Max one dot for file extension
    num_underscores=$(grep -o "_" <<< "$maskname" | wc -l)
    num_dots=$(grep -o "\." <<< "$maskname" | wc -l)

    if [[ "$num_underscores" -ne 1 ]]; then
        echo "Mask error. The date must be separated by exactly one underscore (e.g., NAME_DDMMYY)."
        exit 1
    fi

    IFS='_' read -r mname mdate_ext <<< "$maskname" # Split by first underscore

    mdate=${mdate_ext%.*} # Get date part before potential extension
    extension=${mdate_ext##*.} # Get extension part
    
    # Validate date part length (DDMMYY)
    if [[ ! "$mdate" =~ ^[0-9]{6}$ ]]; then
        echo "Mask error. Date part must be 6 digits (DDMMYY)."
        exit 1
    fi

    # Determine if it's a file mask or directory mask based on dot count and extension presence
    if [[ "$num_dots" -gt 1 ]]; then
        echo "Mask error. More than one dot entered for file extension."
        exit 1
    fi

    if [[ "$num_dots" -eq 1 && "$extension" == "$mdate_ext" ]]; then
        # Dot but no extension, e.g., "myname_123456." -> error
        echo "Mask error. Missing extension after dot for file mask."
        exit 1
    fi
    
    # Use find with the mask pattern, considering Part 2 naming conventions (NAME + optional char + _DATE + optional .EXT)
    # Assuming Part 2 created names like 'abcdirX_DDMMYY' and 'filenameY_DDMMYY.EXT'
    
    # Find and delete directories
    find_dirs_cmd="find / -path "/dev/*" -prune -o \
                 -path "/proc/*" -prune -o \
                 -path "/sys/*" -prune -o \
                 -path "/run/*" -prune -o \
                 -path "/tmp/*" -prune -o \
                 -path "/var/log/*" -prune -o \
                 -path "/var/cache/*" -prune -o \
                 -path "/var/tmp/*" -prune -o \
                 -path "/boot/*" -prune -o \
                 -path "/snap/*" -prune -o \
                 -path "/home/*/.cache/*" -prune -o \
                 -path "/home/*/.config/*" -prune -o \
                 -name \"${mname}*_${mdate}\" -type d -print 2>/dev/null"
    
    eval "$find_dirs_cmd" | while IFS= read -r found_url
    do
        echo "Deleting directory: $found_url" >> 03.log
        rm -rf "$found_url"
    done

    # Find and delete files if an extension is provided or if mask implies a file
    if [[ "$num_dots" -eq 1 ]]; then # If a dot exists, assume it's a file mask
        find_files_cmd="find / -path "/dev/*" -prune -o \
                     -path "/proc/*" -prune -o \
                     -path "/sys/*" -prune -o \
                     -path "/run/*" -prune -o \
                     -path "/tmp/*" -prune -o \
                     -path "/var/log/*" -prune -o \
                     -path "/var/cache/*" -prune -o \
                     -path "/var/tmp/*" -prune -o \
                     -path "/boot/*" -prune -o \
                     -path "/snap/*" -prune -o \
                     -path "/home/*/.cache/*" -prune -o \
                     -path "/home/*/.config/*" -prune -o \
                     -name \"${mname}*_${mdate}.${extension}\" -type f -print 2>/dev/null"
        
        eval "$find_files_cmd" | while IFS= read -r found_url
        do
            echo "Deleting file: $found_url" >> 03.log
            rm -rf "$found_url" # Delete the file itself
        done
    fi
    echo "Deletion by mask completed."
fi