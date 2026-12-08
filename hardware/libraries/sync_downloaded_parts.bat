@echo off
rem Double-click after downloading parts in OrCAD X. Add -Force to overwrite changed files.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_downloaded_parts.ps1" %*
pause
