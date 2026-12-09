# Wget for AROS

GNU Wget 1.25.0 for AROS: downloads files over HTTP, HTTPS and FTP from the Shell.
This repository holds the port: the pinned GNU release, our patches and the build
scripts. Programs are built for AROS x86_64 ABIv1 (mainline), AROS x86_64 ABIv11 and the
Raspberry Pi (AArch64 ABIv1); the Raspberry Pi program has not been run yet.

## Start here

- [Documentation](docs/README.md): use on AROS and what differs from Wget elsewhere.
- [Development](docs/development.md): build from a clean clone.
- [Patching](docs/patching.md): the pinned source and the patch series.

## Project boundaries

The GNU source is not edited in place: `upstreams.json` pins the release archive by
its SHA-256, `upstream/` and `work/` are local checkouts, and every change is a
numbered patch in `patches/wget/`. The AROS changes start from retrofaza's Wget
1.20.3 port for ABIv11 (github.com/retrofaza/contrib, branch `wget-1.20.3`).

Wget is free software under the GNU General Public License version 3 or later.
