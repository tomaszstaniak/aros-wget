# Wget for AROS

Port of GNU Wget to AROS. This repository holds the port: the pinned upstream
source, our patches, build scripts and packaging. Nothing is built yet.

## Start here

- [Documentation](docs/README.md): installation, usage, and public guides.
- [Development](docs/development.md): contributor setup, build, and tests.

## Project boundaries

The upstream source is not edited in place: `upstreams.json` pins it, `upstream/` and
`work/` are local checkouts, and every change is a numbered patch in `patches/`.
The upstream version and the supported targets are not selected yet.
