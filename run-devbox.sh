#!/bin/bash
# Launch FreeRDP connection to Dev Box via AVD
# Uses SSO MIB for authentication + FIDO2/WebAuthn passthrough

SCRIPTDIR="$(cd "$(dirname "$0")" && pwd)"
INSTALLDIR="/opt/freerdp-sso"
RDPFILE="${1:-${SCRIPTDIR}/dbvscode.rdpw}"

export LD_LIBRARY_PATH="/usr/local/lib:${INSTALLDIR}/lib:${LD_LIBRARY_PATH}"

# Get screen resolution for maximized start
SCREEN_RES=$(xdpyinfo 2>/dev/null | grep dimensions | awk '{print $2}' | head -1)
if [ -z "$SCREEN_RES" ]; then
    SIZE_ARG="/size:100%"
else
    SIZE_ARG="/size:${SCREEN_RES}"
fi

# Pick the best available client: sdl3 > sdl2 > xfreerdp > wlfreerdp
if [ -x "${INSTALLDIR}/bin/sdl3-freerdp" ]; then
    CLIENT="${INSTALLDIR}/bin/sdl3-freerdp"
elif [ -x "${INSTALLDIR}/bin/sdl-freerdp" ]; then
    CLIENT="${INSTALLDIR}/bin/sdl-freerdp"
elif [ -x "${INSTALLDIR}/bin/xfreerdp" ]; then
    CLIENT="${INSTALLDIR}/bin/xfreerdp"
else
    CLIENT="${INSTALLDIR}/bin/wlfreerdp"
fi

echo "Using client: $CLIENT"
echo "RDP file:     $RDPFILE"

exec "$CLIENT" "$RDPFILE" /dynamic-resolution "$SIZE_ARG" "$@"
