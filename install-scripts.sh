#!/bin/bash
set -e

# Install devbox command and FreeRDP binaries
# Run: sudo ./install-scripts.sh
#
# What this does:
#   1. Copies run-devbox.sh -> /usr/local/bin/devbox
#   2. Runs ninja install from build-sso/ (if available)
#   3. Refreshes linker cache
#
# Workflow:
#   - Edit run-devbox.sh, then re-run this to update devbox command
#   - Run build-freerdp.sh first if you need to rebuild FreeRDP
#   - To pull upstream: git fetch upstream && git merge upstream/master

SCRIPTDIR="$(cd "$(dirname "$0")" && pwd)"

echo "[1/4] Installing devbox command ..."
cp "${SCRIPTDIR}/run-devbox.sh" /usr/local/bin/devbox
chmod +x /usr/local/bin/devbox

echo "[2/4] Installing desktop shortcut and icon ..."
cp "${SCRIPTDIR}/devbox.desktop" /usr/share/applications/devbox.desktop
cp "${SCRIPTDIR}/resources/FreeRDP_Icon.svg" /usr/share/icons/hicolor/scalable/apps/devbox.svg
update-desktop-database /usr/share/applications/ 2>/dev/null || true
gtk-update-icon-cache /usr/share/icons/hicolor/ 2>/dev/null || true

if [ -d "${SCRIPTDIR}/build-sso" ]; then
    echo "[3/4] Installing FreeRDP binaries ..."
    cd "${SCRIPTDIR}/build-sso" && ninja install
else
    echo "[3/4] No build-sso/ found, skipping binary install"
fi

echo "[4/4] Refreshing linker cache ..."
ldconfig

echo ""
echo "Done. Run: devbox | devbox -f | devbox myfile.rdpw"
