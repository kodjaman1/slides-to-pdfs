#!/bin/bash

set -euo pipefail
IFS=$'\n\t'


#First count the number of slides and ask for confirmation
file_count=$(find . -type f \( -iname '*.pptx' -o -iname '*.ppt'  \) | wc -l)

if [ "$file_count" -eq 0 ]; then
  echo "No .ppt or .pptx files found to delete."
  exit 0
else 
  echo "Found $file_count .ppt/.pptx files to delete."
  read -p "Do you want to proceed? (y/n): " confirm
  if [[ "$confirm" != "y" && "$confirm" != "Y" ]]; then
    echo "Deletion cancelled."
    exit 0
  fi

  read -p "Are you sure? (y/n): " sure
  if [[ ("$sure" != "y") && ("$sure" != "Y") ]]; then
    echo "Deletion cancelled."
    exit 0
  fi

fi

count=0

while IFS= read -r -d '' file; do
echo hello
  if rm -rf "$file"; then
    echo "Successfully deleted $file"
    count=$((count+1))
  else
    echo "Couldn\'t delete the file $file" >&2 #send to stderr instead of standard stdout
  fi
done < <(find . -type f \( -iname '*.ppt' -o -iname '*.pptx' \) -print0)

echo "Done. Deleted $count ppt/pptx files."
