"""Vozes do DreamMaze (v3): voz do Chatterbox Multilingual (MIT, local; gerada e
conferida por gen_voices.py) -> tratamento em
Python (sussurro, fala reversa, queda de pitch) -> SoundCraft (pitch_shifter,
saturator, lofi, plate_reverb) -> normaliza -> OGG em assets/audio.

Substitui os sons de formante sintético (que soavam como assobio/ruído):
  ele_chase_voice  voz do Drifter: fala reversa, grave, sem palavras (12 s)
  stinger_voice    "não..." grave caindo (3 s)

Uso:  (1) venv dreammaze-tts: gen_voices.py  (2) python3.12 -u tools/audio_voice/sc_voice.py   (originais vão para _legacy/voice_v1_20261219)
"""
import asyncio, json, os, shutil, subprocess, sys
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy.signal import stft, istft, resample, butter, sosfiltfilt

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets" / "audio"
BUILD = ROOT / "tools" / "audio_voice" / "_build"
LEGACY = ROOT / "_legacy" / "voice_v1_20261219"
SC = Path(os.environ["LOCALAPPDATA"]) / "Programs/ArtCraft/SoundCraft/soundcraft-cli.exe"
FFMPEG = shutil.which("ffmpeg") or "C:/yt-dlp/ffmpeg.exe"
SR = 48000
RNG = np.random.default_rng(13)


def tts(text, voice, rate, name):
    """Carrega a fala crua gerada por gen_voices.py (texto/voz/rate só documentam)."""
    raw = BUILD / "raw" / f"{name}.wav"
    if not raw.exists():
        sys.exit(f"falta {raw}: rode gen_voices.py no venv dreammaze-tts")
    wav = BUILD / f"{name}_48k.wav"
    subprocess.run([FFMPEG, "-loglevel", "error", "-y", "-i", str(raw), "-ar", str(SR), "-ac", "1", str(wav)], check=True)
    sr, x = wavfile.read(wav)
    return x.astype(np.float32) / 32768.0


def whisperize(x, keep=0.12):
    """Mantém o envelope espectral (formantes = inteligível) e troca a fase por
    ruído: voz sussurrada de verdade, sem o 'apito' de formante sobre ruído branco."""
    f, t, Z = stft(x, SR, nperseg=1024, noverlap=768)
    mag = np.abs(Z)
    mag[f < 180] *= 0.1  # sussurro não tem fundamental
    ph = np.exp(1j * RNG.uniform(0, 2 * np.pi, Z.shape))
    _, y = istft(mag * ph, SR, nperseg=1024, noverlap=768)
    y = y[: len(x)]
    return y * (1 - keep) + x * keep


def varispeed_fall(x, start=1.0, end=0.55):
    """Toca mais devagar ao longo do tempo (pitch cai como fita freando)."""
    rate = np.linspace(start, end, len(x))
    pos = np.cumsum(rate)
    pos = pos[pos < len(x) - 1]
    return np.interp(pos, np.arange(len(x)), x)


def place(buf, x, at):
    i = int(at * SR)
    n = min(len(x), len(buf) - i)
    buf[i:i + n] += x[:n]


def fade(x, a=0.01, r=0.15):
    n = len(x)
    e = np.ones(n)
    na, nr = int(a * SR), int(r * SR)
    e[:na] = np.linspace(0, 1, na)
    e[n - nr:] = np.linspace(1, 0, nr)
    return x * e


def soundcraft(name, x, secs, inserts):
    src = BUILD / f"{name}_src.wav"
    wavfile.write(src, SR, (np.clip(x, -1, 1) * 32767).astype(np.int16))
    cmds = ["--cmd", "file.import_audio=" + json.dumps({"path": src.as_posix()})]
    for plug, params in inserts:
        cmds += ["--cmd", "mix.insert=" + json.dumps({"track": src.stem, "plugin": plug, "params": params})]
    out = BUILD / f"{name}_sc.wav"
    r = subprocess.run([str(SC), "run", *cmds, "--bounce", out.as_posix(), "--start", "0", "--end", str(secs),
                        "--save", (BUILD / f"{name}.scraft").as_posix()], capture_output=True, text=True)
    if r.returncode != 0 or not out.exists():
        sys.exit(f"SoundCraft falhou em {name}: {r.stdout[-400:]} {r.stderr[-400:]}")
    sr, y = wavfile.read(out)
    y = y.astype(np.float32)
    if y.dtype != np.float32 or np.abs(y).max() > 2:
        y = y / (2 ** 23 if np.abs(y).max() > 40000 else 32768.0)
    if y.ndim == 2:
        y = y.mean(axis=1)
    return y


def finish(name, y, peak_db=-3.0):
    y = y / (np.abs(y).max() + 1e-9) * 10 ** (peak_db / 20)
    y = fade(y, 0.005, 0.3)
    wav = BUILD / f"{name}_final.wav"
    wavfile.write(wav, SR, (y * 32767).astype(np.int16))
    dst = OUT / f"{name}.ogg"
    if dst.exists() and not (LEGACY / dst.name).exists():
        LEGACY.mkdir(parents=True, exist_ok=True)
        shutil.copy2(dst, LEGACY / dst.name)
    subprocess.run([FFMPEG, "-loglevel", "error", "-y", "-i", str(wav), "-c:a", "libvorbis", "-q:a", "5", str(dst)], check=True)
    print(f"ok {name}: {len(y)/SR:.2f}s")


def main():
    BUILD.mkdir(parents=True, exist_ok=True)
    (BUILD / ".gdignore").touch()

    # (sussurro da intro removido do jogo em 19/12/2026)

    # 2) voz do Drifter: frases humanas tocadas ao contrário, ~9 semitons abaixo
    lines = ["Eu estou aqui.", "Você não devia ter voltado.", "Carlito, olha pra mim.",
             "Ninguém sai.", "Eu vi você."]
    buf = np.zeros(int(12.0 * SR))
    at = 0.3
    for i, ln in enumerate(lines):
        v = tts(ln, "chatterbox", "", f"e{i}")[::-1]
        v = fade(v, 0.15, 0.25)
        if at + len(v) / SR > 11.4:
            break
        place(buf, v, at)
        at += len(v) / SR + RNG.uniform(0.5, 1.2)
    y = soundcraft("ele_chase_voice", buf, 12.0, [
        ("pitch_shifter", {"semitones": -9, "mix": 100}),
        ("saturator", {"drive": 14, "mix": 55, "tone": 2500}),
        ("plate_reverb", {"mix": 22, "decay": 1.4, "size": 45, "damping": 2500}),
    ])
    finish("ele_chase_voice", y, -3.0)

    # 3) stinger: "não..." que desaba como fita freando
    v = tts("Não...", "chatterbox", "", "s0")
    v = sosfiltfilt(butter(8, 4000, fs=SR, output="sos"), v)  # anti-aliasing antes de frear
    v = varispeed_fall(resample(v, int(len(v) * 1.6)), 1.0, 0.55)  # ~-8 st + queda, sem pitch_shifter (gerava cliques)
    buf = np.zeros(int(3.0 * SR))
    place(buf, fade(v, 0.02, 0.4), 0.05)
    y = soundcraft("stinger_voice", buf, 3.0, [
                ("plate_reverb", {"mix": 40, "decay": 2.6, "size": 85, "damping": 2000}),
    ])
    finish("stinger_voice", y, -3.0)


if __name__ == "__main__":
    main()
