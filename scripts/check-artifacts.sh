#!/usr/bin/env bash
# Stop a publication if any file, binaries included, contains local build paths or a term
# listed in the maintainer's private file (one extended regex, kept outside this repository).
# Usage: scripts/check-artifacts.sh <file-or-directory>...
set -euo pipefail
export LC_ALL=C
TERMS=${FORBIDDEN_TERMS_FILE:-$(cd "$(dirname "$0")/../.." && pwd)/forbidden-terms.txt}
[ $# -gt 0 ] || { echo "Usage: $0 <file-or-directory>..." >&2; exit 2; }
[ -s "$TERMS" ] || { echo "BLOCKED: missing or empty terms file: $TERMS" >&2; exit 1; }
for f in "$@"; do [ -e "$f" ] || { echo "BLOCKED: not found: $f" >&2; exit 1; }; done
PATTERN="/home/[a-z]|/Users/[a-z]|/root/|/tmp/[a-z]|$(head -n 1 "$TERMS")"

# Some grep replacements skip binary files: prove that this one does not.
printf '\0\1\2/home/probe\0' | command grep -aEiq -e "$PATTERN" || {
  echo "BLOCKED: this grep does not search binary data" >&2; exit 1; }

rc=0
hits=$(command find "$@" -type f -exec grep -aEioH -e ".{0,20}($PATTERN).{0,60}" {} + | tr -d '\0') || rc=$?
names=$(command find "$@" | command grep -Ei -e "$(head -n 1 "$TERMS")") || true
if [ -n "$hits$names" ]; then
  echo "BLOCKED: forbidden content in the files to publish:" >&2
  printf '%s\n' "$names" "$hits" | tr -cd '\n[:print:]' | sed '/^$/d' | head -n 20 >&2
  exit 1
fi
[ "$rc" -le 1 ] || { echo "BLOCKED: the search failed" >&2; exit 1; }
echo "Artifact check passed: $*"
