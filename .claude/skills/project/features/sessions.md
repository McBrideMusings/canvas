# Sessions

A session is one coding-agent run. canvasd creates it on that session's first `canvas post`, never
at `session-start`, and ends it on `session-end` or when its recorded pid is gone (30s sweep).

## Sub-features

- `start-hook` — `canvas hook session-start` prints the composed instructions and registers nothing.
- `end-hook` — `canvas hook session-end` ends a session that posted; for one that never posted it is a no-op.
- `chip` — each session shows as a chip under the title bar and on its cards.

## How to get to it (user POV)

- Claude Code runs the plugin's SessionStart and SessionEnd hooks.
- The first `canvas post` of a session makes its chip appear.

## Driving it with the CLI

Preconditions: `verify.md` Launch done, `doctor.sh` passes, env exported.

- Start hook: `echo '{"session_id":"f1","cwd":"'"$PWD"'"}' | env -u WHEEL_ENV canvas hook session-start`
  prints text beginning "Canvas is the document side of this chat." and exits 0. `/api/state` still
  has no session `f1`. `cli.log`: `hook event=session-start agent=claude-code outcome=printed session=f1`.
- First post: `CLAUDE_CODE_SESSION_ID=f1 canvas post - --format html <<< '<h1>A</h1>'`. State has
  session `f1` with `agent` `claude-code`, `cwd`, `name`, `repo` (`owner/repo` from the git
  `origin`), `startedAt`, `pid`, `machine`. Screenshot: a chip with the repo's name and count 1.
- End after a post: `echo '{"session_id":"f1"}' | env -u WHEEL_ENV canvas hook session-end`; state
  gains `endedAt` on `f1`; `daemon.log` has `POST /api/sessions/f1/end status=200`.
- End with no post (session `f2` started but never posted): exits 0, prints nothing; `daemon.log`
  and `cli.log` carry `POST /api/sessions/f2/end status=404` and `cli.log` `hook failed
  event=session-end … error="canvasd returned HTTP 404"` (expected, not a bug).

## Gotchas

- Inside Wheel (`WHEEL_ENV=1`) `session-start` prints nothing and logs `skipped=wheel`; run with `env -u WHEEL_ENV`.
- The session pid comes from `CLAUDE_PID`, else the first agent ancestor; a drive from a Claude
  Code shell therefore records that shell's pid, and a sweep ends the session when it exits.
- Hooks exit 0 on every failure, so check `cli.log`, never the exit code.
