# Posts

A post is one card in the stream: HTML, Markdown or text an agent posts on purpose with `canvas
post`. canvasd keeps the newest 500 and appends each to `stream.jsonl`.

## Sub-features

- `create` — `canvas post <file|->` makes a new card.
- `update` — `canvas post --update <card_id>` replaces the card in place, keeping id and `at`.
- `read` — `canvas card <card_id>` prints the card as JSON.
- `render` — Canvas.app shows the card in a sandboxed iframe.

## How to get to it (user POV)

- An agent runs `canvas post` in a Bash tool call; the card appears in the Timeline.
- A `canvas-post://<card_id>` link opens the card; its menu has "Copy post link".

## Driving it with the CLI and the app window

Preconditions: `verify.md` Launch done, `doctor.sh` passes, env exported, session `f1` from `sessions.md`.

- Create: `CLAUDE_CODE_SESSION_ID=f1 canvas post - --format html <<< '<h1>A</h1>'` prints
  `{"card_id":"<uuid>","images":[],"targets":[],"hints":[]}`. State `cards` gains `{id, sessionId, at, html}`.
  `daemon.log` and `cli.log` both have `POST /api/posts status=200 ms=N`. Screenshot via
  `bash scripts/verify-app.sh shot <png>`: a card headed with the session name and repo, `12s ago`, the heading.
- Update: `canvas post --update <card_id> - --format html <<< '<h1>A2</h1>'` prints the same
  `card_id`; the card now has `updatedAt`; `daemon.log` has `card updated id=<id> at=… updated_at=…`
  beside `PUT /api/cards/<id> status=200`; the card moves to the top of the Timeline.
- Read: `canvas card <card_id>` prints the card JSON and logs `GET /api/cards/<id> status=200`.
  An unknown id exits 1 with `canvasd returned HTTP 404 (no card with that id)`; both logs have
  `GET /api/cards/nope status=404`.
- Failure path: `canvas post` with no `CLAUDE_CODE_SESSION_ID` exits non-zero with one stderr line.
- Disconnected: `kill "$(cat $CANVAS_DATA_DIR/daemon.pid)"`, wait 3s, shoot: banner "Reconnecting to
  canvasd…" and `app.log` `event stream closed`; restart the daemon from `$CANVAS_DATA_DIR/bin/canvas
  daemon` with the env, record its new pid in `daemon.pid`, shoot again: banner gone.

## Gotchas

- `post` prints a card id once the daemon holds the card; only the screenshot shows it rendered.
- A card with a local image or video goes through `POST /api/media` first (`media stored` in `daemon.log`).
- A post whose HTML would freeze WebKit is refused (400, `card refused`).
- `shot` needs a Canvas window on screen; it takes no focus.
