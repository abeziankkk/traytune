@echo off
chcp 65001 >nul
rem Собирает релиз и складывает в чистую папку «TrayTune release»:
rem   - готовые сборки: TrayTune-net10.exe, TrayTune-portable.exe
rem   - исходный код без мусора: player\, spike\, shots\, .github\, скрипты, документация
rem Промежуточные сборки остаются в dist-release (мусор, в git не попадает).
setlocal
set "ROOT=%~dp0"
set "OUT=%ROOT%dist-release"
set "CLEAN=%ROOT%..\TrayTune release"

echo [1/7] framework-dependent single file...
dotnet publish "%ROOT%player\TrayTune.csproj" -c Release -r win-x64 --self-contained false -p:PublishSingleFile=true -o "%OUT%\fd" --nologo
if errorlevel 1 goto :err

echo [2/7] self-contained single file...
dotnet publish "%ROOT%player\TrayTune.csproj" -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -o "%OUT%\sc" --nologo
if errorlevel 1 goto :err

echo [3/7] copying exe files...
copy /y "%OUT%\fd\TrayTune.exe" "%OUT%\TrayTune-net10.exe" >nul
if errorlevel 1 goto :err
copy /y "%OUT%\sc\TrayTune.exe" "%OUT%\TrayTune-portable.exe" >nul
if errorlevel 1 goto :err

echo [4/7] cleanup intermediate builds...
rmdir /s /q "%OUT%\fd" 2>nul
rmdir /s /q "%OUT%\sc" 2>nul

echo [5/7] clean release folder: %CLEAN%
if not exist "%CLEAN%" mkdir "%CLEAN%"
copy /y "%OUT%\TrayTune-net10.exe" "%CLEAN%\TrayTune-net10.exe" >nul
if errorlevel 1 goto :locked
copy /y "%OUT%\TrayTune-portable.exe" "%CLEAN%\TrayTune-portable.exe" >nul
if errorlevel 1 goto :locked

echo [6/7] documentation and scripts...
copy /y "%ROOT%Troubleshooting.txt" "%CLEAN%\Troubleshooting.txt" >nul
copy /y "%ROOT%README.md" "%CLEAN%\README.md" >nul
copy /y "%ROOT%CHANGELOG.md" "%CLEAN%\CHANGELOG.md" >nul
copy /y "%ROOT%DEVELOPMENT.md" "%CLEAN%\DEVELOPMENT.md" >nul
copy /y "%ROOT%LICENSE" "%CLEAN%\LICENSE" >nul
copy /y "%ROOT%.gitignore" "%CLEAN%\.gitignore" >nul
copy /y "%ROOT%build-release.cmd" "%CLEAN%\build-release.cmd" >nul
copy /y "%ROOT%build-release-assets.cmd" "%CLEAN%\build-release-assets.cmd" >nul
copy /y "%ROOT%build-portable.cmd" "%CLEAN%\build-portable.cmd" >nul
copy /y "%ROOT%player.cmd" "%CLEAN%\player.cmd" >nul
copy /y "%ROOT%spike.cmd" "%CLEAN%\spike.cmd" >nul
copy /y "%ROOT%remove-autostart.cmd" "%CLEAN%\remove-autostart.cmd" >nul

echo [7/7] source code (without bin, obj, logs)...
robocopy "%ROOT%player" "%CLEAN%\player" /E /XD bin obj /XF debug.log /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :locked
robocopy "%ROOT%spike" "%CLEAN%\spike" /E /XD bin obj /XF debug.log /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :locked
if not exist "%CLEAN%\shots" mkdir "%CLEAN%\shots"
copy /y "%ROOT%shots\docked.png" "%CLEAN%\shots\docked.png" >nul
copy /y "%ROOT%shots\settings.png" "%CLEAN%\shots\settings.png" >nul
if errorlevel 8 goto :locked
robocopy "%ROOT%.github" "%CLEAN%\.github" /E /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :locked

echo.
echo Ready for the release: %CLEAN%
dir /b "%CLEAN%"
exit /b 0

:locked
echo.
echo Не удалось обновить файлы в "%CLEAN%": приложение запущено. Закрой TrayTune и повтори.
pause
exit /b 1

:err
echo.
echo BUILD FAILED. Close TrayTune.exe if it is running and try again.
pause
exit /b 1
