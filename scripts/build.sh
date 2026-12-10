#!/bin/bash
# Configure and build work/wget for one ABI: build/<abi>-x86_64/src/wget.
#   scripts/build.sh v1|abiv11|raspi [configure|make]     (default: both steps)
#   v1      mainline AROS (ABIv1) x86_64: CT_TOOLCHAIN_V1, CT_SDK_V1
#   abiv11  AROS ABIv11 x86_64:           CT_TOOLCHAIN_ABIV11, CT_SDK_ABIV11
#   raspi   Raspberry Pi AArch64 ABIv1:   CT_TOOLCHAIN_RASPI (bin directory with
#           aarch64-aros-clang), CT_SDK_RASPI
# One toolchain, SDK and build directory per ABI; binaries do not cross ABIs.
set -euo pipefail
. "$(dirname "$0")/env.sh"
ABI=${1:?v1, abiv11 or raspi}; STEP=${2:-all}
ARCH=x86_64 CCNAME=gcc XCFLAGS=
case $ABI in
  v1)     TC=${CT_TOOLCHAIN_V1:?set in local.env} SDK=${CT_SDK_V1:?set in local.env} ;;
  abiv11) TC=${CT_TOOLCHAIN_ABIV11:?set in local.env} SDK=${CT_SDK_ABIV11:?set in local.env} ;;
  raspi)  TC=${CT_TOOLCHAIN_RASPI:?set in local.env} SDK=${CT_SDK_RASPI:?set in local.env}
          ARCH=aarch64 CCNAME=clang
          # Plain char signed as on x86; no native TLS (the Pi loader refuses it).
          XCFLAGS="-fsigned-char -femulated-tls"
          export RPI_SDK=$SDK ;;
  *) echo "unknown ABI \"$ABI\": v1, abiv11 or raspi" >&2; exit 2 ;;
esac
R=$CT_ROOT S=$R/work/wget B=$R/build/$ABI-$ARCH
mkdir -p "$B"
# Paths of this machine must not end up in the program.
PMAP="-ffile-prefix-map=$R=/wget -ffile-prefix-map=$SDK=/sdk -ffile-prefix-map=$TC=/toolchain"
# Limpet SDK (optional): its two source files are built for the target; with
# them the program asks the console whether it is a Limpet window and shows
# the state of the download in its title.
LIMPET_CPP= LIMPET_LIB=
if [ -n "${CT_LIMPET_SDK-}" ]; then
  PMAP="$PMAP -ffile-prefix-map=$CT_LIMPET_SDK=/limpet-sdk"
  LIMPET_CPP="-DWITH_LIMPET -I$CT_LIMPET_SDK/include" LIMPET_LIB="$B/liblimpet.a"
  for f in limpet_query limpet_format; do
    "$TC/$ARCH-aros-$CCNAME" --sysroot="$SDK" -O2 -Wall $XCFLAGS $PMAP -I"$CT_LIMPET_SDK/include" \
      -c "$CT_LIMPET_SDK/src/$f.c" -o "$B/$f.o"
  done
  rm -f "$LIMPET_LIB"; "$TC/$ARCH-aros-ar" rcs "$LIMPET_LIB" "$B/limpet_query.o" "$B/limpet_format.o"
fi
# posixc strptime() knows only numeric conversions (no %a, %b, %T), so the dates
# of HTTP headers are not parsed: ac_cv_func_strptime=no builds gnulib's.
# select() is a macro of <defines/bsdsocket.h> for WaitSelect(); gnulib's
# replacements (they test descriptors with dup2(), which does not know sockets
# on ABIv11) are switched off by answering its cross-compilation guesses.
if [ "$STEP" != make ]; then
  cd "$B"
  "$S/configure" --host=$ARCH-aros --build="$("$S/build-aux/config.guess")" \
    --prefix=/wget --sysconfdir=/wget/etc \
    CC="$TC/$ARCH-aros-$CCNAME --sysroot=$SDK" AR="$TC/$ARCH-aros-ar" RANLIB="$TC/$ARCH-aros-ranlib" \
    CFLAGS="-O2 -Wall -Werror=implicit-function-declaration $XCFLAGS $PMAP" \
    CPPFLAGS="$LIMPET_CPP" \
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
  sed -i.orig -e "s|$TC/||g" -e "s|$TC|/toolchain|g" -e "s|$SDK|/sdk|g" -e "s|$R|/wget|g" \
    ${CT_LIMPET_SDK:+-e "s|$CT_LIMPET_SDK|/limpet-sdk|g"} "$B/src/version.c"
  rm -f "$B/src/version.c.orig"
  make -C "$B" -j8 LIBS="$(sed -n 's/^LIBS = //p' "$B/src/Makefile") $LIMPET_LIB"
  if strings "$B/src/wget" | grep -F -e "$TC" -e "$SDK" -e "$R" -e "$HOME" ${CT_LIMPET_SDK:+-e "$CT_LIMPET_SDK"}; then
    echo "host paths in the program" >&2; exit 1
  fi
  # collect-aros can exit 0 with unresolved symbols left; check ourselves.
  syms=$("$TC/$ARCH-aros-nm" -u "$B/src/wget")
  undef=$(printf '%s\n' "$syms" | grep -v ' w ' || true)
  if [ -n "$undef" ]; then echo "unresolved symbols:"; echo "$undef"; exit 1; fi
  ls -l "$B/src/wget"
fi
