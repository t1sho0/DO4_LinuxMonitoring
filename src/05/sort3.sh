#!/bin/bash

if [ "$logfile" -eq 3 ]; then
    # Фильтруем записи, где 9-е поле (код ответа) начинается с '4' (4xx) или '5' (5xx).
    echo "$content" | awk '($9 ~ /^4/ || $9 ~ /^5/)' > 05-3.log
    echo "Error requests (4xx/5xx) saved to 05-3.log"
fi