@echo off
setlocal
call "%~dp0install.cmd" -VSCodeOnly %*
if errorlevel 1 exit /b 1
if "%~1"=="" pause
