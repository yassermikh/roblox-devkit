@echo off
setlocal
set "SOURCE=%~dp0RobloxDevKit.rbxm"
set "DEST=%LOCALAPPDATA%\Roblox\Plugins"
if not exist "%SOURCE%" goto missing
if not exist "%LOCALAPPDATA%\Roblox" goto nostudio
tasklist /FI "IMAGENAME eq RobloxStudioBeta.exe" | find /I "RobloxStudioBeta.exe" >nul
if not errorlevel 1 goto running
if not exist "%DEST%" mkdir "%DEST%" || goto failed
if exist "%DEST%\RobloxDevKit.rbxm" (
 echo Existing DevKit installation detected.
 choice /C YN /M "Replace existing installation"
 if errorlevel 2 exit /b 0
 copy /Y "%DEST%\RobloxDevKit.rbxm" "%DEST%\RobloxDevKit.rbxm.bak" >nul || goto failed
)
copy /Y "%SOURCE%" "%DEST%\RobloxDevKit.rbxm" >nul || goto failed
fc /b "%SOURCE%" "%DEST%\RobloxDevKit.rbxm" >nul || goto failed
echo Installed. Open Roblox Studio and select Plugins ^> DevKit.
pause
exit /b 0
:missing
echo Extract the entire downloaded ZIP before running this installer.
goto failed
:nostudio
echo Install and open Roblox Studio at least once first.
goto failed
:running
echo Close Roblox Studio and run this installer again.
:failed
echo Installation did not complete.
pause
exit /b 1
