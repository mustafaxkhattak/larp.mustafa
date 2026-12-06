@echo off
setlocal
title GTA VI - Larp Low Spec (Keyboard + Mouse)
set "LARP_ROOT=%~dp0"
if "%LARP_ROOT:~-1%"=="\" set "LARP_ROOT=%LARP_ROOT:~0,-1%"

if not exist "%LARP_ROOT%\game-dir.txt" (
    echo ERROR: game-dir.txt not found!
    echo Please run 1-Select-Game-Folder.bat first to choose your GTA VI folder.
    pause
    exit /b 1
)

set /p "LARP_GAME_DIR="<"%LARP_ROOT%\game-dir.txt"
set "LARP_GAME_DIR=%LARP_GAME_DIR:"=%"
if "%LARP_GAME_DIR:~-1%"=="\" set "LARP_GAME_DIR=%LARP_GAME_DIR:~0,-1%"
set "LARP_GAME_EXE=%LARP_GAME_DIR%\game_scarlett_master.exe"

if not exist "%LARP_GAME_EXE%" (
    echo ERROR: game_scarlett_master.exe not found at:
    echo   %LARP_GAME_EXE%
    echo Please re-run 1-Select-Game-Folder.bat and pick the correct folder.
    pause
    exit /b 1
)

if not exist "%LARP_ROOT%\cache" mkdir "%LARP_ROOT%\cache"
if not exist "%LARP_ROOT%\data" mkdir "%LARP_ROOT%\data"
if not exist "%LARP_ROOT%\logs" mkdir "%LARP_ROOT%\logs"
if not exist "%LARP_ROOT%\mods" mkdir "%LARP_ROOT%\mods"

set "LARP_CACHE_DIR=%LARP_ROOT%\cache"
set "LARP_DATA_DIR=%LARP_ROOT%\data"
set "LARP_DLSS_PATH=%LARP_ROOT%\bin\dlss"
set "LARP_FSR_PATH=%LARP_ROOT%\bin\fsr"
set "LARP_SHADER_REPLACE=%LARP_ROOT%\bin\shader-replace"
set "LARP_CONTROLS=mnk"
set "LARP_CONTROLS_INI=%LARP_ROOT%\controls.ini"
set "LARP_PROMPTS=keys"
set "LARP_MOUSE_CAMERA=direct"
set "LARP_KEYBOARD_DRIVING=1"
set "LARP_VEHICLE_AUTO_CENTER=0"
set "LARP_DISPLAY_MODE=borderless"
rem Low-spec profile: stream budget and texture detail are filled in by the
rem layer when left at default. Three compile workers cost ~1.5 GB at most,
rem where the automatic count would be three on a 16 GiB PC anyway; four
rem DirectStorage workers are enough for an NVMe drive without reserving a
rem stack for every logical processor.
set "LARP_LOW_SPEC=1"
set "LARP_LOW_SPEC_TEXTURE_DROP=2"
set "LARP_PRELOAD_THREADS=3"
set "LARP_DSTORAGE_WORKERS=4"
set "LARP_SKIP_INTRO=1"

echo Starting GTA VI - Larp (Low Spec, Keyboard + Mouse)...
echo Game:     %LARP_GAME_DIR%
echo Mode:     Low spec (small stream budget, 2 texture levels down, 3 compile workers)
echo Data:     %LARP_DATA_DIR%
echo Cache:    %LARP_CACHE_DIR%
echo In-game:  F10 = Settings, F9 = Overlay, F7 = 1st-Person, Alt+Enter = Fullscreen
echo.

pushd "%LARP_ROOT%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$log = Join-Path (Join-Path $env:LARP_ROOT 'logs') ('larp-lowspec-kbm-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date)); Write-Host ('Log: ' + $log); & (Join-Path $env:LARP_ROOT 'bin\larp.exe') run $env:LARP_GAME_EXE --console series-s --execute 2>&1 | Tee-Object -FilePath $log; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" pause
exit /b %RC%
