#!/bin/bash

if [ "$logfile" -eq 4 ]; then
    # Сначала фильтруем запросы с ошибками (4xx/5xx), затем извлекаем IP-адреса (1-е поле),
    # сортируем их и получаем только уникальные IP.
    echo "$content" | awk '($9 ~ /^4/ || $9 ~ /^5/) {print $1}' | sort | uniq > 05-4.log
    echo "Unique IPs from error requests saved to 05-4.log"
fi