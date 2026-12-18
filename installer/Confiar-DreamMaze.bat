@echo off
setlocal
cd /d "%~dp0"
echo Confiando no certificado de publicador do DreamMaze...
certutil -user -addstore -f Root "DreamMaze-CodeSign.cer" >nul 2>nul
certutil -user -addstore -f TrustedPublisher "DreamMaze-CodeSign.cer" >nul 2>nul
if exist "DreamMaze_Setup.exe" powershell -NoProfile -Command "Unblock-File -LiteralPath '%~dp0DreamMaze_Setup.exe'" >nul 2>nul
echo Certificado instalado e instalador desbloqueado.
echo Agora execute DreamMaze_Setup.exe normalmente.
pause
