---
type: guide
updated: 2026-12-09
---

# Reproducing and saving upstream changes

`upstreams.json` pins `wget` to the GNU release archive `wget-1.25.0.tar.gz` and its
SHA-256. `scripts/bootstrap.sh` downloads it, checks the sum, unpacks it to
`upstream/wget` as a one-commit Git repository, clones that to `work/wget` and
applies `patches/wget/series` in order with `git am`. It leaves an existing
`work/wget` alone.

To change the port: edit `work/wget`, commit there with the patch header in the
message (Title, Repository, Base-Commit, Requires, Author, Date, Upstream-Status,
Scope, Problem, Solution, Validation, Removal), then run
`scripts/save-patches.sh wget`. It refuses uncommitted changes and rewrites the
numbered patches and `series` from the commits after the pin.

To check reproduction: clone `upstream/wget` elsewhere, apply the series with
`git am` and compare the tree with `work/wget`.

Sources are configured in `upstreams.json`; changes and their rationale are kept in
`patches/`. An empty series represents the unchanged pin. Preserve local work and Git
history before recreating checkouts. Do not infer safety from a clean tree alone.
