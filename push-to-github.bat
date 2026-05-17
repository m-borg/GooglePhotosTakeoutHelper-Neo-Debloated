@echo off
REM Push debloated version to GitHub

cd /d "%~dp0"

echo Initializing git...
git init

echo Adding files...
git add .

echo Committing...
git commit -m "Debloated version: removed albums, interactive prompts, multi-platform support"

echo Adding remote...
git remote add origin https://github.com/m-borg/GooglePhotosTakeoutHelper-Neo-Debloated.git

echo Pushing to GitHub...
git branch -M main
git push -u origin main

echo Done! Check https://github.com/m-borg/GooglePhotosTakeoutHelper-Neo-Debloated
pause
