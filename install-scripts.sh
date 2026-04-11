#!/bin/bash
set -e

# Install FreeRDP run script as 'devbox' command system-wide
# Run: sudo ./install-scripts.sh

SCRIPTDIR="$(cd "$(dirname "$0")" && pwd)"
BINDIR="/usr/local/bin"

echo "Installing devbox command to ${BINDIR}/devbox ..."
cp "${SCRIPTDIR}/run-devbox.sh" "${BINDIR}/devbox"
chmod +x "${BINDIR}/devbox"

# Also install FreeRDP binaries if build is available
if [ -d "${SCRIPTDIR}/build-sso" ]; then
    echo "Installing FreeRDP from build-sso ..."
    cd "${SCRIPTDIR}/build-sso"
    ninja install
fi

# Refresh linker cache for /usr/local/lib
ldconfig

echo ""
echo "Done. You can now run:"
echo "  devbox                  # maximized window (default)"
echo "  devbox --fullscreen     # true fullscreen"
echo "  devbox myfile.rdpw      # custom rdp file"
