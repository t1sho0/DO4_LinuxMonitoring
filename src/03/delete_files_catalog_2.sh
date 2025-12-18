#!/bin/bash

if [[ "$logfile" -eq 2 ]]; then
	echo -e "To delete files/directories by date range, you must enter the date range one by one!"
	echo -e "Enter the start date and time in format YYYY-MM-DD HH:MI:SS : "
	read firstdate;
	if [[ -z  "$firstdate" ]]; then
        echo "Empty value, script completed!"
		exit 1
    fi
	echo -e "Enter the end date and time in format YYYY-MM-DD HH:MI:SS : "
	read secondate;
	if [[ -z  "$secondate" ]]; then
        echo "Empty value, script completed!"
		exit 1
    fi
	echo "Dates entered! The script is running."
	v=0

	# Find files and directories created between firstdate and secondate
	# Exclude common system directories to avoid accidental deletion
	# The -newermt argument expects YYYY-MM-DD HH:MM:SS (which matches the prompt)
	# Using -prune to avoid descending into excluded directories
	find / -path "/dev/*" -prune -o \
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
         -newermt "$firstdate" ! -newermt "$secondate" \
         -print 2>/dev/null | while IFS= read -r url # Loop through results from find
	do
		# Check if the found item matches the pattern of created files/folders
		# from Part 2 (e.g., ending with _DDMMYY or _DDMMYY.EXT)
		# This is an extra safety check to target only what Part 2 created
		if [[ "$url" =~ _[0-9]{6}(\.[a-zA-Z]{0,3})?$ ]]; then
			((v++))
			echo "Deleting: $url" >> 03.log
			rm -rf "$url";
		fi
	done
	echo "Found and deleted $v items by date range."
fi