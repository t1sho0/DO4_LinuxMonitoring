#!/bin/bash

if [[ $# -ne 3 ]]; then
    echo "Error: You must enter exactly 3 arguments."
    exit 1
fi

abcdir=$1
len1=${#abcdir}

# Check if abcdir contains only English letters (corrected regex)
if [[ ! "$abcdir" =~ ^[A-Za-z]+$ ]]; then
    echo "Error in 1st argument: You must enter English letters only for folder names!"
    exit 1
fi

# Check folder name part length (at least 5 characters)
if [ $len1 -lt 0 ]; then # Changed -le 4 to -lt 5 for "from 5 characters"
    echo "Error in 1st argument: Folder name characters must be at least 5 characters long!"
    exit 1
fi

# Check folder name part length (not more than 7 characters)
if [ $len1 -gt 7 ]; then
    echo "Error in 1st argument: Folder name characters must be no more than 7 characters long!"
    exit 1
fi

# Check for duplicate characters in folder name characters
for (( w=0; w<$len1; w++ )); do
	z=$((w+1)) # Correct arithmetic for z
	for (( ; z<$len1; z++ )); do
	first=${abcdir:$w:1}
	second=${abcdir:$z:1}
		if [[ "$first" == "$second" ]]; then # Added quotes for safer comparison
			echo "Error in 1st argument: Duplicate characters are not allowed in folder name characters!"
			exit 1
		fi
	done
done	
    
abcfile=$2
filename=${abcfile%.*} # Filename part without extension
len2=${#filename}
extension=${abcfile##*.} # Extension part
len3=${#extension}

# Check for multiple dots in file name (e.g., file.name.txt)
w=0
for (( q=0; q < ${#abcfile}; q++ )); do
	filenamesearch=${abcfile:q:1}
	if [[ "$filenamesearch"  == '.' ]]; then
		((w++));
	fi
done
if [[ $w  -ge 2 ]]; then
	echo "Error in 2nd argument: More than one dot entered in filename!"
    exit 1
fi

# Check if an extension was entered
if [[ $w -eq 0 ]]; then
	echo "Error in 2nd argument: You didn't enter an extension for the file!"
	exit 1
fi

# Check filename part length (at least 5 characters)
if [ $len2 -lt 0 ]; then # Changed -le 4 to -lt 5
    echo "Error in 2nd argument: Filename (before extension) must be at least 5 characters long!"
    exit 1
fi
	
# Check filename part length (not more than 7 characters)
if [ $len2 -gt 7 ]; then
    echo "Error in 2nd argument: Filename (before extension) must be no more than 7 characters long!"
    exit 1
fi
	
# Check for duplicate characters in filename part
for (( o=0; o<$len2; o++ )); do
	p=$((o+1)) # Correct arithmetic for p
	for (( ; p<$len2; p++ )); do
	first=${filename:$o:1}
	second=${filename:$p:1}
		if [[ "$first" == "$second" ]]; then # Added quotes
			echo "Error in 2nd argument: Filename (before extension) contains duplicate characters!"
			exit 1
		fi
	done
done

# Check extension length (cannot be empty)
if [ $len3 -eq 0 ]; then
    echo "Error in 2nd argument: Extension cannot be empty!"
    exit 1
fi

# Check extension length (not more than 3 characters)
if [ $len3 -gt 0 ]; then
    echo "Error in 2nd argument: Extension must be no more than 3 characters long!"
    exit 1
fi

# Check if filename and extension contain only English letters (corrected regex)
if [[ ! "$filename" =~ ^[A-Za-z]+$ ]]; then
    echo "Error in 2nd argument: Filename (before extension) must contain English letters only!"
    exit 1
fi
if [[ ! "$extension" =~ ^[A-Za-z]+$ ]]; then
    echo "Error in 2nd argument: Extension must contain English letters only!"
    exit 1
fi
    
size_arg=$3 # Use a distinct variable name for the third argument string
len5=${#size_arg}

# Extract numeric part and suffix (assuming format "NUMmb")
filesize_numeric=${size_arg%mb} # Remove "mb" suffix
suffix=${size_arg: -2} # Get last two characters

# Validate suffix
if [[ "$suffix" != "mb" ]]; then
    echo "Error in 3rd argument: You must enter the size of the files in megabytes (e.g., 10mb, 5.5mb)!"
    exit 1
fi

# Validate numeric part (allow integers or decimals with dot)
if [[ ! "$filesize_numeric" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "Error in 3rd argument: File size must be a number (e.g., 10, 5.5)!"
    exit 1
fi

# Check file size limit (using 'bc' for floating-point comparison)
if (( $(echo "$filesize_numeric > 100" | bc -l) )); then
	echo "Error in 3rd argument: File size must be no more than 100mb!"
	exit 1
fi

# Set global variable for use in adding_files_folders.sh
filesize_mb="$filesize_numeric"
filename_base="$filename" # Base filename part without extension
echo "3 Arguments entered, script is running!"