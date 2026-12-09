#!/bin/bash
# Configure and build work/wget for one ABI: build/<abi>-x86_64/src/wget.
#   scripts/build.sh v1|abiv11 [configure|make]     (default: both steps)
#   v1      mainline AROS (ABIv1) x86_64: CT_TOOLCHAIN_V1, CT_SDK_V1
#   abiv11  AROS ABIv11 x86_64:           CT_TOOLCHAIN_ABIV11, CT_SDK_ABIV11
# One toolchain, SDK and build directory per ABI; binaries do not cross ABIs.
set -euo pipefail
. "$(dirname "$0")/env.sh"
ABI=${1:?v1 or abiv11}; STEP=${2:-all}
case $ABI in
  v1)     TC=${CT_TOOLCHAIN_V1:?set in local.env} SDK=${CT_SDK_V1:?set in local.env} ;;
  abiv11) TC=${CT_TOOLCHAIN_ABIV11:?set in local.env} SDK=${CT_SDK_ABIV11:?set in local.env} ;;
  *) echo "unknown ABI \"$ABI\": v1 or abiv11" >&2; exit 2 ;;
esac
R=$CT_ROOT S=$R/work/wget B=$R/build/$ABI-x86_64
mkdir -p "$B"
# Paths of this machine must not end up in the program.
PMAP="-ffile-prefix-map=$R=/wget -ffile-prefix-map=$SDK=/sdk -ffile-prefix-map=$TC=/toolchain"
# posixc strptime() knows only numeric conversions (no %a, %b, %T), so the dates
# of HTTP headers are not parsed: ac_cv_func_strptime=no builds gnulib's.
# select() is a macro of <defines/bsdsocket.h> for WaitSelect(); gnulib's
# replacements (they test descriptors with dup2(), which does not know sockets
# on ABIv11) are switched off by answering its cross-compilation guesses.
if [ "$STEP" != make ]; then
  cd "$B"
  "$S/configure" --host=x86_64-aros --build="$("$S/build-aux/config.guess")" \
    --prefix=/wget --sysconfdir=/wget/etc \
    CC="$TC/x86_64-aros-gcc --sysroot=$SDK" AR="$TC/x86_64-aros-ar" RANLIB="$TC/x86_64-aros-ranlib" \
    CFLAGS="-O2 -Wall -Werror=implicit-function-declaration $PMAP" \
    PKG_CONFIG=false \
    ac_cv_func_strptime=no \
    gl_cv_func_select_supports0=yes gl_cv_func_select_detects_ebadf=yes \
    gl_cv_func_pselect_detects_ebadf=yes \
    OPENSSL_CFLAGS=" " OPENSSL_LIBS="-lssl -lcrypto" ZLIB_CFLAGS=" " ZLIB_LIBS="-lz" \
    --with-ssl=openssl --with-zlib \
    --disable-nls --disable-iri --disable-pcre --disable-pcre2 --disable-threads \
    --disable-opie --disable-ntlm --disable-ipv6 --disable-rpath \
    --without-libpsl --without-metalink --without-libuuid --without-cares
fi
if [ "$STEP" != configure ]; then
  # src/version.c records the compile and link commands for "wget --version":
  # generate it first and write this machine's paths as fixed names.
  make -C "$B/lib" -j8
  make -C "$B/src" version.c
  sed -i.orig -e "s|$TC/||g" -e "s|$TC|/toolchain|g" -e "s|$SDK|/sdk|g" -e "s|$R|/wget|g" "$B/src/version.c"
  rm -f "$B/src/version.c.orig"
  make -C "$B" -j8
  if strings "$B/src/wget" | grep -F -e "$TC" -e "$SDK" -e "$R" -e "$HOME"; then
    echo "host paths in the program" >&2; exit 1
  fi
  # collect-aros can exit 0 with unresolved symbols left; check ourselves.
  undef=$("$TC/x86_64-aros-nm" -u "$B/src/wget" | grep -v ' w ' || true)
  if [ -n "$undef" ]; then echo "unresolved symbols:"; echo "$undef"; exit 1; fi
  ls -l "$B/src/wget"
fi
