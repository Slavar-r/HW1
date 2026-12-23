#!/bin/bash

set -euo pipefail

usage() {
    echo "Usage: $0 <directory>"
    echo "  directory    Path to directory (recursive search)"
    exit 1
}

if [[ $# -ne 1 ]]; then
    echo "Error: exactly 1 argument required" >&2
    usage
fi

dir="$1"

if [[ ! -d "$dir" ]]; then
    echo "Error: '$dir' is not a directory or does not exist" >&2
    exit 1
fi

declare -A stats

while IFS= read -r -d '' file; do
    filename=$(basename "$file")
    
    temp="${filename#.}"
    
    if [[ "$temp" == *.* ]]; then
        suffix=".${temp##*.}"
    else
        suffix="NO_SUFFIX"
    fi
    
    ((stats["$suffix"]++)) || true
done < <(find "$dir" -type f -print0)

for key in "${!stats[@]}"; do
    echo "${stats[$key]} $key"
done | sort -nr | while read -r count suffix; do
    if [[ "$suffix" == "NO_SUFFIX" ]]; then
        echo "no suffix: $count"
    else
        echo "$suffix: $count"
    fi
done