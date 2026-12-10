#!/bin/bash
# Pack the built programs into dist/: one archive per target, named
# Wget-<version>-r<revision>-aros-<arch>-<abi>-<platform>.zip, with SHA256SUMS.
#
#     scripts/package.sh <revision>
#
# Build every target first (scripts/build.sh). An archive that exists is never
# replaced: a rebuild gets the next revision.
set -euo pipefail
. "$(dirname "$0")/env.sh"
REV=${1:?revision number, for example 3}
R=$CT_ROOT VERSION=1.25.0 DATE=$(date +%Y-%m-%d)
mkdir -p "$R/dist"
for t in v1-x86_64=x86_64-abiv1-pc abiv11-x86_64=x86_64-abiv11-pc raspi-aarch64=aarch64-abiv1-raspi; do
  build=${t%%=*} suffix=${t#*=}
  prog="$R/build/$build/src/wget"
  [ -f "$prog" ] || { echo "missing $prog: run scripts/build.sh" >&2; exit 1; }
  zip="$R/dist/Wget-$VERSION-r$REV-aros-$suffix.zip"
  [ ! -e "$zip" ] || { echo "$zip exists: use the next revision" >&2; exit 1; }
  tmp=$(mktemp -d)
  mkdir -p "$tmp/Wget/Completions"
  cp "$prog" "$tmp/Wget/wget"
  for f in COPYING; do cp "$R/work/wget/$f" "$tmp/Wget/"; done
  # notice of the OpenSSL built into the program: the SDK of ABIv11
  # distributions has OpenSSL 1.1.0h, mainline and the Pi have 4.0.1
  mkdir -p "$tmp/Wget/Licenses"
  case $build in
    abiv11-*) cp "$R/packaging/licenses/OpenSSL-1.1.0h.txt" "$tmp/Wget/Licenses/" ;;
    *)        cp "$R/packaging/licenses/OpenSSL-4.0.1.txt" "$tmp/Wget/Licenses/" ;;
  esac
  cp "$R/Completions/wget" "$tmp/Wget/Completions/"
  sed -e "s/@REV@/$REV/" -e "s/@DATE@/$DATE/" "$R/packaging/ReadMe.txt" > "$tmp/Wget/ReadMe.txt"
  if grep -r -l -F -e "$HOME" -e "$R" "$tmp" >/dev/null; then
    echo "host paths in the archive contents" >&2; rm -rf "$tmp"; exit 1
  fi
  (cd "$tmp" && zip -q -r -X "$zip" Wget)
  rm -rf "$tmp"
  (cd "$R/dist" && shasum -a 256 "$(basename "$zip")" >> SHA256SUMS)
  echo "$zip"
done
