#!/bin/bash

if [[ "$logfile" -eq 1 ]]; then
    echo -e "Deleting files by log file (02.log)..."
    # Assuming 02.log is in the current directory
    if [ -e "02.log" ]; then
        echo "Log file 02.log found! The script is running."
        # Extract paths from 02.log, skipping lines that don't look like paths (e.g., "Start-" lines)
        # Use grep to filter lines that start with a date and contain '/', then awk for the path, tac for reverse order
        content=$(grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2} .*' 02.log | awk '{print $2}' | tac)
        if [[ -z "$content" ]]; then
            echo "No entries to delete found in 02.log."
        else
            for delcontent in $content
            do
                echo "Deleting: $delcontent" >> 03.log
                rm -rf "$delcontent"
            done
            echo "Deletion by log file completed."
        fi
    else
        echo "Log file 02.log not found! Please ensure it's in the current directory."
    fi
fi