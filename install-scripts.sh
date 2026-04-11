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

echo "[1/3] Installing devbox command ..."
cp "${SCRIPTDIR}/run-devbox.sh" /usr/local/bin/devbox
chmod +x /usr/local/bin/devbox

if [ -d "${SCRIPTDIR}/build-sso" ]; then
    echo "[2/3] Installing FreeRDP binaries ..."
    cd "${SCRIPTDIR}/build-sso" && ninja install
else
    echo "[2/3] No build-sso/ found, skipping binary install"
fi

echo "[3/3] Refreshing linker cache ..."
ldconfig

echo ""
echo "Done. Run: devbox | devbox -f | devbox myfile.rdpw"
