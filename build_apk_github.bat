@echo off
title Build PlayMint APK via GitHub Actions
cd /d "%~dp0"

echo =========================================================================
echo        PLAYMINT - GITHUB ACTIONS APK BUILDER
echo =========================================================================
echo.
echo 1. GitHub par ek New Repository banayein (e.g. playmint-app)
echo 2. Repo URL copy karke neeche paste karein:
echo.
set /p REPO_URL="GitHub Repo URL paste karke ENTER dabayein: "

if "%REPO_URL%"=="" (
    echo Koi URL enter nahi kiya gaya! Exiting...
    pause
    exit /b
)

git init
git add .
git commit -m "feat: PlayMint Flutter mobile earning games app"
git remote remove origin >nul 2>&1
git remote add origin %REPO_URL%
git branch -M main
git push -u origin main

echo.
echo =========================================================================
echo   UPLOAD COMPLETE! GitHub Actions build finish hone par APK seedha
echo   Repo ke "Releases" section mein (PlayMint_App.apk) mil jayega!
echo =========================================================================
pause
