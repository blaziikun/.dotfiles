#!/usr/bin/env bash
# tools/guard.sh
# ─────────────────────────────────────────────────────────────────
#  The identity guard: fails if any of my private words appear in the repo's
#  files or commit authors, or if an image still carries metadata (camera,
#  location, my Mac's name). Same idea as the guard in my other repos.
#
#  Locally:  ./tools/guard.sh            reads ~/.config/sayel/private-words
#  In CI:    PRIVATE_WORDS="…" ./tools/guard.sh   (the repository secret, one word per line)
# ─────────────────────────────────────────────────────────────────
set -euo pipefail
cd "$(dirname "$0")/.."

# Without a git repo, `git ls-files` lists nothing and every check below passes
# on an empty list. So: no repo, no "clean".
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "guard: not a git repo yet, so nothing to check (git init first)" >&2
    exit 1
fi

words="${PRIVATE_WORDS:-}"
if [ -z "$words" ] && [ -f "$HOME/.config/sayel/private-words" ]; then
    words="$(cat "$HOME/.config/sayel/private-words")"
fi
if [ -z "$words" ]; then
    echo "guard: no private words (set PRIVATE_WORDS or make ~/.config/sayel/private-words)" >&2
    exit 1
fi

found=0
count=0
while IFS= read -r word; do
    word="$(printf '%s' "$word" | tr -d '\r' | xargs)"
    [ -z "$word" ] && continue
    count=$((count + 1))
    # files git tracks (or would track), case-insensitive, fixed string
    if git ls-files -co --exclude-standard -z | xargs -0 grep -I -i -l -F -- "$word" 2>/dev/null; then
        echo "guard: a private word is in the file(s) above" >&2
        found=1
    fi
    # commit authors and committers
    if git log --all --format='%an %ae %cn %ce' 2>/dev/null | grep -q -i -F -- "$word"; then
        echo "guard: a private word is in the commit authors (git log --format='%an <%ae>')" >&2
        found=1
    fi
done <<< "$words"

# images must have no metadata
if command -v exiftool >/dev/null 2>&1; then
    while IFS= read -r -d '' img; do
        if exiftool -q -q -EXIF:all -XMP:all -IPTC:all "$img" | grep -q .; then
            echo "guard: $img still has metadata (strip it: exiftool -all= \"$img\")" >&2
            found=1
        fi
    done < <(git ls-files -co --exclude-standard -z -- '*.png' '*.jpg' '*.jpeg' '*.heic' '*.webp')
else
    echo "guard: exiftool not installed, skipped the image check" >&2
fi

if [ "$found" -ne 0 ]; then exit 1; fi
echo "guard: clean ($count private words checked)."
