@echo off
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0welcome.ps1"
"%~dp0clink\clink_ARCH.exe" inject --quiet --nolog --profile "%~dp0profile"
