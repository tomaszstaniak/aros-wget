#!/bin/sh
# Write Completions/wget, the definition Limpet reads for TAB after "wget".
#
#     scripts/make-completions.sh
#
# The options and their texts are the help strings of src/main.c as the
# mainline x86_64 build compiles them (scripts/build.sh v1 configure first),
# so options that are not built in are left out.
set -eu
. "$(dirname "$0")/env.sh"
R=$CT_ROOT S=$R/work/wget B=$R/build/v1-x86_64
[ -f "$B/src/config.h" ] || { echo "run scripts/build.sh v1 first" >&2; exit 1; }
mkdir -p "$R/Completions"
"${CT_TOOLCHAIN_V1:?set in local.env}/x86_64-aros-gcc" --sysroot="${CT_SDK_V1:?set in local.env}" \
  -E -P -DHAVE_CONFIG_H -DHAVE_LIBSSL -I"$B/src" -I"$S/src" -I"$B/lib" -I"$S/lib" "$S/src/main.c" |
python3 "$R/scripts/make-completions.py" "$R/Completions/wget"
wc -c < "$R/Completions/wget"
