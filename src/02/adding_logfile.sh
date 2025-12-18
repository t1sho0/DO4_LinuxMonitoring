#!/bin/bash

# 02.log will be created/cleared by main.sh
# error.log will be created/cleared by main.sh

datestart=$(date +%s)
echo "Start-$(date +"%D-%T")" >> 02.log
datestartscript=$(date +"%D-%T")