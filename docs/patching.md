---
type: guide
updated: 2026-12-09
---

# Reproducing and saving upstream changes

No upstream is pinned yet: there is no `upstreams.json` and no patch series. The
bootstrap, save and reproduction tools are not implemented.

Sources are configured in `upstreams.json`; changes and their rationale are kept in
`patches/`. An empty series represents the unchanged pin. Preserve local work and Git
history before recreating checkouts. Do not infer safety from a clean tree alone.

Published instructions and patch verification summaries must stand on their own.
Private run reports and screenshots belong in private `<workspace>/docs/` outside repository Git; do not link to them
as a prerequisite for reproducing this project from a public clone.
