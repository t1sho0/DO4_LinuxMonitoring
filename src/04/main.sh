#!/bin/bash
LANG=en_us_8859_1

min_increment=$(( 60 * 1 )) # Приращение времени на 1 минуту для каждой записи лога
log_file_number=1 # Используется для именования лог-файлов: access1.log, access2.log и т.д.

# Цикл для генерации 5 лог-файлов, каждый за свой день (сегодняшний и 4 предыдущих)
for ((day_offset=0; day_offset < 5; day_offset++))
do
    # Вычисляем дату для текущего лог-файла (сегодня минус day_offset дней)
    current_log_date=$(date -d "today - $day_offset days" +%Y-%m-%d)
    log_day_num=$(date -d "$current_log_date" +%d)       # Номер дня (например, 05)
    log_month_year=$(date -d "$current_log_date" +%b/%Y) # Месяц/Год (например, Jul/2025)

    logcount=$((($RANDOM%900)+100)) # Случайное количество записей в логе от 100 до 1000

    # Переменная 'b' используется в adding_logfile.sh
    b=$log_file_number
    . adding_logfile.sh # Создает или очищает файл access$b.log

    # Инициализируем метку времени для текущего дня, начиная с полуночи
    current_timestamp=$(date -d "$current_log_date 00:00:00" +%s)

    # Цикл для генерации записей лога
    for ((entry_num=0; entry_num < logcount; entry_num++))
    do
        (( current_timestamp += min_increment )) # Увеличиваем метку времени на 1 минуту
        log_entry_time=$(date -d "@$current_timestamp" '+%T') # Форматируем время как HH:MI:SS

        . adding_ip.sh           # Генерирует IP-адрес
        . adding_method.sh       # Генерирует HTTP-метод
        . adding_url.sh          # Генерирует часть URL (исправлено)
        . adding_code.sh         # Генерирует код ответа HTTP
        . adding_agent.sh        # Генерирует User-Agent
        . adding_page_size.sh    # Генерирует размер страницы (байт)

        # Вывод записи в формате Nginx combined log
        echo "$ip1"."$ip2"."$ip3"."$ip4" " - - "["$log_day_num"/"$log_month_year":"$log_entry_time" +0000] '"'"$method" /"$url"/index.html HTTP/1.1'"' "$code" "$size" '"'-'"' '"'"Mozilla/5.0" "$agent"'"' >> access$log_file_number.log
    done
    ((log_file_number++)) # Переходим к следующему лог-файлу
done