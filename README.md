# slides-to-pdfs

Small collection of Bash scripts to convert lecturer slide files (PowerPoint `.ppt` / `.pptx`) into PDF and to optionally delete the original slide files.

Goal
------
Make it easy to convert many slides dropped into a project folder (or nested subfolders) into PDFs so you can distribute or archive them quickly.

What is included
-----------------
- `convert-to-pdf.bash` — Recursively finds `.ppt` and `.pptx` files and converts each to PDF using LibreOffice (headless). It writes the PDF next to the source file.
- `delete-the-slides.bash` — Recursively finds `.ppt`/`.pptx` files and deletes them. It prompts twice for confirmation before deleting.

Requirements
------------
- Linux (the scripts use Bash features; shebangs point to `bash`).
- `libreoffice` / `soffice` available on PATH for `convert-to-pdf.bash` to perform conversions.
- (Optional) Java JRE if you need LibreOffice features that require Java. Many conversions work without Java, but LibreOffice may print a warning like "failed to launch javaldx" when no JRE is found.

Quick usage
-----------
Make the scripts executable and run them from the top-level folder that contains the slides (or run them from anywhere; they operate on `.`):

```bash
chmod +x convert-to-pdf.bash delete-the-slides.bash
# Dry-run: show files that would be converted
find . -type f \( -iname '*.pptx' -o -iname '*.ppt' \) -print

# Convert everything under current directory (script prompts for confirmation)
./convert-to-pdf.bash

# When you are sure, delete the original files (script prompts twice)
./delete-the-slides.bash
```

How the conversion script works (short technical summary)
------------------------------------------------------
- Safety flags
  - `set -euo pipefail` — fail fast on errors, treat unset variables as errors, and make pipelines fail if any part fails.
- Safe filename iteration
  - The script uses `find` with `-print0` (NUL-delimited output) and reads entries with `while IFS= read -r -d '' file; do ... done < <(find ... -print0)`.
  - This combination is robust for filenames that contain spaces, newlines or other unusual characters.
- Conversion
  - For each discovered file the script runs `soffice --headless --convert-to pdf --outdir "$(dirname -- "$file")" "$file"` which writes the PDF next to the source file.
  - The script counts successful conversions and prints a final summary.

How the deletion script works
----------------------------
- It first counts matches with `find` and asks for confirmation.
- If confirmed twice, it iterates the same NUL-safe `find ... -print0` output and runs `rm -- "$file"` (current script uses `rm -rf "$file"`) for each file, reporting successes and failures.

Common caveats & troubleshooting
--------------------------------
- "Only converts 1 file" — If you see the script stop after one file and exit early, check `set -e` interactions with commands that can return a non-zero exit code even on success (for example `((count++))` returns the old value and can be non-zero). The scripts here use `count=$((count+1))` to avoid that pitfall.
- `javaldx` warning — LibreOffice may warn with "failed to launch javaldx - java may not function correctly" when no JRE is available. To fix on Debian/Ubuntu:
  ```bash
  sudo apt update
  sudo apt install -y default-jre-headless libreoffice-java-common
  ```
  A headless JRE is sufficient for conversions.
- Filename safety — The scripts use NUL-delimited `find` + `read -r -d ''` to avoid issues with spaces/newlines in names. Do not replace that with naive `for f in $(find ...)` because that breaks on spaces.
- Deletion is destructive — The `delete-the-slides.bash` script prompts twice, but you should still perform a dry-run before deleting. Use the `find ... -print` command above to list affected files.


License and attribution
------------------------
This repository contains utility scripts. Use them at your own risk. No warranty is provided.

