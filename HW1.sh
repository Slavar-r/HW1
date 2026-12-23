#!/bin/bash

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

step=0
hits=0
misses=0

declare -a hist_nums
declare -a hist_res

while true; do
    target=$((RANDOM % 10))
    step=$((step + 1))

    while true; do
        echo "Step: $step"
        read -p "Please enter number from 0 to 9 (q - quit): " guess

        if [[ "$guess" == "q" || "$guess" == "Q" ]]; then
            echo "Game over. Thanks for playing!"
            exit 0
        fi

        if [[ "$guess" =~ ^[0-9]$ ]]; then
            break
        else
            echo "Error: Invalid input. Please enter a single digit from 0 to 9."
        fi
    done

    if [[ "$guess" -eq "$target" ]]; then
        echo "Hit! My number: $target"
        hits=$((hits + 1))
        res="hit"
    else
        echo "Miss! My number: $target"
        misses=$((misses + 1))
        res="miss"
    fi

    hist_nums+=("$target")
    hist_res+=("$res")

    if [[ ${#hist_nums[@]} -gt 10 ]]; then
        hist_nums=("${hist_nums[@]:1}")
        hist_res=("${hist_res[@]:1}")
    fi

    total=$((hits + misses))
    hit_pct=$(awk "BEGIN {printf \"%.0f\", ($hits/$total)*100}")
    miss_pct=$(awk "BEGIN {printf \"%.0f\", ($misses/$total)*100}")

    hist_str=""
    for i in "${!hist_nums[@]}"; do
        num=${hist_nums[$i]}
        r=${hist_res[$i]}
        if [[ "$r" == "hit" ]]; then
            hist_str+="${GREEN}${num}${NC} "
        else
            hist_str+="${RED}${num}${NC} "
        fi
    done
    hist_str="${hist_str% }"

    echo "Hit: ${hit_pct}% Miss: ${miss_pct}%"
    echo "Numbers: $hist_str"
done