#!/bin/bash
# Launch FreeRDP connection to Dev Box via AVD
# Uses SSO MIB for authentication + FIDO2/WebAuthn passthrough
#
# Usage:
#   ./run-devbox.sh                    # maximized window (default)
#   ./run-devbox.sh -f                 # true fullscreen
#   ./run-devbox.sh myfile.rdpw        # custom rdp file
#   ./run-devbox.sh -f myfile.rdpw

SCRIPTDIR="$(cd "$(dirname "$0")" && pwd)"
INSTALLDIR="/opt/freerdp-sso"
RDPFILE_DEFAULT="${HOME}/FreeRDP/dbvscode.rdpw"

# Parse options
FULLSCREEN=0
RDPFILE=""
EXTRA_ARGS=()
for arg in "$@"; do
    case "$arg" in
        --fullscreen|-f) FULLSCREEN=1 ;;
        *.rdp|*.rdpw)     RDPFILE="$arg" ;;
        *)                EXTRA_ARGS+=("$arg") ;;
    esac
done
RDPFILE="${RDPFILE:-${RDPFILE_DEFAULT}}"

export LD_LIBRARY_PATH="/usr/local/lib:${INSTALLDIR}/lib:${LD_LIBRARY_PATH}"

# Build size argument (default: windowed, toggle fullscreen with Alt+Shift+Enter)
if [ "$FULLSCREEN" -eq 0 ]; then
    SIZE_ARG="/size:100%"
else
    SIZE_ARG="/f"
fi

# Pick the best available client: sdl3 > sdl2 > xfreerdp > wlfreerdp
if [ -x "${INSTALLDIR}/bin/sdl3-freerdp" ]; then
    CLIENT="${INSTALLDIR}/bin/sdl3-freerdp"
elif [ -x "${INSTALLDIR}/bin/sdl2-freerdp" ]; then
    CLIENT="${INSTALLDIR}/bin/sdl2-freerdp"
elif [ -x "${INSTALLDIR}/bin/xfreerdp" ]; then
    CLIENT="${INSTALLDIR}/bin/xfreerdp"
else
    CLIENT="${INSTALLDIR}/bin/wlfreerdp"
fi

echo "Using client: $CLIENT"
echo "RDP file:     $RDPFILE"
echo "Mode:         $([ "$FULLSCREEN" -eq 1 ] && echo fullscreen || echo "maximized ($SIZE_ARG)")"

exec "$CLIENT" "$RDPFILE" /dynamic-resolution "$SIZE_ARG" "${EXTRA_ARGS[@]}"
