---
name: project
description: "Canvas: how to verify it works (a throwaway canvasd plus the dev Canvas.app, driven through the canvas CLI and the daemon's Unix socket), where its logs live (daemon.log, cli.log and app.log in the data dir's logs/ folder, on this Mac only) and how to fetch them, and how swarm workers build it. Read before declaring a change verified, before diagnosing anything that happened while it ran, and before the first build in a swarm worktree."
---

# Canvas

- **Verify** — read [verify.md](verify.md) before reporting any change works.
- **Logs** — read [logs.md](logs.md) when something happened while it ran: in the app, the
  daemon or a hook, at a time. It fetches the lines itself; never ask the user to paste them.
- **Swarm** — read [swarm.md](swarm.md) before the first build or test in a swarm worktree.

Scripts the sections call live in [tools/](tools/).
