#!/bin/bash
set -e

# Build FreeRDP with SSO MIB + FIDO2/WebAuthn + SDL3
#
# Prerequisites (Ubuntu 22.04):
#   sudo apt install libfido2-dev libcbor-dev
#   (or build libcbor >= 0.9 and libfido2 >= 1.13 from source to /usr/local)
#
# After building, run: sudo ./install-scripts.sh

SRCDIR="$(cd "$(dirname "$0")" && pwd)"
BUILDDIR="${SRCDIR}/build-sso"

mkdir -p "$BUILDDIR"
cd "$BUILDDIR"

cmake "$SRCDIR" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/opt/freerdp-sso \
    -DCMAKE_PREFIX_PATH=/usr/local \
    -DWITH_AAD=ON \
    -DWITH_SSO_MIB=ON \
    -DWITH_WEBVIEW=OFF \
    -DCHANNEL_RDPEWA=ON \
    -DCHANNEL_RDPEWA_CLIENT=ON \
    -DWITH_CLIENT_SDL3=ON

ninja -j"$(nproc)"

echo ""
echo "Build complete. Run: sudo ./install-scripts.sh"
