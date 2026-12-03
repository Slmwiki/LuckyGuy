#!/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 A. Lunev (SOLOMON), see COPY-ORIGIN. Written with a language model (src: HY, machine-made parts ‡).
# verify2.sh: the archive check of SPEC-T-FORMATS ed. 4, point 4 ("one rule at every level"), for sh + sha256sum only.
# 1) every member of INDEX.t.md is there with its size and sha256; 2) NEW: the tail of INDEX.t.md holds "raw", the sha256 of every byte
# of the index before its last line (the tail line), and it must agree. Exit 0: all agree.
D=${1:-.}
IX="$D/INDEX.t.md"
[ -f "$IX" ] || { echo "NO INDEX.t.md in $D"; exit 1; }
L=$(mktemp 2>/dev/null || echo "/tmp/verify.$$")
trap 'rm -f "$L"' EXIT
fail=0; n=0
raw=$(tail -n 1 "$IX" | sed -n 's/.*"raw":"\([0-9a-f]*\)".*/\1/p')
have=$(sed '$d' "$IX" | sha256sum | cut -d' ' -f1)
if [ -z "$raw" ]; then echo "FAIL the index tail has no raw sum"; fail=1
elif [ "$raw" != "$have" ]; then echo "FAIL the index body differs from its tail (raw)"; fail=1
else echo "ok   INDEX.t.md (raw)"; fi
sed -n '/^```files$/,/^```$/p' "$IX" | grep ' | ' > "$L"
while IFS= read -r line; do
  path=$(printf '%s' "$line" | cut -d'|' -f1 | sed 's/^ *//; s/ *$//')
  size=$(printf '%s' "$line" | cut -d'|' -f2 | tr -d ' ')
  sha=$(printf '%s' "$line" | cut -d'|' -f3 | tr -d ' ')
  f="$D/$path"; n=$((n+1))
  if [ ! -f "$f" ]; then echo "FAIL missing: $path"; fail=1; continue; fi
  s=$(wc -c < "$f" | tr -d ' ')
  if [ "$s" != "$size" ]; then echo "FAIL size differs: $path"; fail=1; continue; fi
  h=$(sha256sum "$f" | cut -d' ' -f1)
  if [ "$h" != "$sha" ]; then echo "FAIL sha256 differs: $path"; fail=1; continue; fi
  echo "ok   $path"
done < "$L"
[ "$n" -gt 0 ] || { echo "FAIL no file list"; exit 1; }
[ "$fail" = 0 ] || exit 1
echo "All $n members agree; the index agrees with its tail."
