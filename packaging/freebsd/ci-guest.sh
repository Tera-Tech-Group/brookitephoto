#!/usr/bin/env bash
# Package BrookitePhoto inside the FreeBSD CI guest.
#
# The workflow starts an x86_64 FreeBSD 15.1 VM and sets ARCH to x86_64 or aarch64.
# aarch64 is cross-compiled in that VM: rustup publishes aarch64-unknown-freebsd
# standard libraries from Rust 1.98.0, which is newer than the workspace's 1.95 pin,
# so only that leg uses 1.98.0. x86_64 stays on 1.95.0.
set -euo pipefail

if [ "$(uname -s)" != FreeBSD ]; then
  echo "error: packaging/freebsd/ci-guest.sh runs in the FreeBSD VM" >&2
  exit 2
fi

ARCH="${ARCH:-x86_64}"
case "$ARCH" in
  x86_64 | aarch64) ;;
  *)
    echo "error: ARCH must be x86_64 or aarch64, got '$ARCH'" >&2
    exit 2
    ;;
esac

# shellcheck disable=SC1091
[ ! -f "$HOME/.cargo/env" ] || . "$HOME/.cargo/env"
if ! command -v rustup >/dev/null 2>&1; then
  curl --proto '=https' --proto-redir '=https' --tlsv1.2 -fsSL https://sh.rustup.rs |
    sh -s -- -y --default-toolchain none --profile minimal
  # shellcheck disable=SC1091
  . "$HOME/.cargo/env"
fi

if [ "$ARCH" = aarch64 ]; then
  rustup toolchain install 1.98.0 --profile minimal
  rustup default 1.98.0
else
  rustup toolchain install 1.95.0 --profile minimal
  rustup default 1.95.0
fi
rustc --version

if [ -n "${LIGHTCRAFT_VERSION:-}" ]; then
  cargo xtask version set "$LIGHTCRAFT_VERSION"
fi

if [ -d craft-fonts/fonts ]; then
  CRAFT_FONTS_DIR="$(pwd)/craft-fonts"
  export CRAFT_FONTS_DIR CRAFT_FONTS_REQUIRED=1
fi

export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-4}"

if [ "$ARCH" = aarch64 ]; then
  target=aarch64-unknown-freebsd
  X=/var/tmp/craft-cross
  S=$X/sysroot
  mkdir -p "$X/db" "$X/cache" "$S"
  # shellcheck disable=SC2312
  release="$(freebsd-version -u | sed 's/-p[0-9]*$//')"
  major="${release%%.*}"
  # shellcheck disable=SC2312
  osversion="$(uname -U)"
  pkg_cross() {
    pkg -o "ABI=FreeBSD:${major}:aarch64" -o "OSVERSION=${osversion}" \
      -o "PKG_DBDIR=$X/db" -o "PKG_CACHEDIR=$X/cache" -o IGNORE_OSVERSION=yes "$@"
  }
  pkg_cross update -q
  sysroot="$(rustc --print sysroot)"
  if ! rustup target add --toolchain "${sysroot##*/}" "$target"; then
    echo "error: rustup could not add $target. Rust 1.98.0 is the first release that publishes this standard library." >&2
    exit 1
  fi

  fetch_release_file() {
    url=$1
    destination=$2
    case "$url" in
      */MANIFEST) max_time=60 ;;
      *) max_time=600 ;;
    esac
    attempt=1
    while [ "$attempt" -le 3 ]; do
      if http_code="$(curl -fL --proto '=https' --proto-redir '=https' --connect-timeout 20 --max-time "$max_time" \
        -C - -w '%{http_code}' -o "$destination.part" "$url")"; then
        mv "$destination.part" "$destination"
        return 0
      else
        curl_status=$?
      fi
      if [ "${3-}" = archived-on-404 ] && [ "$curl_status" -eq 22 ] && [ "$http_code" = 404 ]; then
        rm -f "$destination.part"
        return 4
      fi
      if [ "$attempt" -eq 3 ]; then
        echo "error: could not fetch $url after $attempt attempts" >&2
        rm -f "$destination.part"
        return 1
      fi
      sleep "$((attempt * 5))"
      attempt=$((attempt + 1))
    done
  }

  base="https://download.freebsd.org/releases/arm64/aarch64/$release"
  if fetch_release_file "$base/MANIFEST" "$X/MANIFEST" archived-on-404; then
    fetch_release_file "$base/base.txz" "$X/base.txz"
  else
    fetch_status=$?
    if [ "$fetch_status" -ne 4 ]; then
      exit "$fetch_status"
    fi
    archive="https://archive.freebsd.org/old-releases/arm64/aarch64/$release"
    if fetch_release_file "$archive/MANIFEST" "$X/MANIFEST" archived-on-404 &&
      fetch_release_file "$archive/base.txz" "$X/base.txz"; then
      :
    else
      fetch_release_file "$base/MANIFEST" "$X/MANIFEST"
      fetch_release_file "$base/base.txz" "$X/base.txz"
    fi
  fi
  expected="$(awk '$1 == "base.txz" { print $2 }' "$X/MANIFEST")"
  # sha256(1) is FreeBSD's hash tool.
  # shellcheck disable=SC2312
  actual="$(sha256 -q "$X/base.txz")"
  if [ "$expected" != "$actual" ]; then
    echo "error: arm64 base.txz does not match its MANIFEST" >&2
    exit 1
  fi
  tar -xf "$X/base.txz" -C "$S" ./lib ./usr/lib ./usr/include ./usr/libdata ./usr/share
  pkg_cross fetch -y -q -d libxkbcommon wayland libX11 libXcursor libXrandr libXi libxcb mesa-libs vulkan-loader gtk3 webkit2-gtk_41 libsoup3 fontconfig freetype2 alsa-lib xorgproto
  for package in "$X"/cache/*; do
    [ -e "$package" ] || continue
    case "$package" in
      */rust-*) continue ;;
    esac
    tar -xf "$package" -C "$S" --exclude '+*'
  done
  if [ ! -f "$S/usr/local/libdata/pkgconfig/gdk-3.0.pc" ]; then
    echo "error: aarch64 sysroot is missing gtk3" >&2
    exit 1
  fi
  for tool in cc c++; do
    printf '#!/bin/sh\nexec %s --target=%s%s --sysroot=%s -fuse-ld=lld -I%s/usr/local/include -L%s/usr/local/lib -Wl,-rpath-link,%s/usr/local/lib "$@"\n' \
      "$tool" "$target" "${release%%-*}" "$S" "$S" "$S" "$S" >"$X/$tool"
    chmod +x "$X/$tool"
  done
  cat >"$X/env" <<EOF
export CARGO_BUILD_TARGET=$target
export CARGO_TARGET_AARCH64_UNKNOWN_FREEBSD_LINKER=$X/cc
export CC_aarch64_unknown_freebsd=$X/cc
export CXX_aarch64_unknown_freebsd=$X/c++
export AR_aarch64_unknown_freebsd=/usr/bin/ar
export PKG_CONFIG_ALLOW_CROSS=1
export PKG_CONFIG_SYSROOT_DIR=$S
export PKG_CONFIG_PATH=$S/usr/local/libdata/pkgconfig:$S/usr/local/lib/pkgconfig:$S/usr/local/share/pkgconfig:$S/usr/share/pkgconfig:$S/usr/libdata/pkgconfig
export PKG_CONFIG_LIBDIR=\$PKG_CONFIG_PATH
EOF
  # shellcheck disable=SC1091
  . "$X/env"
  if [ "${CARGO_BUILD_TARGET:-}" != "$target" ]; then
    echo "error: cross env did not set CARGO_BUILD_TARGET=$target" >&2
    exit 1
  fi
  if ! pkg-config --exists gdk-3.0; then
    echo "error: pkg-config cannot resolve gdk-3.0 from the aarch64 sysroot" >&2
    exit 1
  fi
  printf 'fn main() {}\n' >"$X/std-check.rs"
  rustc --edition 2021 --target "$target" -C linker="$X/cc" -o "$X/std-check" "$X/std-check.rs"
fi

bash packaging/freebsd/package.sh
shopt -s nullglob
found=0
for archive in dist/release/*-freebsd-"$ARCH".tar.gz; do
  tar -tzf "$archive" >/dev/null
  echo "ok $archive"
  found=$((found + 1))
done
if [ "$found" -lt 1 ]; then
  echo "error: no FreeBSD $ARCH package was produced" >&2
  exit 1
fi
