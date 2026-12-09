#!/usr/bin/env bash
# Package exactly the tracked files of the checked-out commit, excluding build output.
# The archive name and top-level directory never contain a distribution number.
set -euo pipefail

if [[ $# -ne 0 ]]; then
  echo 'Usage: scripts/make-dist-src.sh (no release number argument)' >&2
  exit 2
fi
cd "$(dirname "$0")/.."

grep -Fxq 'char *release = "3.4jec";' src/vers.c || {
  echo 'src/vers.c must declare the fixed game version 3.4jec.' >&2
  exit 1
}

git rev-parse --verify HEAD >/dev/null
archive='rogue_3.4_jec-src.tar.gz'
tmp=$(mktemp "./.${archive}.XXXXXX")
trap 'rm -f "$tmp"' EXIT

# Archive the commit, not untracked files, generated objects or local changes.
git archive --format=tar --prefix='rogue_3.4_jec/' HEAD | gzip -n > "$tmp"
tar -tzf "$tmp" > /dev/null
mv -f "$tmp" "$archive"
printf 'Created %s from %s\n' "$archive" "$(git rev-parse HEAD)"
