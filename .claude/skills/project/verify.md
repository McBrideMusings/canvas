# Verify Canvas

Canvas is a daemon (`canvas daemon`, axum on a Unix socket, no TCP port), a CLI (`canvas`, the
same binary), a Tauri app (Canvas.app, the only viewer) and a plain-JS viewer the daemon serves
to it. Primary surface: the `canvas` CLI and the daemon's HTTP API over the socket, then a
screenshot of the app window. The code is both a live app and a Rust workspace, so this page
uses the feature-map template and also lists the test suite.

A passing `cargo test` or a clean build is not verification. A card is verified when `/api/state`
holds it, the log lines below exist, and a screenshot of the app window shows it.

## Launch

Never touch the installed daemon (launchd agent `com.piercemakes.canvasd`), `~/.local/bin/canvas`
or `/Applications/Canvas.app`. Drive a throwaway pair in this checkout's own folder:

```sh
bash scripts/verify-app.sh start      # builds canvas and the dev app, starts both; prints pids, folder, socket
eval "$(bash scripts/verify-app.sh env)"   # exports CANVAS_DATA_DIR, CANVAS_SOCKET, and puts this build's canvas first on PATH
```

The folder is `/tmp/cv-<8 hex hashed from the checkout's path>` (`bash scripts/verify-app.sh dir`
prints it; `CANVAS_VERIFY_DIR` overrides). Each checkout and worktree gets its own, so two verify
at once. In a worktree run the script from that worktree, never `admin` (it runs the main
checkout's tree). Under Wheel (`WHEEL_ENV=1`) run hook commands as `env -u WHEEL_ENV canvas hook …`
or `session-start` and `prompt` print nothing and log `skipped=wheel`.

## Doctor

```sh
bash .claude/skills/project/tools/doctor.sh
```

Read-only: the recorded daemon and app pids are alive, the socket exists and `/api/state`
answers. Run it before the first drive and after any failed one. A fresh instance answers
`{"sessions":[],"cards":[],"artifacts":[]}`.

## Drive

With the env from Launch exported (curl needs `--unix-socket`; put loops in a `bash <script>`):

```sh
echo '{"session_id":"v1","cwd":"'"$PWD"'"}' | canvas hook session-start     # prints the composed instructions
CLAUDE_CODE_SESSION_ID=v1 canvas post - --format html <<< '<h1>drive</h1>'  # prints {"card_id":…,"images":[],"targets":[],"hints":[]}
curl -s --unix-socket "$CANVAS_SOCKET" http://localhost/api/state           # the state query
bash scripts/verify-app.sh shot /private/tmp/claude/canvas/<name>.png       # the app's "Canvas" window, no focus taken
bash scripts/verify-app.sh eval <js|-> [settings]                           # run JS in the main (or Settings) window
bash scripts/seed.sh "$CANVAS_SOCKET"                                       # the fixed five-session fixture
```

`canvas post` fails loudly (stderr line, non-zero exit) on any error. Hooks exit 0 on any failure by
design, so a hook check reads its output and `cli.log`, never its exit code. Feature recipes are in
[features/](features/README.md). The long recipe set for every older feature is in the
checkout's untracked `.claude/skills/verify-project/SKILL.md` when it exists.

## Evidence

- The state query's JSON: the card's `id`, `sessionId`, `at` and `html`, the session's `repo`
  and `pid`.
- The screenshot, looked at (a `screenshot-checker` agent returns words, or read the PNG yourself).
  Name the absolute path in the report. States: empty ("No posts yet…"), populated, and
  disconnected (kill the daemon pid, wait 3s: banner "Reconnecting to canvasd…").
- The log lines the feature names, read back with [logs.md](logs.md).
- For a side effect, the file itself: `$CANVAS_DATA_DIR/stream.jsonl`, `artifacts.json`,
  `media/`, `artifact-log.jsonl`.

## Logs and state

- Log directory: `canvas logs --path` (with the env exported it prints `$CANVAS_DATA_DIR/logs`).
- State: the curl on `/api/state` above. Gap against the observability checklist: no `canvas`
  subcommand prints it (the CLI has `card`, `artifact list|show`, `theme`, `artifact pane`, but
  no whole-state command), so a program reads the socket with curl.
- Each drive ends by reading both back: the state JSON, then
  `bash .claude/skills/project/tools/logs.sh 10m all "$CANVAS_DATA_DIR"`.
  Every line is `<UTC time> <daemon|cli|app> <INFO|WARN|ERROR> <message> key=value …`.

## Tests

```sh
cargo fmt --all -- --check && cargo test --workspace && cargo check --manifest-path app/src-tauri/Cargo.toml
```

This is `admin test`. The `cli` crate's `tests/*.rs` start a real daemon on their own socket.
In a swarm worker run it through `swarm heavy` (see [swarm.md](swarm.md)). Tests prove what their
authors thought of; the drive above proves the surface.

## Cleanup

```sh
bash scripts/verify-app.sh stop       # kills exactly the two pids start recorded
```

It leaves `$CANVAS_DATA_DIR` (logs, `stream.jsonl`) and any PNG under
`/private/tmp/claude/canvas/` in place; the next `start` recreates the folder. Never `pkill canvas`:
the person's own daemon matches. `admin kill` only matches `target/debug/canvas daemon`, the
foreground `admin dev canvas`; use the recorded pid instead.

## Not verification

- `cargo build`, `cargo test` or `cargo check` alone.
- A clean `git status`, or reading the diff.
- A `canvas post` that printed a card id with no screenshot: the daemon holds it, the viewer may
  not render it.
- A `canvas hook` run that exited 0: it exits 0 whether it worked or not.
- The installed daemon answering: it is the person's, and may run an older build.
- A viewer change judged from `viewer/` source without the app window; the dev app's `viewer/`
  is served by the daemon you started, so rebuild and restart before looking.

## Not possible yet

- A release-only path (`daemon install`, the bundled `canvas` resource, `integration installed`
  lines, the relaunch banner) only runs from a bundled build, which needs `admin deploy` and the
  person's signing identity. A debug drive cannot reach it.
- `canvas record` needs the Screen Recording grant for the terminal's app; without it the command
  exits 1 with one stderr line.
