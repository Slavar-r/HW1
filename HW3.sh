#!/bin/bash

board=()
while true; do
    nums=({1..15} 0)
    for ((i=15; i>0; i--)); do
        j=$((RANDOM % (i+1)))
        tmp=${nums[i]}
        nums[i]=${nums[j]}
        nums[j]=$tmp
    done
    board=("${nums[@]}")
    
    inv=0
    zero_row=0
    for ((i=0; i<16; i++)); do
        if [[ ${board[i]} -eq 0 ]]; then
            zero_row=$(( 4 - (i / 4) ))
            continue
        fi
        for ((j=i+1; j<16; j++)); do
            if [[ ${board[j]} -ne 0 && ${board[i]} -gt ${board[j]} ]]; then
                ((inv++))
            fi
        done
    done
    
    if (( (inv + zero_row) % 2 != 0 )); then
        break
    fi
done

step=1

print_board() {
    echo "+-------------------+"
    for ((r=0; r<4; r++)); do
        line="|"
        for ((c=0; c<4; c++)); do
            val=${board[r*4+c]}
            if [[ $val -eq 0 ]]; then
                line+="    |"
            else
                line+=$(printf " %2d |" "$val")
            fi
        done
        echo "$line"
        if [[ $r -lt 3 ]]; then
            echo "|-------------------|"
        fi
    done
    echo "+-------------------+"
}

while true; do
    echo "Ход № $step"
    print_board
    
    read -p "Ваш ход (q - выход): " move
    
    if [[ "$move" == "q" || "$move" == "Q" ]]; then
        exit 0
    fi
    
    if [[ ! "$move" =~ ^[1-9][0-5]?$ && ! "$move" =~ ^[1-9]$ ]]; then
        echo "Неверный ход! Введите число от 1 до 15."
        continue
    fi

    zero_idx=-1
    for ((i=0; i<16; i++)); do
        if [[ ${board[i]} -eq 0 ]]; then zero_idx=$i; break; fi
    done
    
    zr=$((zero_idx / 4))
    zc=$((zero_idx % 4))
    
    can_move=()
    for dr in -1 1; do
        nr=$((zr + dr))
        if ((nr >= 0 && nr < 4)); then
            can_move+=(${board[nr*4+zc]})
        fi
    done
    for dc in -1 1; do
        nc=$((zc + dc))
        if ((nc >= 0 && nc < 4)); then
            can_move+=(${board[zr*4+nc]})
        fi
    done
    
    valid=0
    for v in "${can_move[@]}"; do
        if [[ $v -eq $move ]]; then valid=1; break; fi
    done
    
    if [[ $valid -eq 0 ]]; then
        echo "Неверный ход!"
        echo "Невозможно костяшку $move передвинуть на пустую ячейку."
        echo "Можно выбрать: $(IFS=', '; echo "${can_move[*]}")"
        continue
    fi
    
    move_idx=-1
    for ((i=0; i<16; i++)); do
        if [[ ${board[i]} -eq $move ]]; then move_idx=$i; break; fi
    done
    
    board[zero_idx]=$move
    board[move_idx]=0
    
    win=1
    for ((i=0; i<15; i++)); do
        if [[ ${board[i]} -ne $((i+1)) ]]; then win=0; break; fi
    done
    if [[ ${board[15]} -ne 0 ]]; then win=0; fi
    
    if [[ $win -eq 1 ]]; then
        echo "Вы собрали головоломку за $step ходов."
        print_board
        exit 0
    fi
    
    ((step++))
done