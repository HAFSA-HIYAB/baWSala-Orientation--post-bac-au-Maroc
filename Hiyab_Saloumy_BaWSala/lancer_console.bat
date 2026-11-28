@echo off
chcp 65001 > nul
title BaWSala - console
cd /d "%~dp0"
if exist "C:\Program Files\swipl\bin\swipl.exe" (
    "C:\Program Files\swipl\bin\swipl.exe" -s console.pl -g lancer -t halt
) else (
    swipl -s console.pl -g lancer -t halt
)
pause
