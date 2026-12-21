"""Trilha v5 — uma música por sala do DreamMaze, guiada pelo relatório das 5 referências
de found footage (docs/RELATORIO-REFERENCIAS-FOUND-FOOTAGE-2026-12-20.md).

Alvos medidos nas referências (26 trechos): LUFS -14..-15, centroide 100-350 Hz na maioria,
>= 70% da energia < 500 Hz, <= 2% em 2-6 kHz (exceção "fita": music_office ~650 Hz / 10%),
LRA 3-16, sem pulso de música pop (exceto chase, 128 BPM audível).

Fontes: SoundCraft (Subtractive Synth + Sampler VSCO-2 CE + room_reverb); diferença, fita e
ruído de ar/zumbido em Python. Originais sobrescritos -> _legacy/audio_v5_precopy/.

Uso: python3.12 tools/audio_v5/sc_rooms_v5.py [nome ...]
"""
import os, re, shutil, subprocess, sys
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "_legacy", "tools_audio_v2"))
import sc_music as V2          # noqa: E402
import sc_music_v3 as V3       # noqa: E402
from dsp import lp, hp, bp, pink, brown, white, peak  # noqa: E402

SR = 48000
OUT = os.path.join(ROOT, "assets", "audio")
LEG = os.path.join(ROOT, "_legacy", "audio_v5_precopy")
V3.OUT = OUT
V3.BUILD = os.path.join(ROOT, "tools", "audio_v5", "_build")
os.makedirs(V3.BUILD, exist_ok=True)
open(os.path.join(V3.BUILD, ".gdignore"), "a").close()
open(os.path.join(V3.BUILD, ".gitignore"), "w").write("*\n")
RNG = np.random.default_rng(2026)

# patches novos (syn_arp/air_pad/drone do v4 + alguns desta versão)
V3.SYNTHS["syn_arp"] = dict(V3.SYNTHS["syn_lead"], osc1_wave=0, osc2_wave=0, osc2_detune=9, cutoff=5200, resonance=28,
                            filter_env_amount=45, filter_decay=140, filter_sustain=15, amp_decay=140, amp_sustain=30,
                            amp_release=60, level=-9)
V3.SYNTHS["syn_air_pad"] = dict(V3.SYNTHS["syn_pad"], cutoff=1900, resonance=18, osc2_detune=22, filter_env_amount=35,
                                filter_attack=3000, amp_attack=3500, amp_release=4000, level=-12)
V3.SYNTHS["syn_drone"] = dict(V3.SYNTHS["syn_pad"], osc1_wave=0, osc2_wave=1, osc2_semitones=-12, osc2_detune=14, osc_mix=45,
                              cutoff=700, resonance=30, filter_env_amount=25, filter_attack=4000, filter_decay=3000,
                              amp_attack=4000, amp_release=4500, level=-10)
V3.SYNTHS["syn_organ"] = dict(V3.SYNTHS["syn_pad"], osc1_wave=1, osc2_wave=0, osc2_semitones=12, osc2_detune=4, osc_mix=25,
                              cutoff=900, resonance=5, filter_env_amount=0, filter_attack=10, amp_attack=120, amp_decay=600,
                              amp_sustain=80, amp_release=900, level=-10)
V3.SYNTHS["syn_whine"] = dict(V3.SYNTHS["syn_lead"], osc1_wave=3, osc2_wave=0, osc2_semitones=7, osc2_detune=14, cutoff=1400,
                              resonance=45, filter_env_amount=20, filter_decay=3000, amp_attack=2500, amp_release=3000, level=-14)


def backup(name):
    os.makedirs(LEG, exist_ok=True)
    p = os.path.join(OUT, name + ".ogg")
    if os.path.exists(p) and not os.path.exists(os.path.join(LEG, name + ".ogg")):
        shutil.copy2(p, os.path.join(LEG, name + ".ogg"))


FF = "C:/yt-dlp/ffmpeg.exe"


def _lufs(path):
    r = subprocess.run([FF, "-hide_banner", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    I = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); P = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", r)
    return (float(I[-1]) if I else float("nan")), (float(P[-1]) if P else float("nan"))


def _limit(y, ceil=0.89):
    if np.abs(y).max() <= ceil:
        return y
    k = ceil * 0.55
    out = y.copy(); a = np.abs(y); over = a > k
    out[over] = np.sign(y[over]) * (k + (ceil - k) * np.tanh((a[over] - k) / (ceil - k)))
    return out


def write_target(name, y, target):
    """Grava e ajusta o ganho até a LUFS integrada (ebur128, a mesma medição das referências) bater."""
    path = os.path.join(OUT, name + ".ogg")
    y = y / (np.abs(y).max() + 1e-9) * 0.8
    L, P = float("nan"), float("nan")
    for _ in range(6):
        V2._write_ogg(path, _limit(y))
        L, P = _lufs(path)
        if not np.isfinite(L) or abs(target - L) < 0.3:
            break
        y = y * 10 ** ((target - L) / 20)
    print(f"ok {name}: LUFS {L:.1f} peak {P:.1f}")


def finish(name, y, target=-14.8, xfade=4.0, exact=None):
    backup(name)
    y = V3.st(y, 0.3) if y.ndim == 1 else y
    if exact:
        L = int(round(exact * SR))
        y = np.pad(y, ((0, max(0, L - len(y))), (0, 0)))
        out = y[:L].copy(); tail = y[L:]
        while len(tail):
            k = min(L, len(tail)); out[:k] += tail[:k]; tail = tail[k:]
        y = out
    else:
        from dsp import make_loop
        y = make_loop(y, xfade)
    y = y - y.mean(0)
    write_target(name, y, target)


def render(score, tail=6.0, vol=None, room=None, extra=None, fold=True):
    """Bounce no SoundCraft, dobrando a cauda sobre o início (loop contínuo)."""
    x = V3.bounce(score, tail=tail, vol=vol or {}, room=room, extra=extra)
    L = int(round(score.seconds * SR))
    y = x[:L].copy()
    t = x[L:]
    while len(t):
        k = min(len(t), L)
        y[:k] += t[:k]
        t = t[k:]
    return y


def breath(y, cycles=2.0, depth_db=2.0, phase=0.0):
    n = len(y)
    e = 10 ** (depth_db * (0.5 - 0.5 * np.cos(2 * np.pi * (cycles * np.arange(n) / n + phase))) / 20 - depth_db / 40)
    return y * (e[:, None] if y.ndim == 2 else e)


def swell(y, a=0.25, peak_at=0.7, d=0.45, floor=0.15):
    """Arco: começa baixo, sobe até peak_at, desce até `floor` (loop fecha se floor≈início)."""
    n = len(y); x = np.linspace(0, 1, n)
    up = np.where(x < peak_at, x / peak_at, 1 - (x - peak_at) / max(1e-6, 1 - peak_at))
    g = floor + (1 - floor) * np.sin(np.clip(up, 0, 1) * np.pi / 2) ** 2
    return y * (g[:, None] if y.ndim == 2 else g)


def sub_sine(n, f, level=0.05):
    t = np.arange(n) / SR
    return (np.sin(2 * np.pi * f * t) * level).astype(np.float32)


def air(n, level=0.004, lo=1800, hi=5000):
    w = bp(RNG.standard_normal(n), lo, hi)
    return (w * level).astype(np.float32)


def hum(n, f=50.0, level=0.01):
    t = np.arange(n) / SR
    return (level * (np.sin(2 * np.pi * f * t) + 0.4 * np.sin(2 * np.pi * 2 * f * t))).astype(np.float32)


def stat(v, c):
    return np.stack([v, v], 1) * c if v.ndim == 1 else v * c


def lowpass(y, fc, order=2):
    return np.stack([lp(y[:, c], fc, order) for c in range(2)], 1) if y.ndim == 2 else lp(y, fc, order)


def wide(y, ms=0.0008):
    """Leve diferença L/R para não soar mono."""
    d = int(ms * SR)
    l = np.roll(y[:, 0], d); r = y[:, 1]
    return np.stack([l, r], 1)


# ====================================================================== 1. MENU
def music_menu():
    """Piano macio esparso em Fá menor + drone: a pergunta 'o que aconteceu aqui?' (ref. old_home, zf_foggy)."""
    s = V2.Score("v5_menu", 52, 4, 12, 31)  # 55.4 s
    chords = [(41, [56, 60, 63]), (41, [56, 60, 63]), (37, [56, 61, 65]), (37, [56, 61, 65]),
              (44, [56, 60, 63]), (43, [55, 58, 62]), (41, [56, 60, 63]), (41, [56, 60, 63]),
              (37, [56, 61, 65]), (36, [55, 60, 64]), (41, [56, 60, 63]), (41, [56, 60, 63])]
    mel = [(72, 1.0, 2.0), (70, 3.0, 1.0), (68, 4.5, 3.0), (67, 8.0, 1.0), (68, 9.0, 2.0), (65, 11.0, 4.0),
           (72, 16.0, 2.0), (75, 18.5, 0.5), (74, 19.0, 3.0), (72, 24.0, 2.0), (70, 26.0, 1.0), (68, 27.0, 4.0),
           (67, 32.0, 2.0), (65, 34.0, 4.0), (63, 39.0, 4.5)]
    for bar, (bass, tones) in enumerate(chords):
        b0 = bar * 4
        s.n("piano_soft", bass, b0, 3.5, 58)
        for k, p in enumerate(tones):
            s.n("piano_soft", p, b0 + 1.0 + 0.07 * k, 3.0, 42 - 4 * k)
    for p, t0, d in mel:
        s.n("piano_soft", p, t0, d, 50)
    s.n("syn_drone", 29, 0, 46, 60)   # F1
    s.n("syn_drone", 41, 8, 40, 55)   # F2
    s.n("cello", 41, 0, 26, 34)
    s.n("cello", 44, 24, 24, 30)
    y = render(s, tail=6.0, vol={"piano_soft": 0, "syn_drone": -13, "cello": -7},
               room={"mix": 40, "decay": 5.0, "size": 88, "pre_delay": 30, "damping": 3200, "low_cut": 50})
    y = V3.tapeify(V3.mono(y), 0.0045, 1.25, 4000, 0.004)
    y = V3.st(y, 0.35)
    y = lowpass(y, 1700, 2)
    y = breath(y, 1.5, 2.0)
    finish("music_menu", y, -14.8)


# ====================================================================== 2. LABIRINTO
def music_labirinto():
    """Drone de sub quase estático + ar (ref. nb_lobby, nb_tranquility)."""
    s = V2.Score("v5_labirinto", 60, 4, 16, 101)  # 64 s
    for b in range(0, s.beats, 16):
        s.n("syn_drone", 26, b, 15.5, 72)   # D1 36.7 Hz
        s.n("syn_drone", 33 if (b // 16) % 2 else 38, b, 15.5, 58)
    for b in range(8, s.beats, 24):
        s.chord("syn_air_pad", [57, 62], b, 14, 40)
    y = render(s, tail=5.0, vol={"syn_drone": 0, "syn_air_pad": -11},
               room={"mix": 32, "decay": 4.0, "size": 80, "pre_delay": 25, "damping": 3000, "low_cut": 40})
    n = len(y)
    y = y + stat(sub_sine(n, 36.7, 0.02), 1.0) + stat(air(n, 0.005), 1.0) + stat(hum(n, 50, 0.004), 1.0)
    y = lowpass(y, 900, 2)
    y = breath(y, 1.0, 1.2)
    finish("music_labirinto", y, -15.0, xfade=5.0)


# ====================================================================== 3. CORREDOR
def music_corredor():
    """Vácuo grave com sinos/gongo longe, quase silêncio entre eles (ref. bk_quiet_wall)."""
    s = V2.Score("v5_corredor", 30, 4, 10, 102)  # 80 beats = 80 s a 30 bpm
    for b, p in [(1.0, 62), (13.0, 69), (24.0, 57), (34.0, 62), (44.0, 60), (56.0, 65), (66.0, 57), (74.0, 62)]:
        s.n("glock", p, b, 1.0, 55, 0.0)
        s.n("perc", 49, b, 2.0, 46, 0.0) if b in (13.0, 34.0, 56.0) else None
    bells = render(s, tail=10.0, vol={"glock": 0, "perc": -2},
                   room={"mix": 65, "decay": 9.0, "size": 100, "pre_delay": 80, "damping": 1600, "low_cut": 60})
    bells = lowpass(bells, 1100, 2)
    n = len(bells)
    t = np.arange(n) / SR
    bed = lowpass(stat(brown(n / SR + 1.0)[:n], 1.0), 120, 2) * 0.10
    bed = bed + stat(hum(n, 50, 0.012), 1.0) + stat(sub_sine(n, 44.0, 0.018), 1.0)
    y = bells * (0.45 / (np.abs(bells).max() + 1e-9)) + bed
    finish("music_corredor", y, -16.0, xfade=4.0)


# ====================================================================== 4. ESCRITÓRIO
def music_escritorio():
    """Piano macio em ré dórico + cello + fita (ref. bk_humble_mri, old_home)."""
    s = V2.Score("v5_escritorio", 60, 4, 14, 103)  # 56 s
    prog = [(38, [50, 57, 62]), (38, [50, 57, 64]), (36, [48, 55, 60]), (41, [53, 57, 60]),
            (38, [50, 57, 62]), (43, [55, 58, 62]), (36, [48, 55, 62]), (45, [52, 57, 61])]
    mel = [(69, 1.0, 1.5), (71, 2.5, 1.0), (74, 3.5, 2.0), (72, 8.0, 2.0), (69, 10.0, 1.5), (67, 11.5, 2.0),
           (64, 16.0, 2.0), (69, 18.0, 1.0), (72, 19.0, 2.5), (74, 24.0, 2.0), (71, 26.0, 1.0), (69, 27.0, 2.5),
           (67, 32.0, 2.0), (64, 34.0, 4.0), (62, 40.0, 2.0), (64, 42.0, 1.0), (69, 44.0, 3.0), (72, 48.0, 3.5)]
    for bar in range(8):
        bass, tones = prog[bar % len(prog)]
        b0 = bar * 4
        s.n("piano_soft", bass, b0, 3.8, 52)
        for k, p in enumerate(tones):
            s.n("piano_soft", p, b0 + 0.5 + 0.08 * k, 3.2, 38 - 3 * k)
        if bar % 4 == 0:
            s.n("cello", bass, b0, 15.5, 34)
    for p, t0, d in mel:
        if t0 < s.beats:
            s.n("piano_soft", p, t0, d, 48)
    y = render(s, tail=6.0, vol={"piano_soft": 0, "cello": -4},
               room={"mix": 38, "decay": 4.2, "size": 80, "pre_delay": 24, "damping": 3000, "low_cut": 50})
    y = V3.tapeify(V3.mono(y), 0.004, 1.2, 3400, 0.0045)
    y = V3.st(y, 0.35)
    y = lowpass(y, 2100, 2)
    y = breath(y, 2.0, 4.0)
    finish("music_escritorio", y, -14.8)


# ====================================================================== 5. ACHADOS
def music_achados():
    """Sub pulsado + caixa de música desafinada em oitavas soltas (ref. bk_furnished_dead_end)."""
    s = V2.Score("v5_achados", 70, 4, 16, 104)  # 54.9 s
    box = [3, 1, 4, 2, 5, 4, 3, 1, 2, 5, 1, 3]
    keys = {1: 74, 2: 76, 3: 77, 4: 79, 5: 81}
    for bar in range(s.bars):
        b0 = bar * 4
        if bar % 2 == 0:
            s.n("perc", 36, b0, 0.6, 76, 0.0)        # bumbo surdo
            s.n("perc", 58, b0 + 0.01, 0.8, 60, 0.0)  # bumbo esfregado
        if bar % 4 == 2:
            s.n("perc", 36, b0 + 2.5, 0.5, 50, 0.0)
    t = 0.5
    i = 0
    while t < s.beats - 1:
        s.n("glock", keys[box[i % len(box)]] - 12, t, 0.8, 40 + (12 if i % 4 == 0 else 0), 0.02)
        t += 1.5 if i % 5 != 4 else 3.0
        i += 1
    s.n("syn_drone", 38, 0, 60, 50)  # D2
    y = render(s, tail=5.0, vol={"glock": -4, "perc": 0, "syn_drone": -10},
               room={"mix": 30, "decay": 2.6, "size": 60, "pre_delay": 12, "damping": 2600, "low_cut": 40})
    y = V3.tapeify(V3.mono(y), 0.0045, 1.35, 2600, 0.003)
    y = V3.st(y, 0.3)
    y = lowpass(y, 1300, 2)
    y = breath(y, 1.0, 2.5)
    finish("music_achados", y, -14.6, exact=s.seconds)


# ====================================================================== 6. ARQUIVO
def music_arquivo():
    """Gongo e metais espaçados + cordas graves sustentadas (ref. bk_cold_floor, zf_petrified)."""
    s = V2.Score("v5_arquivo", 50, 4, 12, 105)  # 57.6 s
    s.n("cello", 41, 0, 46, 38)   # F2
    s.n("cello", 48, 0, 46, 32)   # C3
    s.n("bass", 29, 4, 46, 40)    # F1
    s.chord("viola_trem", [56, 57], 18, 14, 30)
    s.chord("viola_trem", [55, 56], 34, 14, 26)
    s.n("perc", 49, 2, 2, 46, 0)       # gongo
    s.n("perc", 50, 14, 2, 40, 0)      # gongo raspado
    s.n("perc", 51, 26, 2, 34, 0)      # prato com arco
    s.n("perc", 49, 38, 2, 42, 0)
    s.n("perc", 54, 22, 1, 26, 0)      # bigorna longe
    s.n("perc", 54, 44, 1, 22, 0)
    y = render(s, tail=8.0, vol={"cello": 0, "bass": -1, "viola_trem": -4, "perc": 0},
               room={"mix": 45, "decay": 6.5, "size": 95, "pre_delay": 45, "damping": 2200, "low_cut": 45})
    y = V3.tapeify(V3.mono(y), 0.0035, 1.2, 3000, 0.0035)
    y = V3.st(y, 0.35)
    y = lowpass(y, 1700, 2)
    y = breath(y, 1.5, 3.0)
    finish("music_arquivo", y, -14.8)


# ====================================================================== 7. ENFERMARIA
def music_enfermaria():
    """Violinos agudos fantasmagóricos sobre cello trêmulo e sub (ref. bk_humble_mri)."""
    s = V2.Score("v5_enfermaria", 60, 4, 14, 106)  # 56 s
    for b in range(0, s.beats, 16):
        s.chord("violins", [81, 82], b, 15.5, 30)   # A5 / Bb5: segunda menor suspensa
        s.n("cello_trem", 38, b, 15.5, 44)            # D2
        s.n("cello_trem", 45, b + 2, 14, 34)          # A2
    s.chord("violins", [86, 87], 30, 12, 22)
    s.chord("viola_trem", [62, 63], 40, 14, 28)
    s.n("syn_drone", 26, 0, 50, 46)  # D1 sub
    y = render(s, tail=6.0, vol={"violins": 0, "cello_trem": -2, "viola_trem": -5, "syn_drone": -9},
               room={"mix": 42, "decay": 5.5, "size": 90, "pre_delay": 35, "damping": 2400, "low_cut": 45})
    y = V3.mono(y)
    # deslize lento de afinação (as cordas "escorregam"): até ~35 cents em ciclo de 28 s
    n = len(y); t = np.arange(n) / SR
    cents = -18 * (1 - np.cos(2 * np.pi * t / 28.0))
    y = V3.varispeed(y, 2 ** (cents / 1200))
    y = np.pad(y, (0, max(0, n - len(y))))[:n]
    y = V3.tapeify(y, 0.003, 1.15, 3200, 0.004)
    y = V3.st(y, 0.45)
    y = lowpass(y, 2600, 2)
    y = breath(y, 2.0, 4.5)
    finish("music_enfermaria", y, -15.0)


# ====================================================================== 8. CAPELA
def music_capela():
    """Coro de cordas graves + gongo: a sala segura, estável (ref. zf_liminal_limit, nb_water_world)."""
    s = V2.Score("v5_capela", 60, 4, 16, 107)  # 64 s
    prog = [(50, [50, 57, 62, 65]), (48, [48, 55, 62, 64]), (46, [46, 53, 60, 62]), (45, [45, 52, 57, 60])]
    for bar in range(16):
        b0 = bar * 4
        root, ch = prog[bar // 4 % 4]
        s.chord("cello", ch[:3], b0, 15.5, 40)
        s.chord("violins", [ch[2] + 12, ch[3] + 12], b0 + 0.2, 15.0, 20)
        s.n("bass", root - 12, b0, 15.5, 40)
    s.n("perc", 49, 4, 2, 36, 0)
    s.n("perc", 49, 36, 2, 32, 0)
    s.n("perc", 49, 52, 2, 34, 0)
    y = render(s, tail=7.0, vol={"cello": 0, "violins": -2, "bass": -1, "perc": -2},
               room={"mix": 46, "decay": 6.0, "size": 95, "pre_delay": 40, "damping": 2400, "low_cut": 40})
    y = V3.tapeify(V3.mono(y), 0.003, 1.2, 2800, 0.004)
    y = V3.st(y, 0.4)
    y = lowpass(y, 1600, 2)
    y = breath(y, 1.0, 2.0)
    finish("music_capela", y, -15.0, xfade=5.0)


# ====================================================================== 9. MÁQUINAS
def music_maquinas():
    """Industrial lento: bigorna, tambor de freio, drone metálico (ref. zf_petrified, nb_true_final)."""
    s = V2.Score("v5_maquinas", 80, 4, 16, 108)  # 48 s
    rng = np.random.default_rng(9)
    for bar in range(16):
        b0 = bar * 4
        s.n("perc", 58, b0, 0.8, 74, 0.0)                  # bumbo esfregado (motor)
        if bar % 2 == 0:
            s.n("perc", 36, b0, 0.6, 60, 0.0)
        if bar % 4 == 1:
            s.n("perc", 55, b0 + 2.5, 0.5, 62, 0.0)        # tambor de freio
        if bar % 4 == 2:
            s.n("perc", 54, b0 + 1.5, 0.5, 56, 0.0)        # bigorna
            s.n("perc", 54, b0 + 1.75, 0.5, 40, 0.0)
        if bar % 8 == 5:
            s.n("perc", 49, b0, 2.0, 40, 0.0)              # gongo (pressão)
    s.n("syn_drone", 26, 0, 46, 60)                       # D1
    s.n("syn_drone", 38, 0, 46, 50)                       # D2
    for b in range(0, s.beats, 8):
        s.n("syn_bass", 38, b, 1.8, 74, 0.002)
        s.n("syn_bass", 38, b + 2.5, 0.6, 66, 0.002)
        s.n("syn_bass", 39, b + 5.5, 1.2, 60, 0.002)       # segunda menor: a falha
    y = render(s, tail=4.0, vol={"perc": 0, "syn_drone": -10, "syn_bass": -6},
               room={"mix": 30, "decay": 2.8, "size": 70, "pre_delay": 14, "damping": 2400, "low_cut": 35})
    y = V3.mono(y)
    y = V3.tapeify(y, 0.0028, 1.3, 2400, 0.003)
    y = V3.st(y, 0.3)
    y = lowpass(y, 1250, 2)
    y = breath(y, 2.0, 5.0)
    finish("music_maquinas", y, -14.6, exact=s.seconds)


# ====================================================================== 10. LAVANDERIA
def music_lavanderia():
    """'Água': cordas trêmulas + sub + ruído de água filtrado (ref. nb_water_world)."""
    s = V2.Score("v5_lavanderia", 60, 4, 14, 109)  # 56 s
    for b in range(0, s.beats, 12):
        k = (b // 12) % 3
        ch = [[50, 57, 65], [48, 55, 64], [53, 60, 69]][k]
        s.chord("viola_trem", ch, b, 11.5, 40)
        s.n("cello", ch[0] - 12, b, 11.5, 44)
    s.n("syn_drone", 38, 0, 50, 44)
    y = render(s, tail=5.0, vol={"viola_trem": 0, "cello": -2, "syn_drone": -8},
               room={"mix": 42, "decay": 4.5, "size": 85, "pre_delay": 28, "damping": 2600, "low_cut": 45})
    n = len(y)
    # água: dois ruídos em bandas médias com LFO lento e independente por canal
    t = np.arange(n) / SR
    wl = bp(RNG.standard_normal(n), 260, 900) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.17 * t + 0.3))
    wr = bp(RNG.standard_normal(n), 300, 1000) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.13 * t + 1.9))
    water = np.stack([wl, wr], 1) * 0.045
    y = y / (np.abs(y).max() + 1e-9) * 0.7
    y = y + water + stat(sub_sine(n, 43, 0.035), 1.0) + stat(hum(n, 50, 0.006), 1.0)
    y = lowpass(y, 1300, 2)
    y = breath(y, 1.0, 1.8)
    finish("music_lavanderia", y, -15.0, xfade=5.0)


# ====================================================================== 11. QUARTO
def music_quarto():
    """Caixinha de música deturpada + piano suave (ref. old_home, bk_next_room_over)."""
    s = V2.Score("v5_quarto", 54, 4, 14, 110)  # 62.2 s
    keys = {1: 74, 2: 76, 3: 77, 4: 79, 5: 81}
    seq = [3, 1, 4, 2, 5, 4, 3, 1, 2, 3, 5, 1, 4, 2, 3, 1]
    t = 0.5
    for i, k in enumerate(seq):
        if t >= s.beats - 1:
            break
        s.n("glock", keys[k], t, 0.9, 44 + (10 if i % 5 == 0 else 0), 0.03)
        t += 0.75 if i % 4 != 3 else 1.5
    for bar, (root, tones) in enumerate([(38, [50, 57, 62]), (34, [46, 53, 58]), (43, [55, 58, 62]), (36, [48, 55, 60])] * 4):
        if bar >= s.bars:
            break
        b0 = bar * 4
        s.n("piano_soft", root, b0, 3.6, 46)
        s.chord("piano_soft", tones, b0 + 1.0, 3.0, 30)
    y = render(s, tail=6.0, vol={"glock": 4, "piano_soft": -8},
               room={"mix": 42, "decay": 4.5, "size": 80, "pre_delay": 30, "damping": 2600, "low_cut": 60})
    y = V3.mono(y)
    y = V3.varispeed(y, 0.94)            # caixinha lenta, um pouco abaixo
    y = V3.tapeify(y, 0.006, 1.2, 2800, 0.004)
    y = V3.st(y, 0.4)
    y = lowpass(y, 2700, 2)
    y = breath(y, 2.0, 3.5)
    finish("music_quarto", y, -15.0)


# ====================================================================== 12. CRISÁLIDA
def music_crisalida():
    """Cordas + sub em arco: quase silêncio -> clímax estático -> queda (ref. bk_furnished_dead_end, bk_quiet_wall)."""
    s = V2.Score("v5_crisalida", 60, 4, 18, 111)  # 72 s
    s.n("cello_trem", 26, 0, 70, 38)        # D1
    s.n("cello_trem", 38, 0, 70, 46)        # D2
    s.n("cello", 45, 4, 64, 40)             # A2
    s.chord("viola_trem", [53, 54], 12, 46, 36)   # F3/F#3 segunda menor
    s.chord("violins", [81, 82], 22, 36, 34)
    s.chord("violins", [86, 87], 34, 26, 30)
    s.n("perc", 49, 40, 2, 50, 0)           # gongo no clímax
    s.n("perc", 54, 43, 1, 40, 0)
    s.n("syn_drone", 26, 0, 68, 55)
    y = render(s, tail=8.0, vol={"cello_trem": 0, "cello": -2, "viola_trem": -1, "violins": -1, "perc": 0, "syn_drone": -16},
               room={"mix": 45, "decay": 7.0, "size": 100, "pre_delay": 50, "damping": 2000, "low_cut": 35})
    y = V3.mono(y)
    n = len(y)
    y = V3.tapeify(y, 0.003, 1.25, 2400, 0.004)
    y = swell(y, peak_at=0.62, floor=0.12)
    y = V3.st(y, 0.45)
    y = lowpass(y, 1700, 2)
    finish("music_crisalida", y, -14.6, xfade=5.0)


# ====================================================================== 13. SAFE
def music_safe():
    """Estado 'seguro' genérico: pad estático de respiração mínima (ref. zf_pools_november)."""
    s = V2.Score("v5_safe", 60, 4, 12, 112)  # 48 s
    s.chord("syn_pad", [41, 48, 53, 60], 0, 46, 60)
    s.chord("syn_pad", [41, 48, 55, 60], 24, 22, 52)
    s.n("syn_drone", 29, 0, 46, 50)
    s.n("piano_soft", 72, 4, 3, 34); s.n("piano_soft", 69, 20, 3, 30); s.n("piano_soft", 65, 34, 4, 30)
    y = render(s, tail=5.0, vol={"syn_pad": 0, "syn_drone": -8, "piano_soft": -10},
               room={"mix": 36, "decay": 4.5, "size": 85, "pre_delay": 30, "damping": 2800, "low_cut": 45})
    y = V3.mono(y)
    y = V3.tapeify(y, 0.004, 1.15, 2400, 0.003)
    y = V3.st(y, 0.4)
    y = lowpass(y, 1500, 2)
    y = breath(y, 1.0, 2.2)
    finish("music_safe", y, -15.2, xfade=5.0)


# ====================================================================== 14. EXPLORE
def music_explore():
    """Estado 'explorar' (labirinto genérico): drone + piano distante (ref. nb_endless_city)."""
    s = V2.Score("v5_explore", 54, 4, 16, 113)  # 71.1 s
    s.n("syn_drone", 26, 0, 62, 60)
    s.n("syn_drone", 38, 0, 62, 50)
    for b in range(4, 62, 16):
        s.n("cello", 38, b, 15, 36)
    mel = [(69, 2, 2), (67, 4, 1.5), (65, 5.5, 3), (62, 12.5, 3), (65, 18, 2), (69, 21, 3), (71, 27, 2),
           (69, 30, 4), (67, 38, 2), (65, 40.5, 3), (64, 46, 2), (62, 49, 4), (65, 55, 3), (60, 58, 4)]
    for p, t0, d in mel:
        s.n("piano_soft", p - 12, t0, d, 46)
    y = render(s, tail=6.0, vol={"syn_drone": -9, "cello": -3, "piano_soft": 0},
               room={"mix": 46, "decay": 5.5, "size": 92, "pre_delay": 40, "damping": 2600, "low_cut": 40})
    y = V3.mono(y)
    y = V3.tapeify(y, 0.004, 1.2, 2400, 0.004)
    y = V3.st(y, 0.4)
    y = lowpass(y, 2200, 2)
    y = breath(y, 1.5, 4.0)
    finish("music_explore", y, -15.0, xfade=5.0)


# ====================================================================== 15. TENSION
def music_tension():
    """Estado 'tensão': pulsos surdos + cordas deslizando (ref. bk_cold_floor)."""
    s = V2.Score("v5_tension", 60, 4, 16, 114)  # 64 s
    rng = np.random.default_rng(14)
    b = 0.0
    while b < s.beats - 3:
        s.n("perc", 58, b, 0.7, 74, 0.0)
        s.n("perc", 58, b + 0.4, 0.6, 58, 0.0)
        b += 2 + rng.choice([0, 0, 0.5, 1.0])
    s.n("perc", 51, 8, 2, 40, 0); s.n("perc", 51, 40, 2, 44, 0); s.n("perc", 49, 54, 2, 36, 0)
    s.chord("viola_trem", [55, 56], 4, 24, 36); s.chord("viola_trem", [53, 54], 34, 24, 34)
    s.chord("violins", [79, 80], 36, 20, 26)
    s.n("cello", 38, 0, 30, 40); s.n("cello", 39, 32, 30, 40)
    s.n("syn_drone", 26, 0, 60, 50)
    y = render(s, tail=5.0, vol={"perc": 0, "viola_trem": -2, "violins": -4, "cello": -1, "syn_drone": -9},
               room={"mix": 32, "decay": 3.2, "size": 70, "pre_delay": 16, "damping": 2400, "low_cut": 30})
    y = V3.mono(y)
    n = len(y); t = np.arange(n) / SR
    cents = -30 * (1 - np.cos(2 * np.pi * t / 22.0))
    y = V3.varispeed(y, 2 ** (cents / 1200))
    y = np.pad(y, (0, max(0, n - len(y))))[:n]
    y = V3.tapeify(y, 0.003, 1.3, 2200, 0.004)
    y = V3.st(y, 0.4)
    y = lowpass(y, 1400, 2)
    y = breath(y, 1.5, 4.5)
    finish("music_tension", y, -14.8)


# ====================================================================== 16. CHASE
def music_chase():
    """Perseguição: ostinato + pulso de 128 BPM, escura mas com ataque audível (ref. ff_slowed, bk_furnished_dead_end)."""
    s = V2.Score("v5_chase", 128, 4, 32, 21)  # 60 s
    riff = [26, 26, 38, 26, 27, 26, 38, 29, 26, 26, 38, 26, 32, 31, 29, 27]
    arp = [74, 75, 79, 75, 77, 75, 82, 75]
    for bar in range(s.bars):
        b0 = bar * 4
        sh = [0, 0, 1, -2][(bar // 4) % 4]
        section = "intro" if bar < 4 else "build" if bar < 12 else "peak" if bar < 24 else "drop" if bar < 28 else "rise"
        if section in ("build", "peak", "rise"):
            vel = {"build": 84, "peak": 112, "rise": 96}[section]
            for i, p in enumerate(riff):
                s.n("syn_bass", p + sh, b0 + i * 0.25, 0.2, vel if i % 4 == 0 else vel - 24, 0.002)
            for beat in range(4):
                s.n("perc", 36, b0 + beat, 0.5, 118 if beat % 2 == 0 else 96, 0.002)
        if section == "peak":
            for i in range(32):
                s.n("syn_arp", arp[i % 8] + sh + (12 if bar % 4 == 3 and i > 15 else 0), b0 + i * 0.125, 0.11, 70 + (i % 4 == 0) * 28, 0.0)
        if section in ("intro", "drop"):
            s.n("perc", 55, b0 + 1.5, 0.3, 70, 0.0)
            s.n("perc", 55, b0 + 3.0, 0.3, 54, 0.0)
            for i, p in enumerate(riff):   # o riff continua, só mais baixo e sem bumbo (LRA ~8)
                s.n("syn_bass", p + sh, b0 + i * 0.25, 0.2, 70 if i % 4 == 0 else 52, 0.002)
            s.n("perc", 36, b0, 0.5, 80, 0.002)
            s.n("perc", 36, b0 + 2, 0.5, 66, 0.002)
        if bar >= 8 and bar % 4 in (0, 2) and section != "drop":
            s.chord("syn_lead", [62 + sh, 63 + sh], b0, 3.6, 92)
        if section in ("peak", "rise") and bar % 8 == 4:
            s.n("syn_lead", 86 + sh, b0, 7.5, 84)
        if section == "peak" and bar % 4 == 3:
            s.n("perc", 55, b0 + 3.5, 0.3, 120, 0.0)
        if bar % 4 == 0 and section != "intro":
            s.n("syn_sub", 26 + sh, b0, 15.8, 80)
        if section == "intro":
            s.n("syn_sub", 26, b0, 3.8, 60)
    sat = [("saturator", {"drive": 12, "mix": 55, "tone": 7000, "output": -5})]
    x = V3.bounce(s, tail=2.0, vol={"syn_bass": 3, "perc": 1, "syn_lead": 0, "syn_sub": -24, "syn_arp": 7},
                  room={"mix": 14, "decay": 1.0, "size": 35, "pre_delay": 5, "damping": 9000, "low_cut": 40},
                  extra={"syn_bass": sat, "syn_arp": [("chorus", {"mix": 35, "depth": 50, "rate": 0.5})],
                         "syn_lead": [("saturator", {"drive": 9, "mix": 40, "tone": 6000, "output": -4})]})
    L = int(s.seconds * SR)
    y = x[:L].copy()
    y[: len(x) - L] += x[L:]
    y = np.tanh(y * 1.5) / np.tanh(1.5)
    # arco de intensidade suave (LRA ~8), por compasso, interpolado
    bar_n = int(4 * 60 / 128 * SR)
    pts = np.array([-2.5] * 4 + [-1.5] * 8 + [0.0] * 12 + [-2.0] * 4 + [-1.0] * 4)
    centers = (np.arange(len(pts)) + 0.5) * bar_n
    envs = 10 ** (np.interp(np.arange(L), centers, pts) / 20)
    y *= envs[:, None]
    y = np.stack([lp(y[:, c], 5200, 2) for c in range(2)], 1)
    finish("music_chase", y, -14.8, exact=s.seconds)


# ====================================================================== 17. OFFICE (exceção "fita")
def music_office():
    """Exceção medida em bk_complex: estática de fita audível + música de espera abafada do T.U.R."""
    s = V2.Score("v5_office", 96, 4, 12, 115)  # 30 s
    prog = [[53, 64, 67, 69], [52, 62, 65, 67], [50, 60, 64, 65], [48, 59, 62, 64]]  # Fmaj7 Em7 Dm7 Cmaj7
    mel = [(76, 0, 1), (74, 1, .5), (72, 1.5, 1.5), (69, 3, 1), (71, 4, 2), (72, 6, 2),
           (74, 8, 1.5), (72, 9.5, .5), (69, 10, 2), (67, 12, 2.5)]
    for bar in range(s.bars):
        ch = prog[bar % 4]; b0 = bar * 4
        s.chord("syn_epiano", ch, b0, 1.4, 58, 0.02)
        s.chord("syn_epiano", ch, b0 + 2.5, 1.2, 48, 0.02)
        s.n("syn_bass", ch[0] - 12, b0, 1.4, 64)
        s.n("perc", 36, b0, 0.4, 58, 0.003)
        s.n("perc", 56, b0 + 1, 0.3, 40, 0.003)
    for p, t0, d in mel:
        s.n("syn_lead", p, t0, d * 0.9, 50)
        s.n("syn_lead", p, t0 + 16, d * 0.9, 46)
        s.n("syn_lead", p, t0 + 32, d * 0.9, 44)
    x = V3.bounce(s, tail=2.0, vol={"syn_epiano": 0, "syn_bass": -4, "perc": -9, "syn_lead": -3},
                  room={"mix": 16, "decay": 0.8, "size": 30, "pre_delay": 5, "damping": 8000, "low_cut": 60},
                  extra={"syn_lead": [("chorus", {"mix": 50, "depth": 40, "rate": 0.9})]})
    L = int(s.seconds * SR)
    y = V3.mono(x[:L].copy()); y[: len(x) - L] += V3.mono(x[L:])
    y = V3.varispeed(y, V3.wow(len(y), 0.005, 0.31, 0.0015))[:L]
    y = np.pad(y, (0, L - len(y)))
    y = V3.st(y, 0.25)
    y = lowpass(y, 4200, 2)                # alto-falante de teto, mas mantendo o brilho da "fita"
    n = len(y)
    # estática: banda 600-5500 Hz, com micro-variação de nível (fita gasta) — a exceção do relatório
    st_l = bp(RNG.standard_normal(n), 600, 5500) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.9 * np.arange(n) / SR))
    st_r = bp(RNG.standard_normal(n), 600, 5500) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.7 * np.arange(n) / SR + 1))
    static = np.stack([st_l, st_r], 1) * 0.085
    y = y / (np.abs(y).max() + 1e-9) * 0.62
    y = y + static
    t = np.arange(n) / SR
    drop = np.ones(n)
    for c in (9.3, 19.4, 26.8):
        drop *= 1 - 0.8 * np.exp(-((t - c) / 0.12) ** 2)
    y = y * drop[:, None]
    y = _tapeify_keep_stereo(y, 1.4, 4000)
    finish("music_office", y, -14.6, exact=s.seconds)


def _tapeify_keep_stereo(y, sat, lpf):
    return np.stack([lp(np.tanh(y[:, c] * sat) / np.tanh(sat), lpf, 2) for c in range(y.shape[1])], 1)



# ====================================================================== 18. BABY MUSIC + caixa
def baby_music():
    """Caixa de música sozinha na Enfermaria: glock desafinado devagar sobre zumbido (ref. zf_foggy, old_home)."""
    keys = {1: 74, 2: 76, 3: 77, 4: 79, 5: 81}
    s = V2.Score("v5_babymusic", 60, 4, 10, 117)
    t, i = 0.25, 0
    while t < s.beats - 0.5:
        s.n("glock", keys[[3, 1, 4, 2, 5][i % 5]], t, 0.8, 70, 0.01)
        t += 0.6 + (0.65 if i % 5 == 4 else 0)
        i += 1
    s.n("syn_drone", 38, 0, 38, 44)
    x = render(s, tail=3.0, vol={"glock": 0, "syn_drone": -30},
               room={"mix": 24, "decay": 1.4, "size": 45, "pre_delay": 6, "damping": 2600, "low_cut": 150})
    y = V3.mono(x)
    n_out = int(len(y) / 0.86)
    curve = np.linspace(1.0, 0.74, n_out) * V3.wow(n_out, 0.004, 0.6, 0.002)
    y = V3.varispeed(y, curve)
    y = lowpass(y, 2000, 2)                 # a mola e a madeira abafam os agudos
    y = V3.tapeify(y, 0.003, 1.2, 2200, 0.004)
    y = V3.hall(V3.st(y, 0.3), 2.6, 0.35, 2400)
    y = y + stat(hum(len(y), 50, 0.002), 1.0)
    finish("baby_music", y, -15.0, xfade=1.6)


def music_box_notes():
    """As 5 notas do puzzle (3-1-4-2-5): glock abafado e levemente desafinado (menos brilho que a v3)."""
    keys = {1: 74, 2: 76, 3: 77, 4: 79, 5: 81}
    for k, p in keys.items():
        sc = V2.Score(f"v5_box_{k}", 60, 4, 1, 70 + k)
        sc.n("glock", p, 0, 1.0, 80, 0)
        x = V3.bounce(sc, tail=3.0, room={"mix": 18, "decay": 0.9, "size": 28, "pre_delay": 3, "damping": 6000, "low_cut": 200})
        y = V3.mono(x)
        a = np.abs(y)
        last = np.where(a > a.max() * 3e-3)[0]
        y = y[: last[-1]] if len(last) else y
        y[-2400:] *= np.linspace(1, 0, 2400)
        y = V3.varispeed(y, 2 ** ((-22 + 9 * np.sin(np.arange(int(len(y) / 0.985)) / SR * 2 * np.pi * 4.5)) / 1200))
        y = V3.record78(y, 1)
        y = lowpass(y, 1800, 2)
        y[-2400:] *= np.linspace(1, 0, 2400)
        backup(f"music_box_{k}")
        write_target(f"music_box_{k}", V3.st(y, 0.2), -18.0)


PIECES = {"menu": music_menu, "labirinto": music_labirinto, "corredor": music_corredor, "escritorio": music_escritorio,
          "achados": music_achados, "arquivo": music_arquivo, "enfermaria": music_enfermaria, "capela": music_capela,
          "maquinas": music_maquinas, "lavanderia": music_lavanderia, "quarto": music_quarto, "crisalida": music_crisalida,
          "safe": music_safe, "explore": music_explore, "tension": music_tension, "chase": music_chase,
          "office": music_office, "baby": baby_music, "box": music_box_notes}

if __name__ == "__main__":
    for nm in (sys.argv[1:] or list(PIECES)):
        PIECES[nm]()
