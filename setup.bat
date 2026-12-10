@echo off
REM setup.bat — Initial setup for PS4/PS5 AIO Cheat Converter on Windows.
REM Double-click this file to run setup; the window stays open afterwards.

setlocal EnableDelayedExpansion
cd /d "%~dp0"

echo ==================================================
echo  PS4/PS5 AIO Cheat Converter - Initial Setup
echo  OS: Windows
echo ==================================================
echo.

REM --- Find a Python 3.11.3+ interpreter ---
set "PYTHON_BIN="
for %%P in (py python3.13 python3.12 python3.11 python3 python) do (
    if not defined PYTHON_BIN (
        where %%P >nul 2>&1 && (
            %%P -c "import sys; sys.exit(0 if sys.version_info >= (3,11,3) else 1)" >nul 2>&1
            if !errorlevel! equ 0 (
                set "PYTHON_BIN=%%P"
            )
        )
    )
)

if not defined PYTHON_BIN (
    echo [ERROR] No Python ^>= 3.11.3 found.
    echo         Install it from: https://www.python.org/downloads/windows/
    echo         Be sure to tick "Add python.exe to PATH" during install.
    echo.
    pause
    exit /b 1
)

for /f "delims=" %%V in ('%PYTHON_BIN% -c "import sys; print('%%d.%%d.%%d' %% sys.version_info[:3])"') do set "PY_VERSION=%%V"
echo [OK] Using %PYTHON_BIN% ^(version %PY_VERSION%^)

REM --- Check tkinter ---
%PYTHON_BIN% -c "import tkinter" >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python's tkinter module is missing.
    echo         Reinstall Python and make sure "tcl/tk and IDLE" is selected.
    echo.
    pause
    exit /b 1
)
echo [OK] tkinter is available.

REM --- Create venv ---
if not exist "venv" (
    echo [INFO] Creating virtual environment at: %CD%\venv
    %PYTHON_BIN% -m venv venv
    if errorlevel 1 (
        echo [ERROR] Failed to create virtual environment.
        pause
        exit /b 1
    )
) else (
    echo [INFO] Virtual environment already exists: %CD%\venv
)

REM --- Upgrade pip and install requirements ---
echo [INFO] Upgrading pip...
"venv\Scripts\python.exe" -m pip install --upgrade pip

if exist "requirements.txt" (
    echo [INFO] Installing dependencies from requirements.txt...
    "venv\Scripts\pip.exe" install -r requirements.txt
) else (
    echo [WARN] requirements.txt not found - skipping dependency install.
)

echo.
echo ==================================================
echo  Setup complete!
echo  Launch the app with: launch.bat
echo ==================================================
echo.
pause
endlocal