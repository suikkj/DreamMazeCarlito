#!/usr/bin/env bash
# Gera o instalador do DreamMaze para Linux (x86_64): build/installer/DreamMaze_Setup_Linux.sh
# O .sh e auto-extraivel: o proprio arquivo carrega o tar.gz com DreamMaze.x86_64,
# LEIA-ME.txt e dreammaze.svg (icone). Usa build/linux/DreamMaze.x86_64 (export Linux).
# Uso: bash tools/build_linux_installer.sh
set -euo pipefail
cd "$(dirname "$0")/.."

OUT="build/installer/DreamMaze_Setup_Linux.sh"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

[ -f build/linux/DreamMaze.x86_64 ] || { echo "falta build/linux/DreamMaze.x86_64 (export Linux)" >&2; exit 1; }
cp build/linux/DreamMaze.x86_64 "$STAGE/DreamMaze.x86_64"
cp build/linux/LEIA-ME.txt "$STAGE/LEIA-ME.txt"
cp icon.svg "$STAGE/dreammaze.svg"
chmod 755 "$STAGE/DreamMaze.x86_64"
tar -C "$STAGE" -czf "$STAGE/payload.tar.gz" DreamMaze.x86_64 LEIA-ME.txt dreammaze.svg

HEADER="$(mktemp)"
cat > "$HEADER" <<'SCRIPT'
#!/usr/bin/env bash
# DreamMaze - instalador para Linux x86_64.
# Uso: bash DreamMaze_Setup_Linux.sh
# Instala em ~/.local/share/DreamMaze (respeita XDG_DATA_HOME), cria o atalho
# ~/.local/bin/dreammaze e o icone no menu de aplicativos. Nao precisa de root.
set -euo pipefail
SELF="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/$(basename "${BASH_SOURCE[0]}")"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
DEST="$DATA/DreamMaze"
BIN="$HOME/.local/bin"
APPS="$DATA/applications"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
LINE="$(grep -an '^__PAYLOAD_BELOW__$' "$SELF" | head -1 | cut -d: -f1)"
if [ -z "$LINE" ]; then echo "erro: instalador corrompido (sem payload)" >&2; exit 1; fi
tail -n +"$((LINE + 1))" "$SELF" | tar -xz -C "$TMP"
mkdir -p "$DEST" "$BIN" "$APPS"
install -m 755 "$TMP/DreamMaze.x86_64" "$DEST/DreamMaze.x86_64"
install -m 644 "$TMP/LEIA-ME.txt" "$DEST/LEIA-ME.txt"
install -m 644 "$TMP/dreammaze.svg" "$DEST/dreammaze.svg"
ln -sf "$DEST/DreamMaze.x86_64" "$BIN/dreammaze"
cat > "$APPS/dreammaze.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=DreamMaze
Comment=O jogo das fitas
Exec="$DEST/DreamMaze.x86_64"
Icon=$DEST/dreammaze.svg
Terminal=false
Categories=Game;
EOF
echo "DreamMaze instalado em: $DEST"
echo "Atalho: $BIN/dreammaze (ou rode $DEST/DreamMaze.x86_64)"
echo "Menu de aplicativos: DreamMaze"
echo "Save: ~/.local/share/godot/app_userdata/DreamMaze/dreammaze_save.json"
echo "Atualizar: rode o instalador novo; o save nao e tocado."
echo "Para desinstalar: apague $DEST, $BIN/dreammaze e $APPS/dreammaze.desktop"
exit 0
SCRIPT

printf '\n__PAYLOAD_BELOW__\n' >> "$HEADER"
cat "$HEADER" "$STAGE/payload.tar.gz" > "$OUT"
rm -f "$HEADER"
chmod +x "$OUT"
ls -l "$OUT"
