@echo off
setlocal enabledelayedexpansion

set "DIR=%~dp0"

for /r "%DIR%" %%f in (index.html) do (
    echo Abrindo: %%f
    start "" "%%f"
    timeout /t 1 /nobreak >nul
)
