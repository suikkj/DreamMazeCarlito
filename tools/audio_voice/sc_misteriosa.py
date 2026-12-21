"""Som de fala da VOZ MISTERIOSA (intro do Cap. 1) — processa as falas cruas do
gen_misteriosa.py no SoundCraft.

Caráter tirado do relatório das referências (docs/RELATORIO-REFERENCIAS-FOUND-FOOTAGE-2026-12-20.md):
  - fala baixa e lenta (não é sussurro): vari-speed ~0.90 (fica mais grave e arrastada)
  - centro tonal ~200-350 Hz: passa-baixa em 2,6 kHz depois do SoundCraft
  - reverb de hall longo (decay 3,6 s) — dissolve a voz no espaço
  - saturação de fita leve + um resto de chiado (como as referências, ínfimo)

Uso: python3.12 tools/audio_voice/sc_misteriosa.py
Saída: assets/audio/voice_misteriosa_0..9.ogg
"""
import json, os, shutil, subprocess, sys
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy.signal import resample_poly

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "_legacy" / "tools_audio_v2"))
from dsp import lp, master, _write_ogg, hp  # noqa: E402

RAW = ROOT / "tools/audio_voice/_build/raw"
BUILD = ROOT / "tools/audio_voice/_build/mis_proc"
OUT = ROOT / "assets/audio"
LEG = ROOT / "_legacy/voice_misteriosa_prev"
SC = os.path.join(os.environ["LOCALAPPDATA"], "Programs", "ArtCraft", "SoundCraft", "soundcraft-cli.exe")
FF = "C:/yt-dlp/ffmpeg.exe"
SR = 48000
RNG = np.random.default_rng(7)
N = 10


def read48(p):
    r = subprocess.run([FF, "-loglevel", "error", "-i", str(p), "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True)
    return np.frombuffer(r.stdout, dtype=np.float32).astype(np.float64)


def varispeed(x, ratio):
    pos = np.cumsum(np.full(len(x), ratio))
    pos = pos[pos < len(x) - 1]
    return np.interp(pos, np.arange(len(x)), x)


def cut(x, thr=0.004, pad=0.04):
    a = np.abs(x); i = np.where(a > thr * a.max())[0]
    if len(i) == 0:
        return x
    return x[max(0, i[0] - int(pad * SR)): min(len(x), i[-1] + int(pad * SR))]


def proc_one(i):
    x = cut(read48(RAW / f"mis_{i}.wav"))
    x = varispeed(x, 0.94)                      # fala mais lenta e grave (como fita slowed)
    x = x / (np.abs(x).max() + 1e-9) * 0.6
    src = BUILD / f"mis_{i}_src.wav"
    wavfile.write(src, SR, (np.clip(x, -1, 1) * 32767).astype(np.int16))
    scraft = BUILD / f"mis_{i}.scraft"; wav = BUILD / f"mis_{i}_sc.wav"
    cmds = ["--cmd", "file.import_audio=" + json.dumps({"path": src.as_posix().replace("\\", "/")}),
            "--cmd", "mix.insert=" + json.dumps({"track": src.stem, "plugin": "saturator", "params": {"drive": 9, "mix": 45, "tone": 2200}}),
            "--cmd", "mix.insert=" + json.dumps({"track": src.stem, "plugin": "plate_reverb", "params": {"mix": 22, "decay": 2.6, "size": 75, "damping": 4200, "low_cut": 80}})]
    end = len(x) / SR + 3.6
    r = subprocess.run([SC, "run", *cmds, "--bounce", wav.as_posix(), "--start", "0", "--end", f"{end:.2f}", "--save", scraft.as_posix()], capture_output=True, text=True)
    if r.returncode != 0 or not wav.exists():
        sys.exit(f"SoundCraft falhou mis_{i}: {r.stdout[-400:]} {r.stderr[-400:]}")
    sr, y = wavfile.read(wav)
    y = y.astype(np.float64)
    if np.abs(y).max() > 2:
        y = y / 32768.0
    if y.ndim == 2:
        y = y.mean(1)
    y = lp(y, 3300, 2)                        # escuridão medida nas referências
    y = y + hp(RNG.standard_normal(len(y)), 3000) * 0.0006   # resto de chiado
    y = master(np.stack([y, np.roll(y, 24)], 1)[:, :], -17.0, -1.8)  # leve deslocamento estéreo
    dst = OUT / f"voice_misteriosa_{i}.ogg"
    if dst.exists() and not (LEG / dst.name).exists():
        LEG.mkdir(parents=True, exist_ok=True)
        shutil.copy2(dst, LEG / dst.name)
    _write_ogg(str(dst), y)
    print(f"ok voice_misteriosa_{i}: {len(y)/SR:.2f}s")


if __name__ == "__main__":
    BUILD.mkdir(parents=True, exist_ok=True)
    for i in range(N):
        proc_one(i)
