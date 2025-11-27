#!/bin/bash
set -euo pipefail
IFS=$'\n\t'

# Convert all .pptx and .ppt files in the current directory and all subdirectories into pdf.
# Uses a NUL-delimited find to safely handle any filename (spaces/newlines).

count=0

#First calculate the number of files to be converted and ask for confirmation

file_count=$(find . -type f \( -iname '*.pptx' -o -iname '*.ppt' \) | wc -l)
if [ "$file_count" -eq 0 ]; then
  echo "No .ppt or .pptx files found to convert."
  exit 0
else 
  echo "Found $file_count .ppt/.pptx files to convert to PDF."
  read -p "Do you want to proceed? (y/n): " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Conversion cancelled."
    exit 0
  fi
fi

# Find all .ppt and .pptx files (case-insensitive) and process them one-by-one.
while IFS= read -r -d '' file; do
  # compute output directory (PDF will be written next to source)
  outdir=$(dirname -- "$file")
  if (soffice --headless --convert-to pdf --outdir "$outdir" "$file"); then
    echo "Converted: $file"
    count=$((count+1))  # (count++) doesnt work since set -e is enabled. it was hard to spot.
  else
    echo "Warning: conversion failed for $file" >&2
  fi
done < <(find . -type f \( -iname '*.pptx' -o -iname '*.ppt' \) -print0)

echo "Done. Converted $count file(s)."
