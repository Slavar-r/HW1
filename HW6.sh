#!/bin/bash

set -euo pipefail

usage() {
    echo "Usage: $0 [--path dirpath] [--mask mask] [--number number] command"
    echo "  --path dirpath   Directory containing files (default: current directory)"
    echo "  --mask mask      Pattern matching mask (default: *)"
    echo "  --number number  Max parallel processes (default: CPU cores)"
    echo "  command          Executable command to process files"
    exit 1
}

path="."
mask="*"
number=""
command=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --path)
            [[ -z "${2:-}" ]] && { echo "Error: --path requires an argument"; exit 1; }
            path="$2"
            shift 2
            ;;
        --mask)
            [[ -z "${2:-}" ]] && { echo "Error: --mask requires an argument"; exit 1; }
            mask="$2"
            shift 2
            ;;
        --number)
            [[ -z "${2:-}" ]] && { echo "Error: --number requires an argument"; exit 1; }
            number="$2"
            shift 2
            ;;
        -*)
            echo "Error: unknown option $1" >&2
            usage
            ;;
        *)
            command="$1"
            shift
            ;;
    esac
done

if [[ -z "$command" ]]; then
    echo "Error: command is required" >&2
    usage
fi

if [[ ! -d "$path" ]]; then
    echo "Error: directory '$path' does not exist or is not a directory" >&2
    exit 1
fi

if [[ -z "$mask" ]]; then
    echo "Error: mask cannot be empty" >&2
    exit 1
fi

if [[ -z "$number" ]]; then
    number=$(nproc)
else
    if ! [[ "$number" =~ ^[1-9][0-9]*$ ]]; then
        echo "Error: number must be a positive integer" >&2
        exit 1
    fi
fi

if [[ ! -x "$command" ]]; then
    echo "Error: command '$command' does not exist or is not executable" >&2
    exit 1
fi

abs_path=$(cd "$path" && pwd)

mapfile -t files < <(find "$abs_path" -maxdepth 1 -type f -name "$mask")

if [[ ${#files[@]} -eq 0 ]]; then
    echo "No files found matching mask '$mask' in '$abs_path'"
    exit 0
fi

running=0

for file in "${files[@]}"; do
    "$command" "$file" &
    ((running++))
    
    if ((running >= number)); then
        wait -n || true
        ((running--))
    fi
done

wait

echo "All files processed."