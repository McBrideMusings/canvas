# Feature map

Each file lists one user-facing feature, how a person reaches it, how to drive it with the
`canvas` CLI plus the throwaway daemon and dev app (see [../verify.md](../verify.md)), and the log
lines and state fields the drive must produce. Add a file when a feature lands.

- [sessions.md](sessions.md) — a session exists once it first posts; `hook session-start|session-end`; the session chip.
- [posts.md](posts.md) — `canvas post`, `post --update`, `canvas card`: one card per post, the stream and the app window.
- [artifacts.md](artifacts.md) — `canvas artifact new|put|show|log|list|delete`, the Artifacts page, provenance.
- [logs.md](logs.md) — the three log files, `canvas logs --path`, rotation.

Older recipes (data push, widgets and refresh, export, snapshot, record, theme, focus, sharing
listener, upstream) sit in the checkout's untracked `.claude/skills/verify-project/SKILL.md`
when it exists; move each into its own file here when you next verify that feature.
