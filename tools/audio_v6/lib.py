"""Biblioteca de áudio v6 — fontes por plugin (RipplerX/Kars/Nekobi/Odin2 no SoundCraft) + foley em Python
+ cadeia de efeitos no SoundCraft (Dragonfly, CHOWTapeModel, MaBitcrush, saturator...).

Uso como módulo: from lib import *
"""
import json, os, re, shutil, subprocess, sys, hashlib
import numpy as np
import mido
from scipy.io import wavfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "_legacy", "tools_audio_v2"))
from dsp import lp, hp, bp, pink, brown, white, peak  # noqa: E402

SR = 48000
SC = os.path.join(os.environ["LOCALAPPDATA"], "Programs", "ArtCraft", "SoundCraft", "soundcraft-cli.exe")
FF = "C:/yt-dlp/ffmpeg.exe"
OUT = os.path.join(ROOT, "assets", "audio")
LEG = os.path.join(ROOT, "_legacy", "audio_v6_precopy")
B = os.path.join(ROOT, "tools", "audio_v6", "_build")
CACHE = os.path.join(B, "cache")
os.makedirs(CACHE, exist_ok=True)
open(os.path.join(B, ".gdignore"), "a").close(); open(os.path.join(B, ".gitignore"), "w").write("*\n")
MATRIX = {m["name"] + "|" + m["id"].split(":")[0]: m["id"] for m in json.load(open(os.path.join(ROOT, "tools/audio_plugins/plugin_matrix.json"), encoding="utf-8"))}
PID = {
    "rippler": MATRIX["RipplerX|vst3"], "odin": MATRIX["Odin2|vst3"], "kars": MATRIX["Kars|vst3"], "nekobi": MATRIX["Nekobi|vst3"],
    "hall": MATRIX["Dragonfly Hall Reverb|vst3"], "plate": MATRIX["Dragonfly Plate Reverb|vst3"], "room": MATRIX["Dragonfly Room Reverb|vst3"],
    "early": MATRIX["Dragonfly Early Reflections|vst3"], "tape": MATRIX["CHOWTapeModel|clap"] if "CHOWTapeModel|clap" in MATRIX else MATRIX["CHOWTapeModel|vst3"],
    "crush": MATRIX["MaBitcrush|vst3"], "pitch": MATRIX["MaPitchshift|vst3"], "soul": MATRIX["Soul Force|vst3"], "mverb": MATRIX["MVerb|vst3"],
    "byod": MATRIX["BYOD|vst3"], "matrix": MATRIX["ChowMatrix|vst3"], "giga": MATRIX["MaGigaverb|vst3"],
}
RNG = np.random.default_rng(6)


def _run(cmds, out, end, save=None):
    args = [SC, "run"]
    for c in cmds:
        args += ["--cmd", c]
    args += ["--bounce", out, "--start", "0", "--end", f"{end:.3f}"]
    r = subprocess.run(args, capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(out):
        raise SystemExit("SoundCraft falhou:\n" + r.stdout[-800:] + r.stderr[-800:])


def _read(path):
    sr, y = wavfile.read(path)
    y = y.astype(np.float64)
    if y.dtype.kind != "f":
        pass
    m = np.abs(y).max()
    y = y / (2 ** 31 if m > 2 ** 24 else (2 ** 23 if m > 40000 else (32768.0 if m > 2 else 1.0)))
    if y.ndim == 2:
        y = y.mean(1)
    return y


def _write16(path, x):
    wavfile.write(path, SR, (np.clip(x, -1, 1) * 32767).astype(np.int16))


def _key(*a):
    return hashlib.md5(json.dumps(a, sort_keys=True, default=str).encode()).hexdigest()[:12]


# ------------------------------------------------------------------ instrumentos de plugin
def synth(plug, notes, dur=None, bpm=60, gain=1.0):
    """Renderiza `notes` [(pitch, start_s, dur_s, vel)] num instrumento hospedado. Mono, SR 48k. Cache em disco."""
    plug_id = PID[plug]
    key = _key(plug, notes, dur, bpm)
    cached = os.path.join(CACHE, f"syn_{plug}_{key}.wav")
    if not os.path.exists(cached):
        end = dur or (max(s + d for _, s, d, _ in notes) + 3.0)
        mf = mido.MidiFile(ticks_per_beat=480)
        meta = mido.MidiTrack(); meta.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(bpm))); mf.tracks.append(meta)
        tr = mido.MidiTrack(); tr.append(mido.MetaMessage("track_name", name="inst"))
        tps = 480 * bpm / 60.0
        ev = []
        for p, s, d, v in notes:
            ev += [(int(s * tps), 1, p, v), (int((s + d) * tps), 0, p, 0)]
        ev.sort(key=lambda e: (e[0], e[1])); now = 0
        for t, on, p, v in ev:
            tr.append(mido.Message("note_on" if on else "note_off", note=p, velocity=v, time=t - now)); now = t
        mf.tracks.append(tr)
        mid = os.path.join(CACHE, f"m_{key}.mid"); mf.save(mid)
        _run(["file.import_midi=" + json.dumps({"path": mid.replace("\\", "/")}),
              "mix.instrument=" + json.dumps({"track": "inst", "plugin": plug_id})], cached.replace("\\", "/"), end)
    return _read(cached) * gain


def chain(x, fx, tail=2.0, name="fx"):
    """Passa `x` (mono/estéreo) por uma cadeia de efeitos no SoundCraft.
    fx: lista de (plugin, params|None); plugin = chave de PID (hospedado) ou id interno ('saturator', 'eq_7band', 'lofi'...)."""
    key = _key(name, [(f, p) for f, p in fx], len(x), float(np.abs(x).sum()))
    src = os.path.join(CACHE, f"in_{key}.wav"); out = os.path.join(CACHE, f"fx_{key}.wav")
    if not os.path.exists(out):
        _write16(src, x if x.ndim == 1 else x.mean(1))
        cmds = ["file.import_audio=" + json.dumps({"path": src.replace("\\", "/")})]
        tn = os.path.splitext(os.path.basename(src))[0]
        for slot, (p, prm) in enumerate(fx):
            d = {"track": tn, "plugin": PID.get(p, p)}
            if prm: d["params"] = prm
            cmds.append("mix.insert=" + json.dumps(d))
        _run(cmds, out.replace("\\", "/"), len(x) / SR + tail)
    return _read(out)


# ------------------------------------------------------------------ foley em Python
def tt(n):
    return np.arange(n) / SR


def env_ad(n, a=0.003, d=0.2, curve=3.0):
    t = tt(n); e = np.minimum(1, t / max(a, 1e-4)) * np.exp(-t / max(d, 1e-3) * curve / 3.0)
    return e


def burst(dur, lo, hi, a=0.002, d=0.08, order=3, level=1.0):
    n = int(dur * SR)
    return bp(RNG.standard_normal(n), lo, hi, order) * env_ad(n, a, d) * level


def tone(f, dur, a=0.002, d=0.2, level=1.0, harm=(1.0,), sweep=None):
    n = int(dur * SR); t = tt(n)
    f0 = np.full(n, float(f)) if sweep is None else f * (sweep ** (t / dur))
    ph = 2 * np.pi * np.cumsum(f0) / SR
    y = sum(h * np.sin(ph * (i + 1)) for i, h in enumerate(harm))
    return y * env_ad(n, a, d) * level


def place(buf, x, at, gain=1.0):
    i = int(at * SR)
    if i >= len(buf): return
    n = min(len(x), len(buf) - i)
    buf[i:i + n] += x[:n] * gain


def silence(sec):
    return np.zeros(int(sec * SR))


def fade_tail(x, ms=40):
    n = int(ms / 1000 * SR); y = x.copy(); y[-n:] *= np.linspace(1, 0, n); return y


def norm(x, peak_db=-3.0):
    return x / (np.abs(x).max() + 1e-12) * 10 ** (peak_db / 20)


def vari(x, ratio):
    """Muda altura e duração juntas (varispeed)."""
    pos = np.arange(0, len(x) - 1, ratio)
    return np.interp(pos, np.arange(len(x)), x)


# ------------------------------------------------------------------ saída e medição
def lufs(path):
    r = subprocess.run([FF, "-hide_banner", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    I = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); P = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", r)
    return (float(I[-1]) if I else float("nan")), (float(P[-1]) if P else float("nan"))


def backup(name):
    p = os.path.join(OUT, name + ".ogg")
    if os.path.exists(p) and not os.path.exists(os.path.join(LEG, name + ".ogg")):
        os.makedirs(LEG, exist_ok=True); shutil.copy2(p, os.path.join(LEG, name + ".ogg"))


LEVELS = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "levels_before.json")))


def save(name, x, peak_db=None, lufs_target=None, stereo=0.0, loop_fold=False, dst=None, trim=True, max_lufs=-13.0, auto_level=True):
    """Grava OGG: normaliza no pico (sons curtos) ou na LUFS (camas), fade final."""
    x = np.asarray(x, float)
    old = LEVELS.get(name)
    if old and peak_db is None and lufs_target is None:
        # mantém o balanço do jogo: pico igual ao do arquivo que está sendo substituído
        peak_db = min(old["peak"], -1.8)
    if peak_db is None:
        peak_db = -2.0
    if old and lufs_target is None and auto_level and old["dur"] > 0.6 and old["lufs"] is not None and old["lufs"] > -60:
        lufs_target = float(np.clip(old["lufs"], -26.0, -14.0))   # mantém o balanço do jogo; limitador de pico abaixo
    if old and trim and len(x) / SR > old["dur"] + 0.03:
        k = int(min(0.12, old["dur"] * 0.2) * SR); n = int(old["dur"] * SR)
        x = x[:n].copy(); x[-k:] *= np.linspace(1, 0, k)[:, None] if x.ndim == 2 else np.linspace(1, 0, k)
    if x.ndim == 1:
        if stereo > 0:
            d = int(0.0007 * SR * (1 + 6 * stereo)); r = np.concatenate([np.zeros(d), x[:-d]]); x = np.stack([x, (1 - stereo) * x + stereo * r], 1)
        else:
            x = np.stack([x, x], 1)
    x = x - x.mean(0)
    if not dst:
        backup(name)
    path = dst or os.path.join(OUT, name + ".ogg")
    wav = os.path.join(B, name + ".tmp.wav")
    y = x / (np.abs(x).max() + 1e-12) * 10 ** (peak_db / 20)
    for _ in range(5 if lufs_target is not None else 1):
        wavfile.write(wav, SR, y.astype(np.float32))
        subprocess.run([FF, "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "6", path], check=True)
        if lufs_target is None: break
        L, P = lufs(path)
        if not np.isfinite(L) or L < -60 or abs(L - lufs_target) < 0.4: break
        y = y * 10 ** ((lufs_target - L) / 20)
        if np.abs(y).max() > 0.84:
            y = np.tanh(y / 0.84) * 0.84
    L, P = lufs(path)
    if lufs_target is None and np.isfinite(L) and L > max_lufs:   # som contínuo/denso: não passa de max_lufs
        y = y * 10 ** ((max_lufs - L) / 20)
        wavfile.write(wav, SR, y.astype(np.float32))
        subprocess.run([FF, "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "6", path], check=True)
    os.remove(wav)
    L, P = lufs(path)
    print(f"ok {name}: {len(x)/SR:.2f}s LUFS {L:.1f} pico {P:.1f}", flush=True)
    return path
