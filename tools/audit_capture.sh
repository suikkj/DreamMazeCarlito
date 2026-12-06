#!/usr/bin/env bash
# Capturas de auditoria — 10 salas, sem tocar no jogo fora de project.godot.
# Uso: bash tools/audit_capture.sh
set -u

ROOT='C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito'
GODOT='C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe'
ROOMS=(corredor labirinto escritorio achados capela arquivo enfermaria maquinas quarto crisalida)
OUT="$ROOT/shots/audit"
EV="$OUT/evidence"
BACKUP="${TMPDIR:-/tmp}/dreammaze_project.godot.audit"
FRAMES=14

cd "$ROOT" || exit 1
mkdir -p "$EV"
cp project.godot "$BACKUP"

restore_project() {
    cp "$BACKUP" "$ROOT/project.godot"
}
trap restore_project EXIT

set_resolution() {
    local w="$1" h="$2"
    cp "$BACKUP" "$ROOT/project.godot"
    if [ "$w" = "1920" ]; then
        python3.12 - "$w" "$h" <<'PY'
from pathlib import Path
import sys
p = Path('project.godot')
s = p.read_text()
s = s.replace('window/size/window_width_override=1280', 'window/size/window_width_override=1920')
s = s.replace('window/size/window_height_override=720', 'window/size/window_height_override=1080')
p.write_text(s)
PY
    fi
}

capture() {
    local room="$1" res="$2" look="$3"
    local w=1280 h=720
    if [ "$res" = "1920" ]; then w=1920; h=1080; fi
    set_resolution "$w" "$h"
    local dir="$OUT/${room}_${res}_${look}"
    rm -rf "$dir"
    mkdir -p "$dir"
    timeout 55 "$GODOT" --path . \
        --write-movie "$dir/f.png" --fixed-fps 12 --quit-after "$FRAMES" \
        -- --loc="$room" --look="$look" > "$dir/log.txt" 2>&1
    local rc=$?
    local last
    last=$(find "$dir" -maxdepth 1 -name 'f*.png' | sort | tail -1)
    if [ -n "$last" ] && [ -f "$last" ]; then
        cp "$last" "$EV/${room}_${res}_${look}.png"
        cp "$dir/log.txt" "$EV/${room}_${res}_${look}.log.txt"
        printf '%-14s %-5s %-5s rc=%s %s\n' "$room" "$res" "$look" "$rc" "$(basename "$last")"
    else
        printf '%-14s %-5s %-5s rc=%s FAIL_NO_FRAME\n' "$room" "$res" "$look" "$rc"
    fi
    rm -rf "$dir"
}

for room in "${ROOMS[@]}"; do
    capture "$room" 1280 entry
    capture "$room" 1280 left
    capture "$room" 1280 right
    capture "$room" 1920 entry
done

restore_project
echo "=== project.godot diff ==="
git diff -- project.godot
echo "=== evidence count ==="
find "$EV" -maxdepth 1 -name '*.png' | wc -l
