@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0install.ps1" %*
if errorlevel 1 (
  echo Installation failed. See README.md.
  pause
  exit /b 1
)
echo OK
if "%~1"=="" pause
