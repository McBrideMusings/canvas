#!/usr/bin/env bash
# logs.sh <since> [daemon|cli|app|all] [data-dir] [grep-pattern]
# Print Canvas log lines at or after <since> (UTC), oldest first, across the live and rotated files.
#   <since>     a duration (90m, 2h, 1d) or an ISO UTC prefix (2026-10-23T18:00)
#   data-dir    default: CANVAS_DATA_DIR, else ~/Library/Application Support/canvas
# Lines start with an ISO UTC timestamp, so a string comparison selects the window.
set -euo pipefail
since="${1:?usage: logs.sh <since: 90m|2h|1d|ISO-UTC-prefix> [daemon|cli|app|all] [data-dir] [pattern]}"
which="${2:-all}"
data="${3:-${CANVAS_DATA_DIR:-$HOME/Library/Application Support/canvas}}"
pat="${4:-}"
case "${since}" in
  *m) from="$(date -u -v-"${since%m}"M +%Y-%m-%dT%H:%M:%S)" ;;
  *h) from="$(date -u -v-"${since%h}"H +%Y-%m-%dT%H:%M:%S)" ;;
  *d) from="$(date -u -v-"${since%d}"d +%Y-%m-%dT%H:%M:%S)" ;;
  *) from="${since}" ;;
esac
dir="${data}/logs"
[ -d "${dir}" ] || { echo "logs.sh: no ${dir}" >&2; exit 1; }
names=(daemon cli app)
[ "${which}" = all ] || names=("${which}")
echo "logs.sh: lines at or after ${from}Z (UTC) in ${dir}" >&2
for n in "${names[@]}"; do
  for f in "${dir}/${n}.log.3" "${dir}/${n}.log.2" "${dir}/${n}.log.1" "${dir}/${n}.log"; do
    [ -f "${f}" ] && cat "${f}"
  done
done | awk -v from="${from}" '$1 >= from' | sort -s -k1,1 | { if [ -n "${pat}" ]; then grep -E -- "${pat}"; else cat; fi; }
