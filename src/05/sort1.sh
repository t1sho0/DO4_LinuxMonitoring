#!/bin/bash

if [[ "$logfile" -eq 1 ]]; then
    # Выводим все записи, отсортированные по коду ответа (9-е поле).
    # -k9,9n указывает на сортировку по 9-му полю как число (-n).
    echo "$content" | awk '{print}' | sort -k9,9n > 05-1.log
    echo "Logs sorted by response code saved to 05-1.log"
fi