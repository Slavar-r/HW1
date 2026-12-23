#!/bin/bash

arr=(0 1 2 3 4 5 6 7 8 9)
for i in {0..9}; do
    j=$((RANDOM % 10))
    tmp=${arr[i]}
    arr[i]=${arr[j]}
    arr[j]=$tmp
done

if [[ ${arr[0]} -eq 0 ]]; then
    for i in {1..3}; do
        if [[ ${arr[i]} -ne 0 ]]; then
            tmp=${arr[0]}
            arr[0]=${arr[i]}
            arr[i]=$tmp
            break
        fi
    done
fi

secret="${arr[0]}${arr[1]}${arr[2]}${arr[3]}"

trap 'echo -e "\nДля завершения работы введите символ «q» или «Q»."' INT

cat << 'EOF'
********************************************************************************
* Я загадал 4-значное число с неповторяющимися цифрами. На каждом ходу делайте *
* попытку отгадать загаданное число. Попытка - это 4-значное число с           *
* неповторяющимися цифрами.                                                    *
********************************************************************************
EOF

attempt=1
history=()

while true; do
    read -p "Попытка $attempt: " guess

    if [[ "$guess" == "q" || "$guess" == "Q" ]]; then
        exit 1
    fi

    if [[ ! "$guess" =~ ^[1-9][0-9]{3}$ ]]; then
        echo "Ошибка: введите 4-значное число (не начинающееся с 0). Повторите ввод."
        continue
    fi

    d1=${guess:0:1}
    d2=${guess:1:1}
    d3=${guess:2:1}
    d4=${guess:3:1}

    if [[ $d1 == $d2 || $d1 == $d3 || $d1 == $d4 || $d2 == $d3 || $d2 == $d4 || $d3 == $d4 ]]; then
        echo "Ошибка: цифры в числе должны быть неповторяющимися. Повторите ввод."
        continue
    fi

    bulls=0
    cows=0
    for i in {0..3}; do
        g=${guess:i:1}
        s=${secret:i:1}
        if [[ $g == $s ]]; then
            ((bulls++))
        elif [[ $secret == *"$g"* ]]; then
            ((cows++))
        fi
    done

    echo "Коров - $cows Быков - $bulls"

    history+=("$attempt. $guess (Коров - $cows Быков - $bulls)")

    echo "История ходов:"
    for line in "${history[@]}"; do
        echo "$line"
    done

    if [[ $bulls -eq 4 ]]; then
        echo "Поздравляем! Вы угадали загаданное число."
        exit 0
    fi

    ((attempt++))
done