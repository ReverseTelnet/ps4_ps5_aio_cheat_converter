#!/usr/bin/env bash
# setup.sh — Initial setup for PS4/PS5 AIO Cheat Converter.
# Works on Linux (Mint, Ubuntu, Fedora, Arch, …) and macOS.
#
# If double-clicked from a file manager (no tty attached), this script
# re-launches itself inside a terminal emulator so output is visible.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# ------------------------------------------------------------------------------
# Detect OS
# ------------------------------------------------------------------------------
OS="$(uname -s)"   # Linux | Darwin | MINGW* | MSYS* | CYGWIN*

# ------------------------------------------------------------------------------
# If we have no terminal attached (stdin is not a tty), re-exec inside one.
# This is what makes double-clicking in a file manager work.
# ------------------------------------------------------------------------------
if [[ ! -t 0 ]]; then
    if [[ "$OS" == "Darwin" ]]; then
        # macOS: use Terminal.app via AppleScript. This re-opens the same script.
        # 'do script' runs in a new Terminal window; we pass the absolute path.
        osascript <<EOF
tell application "Terminal"
    activate
    do script "bash '$SCRIPT_DIR/setup.sh'"
end tell
EOF
        exit 0
    else
        # Linux: try common terminal emulators.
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
        echo "        Install one of: x-terminal-emulator, gnome-terminal,"
        echo "        xfce4-terminal, mate-terminal, konsole, or xterm."
        exit 1
    fi
fi

# ------------------------------------------------------------------------------
# From here on we're inside a real terminal.
# ------------------------------------------------------------------------------
VENV_DIR="$SCRIPT_DIR/venv"
MIN_PY_MAJOR=3
MIN_PY_MINOR=11
MIN_PY_MICRO=3

echo "=================================================="
echo " PS4/PS5 AIO Cheat Converter - Initial Setup"
echo " OS: $OS"
echo "=================================================="
echo

# --- Find a suitable Python 3 interpreter ---
# On macOS 'python3' may be missing (Command Line Tools not installed),
# or may be aliased to 3.9 via /usr/bin. We try several names.
PYTHON_BIN=""
for candidate in python3.13 python3.12 python3.11 python3 python; do
    if command -v "$candidate" >/dev/null 2>&1; then
        if "$candidate" -c 'import sys; sys.exit(0 if sys.version_info >= (3,11,3) else 1)' >/dev/null 2>&1; then
            PYTHON_BIN="$candidate"
            break
        fi
    fi
done

if [[ -z "$PYTHON_BIN" ]]; then
    echo "[ERROR] No Python >= 3.11.3 found."
    if [[ "$OS" == "Darwin" ]]; then
        echo "        Install it with: brew install python@3.12"
        echo "        Or from: https://www.python.org/downloads/macos/"
    else
        echo "        On Linux Mint 21 you may need the deadsnakes PPA:"
        echo "          sudo add-apt-repository ppa:deadsnakes/ppa"
        echo "          sudo apt install python3.12 python3.12-venv python3.12-tk"
    fi
    echo
    read -rp "Press Enter to close..." _
    exit 1
fi

PY_VERSION="$("$PYTHON_BIN" -c 'import sys; print("%d.%d.%d" % sys.version_info[:3])')"
echo "[OK] Using $PYTHON_BIN (version $PY_VERSION)"

# --- Check tkinter (needed by the file dialog) ---
if ! "$PYTHON_BIN" -c "import tkinter" >/dev/null 2>&1; then
    echo "[ERROR] Python's tkinter module is missing."
    if [[ "$OS" == "Darwin" ]]; then
        echo "        brew install python-tk@3.12   # match your Python version"
    else
        echo "        sudo apt install python3-tk"
    fi
    echo
    read -rp "Press Enter to close..." _
    exit 1
fi
echo "[OK] tkinter is available."

# --- Create virtual environment ---
if [[ ! -d "$VENV_DIR" ]]; then
    echo "[INFO] Creating virtual environment at: $VENV_DIR"
    "$PYTHON_BIN" -m venv "$VENV_DIR"
else
    echo "[INFO] Virtual environment already exists: $VENV_DIR"
fi

# --- Upgrade pip and install requirements ---
echo "[INFO] Upgrading pip..."
"$VENV_DIR/bin/python" -m pip install --upgrade pip

if [[ -f "$SCRIPT_DIR/requirements.txt" ]]; then
    echo "[INFO] Installing dependencies from requirements.txt..."
    "$VENV_DIR/bin/pip" install -r "$SCRIPT_DIR/requirements.txt"
else
    echo "[WARN] requirements.txt not found — skipping dependency install."
fi

echo
echo "=================================================="
echo " Setup complete!"
echo " Launch the app with: ./launch.sh"
echo "=================================================="
echo
read -rp "Press Enter to close..." _