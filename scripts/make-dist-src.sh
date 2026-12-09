#!/usr/bin/env bash
# Package only tracked files from the checked-out commit, without build output.
set -euo pipefail

if [[ $# -ne 1 || ! "$1" =~ ^[0-9]{3}$ ]]; then
  echo 'Usage: scripts/make-dist-src.sh NNN (three-digit release number)' >&2
  exit 2
fi
number="$1"
cd "$(dirname "$0")/.."

# Distribution metadata must describe this exact source snapshot.
grep -Fxq "**Rogue 3.4 JEC $number**" README.md
grep -Fxq "**Rogue 3.4 JEC $number**" README_ja.md
grep -Fxq "配布番号：$number" src/windows/binary/README_ja.txt
grep -Fxq "Distribution number: $number" src/windows/binary/README_en.txt

git rev-parse --verify HEAD >/dev/null
archive="rogue_3.4_jec-${number}.tar.gz"
# mktemp in the same directory makes the final rename atomic.
tmp=$(mktemp "./.${archive}.XXXXXX")
trap 'rm -f "$tmp"' EXIT
prefix="rogue_3.4_jec-${number}/"
# Read the committed tree, not untracked files or build artifacts.
git archive --format=tar --prefix="$prefix" HEAD | gzip -n > "$tmp"
tar -tzf "$tmp" >/dev/null
mv -f "$tmp" "$archive"
printf 'Created %s from %s\n' "$archive" "$(git rev-parse HEAD)"
