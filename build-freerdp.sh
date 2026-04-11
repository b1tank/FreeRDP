#!/bin/bash
set -e

# FreeRDP build script with SSO MIB + FIDO2/WebAuthn support
# Prerequisites:
#   sudo apt install libfido2-dev libcbor-dev   (or build from source if too old)
#   libsso-mib, libfido2 >= 1.13, libcbor >= 0.9
#
# Newer libcbor (0.11.0) and libfido2 (1.15.0) installed to /usr/local from source.

SRCDIR="$(cd "$(dirname "$0")" && pwd)"
BUILDDIR="${SRCDIR}/build-sso"
INSTALLDIR="/opt/freerdp-sso"

mkdir -p "$BUILDDIR"
cd "$BUILDDIR"

cmake "$SRCDIR" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$INSTALLDIR" \
    -DCMAKE_PREFIX_PATH=/usr/local \
    -DWITH_AAD=ON \
    -DWITH_SSO_MIB=ON \
    -DWITH_WEBVIEW=OFF \
    -DCHANNEL_RDPEWA=ON \
    -DCHANNEL_RDPEWA_CLIENT=ON \
    -DWITH_CLIENT_SDL3=ON

ninja -j"$(nproc)"

echo ""
echo "Build complete. To install:"
echo "  cd $BUILDDIR && sudo ninja install"
