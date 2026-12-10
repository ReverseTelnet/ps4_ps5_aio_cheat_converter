# PS4/PS5 - All-In-One Cheat Converter

Convert a JSON, SHN (XML), or MC4 cheat to a JSON, SHN (XML), or MC4 cheat.

## About This Script
This script takes no command line arguments.
When run, a file selection dialog box opens.

The script will then convert and standardize the input file into three output files:
* JSON
* SHN
* MC4

---

## Installation & Launch (Cross-Platform)

This repository ships with small launcher scripts for **Linux**, **macOS**, and **Windows**.
Pick the pair that matches your OS. Each launcher:

1. Detects (or installs into) a project-local `venv/`.
2. Keeps its terminal window open after exit so errors aren't lost.
3. Re-opens itself inside a real terminal when double-clicked from a file manager
   (Linux & macOS only — Windows `.bat` files always get their own `cmd` window).

### Supported platforms

| Platform      | Setup         | Launch         | Notes |
|---------------|---------------|----------------|-------|
| Linux Mint    | `setup.sh`    | `launch.sh`    | Re-execs in `x-terminal-emulator` → `gnome-terminal` → `xfce4-terminal` → `mate-terminal` → `konsole` → `xterm` |
| macOS         | `setup.sh`    | `launch.sh`    | Re-execs in **Terminal.app** via `osascript`. Symlink to `Setup.command` / `Launch.command` for Finder double-click |
| Windows       | `setup.bat`   | `launch.bat`   | Native `cmd` window; `pause` keeps it open |

### Linux Mint

```bash
chmod +x setup.sh launch.sh
./setup.sh        # first-time only
./launch.sh       # every time you want to run
```

If you'd rather double-click: in **Nemo → Preferences → Behavior → Executable Text Files**, set it to **"Run executable text files when they are opened"** (or "Ask each time").

### macOS

```bash
chmod +x setup.sh launch.sh
./setup.sh
./launch.sh

# Optional: make Finder-friendly double-clickable entries
ln -s "$PWD/setup.sh"  "$PWD/Setup.command"
ln -s "$PWD/launch.sh" "$PWD/Launch.command"
```

The `.sh` scripts auto-detect `Darwin` and use `osascript` to open **Terminal.app** when they are started without a tty.

### Windows

Double-click **`setup.bat`** once, then **`launch.bat`** whenever you want to run the app.

From a `cmd` prompt you can also run:

```bat
setup.bat
launch.bat
```

### What the launchers do

* `cd` into the script's own directory (so `script_results/` is created next to the repo on every OS, matching what the app expects from `getcwd()`).
* Locate a working Python `>= 3.11.3` (tries `python3.13`, `python3.12`, `python3.11`, `python3`, `python`, and on Windows also the `py` launcher).
* Verify `tkinter` is available (required by the file-picker dialog).
* Create the virtual environment if it does not already exist.
* Install / upgrade dependencies from `requirements.txt`.
* Launch `aio_cheat_converter.py` inside that environment.
* Keep the terminal open after exit so any error messages remain visible.

---

## Output Files and Directory

The output files are saved to `script_results` directory.
Script Results will contain a sub-directory for the date (`log_date_folder`).
The Log Date Folder will have sub-directories per Title-ID.

Example:
```perl
    script_results
        ├── 2025-12-28
        │   └── CUSA04480
        │       ├── CUSA04480_01.06.json
        │       ├── CUSA04480_01.06.mc4
        │       └── CUSA04480_01.06.shn
        ├── 2025-12-29
        │   └── CUSA02378
        │       ├── CUSA02378_01.52.json
        │       ├── CUSA02378_01.52.mc4
        │       └── CUSA02378_01.52.shn
        └── 2025-12-30
            └── CUSA00103
                ├── CUSA00103_01.04.json
                ├── CUSA00103_01.04.mc4
                └── CUSA00103_01.04.shn
```

## Script Conversion Workflow

1. If input file is JSON:
   * Convert JSON to SHN
   * Encrypt SHN to MC4

2. If input file is SHN:
   * Convert SHN to JSON
   * Encrypt SHN to MC4

3. If input file is MC4:
   * Decrypt MC4 to SHN
   * Convert SHN to JSON

## Python Version

Due to the various f-strings methods used, this script hard-enforces a minimum Python Version of 3.11.3.

The provided launchers help you meet this requirement automatically:

* **Linux / macOS** — `setup.sh` loops over `python3.13`, `python3.12`, `python3.11`, `python3`, and `python`, and picks the first one that reports `>= 3.11.3`.
* **Windows** — `setup.bat` checks the same version names plus the `py` launcher.

If none of those are present, the launcher prints the appropriate install hint for your OS (e.g. `brew install python@3.12` on macOS, the deadsnakes PPA on Linux Mint 21, or the python.org installer on Windows).

---

## Repository Layout

```
reversetelnet-ps4_ps5_aio_cheat_converter/
├── README.md
├── aio_cheat_converter.py
├── LICENSE
├── requirements.txt
├── setup.sh              # Linux / macOS initial setup
├── launch.sh             # Linux / macOS launcher
├── setup.bat             # Windows initial setup
├── launch.bat            # Windows launcher
└── utilities/
    ├── catch_exceptions_utilities.py
    ├── common_utilities.py
    ├── file_endian_utilities.py
    ├── json_utilities.py
    ├── mc4_utilities.py
    ├── number_utilities.py
    ├── shn_utilities.py
    └── write_and_save_utilities.py
```

## License

GNU General Public License v3.0 — see [`LICENSE`](LICENSE).
