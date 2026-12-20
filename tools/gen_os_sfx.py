#!/usr/bin/env python3
"""Gera os sons do desktop KALI-OS (reforma 20/12/2026, Fase 5) com ffmpeg/lavfi.

Sons curtos, secos, de laptop dos anos 2000 (síntese própria, sem amostras de terceiros):

  os_boot_chime   1,6 s  acorde suave subindo (login aceito)
  os_window_open  0,16 s  varredura curta para cima
  os_window_close 0,16 s  varredura curta para baixo
  os_notify       0,55 s  'ding' duplo discreto (aviso / senha pedida)
  os_hdd          0,75 s  rajada de busca de disco rígido

Uso:  python tools/gen_os_sfx.py [pasta_de_saida]   (padrão: assets/audio)
Requer ffmpeg no PATH (ou em C:/yt-dlp/ffmpeg). Depois do primeiro uso, rode o import
do Godot para criar os .import (ver README, seção QA).
"""
from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FFMPEG = shutil.which("ffmpeg") or "C:/yt-dlp/ffmpeg"

# nome -> (entrada lavfi, filtro final opcional, volume linear)
SOUNDS: dict[str, tuple[list[str], str]] = {
    "os_boot_chime": (
        [
            "-f", "lavfi", "-i",
            # cada nota entra com ataque de ~7 ms (1-exp(-150 dt)): sem degrau, sem clique
            "aevalsrc='0.34*sin(2*PI*523.25*t)*exp(-2.4*t)*(1-exp(-400*t))"
            "+0.26*sin(2*PI*659.25*t)*exp(-2.4*(t-0.12))*(1-exp(-150*(t-0.12)))*gt(t,0.12)"
            "+0.22*sin(2*PI*783.99*t)*exp(-2.2*(t-0.26))*(1-exp(-150*(t-0.26)))*gt(t,0.26)':d=1.6:s=44100",
        ],
        "aecho=0.7:0.5:70|140:0.30|0.18,lowpass=f=5200,afade=t=in:d=0.01,afade=t=out:st=1.2:d=0.4,volume=0.9",
    ),
    "os_window_open": (
        ["-f", "lavfi", "-i", "aevalsrc='0.42*sin(2*PI*(420*t+2600*t*t))*exp(-13*t)':d=0.16:s=44100"],
        "lowpass=f=4800,afade=t=out:st=0.10:d=0.06",
    ),
    "os_window_close": (
        ["-f", "lavfi", "-i", "aevalsrc='0.42*sin(2*PI*(980*t-3200*t*t))*exp(-15*t)':d=0.16:s=44100"],
        "lowpass=f=4200,afade=t=out:st=0.10:d=0.06",
    ),
    "os_notify": (
        [
            "-f", "lavfi", "-i",
            "aevalsrc='0.34*sin(2*PI*1318.5*t)*exp(-8*t)*(1-exp(-500*t))"
            "+0.18*sin(2*PI*1976*t)*exp(-11*t)*(1-exp(-500*t))"
            "+0.30*sin(2*PI*1568*(t-0.16))*exp(-8*(t-0.16))*(1-exp(-300*(t-0.16)))*gt(t,0.16)':d=0.55:s=44100",
        ],
        "aecho=0.7:0.5:55:0.22,lowpass=f=6500,afade=t=out:st=0.35:d=0.2",
    ),
    "os_hdd": (
        ["-f", "lavfi", "-i", "anoisesrc=d=0.75:c=brown:a=0.6:r=44100"],
        "highpass=f=220,lowpass=f=2600,tremolo=f=19:d=0.95,"
        "volume='0.55+0.45*sin(2*PI*7*t)':eval=frame,afade=t=in:d=0.02,afade=t=out:st=0.55:d=0.2,volume=1.6",
    ),
}


def render(name: str, out_dir: Path) -> Path:
    inputs, flt = SOUNDS[name]
    out = out_dir / f"{name}.ogg"
    cmd = [FFMPEG, "-y", "-hide_banner", "-loglevel", "error", *inputs, "-af", flt, "-ac", "2", "-c:a", "libvorbis", "-q:a", "4", str(out)]
    subprocess.run(cmd, check=True)
    return out


def stats(path: Path) -> str:
    r = subprocess.run(
        [FFMPEG, "-hide_banner", "-nostats", "-i", str(path), "-af", "volumedetect", "-f", "null", "-"],
        capture_output=True, text=True,
    )
    keep = [ln.split("]")[-1].strip() for ln in r.stderr.splitlines() if "mean_volume" in ln or "max_volume" in ln or "Duration" in ln]
    return " | ".join(k.split(",")[0] for k in keep)


def main() -> int:
    out_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets" / "audio"
    out_dir.mkdir(parents=True, exist_ok=True)
    for name in SOUNDS:
        p = render(name, out_dir)
        print(f"{p.name:22s} {p.stat().st_size:7d} B   {stats(p)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
