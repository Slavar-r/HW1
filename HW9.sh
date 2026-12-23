#!/bin/bash

set -euo pipefail

usage() {
    echo "Usage: $0 <directory>"
    echo "  directory    Path to directory (non-recursive)"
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

user_name=$(whoami)
date=$(date -I)
header="Approved $user_name $date"

for file in "$dir"/*.txt; do
    if [[ ! -f "$file" ]]; then
        continue
    fi
    
    tmpfile=$(mktemp)
    { echo "$header"; cat "$file"; } > "$tmpfile"
    mv "$tmpfile" "$file"
    
    echo "Processed: $file"
done

echo "All .txt files processed."