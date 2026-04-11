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

# Build size argument
if [ "$FULLSCREEN" -eq 1 ]; then
    SIZE_ARG="/f"
else
    # Get logical screen resolution (accounts for Wayland/HiDPI scaling)
    SCREEN_RES=$(xrandr 2>/dev/null | grep '\*' | head -1 | awk '{print $1}')
    if [ -z "$SCREEN_RES" ]; then
        SCREEN_RES=$(xdpyinfo 2>/dev/null | grep dimensions | awk '{print $2}' | head -1)
    fi
    # On Wayland with HiDPI, xrandr reports physical pixels but compositor scales.
    # Detect scale factor and divide resolution accordingly.
    SCALE=$(wlr-randr 2>/dev/null | grep -A1 "current" | grep "scale" | awk '{print int($2)}' || true)
    if [ -z "$SCALE" ]; then
        # Fallback: check Xft.dpi (96=1x, 192=2x)
        XFT_DPI=$(xrdb -query 2>/dev/null | grep "Xft.dpi" | awk '{print $2}')
        SCALE=$(( ${XFT_DPI:-96} / 96 ))
    fi
    if [ "${SCALE:-1}" -gt 1 ] && echo "$SCREEN_RES" | grep -q "x"; then
        W=$(echo "$SCREEN_RES" | cut -dx -f1)
        H=$(echo "$SCREEN_RES" | cut -dx -f2)
        SCREEN_RES="$(( W / SCALE ))x$(( H / SCALE ))"
    fi
    SIZE_ARG="/size:${SCREEN_RES:-100%}"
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
