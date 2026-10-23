#!/usr/bin/env bash
# doctor.sh — read-only: is this checkout's throwaway daemon and dev app worth driving?
# Exit 0 when the daemon and app that `bash scripts/verify-app.sh start` recorded are alive and
# the daemon answers /api/state on its own socket; exit 1 with the first failure otherwise.
set -u
repo_root="$(cd "$(dirname "$0")/../../../.." && pwd)"
dir="$(bash "${repo_root}/scripts/verify-app.sh" dir)"
fail() { echo "doctor: FAIL $*" >&2; exit 1; }
for name in daemon app; do
  [ -f "${dir}/${name}.pid" ] || fail "no ${dir}/${name}.pid (run: bash scripts/verify-app.sh start)"
  pid="$(cat "${dir}/${name}.pid")"
  kill -0 "${pid}" 2>/dev/null || fail "${name} pid ${pid} is not running"
  echo "doctor: ${name} pid ${pid} alive"
done
[ -S "${dir}/canvasd.sock" ] || fail "no socket ${dir}/canvasd.sock"
state="$(curl -s --max-time 2 --unix-socket "${dir}/canvasd.sock" http://localhost/api/state)" || fail "daemon does not answer on ${dir}/canvasd.sock"
echo "doctor: daemon answers on ${dir}/canvasd.sock: $(printf %s "${state}" | head -c 120)"
echo "doctor: logs ${dir}/logs"
