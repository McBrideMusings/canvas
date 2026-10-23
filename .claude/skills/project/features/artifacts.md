# Artifacts

An artifact is a web page canvasd keeps until someone deletes it: an owned folder under
`artifacts/<id>/` in the data dir, or a link to a folder or `.html` file the person owns.

## Sub-features

- `new` — `canvas artifact new [--title t] [--link <path>]`.
- `put` — `canvas artifact put <id> <file|dir>` copies files in and stamps `updatedAt`.
- `show-list` — `canvas artifact show <id>`, `list`.
- `provenance` — `canvas artifact log <id>` prints who created and changed it.
- `pane` — the Artifacts page in the app lists artifacts and shows one in a frame.

## How to get to it (user POV)

- An agent runs `canvas artifact new`, then writes or `put`s files.
- The person opens the Timeline | Artifacts switch in the title bar.

## Driving it with the CLI

Preconditions: `verify.md` Launch done, `doctor.sh` passes, env exported, an `index.html` at `/tmp/cv-art/index.html`.

- New: `canvas artifact new --title drive` prints `{"id":"art-<10 hex>","kind":"owned","path":"$CANVAS_DATA_DIR/artifacts/art-…",…}`.
  `daemon.log`: `artifact created id=art-… kind=owned path=… widget=false refresh=none`.
- Put: `canvas artifact put <id> /tmp/cv-art/index.html` prints the record; `show <id>` now has
  `"entry":"index.html"` and a newer `updatedAt`. `daemon.log`: `artifact put id=… source=… files=1`.
- Provenance: `canvas artifact log <id>` prints a JSON array with a `create` and a `put` entry, each
  with `at`, `sessionId`, `agent`, `pid`.
- Unknown id: `canvas artifact show art-nope` exits 1, `canvasd returned HTTP 404 (no artifact with that id)`;
  `daemon.log` `GET /api/artifacts/art-nope status=404 … error="no artifact with that id"`.
- Page: open the Artifacts page with `bash scripts/verify-app.sh eval - <<< "<click the Artifacts tab>"`
  (or `canvas focus <art-id>`, which switches every viewer and rings the frame), then `shot`; the row
  shows the title and the frame shows the page.

## Gotchas

- Delete artifacts you created (`canvas artifact delete <id>`) in a shared data dir; in the throwaway
  folder the next `start` removes them.
- A watched change within one burst may log `artifact files unchanged since last stamp` after a
  `put`: the `put` already stamped it, so no second reload (expected).
- A linked artifact is never written by canvasd; `put` on it is refused.
