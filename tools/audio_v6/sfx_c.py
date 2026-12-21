"""Lote C — passos por superfície, criaturas, sustos, glitch e ambiências (v6).
python3.12 tools/audio_v6/sfx_c.py [nome ...]
Referências medidas (audio_refs/): passos de corredor ~480 Hz de centroide e 43% <120 Hz; passos em metal ~2 kHz;
respiração de monstro ~1,3 kHz; sustos violinos ~2,2 kHz com 34% em 2-8 kHz.
"""
import sys
from lib import *
from dsp import glottal, formant, metal_hit, wood_hit, modal, reson, creak
from sfx_a import hit, room, crinkle, swoosh
from sfx_b import loop_xfade, creak_hi


# ------------------------------------------------------------------ passos
def _thump(f0, f1, dur, level=1.0, d=0.05):
    n = int(dur * SR); t = tt(n)
    f = f0 * (f1 / f0) ** (t / dur)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / d) * level


def step_concrete(seed):
    r = np.random.default_rng(100 + seed); x = silence(0.87)
    f = r.uniform(0.9, 1.15)
    place(x, _thump(115 * f, 55 * f, 0.18, 1.0, 0.045), 0.0)                              # calcanhar: corpo grave
    place(x, burst(0.05, 250 * f, 2200 * f, 0.0008, 0.018, 2, 0.8), 0.0)                  # contato
    place(x, burst(0.03, 2500, 6000, 0.0006, 0.01, 2, 0.18), 0.0)                         # grão
    place(x, burst(0.07, 300, 1800, 0.004, 0.03, 2, 0.35), 0.11 + r.uniform(0, 0.03))     # antepé
    place(x, _thump(90 * f, 50 * f, 0.12, 0.5, 0.035), 0.11)
    return room(x, 0.9, "room")


def step_wood(seed):
    r = np.random.default_rng(200 + seed); x = silence(0.65); f = r.uniform(0.9, 1.2)
    place(x, _thump(150 * f, 70 * f, 0.15, 0.9, 0.04), 0.0)
    place(x, wood_hit(190 * f, 0.3, r) * 0.7, 0.0)
    place(x, burst(0.04, 500, 3500, 0.001, 0.015, 2, 0.4), 0.0)
    if seed % 3 == 0:                                                                       # tábua que geme
        place(x, creak_hi(0.25, body=(350, 800, 1500), rate=(25, 55), seed=seed, bright=0.2) * 0.12, 0.08)
    place(x, burst(0.05, 300, 2000, 0.003, 0.02, 2, 0.3), 0.12)
    return room(x, 0.7, "room")


def step_metal(seed):
    r = np.random.default_rng(300 + seed); x = silence(0.18)
    p = int(r.integers(70, 82))
    place(x, hit("rippler", p, int(r.integers(70, 110)), 0.17, 0.08), 0.0, 0.55)           # grade ressoa
    place(x, burst(0.02, 1200, 6500, 0.0004, 0.006, 2, 0.8), 0.0)
    place(x, _thump(130, 70, 0.08, 0.6, 0.03), 0.0)
    return x


def step_tile(seed):
    r = np.random.default_rng(400 + seed); x = silence(0.13)
    place(x, burst(0.02, 1800, 7000, 0.0004, 0.005, 2, 1.0), 0.0)                          # salto duro
    place(x, burst(0.04, 700, 3000, 0.001, 0.012, 2, 0.5), 0.0)
    place(x, _thump(180 * r.uniform(0.9, 1.1), 90, 0.06, 0.5, 0.02), 0.0)
    return x


def step_carpet(seed):
    r = np.random.default_rng(500 + seed); x = silence(0.16)
    place(x, _thump(95 * r.uniform(0.9, 1.1), 55, 0.12, 0.9, 0.05), 0.0)
    place(x, burst(0.1, 200, 1400, 0.006, 0.04, 2, 0.5), 0.0)
    return lp(x, 2500, 2)


def step_generic(seed):
    """step_1..4: passos do Drifter (pesados, com sala)."""
    r = np.random.default_rng(600 + seed); n = [1.12, 1.14, 1.51, 1.51][seed % 4]; x = silence(n)
    f = r.uniform(0.8, 1.0)
    place(x, _thump(80 * f, 38 * f, 0.3, 1.0, 0.1), 0.0)
    place(x, burst(0.12, 150, 1500, 0.003, 0.05, 2, 0.8), 0.0)
    place(x, burst(0.06, 1500, 5000, 0.001, 0.02, 2, 0.35), 0.0)
    place(x, hit("rippler", 31, 90, 0.6, 0.3), 0.0, 0.35)
    place(x, _thump(70 * f, 36 * f, 0.25, 0.6, 0.08), 0.16)
    return room(x, 1.0, "room")


# ------------------------------------------------------------------ criaturas
def _breath_cycle(dur, period, lo, hi, formants, level, seed, fry=0.0):
    r = np.random.default_rng(seed); n = int(dur * SR); t = tt(n)
    src = r.standard_normal(n)
    y = bp(src, lo, hi, 2) * 0.5
    for f0, q, g in formants:
        y += reson(src, f0, q) * g
    ph = (t / period) % 1.0
    inh = np.where(ph < 0.42, np.sin(np.pi * ph / 0.42) ** 1.4, 0) * 0.65
    exh = np.where((ph >= 0.5) & (ph < 0.98), np.sin(np.pi * (ph - 0.5) / 0.48) ** 1.2, 0)
    env = inh + exh
    env = lp(env, 12, 1)
    out = y * env
    if fry > 0:
        out *= (1 + fry * np.sin(2 * np.pi * 38 * t + 3 * np.sin(2 * np.pi * 1.5 * t)))
    return out * level


def breath():
    x = _breath_cycle(9.2, 3.0, 350, 4200, [(850, 4, 0.6), (1500, 6, 0.35)], 0.5, 31)
    x = lp(x, 5200, 2)
    return room(x / (np.abs(x).max() + 1e-9) * 0.7, 0.5)


def creature_breath():
    x = _breath_cycle(8.0, 4.0, 120, 2600, [(230, 5, 1.2), (560, 6, 0.8), (1100, 8, 0.4)], 0.5, 41, fry=0.5)
    n = len(x); t = tt(n)
    g = glottal(np.full(n, 46.0) * (1 + 0.04 * np.sin(2 * np.pi * 0.25 * t)), np.random.default_rng(3), 0.05)
    gr = formant(g, "o", 0.7, 5) * 0.35 * (np.sin(np.pi * ((t / 4.0) % 1.0)) ** 2) * (((t / 4.0) % 1.0) > 0.5)   # rosnado só na expiração
    x = x / (np.abs(x).max() + 1e-9) * 0.6 + gr[:n] * 0.5
    return room(lp(x, 3600, 2), 1.0, "room")


def heartbeat():
    x = silence(1.95)
    for at in (0.0, 0.99):
        place(x, _thump(75, 42, 0.22, 1.0, 0.06), at)
        place(x, burst(0.05, 40, 400, 0.002, 0.02, 2, 0.5), at)
        place(x, _thump(90, 48, 0.2, 0.7, 0.05), at + 0.25)
        place(x, burst(0.04, 60, 500, 0.002, 0.015, 2, 0.35), at + 0.25)
    return lp(x, 400, 2)


def baby_cry():
    r = np.random.default_rng(55); n = int(9.91 * SR); x = np.zeros(n); at = 0.4
    while at < 8.4:
        d = r.uniform(0.7, 1.2); m = int(d * SR); t = np.linspace(0, 1, m)
        f0 = (400 + 190 * np.sin(np.pi * t ** 0.8) + 25 * np.sin(2 * np.pi * 6.2 * t * d)) * r.uniform(0.95, 1.08)
        g = glottal(f0, r, 0.025)
        v = formant(g, "a", 1.55, 5) + 0.5 * formant(g, "e", 1.6, 6)
        v *= np.sin(np.pi * t) ** 0.55 * (1 + 0.25 * np.sin(2 * np.pi * 11 * t * d))
        place(x, v, at)
        place(x, burst(0.22, 800, 3600, 0.06, 0.12, 2, 0.12), at + d + 0.02)                # inspiração
        at += d + r.uniform(0.35, 0.75)
    x = lp(x, 1900, 2)                                                                     # atrás da parede
    return room(x / (np.abs(x).max() + 1e-9), 1.2, "hall")


# ------------------------------------------------------------------ susto, glitch, sinal
def _cluster(freqs, dur, a, d, level=1.0, detune=0.004):
    x = silence(dur)
    for f in freqs:
        for k in (-1, 0, 1):
            fr = f * (1 + k * detune)
            n = int(dur * SR); t = tt(n)
            w = 2 * ((fr * t) % 1.0) - 1
            x += lp(w, 3800, 2) * env_ad(n, a, d) * level / (len(freqs) * 3)
    return x


def stinger():
    x = silence(5.01)
    n = int(1.3 * SR); t = tt(n); u = t / 1.3
    rise = bp(RNG.standard_normal(n), 800, 9000, 2) * u ** 2.2 * 0.5                      # sopro reverso
    for f0 in (466, 494, 740, 831):                                                       # cluster de violino subindo
        fr = f0 * (0.7 + 0.3 * u ** 1.5)
        rise += lp(2 * ((np.cumsum(fr) / SR) % 1) - 1, 4200, 2) * u ** 2.6 * 0.18
    place(x, rise, 0.0)
    h = 1.3
    place(x, burst(0.5, 400, 9000, 0.0005, 0.12, 2, 1.0), h)                              # impacto
    place(x, _cluster([466, 494, 740, 831, 1245], 3.0, 0.004, 1.4, 1.0), h)               # acorde
    place(x, hit("rippler", 28, 127, 2.5, 1.0, dur=5.0), h, 1.0)                           # boom
    x = np.tanh(x * 1.6) / np.tanh(1.6)
    return chain(x, [("hall", None)], tail=2.0, name="stinger")


def stinger_low():
    x = silence(5.11)
    place(x, _thump(70, 26, 1.6, 1.0, 0.5), 0.0)
    place(x, _cluster([73.4, 77.8, 110, 116.5], 4.0, 0.02, 2.0, 0.9, 0.006), 0.0)
    place(x, hit("rippler", 26, 127, 3.0, 1.2, dur=5.0), 0.0, 1.0)
    place(x, creak_hi(2.2, body=(300, 620, 1300), rate=(5, 14), seed=44, bright=0.5) * 0.4, 0.5)   # raspar de metal
    place(x, burst(0.3, 100, 2500, 0.002, 0.1, 2, 0.8), 0.0)
    return chain(np.tanh(x * 1.4) / np.tanh(1.4), [("hall", None)], tail=2.0, name="stlow")


def caught():
    x = silence(3.01); r = np.random.default_rng(60)
    place(x, hit("rippler", 28, 127, 1.5, 0.6), 0.0, 1.0)
    place(x, burst(0.35, 80, 6000, 0.0005, 0.1, 2, 1.0), 0.0)
    n = int(2.2 * SR); t = tt(n)
    place(x, bp(r.standard_normal(n), 300, 3500, 2) * np.exp(-t / 0.9) * 0.5 * (0.6 + 0.4 * np.sin(2 * np.pi * 33 * t)), 0.1)   # fita mastigando
    g = glottal(np.linspace(110, 55, int(1.4 * SR)), r, 0.06)
    place(x, formant(g, "a", 0.8, 5) * np.hanning(len(g)) ** 0.5 * 0.7, 0.05)             # rugido
    x = np.tanh(x * 1.5) / np.tanh(1.5)
    return chain(x, [("crush", None)], tail=0.3, name="caught")


def chase():
    n = int(32.59 * SR); t = tt(n); u = t / 32.59; x = np.zeros(n)
    bpm = 78 + 58 * u
    ph = np.cumsum(bpm / 60.0) / SR
    beat = np.diff(np.floor(ph), prepend=0) > 0
    for i in np.where(beat)[0]:
        at = i / SR
        place(x, _thump(75, 42, 0.2, 1.0, 0.055), at)
        place(x, _thump(90, 48, 0.17, 0.6, 0.04), at + 0.22 * (60 / bpm[i]) / 0.7)
    x = lp(x, 500, 2)
    br = _breath_cycle(32.59, 1.6, 350, 4200, [(850, 4, 0.6)], 0.3, 70)
    x += br * (0.4 + 0.6 * u)
    x += lp(brown(32.7)[:n], 90, 2) * 0.3 * u
    ris = bp(RNG.standard_normal(n), 1500, 8000, 2) * u ** 3 * 0.15
    return x + ris


def glitch():
    r = np.random.default_rng(5); x = silence(0.7)
    base = tone(520, 0.12, 0.001, 0.2, 0.7, harm=(1, 0.5, 0.3)) + burst(0.12, 800, 6000, 0.001, 0.08, 2, 0.5)
    t = 0.0
    for k, ln in enumerate([0.11, 0.08, 0.06, 0.05, 0.04, 0.03, 0.02]):
        seg = base[:int(ln * SR)] * r.uniform(0.6, 1.0)
        place(x, seg if k % 2 == 0 else seg[::-1], t)
        t += ln + r.uniform(0.01, 0.05)
    return chain(x, [("crush", None)], tail=0.15, name="glitch")


def signal_lost():
    x = silence(2.79); r = np.random.default_rng(9); n = len(x); t = tt(n)
    st = r.standard_normal(n) * np.exp(-t / 1.1) * 0.9
    st = bp(st, 200, 9000, 2)
    place(x, st, 0.0)
    f = 2200 * (0.12 ** np.clip(t / 2.2, 0, 1))
    x += np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 1.4) * 0.4
    place(x, hit("rippler", 30, 127, 1.5, 0.6), 0.0, 0.9)                                    # CRT desligando
    place(x, burst(0.03, 100, 800, 0.001, 0.01, 2, 0.8), 1.4)
    return np.tanh(x * 1.4) / np.tanh(1.4)


# ------------------------------------------------------------------ ambiências (camas em loop)
def _air(n, lo, hi, level, lfo=0.07, seed=0):
    r = np.random.default_rng(seed); t = tt(n)
    return bp(r.standard_normal(n), lo, hi, 2) * level * (0.6 + 0.4 * np.sin(2 * np.pi * lfo * t + r.uniform(0, 6)))


def _odin_bed(notes, dur, cutoff):
    x = synth("odin", [(p, s, d, v) for p, s, d, v in notes], dur=dur + 2)[: int(dur * SR)]
    return lp(x / (np.abs(x).max() + 1e-9), cutoff, 3) * 0.5


def amb_chapel():
    d = 63.0; n = int(d * SR)
    x = _odin_bed([(50, 0, 28, 70), (57, 0, 28, 55), (48, 29, 29, 70), (55, 29, 29, 55)], d, 800)
    x += _air(n, 400, 1800, 0.03, 0.05, 1) + lp(brown(d + 1)[:n], 120, 2) * 0.25
    y = chain(x[: n], [("hall", None)], tail=3.0, name="ambchapel")[:n]
    return loop_xfade(y, 3.0)


def amb_chrysalis():
    d = 63.0; n = int(d * SR); t = tt(n); r = np.random.default_rng(81)
    sub = np.sin(2 * np.pi * 47 * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.37 * t)) ** 2 * 0.6
    wh = _odin_bed([(83, 0, 30, 50), (84, 30, 30, 50)], d, 1500) * 0.35
    cr = np.zeros(n)
    for _ in range(70):
        place(cr, burst(0.04, 300, 3000, 0.001, 0.015, 2, r.uniform(0.1, 0.5)), r.uniform(0, d - 0.1))
    x = sub + wh + cr * 0.4 + _air(n, 600, 2500, 0.05, 0.11, 2)
    return loop_xfade(chain(x, [("hall", None)], tail=3.0, name="ambchry")[:n], 3.0)


def amb_fluorescent():
    d = 58.0; n = int(d * SR); t = tt(n); r = np.random.default_rng(82)
    h = sum(np.sin(2 * np.pi * 100 * k * t + r.uniform(0, 6)) * (0.5 / k) for k in (1, 2, 3, 5, 7))
    h *= 0.08 * (1 + 0.15 * np.sin(2 * np.pi * 0.21 * t))
    buz = bp(r.standard_normal(n), 3500, 8000, 2) * 0.03 * (0.6 + 0.4 * np.sin(2 * np.pi * 100 * t) ** 2)
    x = h + buz
    for _ in range(9):                                                                    # tubo falhando
        at = r.uniform(2, d - 2)
        for k in range(r.integers(2, 6)):
            place(x, burst(0.03, 1000, 9000, 0.0005, 0.01, 2, r.uniform(0.2, 0.6)), at + k * r.uniform(0.04, 0.09))
    return loop_xfade(room(x, 0.0, "early")[:n] if False else x, 2.0)


def amb_machine_room():
    d = 61.5; n = int(d * SR); t = tt(n); r = np.random.default_rng(83)
    rum = lp(brown(d + 1)[:n], 160, 2) * 0.9
    hu = sum(np.sin(2 * np.pi * 50 * k * t) * (0.2 / k) for k in (1, 2, 3)) * 0.4
    steam = _air(n, 2500, 8000, 0.04, 0.09, 3)
    x = rum * 0.5 + hu + steam
    cl = np.zeros(n)
    for at in np.sort(r.uniform(3, d - 5, 7)):
        place(cl, hit("rippler", int(r.integers(33, 52)), int(r.integers(50, 110)), 1.5, 0.6, dur=3.0), at, r.uniform(0.15, 0.4))
    y = x + chain(cl[:n], [("plate", None)], tail=2.0, name="ambmach")[:n] * 0.9
    return loop_xfade(y, 3.0)


def amb_nursery():
    d = 61.0; n = int(d * SR); t = tt(n); r = np.random.default_rng(84)
    hu = sum(np.sin(2 * np.pi * 60 * k * t + r.uniform(0, 6)) * (0.1 / k) for k in (1, 2, 3)) * 0.5
    x = hu + _air(n, 300, 1500, 0.035, 0.06, 4) + lp(brown(d + 1)[:n], 100, 2) * 0.12
    mb = np.zeros(n)
    keys = [77, 74, 79, 76, 81]
    for k, at in enumerate(np.arange(5.0, d - 6, 9.5)):
        for j in range(5):
            place(mb, hit("kars", keys[(j + k) % 5] - 12, 55, 0.6, 0.25), at + j * 0.7, 0.35)
    y = x + chain(lp(mb[:n], 2600, 2), [("room", None)], tail=1.5, name="ambnurs")[:n] * 0.5
    return loop_xfade(y, 3.0)


def ambience():
    d = 62.5; n = int(d * SR)
    x = _odin_bed([(38, 0, 30, 60), (45, 0, 30, 50), (36, 30, 30, 60), (43, 30, 30, 50)], d, 700)
    x += _air(n, 500, 3000, 0.04, 0.08, 5) + lp(brown(d + 1)[:n], 110, 2) * 0.3
    return loop_xfade(chain(x, [("room", None)], tail=2.0, name="ambgen")[:n], 3.0)


def _steps():
    out = {}
    for i in range(1, 9): out[f"step_concrete_{i}"] = (lambda s=i: step_concrete(s))
    for i in range(1, 7):
        out[f"step_wood_{i}"] = (lambda s=i: step_wood(s)); out[f"step_metal_{i}"] = (lambda s=i: step_metal(s))
        out[f"step_tile_{i}"] = (lambda s=i: step_tile(s)); out[f"step_carpet_{i}"] = (lambda s=i: step_carpet(s))
    for i in range(1, 5): out[f"step_{i}"] = (lambda s=i: step_generic(s))
    return out


RECIPES = {n: globals()[n] for n in ("breath creature_breath heartbeat baby_cry stinger stinger_low caught chase glitch signal_lost "
                                    "amb_chapel amb_chrysalis amb_fluorescent amb_machine_room amb_nursery ambience").split()}
RECIPES.update(_steps())
LOOPS = {"amb_chapel", "amb_chrysalis", "amb_fluorescent", "amb_machine_room", "amb_nursery", "ambience", "heartbeat"}

if __name__ == "__main__":
    for nm in (sys.argv[1:] or list(RECIPES)):
        old = LEVELS.get(nm, {})
        tgt = old.get("lufs") if nm in LOOPS and nm != "heartbeat" else None
        save(nm, RECIPES[nm](), lufs_target=tgt, trim=nm not in LOOPS)
