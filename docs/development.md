---
type: guide
updated: 2026-12-09
---

# Development

## Supported scope

| Target | Compiler and libraries | State |
|---|---|---|
| AROS x86_64 ABIv1 (mainline) | GCC 10.5, SDK of nightly 2026-12-08 with contrib (OpenSSL 4.0.1, zlib) | builds; download checks run on nightly 2026-12-08 |
| AROS x86_64 ABIv11 | GCC 10.5, SDK 2026.09 (OpenSSL 1.1.0h, zlib) | builds; download checks run on AROS One |
| AROS Raspberry Pi AArch64 ABIv1 | clang (aarch64-aros-clang), SDK of nightly 2026-12-07 with contrib (OpenSSL 4.0.1, zlib) | builds; download checks run on nightly 2026-12-07 |

## Setup and commands

Needed on the host (macOS or Linux): bash, git, curl, python3, make, and for each
target an AROS cross compiler (`x86_64-aros-gcc`) with the matching SDK, whose
`lib/` has `libssl.a`, `libcrypto.a` and `libz.a`.

```
cp local.env.example local.env      # set the paths of the targets you build
scripts/bootstrap.sh                # fetch the pinned archive, create work/wget, apply patches
scripts/build.sh v1                 # build/v1-x86_64/src/wget
scripts/build.sh abiv11             # build/abiv11-x86_64/src/wget
scripts/build.sh raspi              # build/raspi-aarch64/src/wget
```

`scripts/build.sh <abi> configure` and `... make` run one step. The script answers
three of gnulib's cross-compilation guesses (see its comments) and fails when the
program has unresolved symbols or contains a path of the build machine.

`CT_LIMPET_SDK` in `local.env` (optional) names an unpacked
[Limpet SDK](https://github.com/tomaszstaniak/limpet/releases). With it the program
asks the console whether it is a Limpet window and sets the window title during a
download; without it everything else works the same. The width of the window comes
from the console's answer to `ACTION_DISK_INFO` in both cases.

`scripts/make-completions.sh` writes `Completions/wget` from the help text of the
configured mainline build; run it after a change to the options.
`scripts/package.sh <revision>` packs the built programs into `dist/`.

Machine values belong in ignored local configuration. The versioned
[configuration example](../local.env.example) documents the selected interface;
[workflow scripts](../scripts/README.md) describe the loader contract.

## Checks

There is no automated test run on AROS. The checks used for 1.25.0, each from a
Shell on the target: `wget --version`; a file over HTTP, HTTPS and FTP compared
with the original; a 5 MB file over HTTPS; expired, wrong-host and self-signed
certificates refused and accepted with `--no-check-certificate`; `-r -l1 -np -A`;
`-N` twice; `--timeout=5` against an address that does not answer; `-O -`;
`ENV:wgetcfg` with `user_agent`; `--wait=3` with three files. Console: a download
with the bar in a Shell window narrower than 80 columns and in Limpet (window
title set and given back, TAB on options and values), and with the output
redirected to a file.
