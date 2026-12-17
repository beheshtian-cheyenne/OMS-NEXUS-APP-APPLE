#!/usr/bin/env bash
set -euo pipefail

# Generate poster frames or thumbnail images with ffmpeg.
# Adjust the timestamp and output format to match your publishing pipeline.

INPUT_DIR="${INPUT_DIR:-./output}"
THUMB_DIR="${THUMB_DIR:-./thumbnails}"
TIMESTAMP="${TIMESTAMP:-00:00:05}"

mkdir -p "$THUMB_DIR"

for file in "$INPUT_DIR"/*.mp4; do
  [ -f "$file" ] || continue

  name="$(basename "${file%.*}")"
  thumb="$THUMB_DIR/${name}.jpg"

  echo "Creating thumbnail for $file -> $thumb"
  # Example:
  # ffmpeg -ss "$TIMESTAMP" -i "$file" -frames:v 1 -q:v 2 "$thumb"
done
