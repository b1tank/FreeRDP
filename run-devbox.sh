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
CLIENT_OVERRIDE=""
EXTRA_ARGS=()
for arg in "$@"; do
    case "$arg" in
        --fullscreen|-f)  FULLSCREEN=1 ;;
        --sdl3)           CLIENT_OVERRIDE="sdl3-freerdp" ;;
        --sdl2)           CLIENT_OVERRIDE="sdl2-freerdp" ;;
        --x11)            CLIENT_OVERRIDE="xfreerdp" ;;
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

# Pick client (override with --sdl3, --sdl2, --x11)
if [ -n "$CLIENT_OVERRIDE" ]; then
    CLIENT="${INSTALLDIR}/bin/${CLIENT_OVERRIDE}"
elif [ -x "${INSTALLDIR}/bin/sdl3-freerdp" ]; then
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

# Retry loop: VM may need to boot (up to 5 min)
MAX_RETRIES=10
RETRY_DELAY=30
for i in $(seq 1 $MAX_RETRIES); do
    "$CLIENT" "$RDPFILE" /dynamic-resolution "$SIZE_ARG" /auto-reconnect /auto-reconnect-max-retries:5 "${EXTRA_ARGS[@]}"
    EXIT_CODE=$?

    # 0 = clean exit, 131 = user closed window
    if [ $EXIT_CODE -eq 0 ] || [ $EXIT_CODE -eq 131 ]; then
        exit 0
    fi

    # Check if it was a VM booting error
    if [ $i -lt $MAX_RETRIES ]; then
        echo ""
        echo "Connection failed (exit $EXIT_CODE). VM may be starting up."
        echo "Retrying in ${RETRY_DELAY}s... (attempt $((i+1))/$MAX_RETRIES)"
        echo "Press Ctrl+C to cancel."
        sleep $RETRY_DELAY
    fi
done

echo "Failed to connect after $MAX_RETRIES attempts."
exit 1
