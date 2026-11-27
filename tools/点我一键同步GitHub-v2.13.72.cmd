@echo off
chcp 65001 >nul
title DengTa v2.13.72 GitHub Sync
powershell -NoProfile -STA -ExecutionPolicy Bypass -File "D:\GZdeepseek\dengta-home\tools\complete-github-release-v2.13.72.ps1"
echo.
pause
