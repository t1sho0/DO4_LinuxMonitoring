#!/bin/bash

# Source argument_checking1.sh to get the 'logfile' variable (which determines the cleanup method)
. argument_cheking.sh

# Source adding_logfile1.sh to prepare 03.log for deletion logs
. adding_logfile.sh

# Based on the 'logfile' variable, execute the appropriate cleanup script
. delete_files_catalog_1.sh
. delete_files_catalog_2.sh
. delete_files_catalog_3.sh # Corrected name