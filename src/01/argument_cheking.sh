#!/bin/bash

if [[ $# -ne 6 ]]; then
    echo 'Error: You must enter exactly 6 arguments.'
    exit 1
fi

url=$1
if [ ! -d "$url" ]; then
    echo "Error in 1st argument: Directory '$url' does not exist!"
    exit 1
fi

coutdir=$2
# Исправление: Добавил ^ для проверки, что вся строка состоит из цифр
if [[ ! "$coutdir" =~ ^[0-9]+$ ]]; then
    echo "Error in 2nd argument: Number of directories must be a positive integer!"
    exit 1
fi

abcdir=$3
len1=${#abcdir}

if [ $len1 -le 0 ]; then
    echo "Error in 3rd argument: You entered less than 4 characters!"
    exit 1
fi

if [ $len1 -gt 7 ]; then
    echo "Error in 3rd argument: You entered more than 7 characters!"
    exit 1
fi

# Проверка на дубликаты символов (логика корректна)
for (( w=0; w<$len1; w++ )); do
	z=$((w+1)) # Инициализация z должна быть арифметической
	for (( ; z<$len1; z++ )); do
	first=${abcdir:$w:1}
	second=${abcdir:$z:1}
		if [[ "$first" == "$second" ]]; then # Кавычки для безопасности сравнения
			echo "Error in 3rd argument: Duplicate characters are not allowed!"
			exit 1
		fi
	done
done

# Исправление: Добавил ^ для проверки, что вся строка состоит из английских букв
if [[ ! "$abcdir" =~ ^[A-Za-z]+$ ]]; then
    echo "Error in 3rd argument: You must enter English letters only!"
    exit 1
fi
    
coutfile=$4
# Исправление: Добавил ^ для проверки, что вся строка состоит из цифр
if [[ ! "$coutfile" =~ ^[0-9]+$ ]]; then
    echo "Error in 4th argument: Number of files must be a positive integer!"
    exit 1
fi

abcfile=$5
filename=${abcfile%.*} # Получаем имя файла без расширения
len2=${#filename}       # Длина имени файла
extension=${abcfile##*.} # Получаем расширение
len3=${#extension}       # Длина расширения

# Проверка на количество точек
w=0
for (( q=0; q < ${#abcfile}; q++ )); do # Используем ${#abcfile} для длины
	filenamesearch=${abcfile:q:1}
	if [[ "$filenamesearch"  == '.' ]]; then
		((w++));
	fi
done
if [[ $w  -ge 2 ]]; then
	echo "Error in 5th argument: More than one dot entered!"
	exit 1
fi
if [[ $w -eq 0 ]]; then
	echo "Error in 5th argument: You didn't enter an extension!"
	exit 1
fi
	
if [ $len2 -le 0 ]; then
    echo "Error in 5th argument: Filename (before extension) must have at least 4 characters!"
    exit 1
fi

if [ $len2 -gt 7 ]; then
    echo "Error in 5th argument: Filename (before extension) must have no more than 7 characters!"
    exit 1
fi
	
# Проверка на дубликаты символов в имени файла (логика корректна)
for (( o=0; o<$len2; o++ )); do
	p=$((o+1)) # Инициализация p должна быть арифметической
	for (( ; p<$len2; p++ )); do
	first=${filename:$o:1}
	second=${filename:$p:1}
		if [[ "$first" == "$second" ]]; then # Кавычки для безопасности сравнения
			echo "Error in 5th argument: Filename contains duplicate characters!"
			exit 1
		fi
	done
done
	
if [ $len3 -eq 0 ]; then
    echo "Error in 5th argument: Extension cannot be empty!"
    exit 1
fi

if [ $len3 -gt 3 ]; then
    echo "Error in 5th argument: Extension must have no more than 3 characters!"
    exit 1
fi

# Проверка, что имя файла и расширение состоят только из английских букв
# Исправление: Проверяем filename и extension по отдельности, чтобы обеспечить формат "буквы.буквы"
if [[ ! "$filename" =~ ^[A-Za-z]+$ ]]; then
    echo "Error in 5th argument: Filename (before extension) must contain English letters only!"
    exit 1
fi
if [[ ! "$extension" =~ ^[A-Za-z]+$ ]]; then
    echo "Error in 5th argument: Extension must contain English letters only!"
    exit 1
fi

size_arg=$6 # Переименовал, чтобы не путать с переменной 'size' из check_free_space.sh

# Исправление: Извлекаем числовую часть и суффикс 'kb'
filesize=${size_arg%kb} # Получаем числовую часть, удаляя "kb"
kilobytes_suffix=${size_arg##*kb} # Проверяем, что в конце есть "kb"

# Исправление: Проверка, что числовая часть - это число (целое или с точкой)
if [[ ! "$filesize" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
    echo "Error in 6th argument: File size must be a number (e.g., 10, 5.5)."
    exit 1
fi

# Исправление: Сравнение чисел с плавающей точкой
# Используем awk для сравнения, если filesize может быть дробным.
# Если sizesize - целое, то можно просто: if [[ "$filesize" -gt 100 ]]; then ...
if (( $(echo "$filesize > 100" | bc -l) )); then # bc -l для работы с десятичными числами
    echo "Error in 6th argument: File size must be no more than 100kb!"
    exit 1
fi

# Исправление: Проверяем, что суффикс "kb" присутствует и стоит в конце
if [[ "$kilobytes_suffix" != "" || "${size_arg: -2}" != "kb" ]]; then
    echo "Error in 6th argument: You must enter the size of the files in kilobytes (e.g., 10kb, 5.5kb)!"
    exit 1
fi

# Переменная для использования в adding_files_folders.sh
filename2="$filename" # Сохраняем имя файла без расширения для использования в цикле

echo "6 Arguments entered, script is running!"