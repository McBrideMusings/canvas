# Canvas swarm

Read `skills/ref-cells/rust/swarm.md` first (swarm sets `CARGO_TARGET_DIR` to a per-worktree clone
of the main `target/` and turns rust-analyzer off). Canvas has two Cargo workspaces, the root and
`app/src-tauri`; both build into that one target folder, under different binary names (`canvas`,
`app`).

## Heavy commands

Run each through `"$HOME/.claude/skills/swarm/swarm" heavy -- <command>`:

- `cargo build …`, `cargo test …`, `cargo clippy …`, `cargo check …` in either workspace.
- The full suite, the two commands `admin test` runs: `cargo test --workspace` and
  `cargo check --manifest-path app/src-tauri/Cargo.toml`.
- `bash scripts/verify-app.sh start` (builds both workspaces, copies the binaries out, opens a window).
- `bash scripts/seed.sh`, `bash scripts/readme-shots.sh`, `bash scripts/clip-demo.sh`: each writes a
  fixed `/tmp/canvas-*` folder, so the lock also keeps two from colliding.
- `canvas record --window app …`: it records the frontmost matching window, which may be another
  worker's dev app.
- `cargo tauri build …` (release bundles; a worker never needs one).

## The cheap check

`cargo fmt --all -- --check` needs no lock. For "does it compile" run
`swarm heavy -- cargo check -p <crate>` (`canvas-core`, `canvasd`, `canvas`) once per round of edits.
Run the full suite once before review, not after each file.

## Shared caches

`CARGO_TARGET_DIR` (set by swarm; `swarm check` prints it as `/Users/pierce/.worktrees/canvas/<bead-id>/target`)
is cloned from the main checkout, so dependencies start built. No `swarm.env` line is needed. Never
`cargo clean`: it empties the worker's own target and the next build starts cold.

## Per-worker resources

- **Throwaway daemon and dev app.** `bash scripts/verify-app.sh start` puts each checkout in its own
  `/tmp/cv-<hash of the checkout path>`: socket, data dir, logs, debug folder and `bin/` copies of
  `canvas` and `app`. A worktree has its own path, so its own folder and socket; no `$SWARM_WORKER`
  derivation is needed. Run the script from the worktree, then `eval "$(bash scripts/verify-app.sh env)"`
  so `canvas` is the worktree's build. Always `bash scripts/verify-app.sh stop` before the pass
  ends, and confirm the two recorded pids are gone.
- **Tests** start their own daemon on a socket in a temp dir; they do not use the live socket.
- **Shared, so leave alone:** the dev app's localStorage (`~/Library/WebKit/app`) is one store for
  every checkout's dev app, so set the theme through `canvas theme light|dark` in your own verify
  env and never assume it. The window's screen position is shared too; set `CANVAS_DEBUG_WINDOW=x,y`
  to move one worker's window.
- **Never touch:** the live socket in `~/Library/Application Support/canvas`, the launchd agent
  `com.piercemakes.canvasd`, `~/.local/bin/canvas`, `/Applications/Canvas.app`.

## Queues and project tools

- `bash scripts/verify-app.sh <start|shot|eval|env|dir|stop>` is the per-worker verify harness;
  `.claude/skills/project/tools/doctor.sh` checks it is up; `tools/logs.sh` reads its logs.
- `admin test` and `admin verify-app` exist, but in a worktree `admin` runs the main checkout's tree:
  call the underlying `cargo` and `bash scripts/…` commands from the worktree instead. Never run
  `admin dev`, `service`, `deploy` or `kill` in a worker; they touch the person's running Canvas.

## Slot cap

None set (the lead's default of 3). Each verify opens a dev Canvas.app window, so a worker takes no
focus and uses `shot` and `eval`, never a click.
