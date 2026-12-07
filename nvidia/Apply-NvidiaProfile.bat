@echo off
:: Opens NVIDIA Profile Inspector with profile.nip so it can be merged into the Base (global) profile.
:: Put nvidiaProfileInspector.exe in this folder first.

set "NPI=%~dp0nvidiaProfileInspector.exe"
set "NIP=%~dp0profile.nip"

if not exist "%NIP%" (
    echo profile.nip not found next to this script.
    pause
    exit /b 1
)

if not exist "%NPI%" (
    echo nvidiaProfileInspector.exe not found in this folder.
    echo Download it from the official releases page, extract it here, then run this script again.
    start "" "https://github.com/Orbmu2k/nvidiaProfileInspector/releases"
    pause
    exit /b 1
)

echo Opening NVIDIA Profile Inspector (accept the admin prompt).
echo In the import window, choose MERGE so only these settings are changed,
echo then click "Apply changes" if it is not applied automatically.
start "" "%NPI%" "%NIP%"
