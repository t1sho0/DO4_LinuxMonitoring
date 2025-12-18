#!/bin/bash

if [ "$logfile" -eq 2 ]; then
    # Извлекаем IP-адреса (1-е поле), сортируем их и затем получаем только уникальные IP.
    echo "$content" | awk '{print $1}' | sort | uniq > 05-2.log
    echo "Unique IPs saved to 05-2.log"
fi