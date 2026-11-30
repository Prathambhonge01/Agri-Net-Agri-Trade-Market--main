@echo off

echo Opening project in VS Code...
code .

echo Starting MySQL...
net start MySQL80 >nul 2>&1

echo Starting Backend...
cd /d D:\My_Project\agrinet\backend
start cmd /k node server.js

echo Setup Complete 🚀
pause