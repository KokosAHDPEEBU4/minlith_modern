@echo off
setlocal enabledelayedexpansion
rem ============================================================
rem  Сборка установщика MINLITH Modern (Inno Setup 6).
rem  Шаги: 1) onedir-сборка приложения (build_exe.bat)
rem        2) версия из pyproject.toml
rem        3) ISCC -> ..\minlith_exe\MINLITH-Setup-<версия>.exe
rem  Inno Setup ищется: %ISCC_EXE% -> Program Files -> реестр;
rem  при отсутствии ставится автоматически через winget.
rem ============================================================

cd /d "%~dp0"
set "PROJ=%~dp0"

echo [1/3] Сборка приложения (onedir)...
call build_exe.bat || goto :err

echo [2/3] Версия приложения...
for /f "usebackq delims=" %%v in (`python -c "import tomllib; print(tomllib.load(open('pyproject.toml','rb'))['project']['version'])"`) do set "VER=%%v"
if not defined VER (
    echo ОШИБКА: не удалось прочитать версию из pyproject.toml
    goto :err
)
echo        версия: %VER%

echo [3/3] Сборка установщика...
set "ISCC="
if defined ISCC_EXE if exist "%ISCC_EXE%" set "ISCC=%ISCC_EXE%"
if not defined ISCC if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
if not defined ISCC if exist "%ProgramFiles%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles%\Inno Setup 6\ISCC.exe"

if not defined ISCC call :find_iscc_in_registry
if not defined ISCC call :install_inno
if not defined ISCC call :find_iscc_in_registry
if not defined ISCC (
    echo ОШИБКА: Inno Setup 6 не найден и не установлен.
    echo Установите вручную: winget install -e --id JRSoftware.InnoSetup
    goto :err
)

"%ISCC%" /DAPP_VERSION=%VER% /O"%PROJ%..\minlith_exe" "installer\minlith_installer.iss" || goto :err

echo.
echo ГОТОВО: "%PROJ%..\minlith_exe\MINLITH-Setup-%VER%.exe"
goto :eof

:find_iscc_in_registry
rem HKCU (per-user установка) и HKLM (все пользователи)
for /f "tokens=1,2,*" %%a in ('reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Inno Setup 6_is1" /v InstallLocation 2^>nul ^| findstr /i "InstallLocation"') do (
    if exist "%%cISCC.exe" set "ISCC=%%cISCC.exe"
)
if defined ISCC goto :eof
for /f "tokens=1,2,*" %%a in ('reg query "HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Inno Setup 6_is1" /v InstallLocation 2^>nul ^| findstr /i "InstallLocation"') do (
    if exist "%%cISCC.exe" set "ISCC=%%cISCC.exe"
)
goto :eof

:install_inno
echo Inno Setup не найден — устанавливаю через winget...
winget install -e --id JRSoftware.InnoSetup --accept-source-agreements --accept-package-agreements --silent
if exist "%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe" set "ISCC=%ProgramFiles(x86)%\Inno Setup 6\ISCC.exe"
goto :eof

:err
echo.
echo ОШИБКА сборки установщика. Смотрите вывод выше.
exit /b 1
