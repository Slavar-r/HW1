#!/bin/bash

set -euo pipefail

usage() {
    echo "Usage: $0 <directory> <old_suffix> <new_suffix>"
    echo "  directory    Path to directory (recursive search)"
    echo "  old_suffix   Old suffix to replace (e.g., .txt)"
    echo "  new_suffix   New suffix (e.g., .bak)"
    exit 1
}

if [[ $# -ne 3 ]]; then
    echo "Error: exactly 3 arguments required" >&2
    usage
fi

dir="$1"
old_suf="$2"
new_suf="$3"

if [[ ! -d "$dir" ]]; then
    echo "Error: '$dir' is not a directory or does not exist" >&2
    exit 1
fi

validate_suffix() {
    local suf="$1"
    local name="$2"
    
    if [[ -z "$suf" ]]; then
        echo "Error: $name suffix cannot be empty" >&2
        exit 1
    fi
    
    if [[ ! "$suf" =~ ^\.[^.]+$ ]]; then
        echo "Error: $name suffix '$suf' is invalid. Must start with '.' and contain no other '.' characters" >&2
        exit 1
    fi
}

validate_suffix "$old_suf" "old"
validate_suffix "$new_suf" "new"

count=0

while IFS= read -r -d '' file; do
    filename=$(basename "$file")
    
    if [[ "$filename" == "${filename%"$old_suf"}" ]]; then
        continue
    fi
    
    new_filename="${filename/%"$old_suf"/"$new_suf"}"
    new_file="$(dirname "$file")/$new_filename"
    
    if [[ -e "$new_file" ]]; then
        echo "Warning: '$new_file' already exists, skipping '$file'" >&2
        continue
    fi
    
    mv "$file" "$new_file"
    echo "Renamed: $file -> $new_file"
    ((count++))
done < <(find "$dir" -type f -name "*$old_suf" -print0)

echo "Total files renamed: $count"