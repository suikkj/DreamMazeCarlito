#!/usr/bin/env bash
# Compila o DreamMaze (Windows + Linux), assina (se houver certificado) e gera o instalador.
#
# Assinatura (Authenticode + carimbo de tempo):
#   export DM_SIGN_THUMBPRINT=<thumbprint>       certificado em Cert:\CurrentUser\My
#   ou export DM_SIGN_PFX=C:/.../cert.pfx DM_SIGN_PFX_PASS=senha
# Sem nenhum dos dois o build sai NÃO assinado (Windows mostra "Editor desconhecido").
#
# Também respeita GODOT / ISCC no ambiente (caminhos dos executáveis).
set -e
cd "$(dirname "$0")/.."
GODOT="${GODOT:-C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe}"
ISCC="${ISCC:-C:/Users/lucas/AppData/Local/Programs/Inno Setup 6/ISCC.exe}"
export APPDATA="${DM_EXPORT_APPDATA:-C:/Users/lucas/AppData/Roaming}"   # templates de export ficam aqui
mkdir -p build/linux build/installer

echo "== export Windows"
"$GODOT" --headless --path . --export-release "Windows Desktop" build/DreamMaze.exe
echo "== export Linux"
"$GODOT" --headless --path . --export-release "Linux" build/linux/DreamMaze.x86_64

if [ -n "$DM_SIGN_THUMBPRINT" ] || [ -n "$DM_SIGN_PFX" ]; then
  echo "== assinando o exe (payload)"
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/sign_windows.ps1 'build\DreamMaze.exe'
else
  echo "AVISO: sem DM_SIGN_THUMBPRINT / DM_SIGN_PFX — payload NÃO assinado"
fi

echo "== instalador (Inno Setup)"
"$ISCC" installer/dreammaze.iss

if [ -n "$DM_SIGN_THUMBPRINT" ] || [ -n "$DM_SIGN_PFX" ]; then
  echo "== assinando o instalador"
  powershell -NoProfile -ExecutionPolicy Bypass -File tools/sign_windows.ps1 'build\installer\DreamMaze_Setup.exe'
fi

cp installer/DreamMaze-CodeSign.cer installer/Confiar-DreamMaze.bat build/installer/
echo "== pronto:"
ls -l build/DreamMaze.exe build/linux/DreamMaze.x86_64 build/installer/DreamMaze_Setup.exe
