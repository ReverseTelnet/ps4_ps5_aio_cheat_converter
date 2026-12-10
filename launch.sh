#!/usr/bin/env bash
# launch.sh — Launch PS4/PS5 AIO Cheat Converter inside its virtual environment.
# Works on Linux and macOS.
#
# If double-clicked from a file manager (no tty attached), this script
# re-launches itself inside a terminal emulator so output is visible.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

OS="$(uname -s)"

# ------------------------------------------------------------------------------
# If we have no terminal attached (stdin is not a tty), re-exec inside one.
# ------------------------------------------------------------------------------
if [[ ! -t 0 ]]; then
    if [[ "$OS" == "Darwin" ]]; then
        osascript <<EOF
tell application "Terminal"
    activate
    do script "bash '$SCRIPT_DIR/launch.sh'"
end tell
EOF
        exit 0
    else
        for TERM_CMD in \
            "x-terminal-emulator -e" \
            "gnome-terminal --" \
            "xfce4-terminal --execute" \
            "mate-terminal --execute" \
            "konsole -e" \
            "xterm -e"; do
            # shellcheck disable=SC2086
            if command -v ${TERM_CMD%% *} >/dev/null 2>&1; then
                # shellcheck disable=SC2086
                exec ${TERM_CMD} bash "$0" "$@"
            fi
        done
        echo "[ERROR] No terminal emulator found."
        exit 1
    fi
fi

# ------------------------------------------------------------------------------
# From here on we're inside a real terminal.
# ------------------------------------------------------------------------------
VENV_DIR="$SCRIPT_DIR/venv"
APP="$SCRIPT_DIR/aio_cheat_converter.py"

echo "=================================================="
echo " PS4/PS5 AIO Cheat Converter"
echo " OS: $OS"
echo "=================================================="
echo

# --- Sanity checks ---
if [[ ! -d "$VENV_DIR" ]]; then
    echo "[ERROR] Virtual environment not found at: $VENV_DIR"
    echo "        Run ./setup.sh first."
    echo
    read -rp "Press Enter to close..." _
    exit 1
fi

if [[ ! -f "$APP" ]]; then
    echo "[ERROR] aio_cheat_converter.py not found in: $SCRIPT_DIR"
    echo
    read -rp "Press Enter to close..." _
    exit 1
fi

# --- Run the app ---
echo "[INFO] Launching AIO Cheat Converter..."
echo
"$VENV_DIR/bin/python" "$APP" "$@"
EXIT_CODE=$?

echo
echo "=================================================="
echo " Application exited with code: $EXIT_CODE"
echo "=================================================="
echo
read -rp "Press Enter to close..." _

exit "$EXIT_CODE"