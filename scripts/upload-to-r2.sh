#!/usr/bin/env bash
set -euo pipefail

# Upload processed videos and thumbnails to Cloudflare R2.
# R2 is S3-compatible, so the AWS CLI is a simple placeholder option.

R2_BUCKET="${R2_BUCKET:-}"
R2_ENDPOINT="${R2_ENDPOINT:-}"
SOURCE_DIR="${SOURCE_DIR:-./output}"

if [ -z "$R2_BUCKET" ] || [ -z "$R2_ENDPOINT" ]; then
  echo "Set R2_BUCKET and R2_ENDPOINT before running this script."
  exit 1
fi

for file in "$SOURCE_DIR"/*; do
  [ -f "$file" ] || continue

  key="$(basename "$file")"
  echo "Uploading $file -> s3://$R2_BUCKET/$key"
  # Example:
  # aws s3 cp "$file" "s3://$R2_BUCKET/$key" --endpoint-url "$R2_ENDPOINT"
done
