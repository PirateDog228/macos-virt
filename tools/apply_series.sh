#!/bin/bash
# Reproduce blacktop/darwin-xnu-build's patch step on a copy of a clean xnu tree:
# run patches/*.sh first (from the xnu root), then `git apply` each *.patch in
# lexical order, skipping (and reporting) any that fail --check.
#   apply_series.sh PATCHDIR CLEAN_XNU WORKCOPY [MACHINE_CONFIG]
set -u
PATCHDIR=$(readlink -f "$1"); BASE=$(readlink -f "$2"); WORK=$3; MC=${4:-SWEET}
rm -rf "$WORK"; cp -a "$BASE" "$WORK"; cd "$WORK" || exit 1
export MACHINE_CONFIG=$MC MACOS_VERSION=13.5
for s in "$PATCHDIR"/*.sh; do
  [ -e "$s" ] || continue
  if ! bash "$s" >/tmp/stage.$$.log 2>&1; then echo "STAGE FAIL: $(basename "$s")"; tail -3 /tmp/stage.$$.log; fi
done
ok=0; skip=0
for p in "$PATCHDIR"/*.patch; do
  if out=$(git apply --check "$p" 2>&1); then git apply "$p"; ok=$((ok+1))
  else skip=$((skip+1)); echo "SKIP $(basename "$p"): $(echo "$out" | head -1)"; fi
done
echo "applied=$ok skipped=$skip"
