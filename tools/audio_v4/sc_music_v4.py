"""Trilha v4 — reescrita guiada por REFERÊNCIAS medidas (audio_refs/, YouTube, só análise).

O que a medição (tools/audio_voice/ref_compare.py) mostrou contra a v3:
  chase  : 58% da energia <200 Hz, centroide 496 Hz, LRA 0,6  -> ref: centroide ~2800, LRA ~8
  ambiências: 66-89% <200 Hz, centroide 100-250 Hz            -> ref: ~500-1200 Hz, "ar" de 2-8 kHz
Tudo é renderizado no SoundCraft (Subtractive Synth + Sampler VSCO-2 CE + room_reverb);
o Python só monta o arco de intensidade, o ruído de ar/zumbido e o loop.

python3.12 tools/audio_v4/sc_music_v4.py [chase maze tone elevator]
(originais -> _legacy/audio_v3_precopy/)
"""
import os, shutil, sys
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, "_legacy", "tools_audio_v2"))
import sc_music as V2          # noqa: E402
import sc_music_v3 as V3       # noqa: E402
from dsp import lp, hp, bp     # noqa: E402

SR = 48000
OUTDIR = os.path.join(ROOT, "assets", "audio")
LEG = os.path.join(ROOT, "_legacy", "audio_v3_precopy")
V3.OUT = OUTDIR
V3.BUILD = os.path.join(ROOT, "tools", "audio_v4", "_build")
os.makedirs(V3.BUILD, exist_ok=True)
open(os.path.join(V3.BUILD, ".gdignore"), "a").close()
open(os.path.join(V3.BUILD, ".gitignore"), "w").write("*\n")
RNG = np.random.default_rng(404)

V3.SYNTHS["syn_arp"] = dict(V3.SYNTHS["syn_lead"], osc1_wave=0, osc2_wave=0, osc2_detune=9, cutoff=5200, resonance=28,
                            filter_env_amount=45, filter_decay=140, filter_sustain=15, amp_decay=140, amp_sustain=30,
                            amp_release=60, level=-9)
V3.SYNTHS["syn_air_pad"] = dict(V3.SYNTHS["syn_pad"], cutoff=1900, resonance=18, osc2_detune=22, filter_env_amount=35,
                                filter_attack=3000, amp_attack=3500, amp_release=4000, level=-12)
V3.SYNTHS["syn_drone"] = dict(V3.SYNTHS["syn_pad"], osc1_wave=0, osc2_wave=1, osc2_semitones=-12, osc2_detune=14, osc_mix=45,
                              cutoff=700, resonance=30, filter_env_amount=25, filter_attack=4000, filter_decay=3000,
                              amp_attack=4000, amp_release=4500, level=-10)


def backup(name):
    p = os.path.join(OUTDIR, name + ".ogg")
    os.makedirs(LEG, exist_ok=True)
    if os.path.exists(p) and not os.path.exists(os.path.join(LEG, name + ".ogg")):
        shutil.copy2(p, os.path.join(LEG, name + ".ogg"))


def env_bars(n, bpm, bpb, curve):
    """curva de intensidade por compasso (lista de dB) -> envelope amostra a amostra, suave."""
    spb = bpb * 60.0 / bpm
    pts = np.repeat(np.array(curve, float), int(spb * SR))
    pts = np.pad(pts, (0, max(0, n - len(pts))), mode="edge")[:n]
    k = int(0.35 * SR)
    pts = np.convolve(np.pad(pts, (k, k), mode="edge"), np.ones(k) / k, "same")[k:-k]
    return 10 ** (pts / 20)


# ------------------------------------------------------------------ PERSEGUIÇÃO
def chase():
    """Arco de 32 compassos @128: gancho -> entrada do baixo -> pico com arpejo agudo -> queda -> subida (loop)."""
    s = V2.Score("v4_chase", 128, 4, 32, 21)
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
        if section in ("build", "peak", "rise"):
            for beat in range(4):
                s.n("perc", 36, b0 + beat, 0.5, 118 if beat % 2 == 0 else 96, 0.002)
        if section == "peak":
            for i in range(32):  # 16avos agudas: o que faltava no brilho
                s.n("syn_arp", arp[i % 8] + sh + (12 if bar % 4 == 3 and i > 15 else 0), b0 + i * 0.125, 0.11, 70 + (i % 4 == 0) * 28, 0.0)
        if section in ("intro", "drop"):
            s.n("perc", 55, b0 + 1.5, 0.3, 70, 0.0)
            s.n("perc", 55, b0 + 3.0, 0.3, 54, 0.0)
        if bar >= 8 and bar % 4 in (0, 2) and section != "drop":
            s.chord("syn_lead", [62 + sh, 63 + sh], b0, 3.6, 92)
        if section in ("peak", "rise") and bar % 8 == 4:
            s.n("syn_lead", 86 + sh, b0, 7.5, 84)
        if section == "peak" and bar % 4 == 3:
            s.n("perc", 55, b0 + 3.5, 0.3, 120, 0.0)
        if bar % 4 == 0 and section != "intro":
            s.n("syn_sub", 26 + sh, b0, 15.8, 92)
        if section == "intro":
            s.n("syn_sub", 26, b0, 3.8, 60)
    sat = [("saturator", {"drive": 12, "mix": 55, "tone": 9000, "output": -5})]
    x = V3.bounce(s, tail=2.0, vol={"syn_bass": 0, "perc": -1, "syn_lead": -3, "syn_sub": -8, "syn_arp": 3},
                  room={"mix": 14, "decay": 1.0, "size": 35, "pre_delay": 5, "damping": 9000, "low_cut": 40},
                  extra={"syn_bass": sat, "syn_arp": [("chorus", {"mix": 35, "depth": 50, "rate": 0.5})],
                         "syn_lead": [("saturator", {"drive": 9, "mix": 40, "tone": 6000, "output": -4})]})
    L = int(s.seconds * SR)
    y = x[:L].copy()
    y[: len(x) - L] += x[L:]
    y = np.tanh(y * 1.5) / np.tanh(1.5)
    y *= env_bars(len(y), 128, 4, [-5] * 4 + [-3] * 8 + [0] * 12 + [-4] * 4 + [-2] * 4)[:, None]
    y = np.stack([lp(y[:, c], 15000, 2) for c in range(2)], 1)
    backup("music_chase")
    V3.loop_out("music_chase", y, -20.0, exact=s.seconds)


# ------------------------------------------------------------------ AMBIÊNCIAS (camas)
def air(n, lo=2200, hi=7000, level=0.012, lfo=0.07):
    w = bp(RNG.standard_normal(n), lo, hi)
    t = np.arange(n) / SR
    return w * (0.5 + 0.5 * np.sin(2 * np.pi * lfo * t + RNG.uniform(0, 6))) * level


def hum(n, f0=60.0, level=0.01, harm=(1, 2, 3, 5)):
    t = np.arange(n) / SR
    return sum(np.sin(2 * np.pi * f0 * h * t + RNG.uniform(0, 6)) * level / h for h in harm)


def bed(name, score_name, notes, seconds, bpm=60, vol=None, extra_air=0.01, hum_f=60.0, hum_lvl=0.008,
        cutoff_lp=9000, target=-24.0, room=None, ref_bump=None):
    s = V2.Score(score_name, bpm, 4, int(seconds * bpm / 60 / 4) , 5)
    for instr, pitches, start, dur, vel in notes:
        for p in pitches:
            s.n(instr, p, start, dur, vel, 0.0)
    x = V3.bounce(s, tail=4.0, vol=vol or {}, room=room or {"mix": 45, "decay": 4.0, "size": 80, "pre_delay": 20, "damping": 5000, "low_cut": 60})
    L = int(s.seconds * SR)
    y = x[:L].copy()
    y[: len(x) - L] += x[L:]
    n = len(y)
    y = y + np.stack([air(n, level=extra_air)] * 2, 1) * 0.6 + hum(n, hum_f, hum_lvl)[:, None]
    y = np.stack([lp(y[:, c], cutoff_lp, 2) for c in range(2)], 1)
    backup(name)
    V3.loop_out(name, y, target, xfade=4.0)


def maze():
    # corredor de laje: cluster dissonante em registro médio (cello trem + drone) + ar
    notes = [("syn_drone", [38, 45], 0, 40, 70), ("syn_air_pad", [62, 63, 69], 0, 36, 60), ("syn_air_pad", [61, 66], 20, 36, 50),
             ("cello_trem", [50, 51], 8, 28, 55)]
    bed("amb_maze", "v4_maze", notes, 40, extra_air=0.006, hum_f=50, hum_lvl=0.010, target=-22.0, cutoff_lp=4500)


def tone():
    # zumbido de sala: fluorescente 120/240 Hz + ar de ventilação + pad quase inaudível
    notes = [("syn_air_pad", [57, 64], 0, 30, 40)]
    bed("room_tone", "v4_tone", notes, 32, extra_air=0.012, hum_f=60, hum_lvl=0.020, target=-23.0, cutoff_lp=5500,
        room={"mix": 25, "decay": 2.0, "size": 50, "pre_delay": 10, "damping": 6500, "low_cut": 100})


def elevator():
    # motor de cabine: sub + cluster grave, ruído de cabo com varredura, "ar" de poço
    notes = [("syn_drone", [31, 38], 0, 20, 85), ("syn_drone", [36, 43], 10, 20, 70)]
    bed("elevator_motor", "v4_elev", notes, 24, extra_air=0.05, hum_f=40, hum_lvl=0.025, target=-21.0,
        room={"mix": 35, "decay": 2.8, "size": 60, "pre_delay": 12, "damping": 5000, "low_cut": 40})


if __name__ == "__main__":
    which = sys.argv[1:] or ["chase", "maze", "tone", "elevator"]
    for w in which:
        globals()[w]()
