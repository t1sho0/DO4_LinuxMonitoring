#!/bin/bash

set -e # Exit immediately if a command exits with a non-zero status.
IFS=$'\n' # Handle spaces in file paths

# Clear error log at the start of the main script
> error.log

. argument_cheking.sh

# . argument_checking.sh # This will validate arguments and exit if incorrect
. adding_logfile.sh    # This will initialize 02.log and time variables
. find_catalog.sh      # This will populate the 'array' variable with paths
. adding_files_folders.sh # This contains the main logic for creating folders and files