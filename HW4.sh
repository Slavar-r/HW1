#!/bin/bash

A=(8 7 6 5 4 3 2 1)
B=()
C=()
step=1

trap 'echo -e "\nДля завершения работы введите символ «q» или «Q»."' INT

print_towers() {
    local max_h=8
    local hA=${#A[@]}
    local hB=${#B[@]}
    local hC=${#C[@]}
    
    for ((i=0; i<max_h; i++)); do
        local idxA=$((i - (max_h - hA)))
        local valA=" "
        if ((idxA >= 0)); then valA=${A[idxA]}; fi
        
        local idxB=$((i - (max_h - hB)))
        local valB=" "
        if ((idxB >= 0)); then valB=${B[idxB]}; fi
        
        local idxC=$((i - (max_h - hC)))
        local valC=" "
        if ((idxC >= 0)); then valC=${C[idxC]}; fi
        
        echo "|${valA}| |${valB}| |${valC}|"
    done
    echo "+-+ +-+ +-+"
    echo " A B C"
}

while true; do
    print_towers
    
    read -p "Ход № $step (откуда, куда): " input
    
    input=$(echo "$input" | tr -d ' ' | tr 'a-z' 'A-Z')
    
    if [[ "$input" == "Q" ]]; then
        exit 1
    fi
    
    if [[ ! "$input" =~ ^[ABC]{2}$ ]]; then
        echo "Ошибка: введите два имени стека (A, B, C)."
        continue
    fi
    
    if [[ "${input:0:1}" == "${input:1:1}" ]]; then
        echo "Ошибка: стек-отправитель и стек-получатель должны различаться."
        continue
    fi
    
    from=${input:0:1}
    to=${input:1:1}
    
    local -n ref_from=$from
    local -n ref_to=$to
    
    if [[ ${#ref_from[@]} -eq 0 ]]; then
        echo "Стек $from пуст!"
        continue
    fi
    
    local top_from=${ref_from[-1]}
    
    if [[ ${#ref_to[@]} -gt 0 ]]; then
        local top_to=${ref_to[-1]}
        if (( top_from > top_to )); then
            echo "Такое перемещение запрещено!"
            continue
        fi
    fi
    
    unset 'ref_from[-1]'
    ref_to+=("$top_from")
    
    win=0
    if [[ ${#B[@]} -eq 8 && "${B[*]}" == "8 7 6 5 4 3 2 1" ]]; then win=1; fi
    if [[ ${#C[@]} -eq 8 && "${C[*]}" == "8 7 6 5 4 3 2 1" ]]; then win=1; fi
    
    if [[ $win -eq 1 ]]; then
        echo "Победа! Головоломка решена."
        print_towers
        exit 0
    fi
    
    ((step++))
done