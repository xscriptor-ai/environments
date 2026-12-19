#!/usr/bin/env bash
set -euo pipefail

handoff="${1:-/home/x/Documents/kernel/.local/kernel-meta/HANDOFF.md}"

if [ ! -r "$handoff" ]; then
  echo "HANDOFF not readable: $handoff" >&2
  exit 1
fi

awk '
  /^### Punto de corte actual/ { start = NR }
  { line[NR] = $0 }
  END {
    if (start == 0) {
      start = (NR > 140) ? NR - 139 : 1
    }
    for (i = start; i <= NR; i++) print line[i]
  }
' "$handoff"
