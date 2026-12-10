@echo off
REM launch.bat — Launch PS4/PS5 AIO Cheat Converter on Windows.
REM Double-click this file to run the app; the window stays open afterwards.

setlocal
cd /d "%~dp0"

echo ==================================================
echo  PS4/PS5 AIO Cheat Converter
echo  OS: Windows
echo ==================================================
echo.

if not exist "venv\Scripts\python.exe" (
    echo [ERROR] Virtual environment not found at: %CD%\venv
    echo         Run setup.bat first.
    echo.
    pause
    exit /b 1
)

if not exist "aio_cheat_converter.py" (
    echo [ERROR] aio_cheat_converter.py not found in: %CD%
    echo.
    pause
    exit /b 1
)

echo [INFO] Launching AIO Cheat Converter...
echo.
"venv\Scripts\python.exe" "aio_cheat_converter.py" %*
set "EXIT_CODE=%errorlevel%"

echo.
echo ==================================================
echo  Application exited with code: %EXIT_CODE%
echo ==================================================
echo.
pause

exit /b %EXIT_CODE%
endlocal