#!/bin/bash

set -e

usage() {
    echo "Usage: $0 -d dir_path -n name"
    echo "  -d dir_path  Path to directory to pack (required)"
    echo "  -n name      Name of the self-extracting archive (required)"
    exit 1
}

dir_path=""
name=""

while getopts "d:n:" opt; do
    case $opt in
        d) dir_path="$OPTARG" ;;
        n) name="$OPTARG" ;;
        *) usage ;;
    esac
done

if [[ -z "$dir_path" || -z "$name" ]]; then
    usage
fi

if [[ ! -d "$dir_path" ]]; then
    echo "Error: directory '$dir_path' does not exist or is not a directory."
    exit 1
fi

normalized_path=$(realpath -s "$dir_path" | sed 's:/*$::')
parent_dir=$(dirname "$normalized_path")
base_name=$(basename "$normalized_path")

if [[ -z "$base_name" || "$base_name" == "." ]]; then
    echo "Error: cannot determine directory name from path '$dir_path'."
    exit 1
fi

tmp_archive=$(mktemp)
trap 'rm -f "$tmp_archive"' EXIT

tar -czf "$tmp_archive" -C "$parent_dir" "$base_name"

b64_content=$(base64 < "$tmp_archive")

cat > "$name" << MKARCH_HEADER
#!/bin/bash
set -e

UNPACK_DIR="."

while getopts "o:" opt; do
    case \$opt in
        o) UNPACK_DIR="\$OPTARG" ;;
        *) echo "Usage: \$0 [-o unpackdir]"; exit 1 ;;
    esac
done

if [[ ! -d "\$UNPACK_DIR" ]]; then
    mkdir -p "\$UNPACK_DIR"
fi

base64 -d << 'ARCHIVE_PAYLOAD' | tar -xzf - -C "\$UNPACK_DIR"
${b64_content}
ARCHIVE_PAYLOAD

echo "Extracted to '\$UNPACK_DIR'."
MKARCH_HEADER

chmod +x "$name"

echo "Self-extracting archive '$name' created successfully."