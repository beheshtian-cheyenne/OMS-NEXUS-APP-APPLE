#!/usr/bin/env bash
set -euo pipefail

# Compress source videos with ffmpeg before upload.
# Replace the input/output paths and tune bitrate or CRF for your workflow.

INPUT_DIR="${INPUT_DIR:-./input}"
OUTPUT_DIR="${OUTPUT_DIR:-./output}"

mkdir -p "$OUTPUT_DIR"

for file in "$INPUT_DIR"/*; do
  [ -f "$file" ] || continue

  name="$(basename "${file%.*}")"
  output="$OUTPUT_DIR/${name}.mp4"

  echo "Compressing $file -> $output"
  # Example:
  # ffmpeg -i "$file" -c:v libx264 -crf 28 -preset medium -c:a aac "$output"
done
