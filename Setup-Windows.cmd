@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0windows\Manage-ZenPixelFont.ps1"
set "zpf_exit=%errorlevel%"
echo.
pause
exit /b %zpf_exit%
