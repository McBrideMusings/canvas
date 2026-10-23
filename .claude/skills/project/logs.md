# Canvas logs

Canvas runs only on the person's Mac: one daemon, the CLI and hooks Claude Code and Codex start,
and Canvas.app. Its logs stay on that Mac, in files. Nothing ships to Loki, so there is no
`logcli` query and no `device` label: this is the exception the observability standard allows for
an app that never leaves the machine it is developed on. The one machine is `Pierces-MacBook-Pro`
(each session and artifact record carries it as `machine`).

Line format, from `canvas-core/src/log.rs`: `<UTC time> <daemon|cli|app> <INFO|WARN|ERROR> <message> key=value …`,
timestamps like `2026-10-23T18:26:58.028Z`.

## Fetch command

```sh
bash .claude/skills/project/tools/logs.sh <since> [daemon|cli|app|all] [data-dir] [grep-pattern]
```

`<since>` is `90m`, `2h`, `1d` or an ISO UTC prefix (`2026-10-23T18:00`). It reads the live file and
the rotated copies, keeps lines at or after that UTC time and prints them oldest first. Without a
`data-dir` it reads `CANVAS_DATA_DIR`, else the installed Canvas's folder. Examples, runnable as written
from the repo root:

```sh
bash .claude/skills/project/tools/logs.sh 2h all "" 'WARN|ERROR'     # the installed Canvas, last 2 hours
bash .claude/skills/project/tools/logs.sh 30m daemon "" 'card|session' # daemon lines about cards and sessions
```

Read the person's "just now" as 15 minutes, "earlier" as 2 hours, "last night" as 12 hours, "today"
as the hours since local midnight. Say the window in UTC beside the local time (`18:26 UTC
(2:26pm EDT)`), and widen once (4x) before saying nothing was found. The folder itself:
`canvas logs --path` (it follows `CANVAS_DATA_DIR`).

## Runtimes

### The installed Canvas on this Mac (production)

- **Where:** `~/Library/Application Support/canvas/logs/` holds `daemon.log` (the launchd agent
  `com.piercemakes.canvasd`), `cli.log` (every `canvas` command and hook, any caller) and `app.log`
  (`/Applications/Canvas.app`). The launchd agent's own stdout and stderr go to `~/Library/Logs/canvasd.log`,
  which holds only the `canvasd listening on …` start lines; a panic would land there.
- **How they get there:** `canvas_core::log::init` names the process and `log::{info,warn,error}` append to the file;
  canvasd logs every request through the axum middleware in `canvasd/src/lib.rs`; the CLI logs each
  call to canvasd in `canvas_core::unix_http::call` and each hook outcome in `cli/src/main.rs`; the
  app logs bridge, event-stream, daemon-install and integration lines. A write failure is swallowed.
  A process rotates only while it holds `<name>.log.lock`, so a busy file may briefly pass 5 MB.
- **Offline or asleep:** nothing is lost or queued; the files are on disk. A daemon that is down
  leaves `cli.log` with `canvasd unreachable … error="Connection refused (os error 61)"` and `app.log`
  with `event stream closed`.
- **Retention:** 5 MB per file, the live file plus three rotated copies (`daemon.log.1` to `.3`),
  so about 20 MB per process. `daemon.log` fills in days, `app.log` in weeks; "two weeks ago" is
  usually gone, so say "rotated out" when the oldest line is newer than the window.

### A drive or dev run (throwaway)

- **Where:** `$CANVAS_DATA_DIR/logs/` in the folder `bash scripts/verify-app.sh dir` prints
  (`/tmp/cv-<8 hex>`). Fetch with the same script and that folder as `data-dir`:
  `bash .claude/skills/project/tools/logs.sh 10m all "$(bash scripts/verify-app.sh dir)"`.
  `admin dev canvas` (foreground daemon on the real socket) writes to the installed folder.
- **Retention:** until the next `verify-app.sh start`, which deletes the folder.

### Hooks inside Claude Code and Codex

They run the installed `~/.local/bin/canvas`, so their lines are in the installed `cli.log`
(`hook event=session-start|prompt|session-end agent=… outcome=… session=<id>`; a prompt hook
adds `triggers`, `posted`, `transcript`). Filter by session: `… all "" 'session=<id>'`.

### The Canvas viewer in a browser

A browser tab on the sharing listener runs `viewer/app.js` outside the app, so it writes no
`app.log`. When a listener is configured, read the browser console with `weblogs query --tab <id>`;
console lines from the viewer carry no fixed prefix (gap: none is set). The listener's own lines are
in `daemon.log`: `listener started`, `listener refused`, `listener not started`.

## Devices and hosts

"my laptop", "the Mac", "Canvas" all mean this one Mac. A forwarded post from another machine names
that machine in `machine`; Canvas ships no logs from it. Sharing hub and upstream lines
(`upstream connected`, `upstream lost`, `post forwarded`, `post forward failed`) are in the
sending and receiving machines' own `daemon.log`; fetch each from its own Mac.

## From a line to a fix

1. Reproduce with the matching drive in [features/](features/README.md): the request lines name
   the route and status (`GET /api/cards/<id> status=404`), the state query (`curl --unix-socket`
   on `/api/state`) shows what the daemon holds, and a screenshot shows what the app drew.
2. Then `diagnose`, an `implement` pass, and ship: `admin deploy` (restarts the daemon and empties
   the in-memory stream) after the person says go.

## Gaps

- Production logs are not off the device: there is no shipper, so a session reads them only on this Mac.
- The viewer's browser console has no log prefix.
