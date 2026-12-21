"""Mede arquivos de áudio quaisquer com as mesmas métricas do relatório.
Uso: python3.12 tools/audio_refs/measure.py <arquivo> [<arquivo> ...]   (ou sem args: todas assets/audio/music*.ogg)
"""
import os, subprocess, sys
import numpy as np
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FF = "C:/yt-dlp/ffmpeg.exe"
SR = 22050
sys.path.insert(0, os.path.join(ROOT, "tools", "audio_refs"))
import analyze as A  # noqa: E402


def load(path):
    r = subprocess.run([FF, "-loglevel", "error", "-t", "90", "-i", path, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True)
    return np.frombuffer(r.stdout, dtype=np.float32).astype(np.float64)


def lufs(path):
    r = subprocess.run([FF, "-t", "180", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    import re
    I = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); L = re.findall(r"LRA:\s+([\d.]+) LU", r)
    return (float(I[-1]) if I else float("nan"), float(L[-1]) if L else float("nan"))


def main():
    args = sys.argv[1:] or sorted(os.path.join(ROOT, "assets/audio", f) for f in os.listdir(os.path.join(ROOT, "assets/audio")) if f.startswith("music") and f.endswith(".ogg"))
    print(f"{'arquivo':34s} {'LUFS':>6} {'LRA':>5} {'cen':>6} {'ro85':>6} {'<120%':>6} {'<500%':>6} {'2-6k%':>6} {'ev/m':>5}")
    for p in args:
        if not os.path.exists(p):
            print("faltando", p); continue
        m = A.bands(load(p)); L, lra = lufs(p)
        b = m["bands"]
        print(f"{os.path.basename(p):34s} {L:6.1f} {lra:5.1f} {m['cen']:6.0f} {m['ro']:6.0f} {b[0]+b[1]:6.1f} {sum(b[:5]):6.1f} {b[6]+b[7]:6.2f} {m['events_per_min']:5.0f}")


if __name__ == "__main__":
    main()
