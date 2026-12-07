@echo off
chcp 65001 > nul
title BaWSala
cd /d "%~dp0"
echo BaWSala demarre sur http://localhost:8080/
start "" cmd /c "timeout /t 3 /nobreak >nul & start http://localhost:8080/"
if exist "C:\Program Files\swipl\bin\swipl.exe" (
    "C:\Program Files\swipl\bin\swipl.exe" -s serveur_Hiyab_Saloumy.pl -g demarrer
) else (
    swipl -s serveur_Hiyab_Saloumy.pl -g demarrer
)
pause
