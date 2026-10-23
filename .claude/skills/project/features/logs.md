# Log files

`canvas-core/src/log.rs` writes one file per process, `daemon.log`, `cli.log` and `app.log`, to
`logs/` under `CANVAS_DATA_DIR`, rotating at 5 MB and keeping three old copies.

## Sub-features

- `path` — `canvas logs --path` prints the folder.
- `format` — every line is `<UTC time> <process> <LEVEL> <message> key=value …`.
- `silent-fail` — a log line that cannot be written changes no command's output or exit code.

## How to get to it (user POV)

- A person never opens them; a session reads them through [../logs.md](../logs.md).

## Driving it with the CLI

Preconditions: `verify.md` Launch done, env exported.

- `canvas logs --path` prints `$CANVAS_DATA_DIR/logs` (`/tmp/cv-<hash>/logs` in a drive).
- After the `posts.md` drive, `bash .claude/skills/project/tools/logs.sh 10m all "$CANVAS_DATA_DIR"`
  prints `daemon`, `cli` and `app` lines, each starting with a `…Z` UTC timestamp. `app.log` has
  lines such as `app started version=…`, `event stream open`, `escape monitor installed`.
- Daemon down: after `kill` of the daemon pid, `cli.log` gains `canvasd unreachable request="…" error="Connection refused (os error 61)"`
  and `app.log` `event stream closed`.
- Tests: `cargo test -p canvas --test logs` covers the four contracts against a real daemon.

## Gotchas

- A folder set to mode 0500 leaves the hook exiting 0 and `logs --path` printing, with no new line.
- `verify-app.sh` also redirects the daemon's stdout to `$CANVAS_DATA_DIR/daemon.log`, one level above `logs/`; it holds panics, not the structured lines.
- The installed daemon's launchd agent writes stdout and stderr to `~/Library/Logs/canvasd.log`
  (only a start line); its structured lines are in the data dir's `logs/`.
