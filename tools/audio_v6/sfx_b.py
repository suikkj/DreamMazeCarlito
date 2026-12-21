"""Lote B — portas, móveis, elevadores, VHS, mecanismos, velas, sino (v6).
python3.12 tools/audio_v6/sfx_b.py [nome ...]
"""
import sys
from lib import *
from dsp import creak, metal_hit, wood_hit, reson, modal
from sfx_a import hit, room, crinkle, swoosh


def creak_hi(dur, body=(700, 1500, 3200), rate=(14, 48), seed=0, bright=0.55):
    """Rangido com brilho: o corpo ressonante + um ar de 3-9 kHz acompanhando o atrito (ref. door_creak tem 44% em 2-8k)."""
    r = np.random.default_rng(seed)
    c = creak(dur, rate, body, r, 0.4)
    n = len(c)
    e = np.abs(c); e = lp(e, 40, 1); e = e / (e.max() + 1e-9)
    air = bp(r.standard_normal(n), 3000, 9000, 2) * e * bright
    return c + air


# ------------------------------------------------------------------ portas
def door():
    x = silence(2.44)
    place(x, creak_hi(0.9, seed=3, bright=0.35) * np.hanning(int(0.9 * SR)) ** 0.5 * 0.35, 0.0)
    place(x, hit("rippler", 36, 120, 0.9, 0.3), 1.0, 0.9)                       # batida na batente
    place(x, burst(0.08, 80, 1100, 0.002, 0.03, 2, 0.9), 1.0)
    place(x, hit("rippler", 62, 90, 0.4, 0.1), 1.02, 0.25)                      # tranca
    place(x, burst(0.01, 2500, 8000, 0.0004, 0.004, 2, 0.5), 1.0)
    return room(x, 1.2, "room")


def door_creak():
    x = lp(creak_hi(3.12, seed=7, bright=0.12), 3200, 2)
    n = len(x); u = np.linspace(0, 1, n)
    x *= (np.sin(np.pi * u) ** 0.7)
    return room(x * 0.8, 1.0, "room")


def drawer_open():
    x = silence(1.02)
    place(x, swoosh(0.55, 250, 1800, 0.35, 0.5), 0.0)                           # madeira deslizando
    place(x, creak(0.5, (30, 90), (350, 800, 1500), np.random.default_rng(4), 0.3) * 0.18, 0.05)
    place(x, hit("rippler", 45, 90, 0.35, 0.12), 0.6, 0.45)                     # bate no limite do trilho
    place(x, burst(0.04, 150, 1500, 0.002, 0.02, 2, 0.7), 0.6)
    return room(x, 0.6, "room")


def cabinet_open():
    x = silence(2.01)
    place(x, creak_hi(1.1, body=(1200, 2400, 4200), rate=(8, 26), seed=9, bright=0.5) * 0.3, 0.1)  # dobradiça de aço
    place(x, hit("rippler", 66, 70, 0.9, 0.3), 0.0, 0.5)                         # trinco
    place(x, burst(0.012, 2500, 8000, 0.0004, 0.004, 2, 0.9), 0.0)
    place(x, hit("rippler", 40, 100, 0.8, 0.3), 1.25, 0.6)                       # porta bate aberta
    place(x, burst(0.05, 100, 1500, 0.002, 0.02, 2, 0.7), 1.25)
    return room(x, 1.0, "room")


def box_open():
    x = silence(1.79)
    place(x, crinkle(0.5, 36, 1200, 5500, 8, 0.7), 0.0)                          # fita/papelão
    place(x, swoosh(0.25, 300, 2000, 0.4, 0.4), 0.1)
    place(x, hit("rippler", 43, 85, 0.6, 0.2), 0.5, 0.5)                         # tampa sobe
    place(x, creak(0.7, (20, 60), (500, 1100, 2000), np.random.default_rng(5), 0.3) * 0.14, 0.45)
    place(x, burst(0.04, 150, 900, 0.002, 0.02, 2, 0.6), 1.1)
    return room(x, 0.8, "room")


def safe_open():
    x = silence(2.01)
    for i, at in enumerate((0.0, 0.22, 0.5)):
        place(x, hit("rippler", 38 + 3 * i, 120, 0.4, 0.12), at, 0.9)           # pinos do cofre
        place(x, burst(0.02, 1500, 6500, 0.0004, 0.006, 2, 1.0), at)
    place(x, hit("rippler", 34, 127, 1.0, 0.4), 0.9, 1.0)                        # alavanca / trinco pesado
    place(x, creak_hi(0.8, body=(900, 2000, 3600), rate=(10, 30), seed=2, bright=0.3) * 0.22, 1.15)
    place(x, burst(0.06, 80, 900, 0.003, 0.03, 2, 0.8), 0.9)
    return room(x, 1.0, "room")


def secret_wall():
    x = silence(5.31)
    r = np.random.default_rng(8); n = len(x); t = tt(n)
    rum = lp(brown(5.4)[:n], 140, 2) * 0.9 * np.sin(np.pi * np.clip(t / 5.2, 0, 1)) ** 0.6
    grit = bp(r.standard_normal(n), 400, 2200, 2) * 0.28 * np.sin(np.pi * np.clip(t / 5.2, 0, 1)) ** 0.8 * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t))
    x = rum + grit
    for at in (0.1, 2.4, 4.7):
        place(x, hit("rippler", 31, 127, 1.2, 0.5), at, 0.8)                     # blocos assentando
    for _ in range(22):                                                         # poeira / pedrinhas
        place(x, burst(0.03, 1500, 6000, 0.001, 0.01, 2, r.uniform(0.1, 0.4)), r.uniform(0.3, 5.0))
    return room(x, 1.6, "hall")


def chrysalis_open():
    n = int(7.01 * SR); t = tt(n); r = np.random.default_rng(12)
    u = np.clip(t / 6.9, 0, 1)
    wet = bp(r.standard_normal(n), 250, 1800, 2) * 0.35 * np.sin(np.pi * u) * (0.5 + 0.5 * np.sin(2 * np.pi * 3.2 * t) ** 2)
    low = tone(48, n / SR, 0.5, 5.0, 0.8, harm=(1, 0.5, 0.3)) * np.sin(np.pi * u) ** 0.7
    x = wet + low
    for _ in range(40):                                                         # estalos orgânicos
        place(x, burst(0.03, 400, 3500, 0.001, 0.012, 2, r.uniform(0.2, 0.8)), r.uniform(0.5, 6.3))
    place(x, hit("rippler", 29, 127, 2.0, 0.8), 3.2, 0.8)
    return room(x, 2.0, "hall")


# ------------------------------------------------------------------ elevador
def elevator_arrive():
    x = silence(3.50)
    place(x, hit("rippler", 91, 100, 1.4, 0.5), 0.0, 0.5)                        # ding
    place(x, hit("kars", 98, 80, 0.8, 0.3), 0.0, 0.2)
    place(x, hit("rippler", 36, 110, 0.7, 0.25), 1.2, 0.7)                       # freio
    place(x, creak_hi(0.9, body=(500, 1100, 2400), rate=(12, 36), seed=11, bright=0.3) * 0.3, 1.5)
    place(x, burst(0.1, 80, 800, 0.004, 0.04, 2, 0.5), 1.2)
    return room(x, 1.5, "room")


def freight_elevator():
    x = silence(5.81); r = np.random.default_rng(14); n = len(x); t = tt(n)
    rum = lp(brown(5.9)[:n], 180, 2) * 0.8 * np.minimum(1, t / 0.5) * np.minimum(1, (5.8 - t) / 0.6)
    chain_n = bp(r.standard_normal(n), 800, 4500, 2) * 0.18 * (0.5 + 0.5 * np.sin(2 * np.pi * 7.5 * t)) ** 2
    x = rum + chain_n
    for k in range(18):                                                         # elos de corrente
        place(x, hit("rippler", 70 + int(r.integers(-4, 5)), int(r.integers(50, 100)), 0.2, 0.08), 0.4 + k * 0.28 + r.uniform(-0.03, 0.03), 0.2)
    place(x, hit("rippler", 34, 127, 1.2, 0.5), 0.0, 0.9)                        # partida
    place(x, hit("rippler", 31, 127, 1.5, 0.6), 5.0, 1.0)                        # trava
    place(x, creak_hi(1.5, seed=15, bright=0.4) * 0.3, 0.2)                      # grade pantográfica
    return room(x, 1.6, "room")


# ------------------------------------------------------------------ mecanismos
def fuse_insert():
    x = silence(2.15)
    place(x, hit("rippler", 80, 90, 0.3, 0.1), 0.0, 0.5)                          # porcelana no encaixe
    place(x, burst(0.01, 2000, 8000, 0.0004, 0.004, 2, 0.9), 0.0)
    place(x, hit("rippler", 52, 120, 0.6, 0.2), 0.12, 0.7)                       # mola de contato
    place(x, burst(0.2, 3000, 9000, 0.0005, 0.06, 2, 0.35), 0.15)                # faísca
    place(x, tone(120, 0.5, 0.01, 0.3, 0.3, harm=(1, 0.5, 0.35)), 0.2)           # zumbido de contato
    return room(x, 1.0, "room")


def valve_turn():
    x = silence(3.02)
    place(x, creak_hi(2.6, body=(380, 760, 1500), rate=(7, 22), seed=16, bright=0.45) * 0.7, 0.1)
    for k in range(6):
        place(x, hit("rippler", 45 + 2 * (k % 3), int(80 + 5 * k), 0.35, 0.12), 0.25 + k * 0.42, 0.55)   # rosca batendo
    place(x, bp(RNG.standard_normal(len(x)), 2500, 8000, 2) * 0.05 * np.sin(np.pi * np.linspace(0, 1, len(x))), 0.0)  # vapor vazando
    return room(x, 1.2, "room")


def power_up():
    n = int(2.51 * SR); t = tt(n); u = t / 2.5
    f = 60 * (3.4 ** u)
    hum = lp((2 * ((np.cumsum(f) / SR) % 1) - 1), 700, 2) * 0.5 * np.minimum(1, t / 0.3) * np.minimum(1, (2.5 - t) / 0.3)
    hum += bp(RNG.standard_normal(n), 1500, 6000, 2) * 0.08 * u
    x = hum
    place(x, hit("rippler", 40, 127, 0.8, 0.3), 0.0, 0.9)                         # relé principal
    place(x, hit("rippler", 45, 120, 0.6, 0.2), 1.1, 0.6)
    place(x, burst(0.02, 1500, 7000, 0.0004, 0.006, 2, 1.0), 0.0)
    place(x, tone(120, 0.6, 0.2, 0.5, 0.35, harm=(1, 0.6, 0.4)), 1.9)             # 120 Hz estabiliza
    return room(x, 0.8, "room")


def phone_dead():
    n = int(3.09 * SR); t = tt(n)
    dial = (np.sin(2 * np.pi * 350 * t) + np.sin(2 * np.pi * 440 * t)) * 0.3
    dial *= np.minimum(1, t / 0.05) * np.minimum(1, (3.09 - t) / 0.2)
    x = lp(bp(dial, 300, 3400, 2) + bp(RNG.standard_normal(n), 400, 3200, 2) * 0.05 * (0.5 + 0.5 * np.sin(2 * np.pi * 0.7 * t)), 3400, 2)
    place(x, burst(0.012, 800, 4500, 0.0004, 0.004, 2, 0.8), 0.0)
    return chain(x, [("lofi", {"bits": 11, "sample_rate": 8000, "noise": 0, "mix": 55})], tail=0.1, name="phone")


# ------------------------------------------------------------------ VHS
def vhs_insert():
    x = silence(1.56)
    place(x, burst(0.1, 200, 2500, 0.005, 0.04, 2, 0.7), 0.0)                      # entra na boca do VCR
    place(x, hit("rippler", 47, 100, 0.4, 0.15), 0.18, 0.6)
    n = int(0.7 * SR); t = tt(n)
    w = lp((2 * ((np.cumsum(np.full(n, 150 + 120 * (t / 0.7))) / SR) % 1) - 1), 1400, 2) * 0.2 * np.minimum(1, t / 0.1) * np.minimum(1, (0.7 - t) / 0.15)
    place(x, w + bp(RNG.standard_normal(n), 1500, 6500, 2) * 0.05, 0.35)           # motor puxa a fita
    place(x, hit("rippler", 55, 110, 0.4, 0.15), 1.1, 0.5)                         # trava o carretel
    place(x, burst(0.01, 2000, 8000, 0.0004, 0.004, 2, 0.8), 1.1)
    return room(x, 0.5)


def vhs_eject():
    x = silence(0.96)
    place(x, hit("rippler", 52, 110, 0.4, 0.15), 0.0, 0.6)
    place(x, burst(0.01, 2000, 8000, 0.0004, 0.004, 2, 0.8), 0.0)
    n = int(0.45 * SR); t = tt(n)
    w = lp((2 * ((np.cumsum(np.full(n, 270 - 120 * (t / 0.45))) / SR) % 1) - 1), 1300, 2) * 0.2 * np.minimum(1, t / 0.05) * np.minimum(1, (0.45 - t) / 0.1)
    place(x, w, 0.1)
    place(x, burst(0.15, 200, 2500, 0.01, 0.07, 2, 0.5), 0.5)
    place(x, hit("rippler", 43, 90, 0.3, 0.1), 0.62, 0.4)
    return room(x, 0.4)


def vhs_rewind():
    n = int(4.0 * SR); t = tt(n)
    m = lp((2 * ((np.cumsum(np.full(n, 520.0)) / SR) % 1) - 1), 2200, 2) * 0.16
    g = bp(RNG.standard_normal(n), 2000, 7000, 2) * 0.12 * (0.6 + 0.4 * np.sin(2 * np.pi * 21 * t))
    ticks = np.zeros(n)
    for at in np.arange(0, 4.0, 1 / 21):
        place(ticks, burst(0.008, 2500, 8000, 0.0003, 0.003, 2, 0.5), at)
    x = m + g + ticks * 0.6 + bp(RNG.standard_normal(n), 400, 1500, 2) * 0.04
    x = lp(x, 9000, 2)
    return loop_xfade(x, 0.3)


def loop_xfade(x, xf):
    n = int(xf * SR); w = np.linspace(0, 1, n)
    head = x[:n] * w + x[-n:] * (1 - w)
    return np.concatenate([head, x[n:-n]])


def vhs_hiss():
    n = int(8.4 * SR); t = tt(n); r = np.random.default_rng(21)
    h = bp(r.standard_normal(n), 800, 9000, 2) * 0.22 * (0.7 + 0.3 * np.sin(2 * np.pi * 0.37 * t + 1))
    band = bp(r.standard_normal(n), 3000, 6000, 2) * 0.1 * (0.5 + 0.5 * np.sin(2 * np.pi * 1.9 * t)) ** 3     # faixa de tracking
    drop = np.ones(n)
    for c in (1.7, 4.4, 6.9):
        drop *= 1 - 0.55 * np.exp(-((t - c) / 0.06) ** 2)
    x = (h + band) * drop + brown(8.6)[:n] * 0.05
    return loop_xfade(x, 0.4)


# ------------------------------------------------------------------ velas e sino
def candle_light():
    x = silence(2.61)
    sc = bp(RNG.standard_normal(int(0.22 * SR)), 1800, 6500, 2) * np.hanning(int(0.22 * SR)) ** 0.7 * 0.8
    place(x, sc, 0.0)                                                             # risca o fósforo
    place(x, burst(0.05, 300, 2500, 0.004, 0.02, 2, 0.8), 0.18)                   # acende
    n = int(2.2 * SR); t = tt(n)
    fl = bp(RNG.standard_normal(n), 500, 2500, 2) * 0.06 * (0.5 + 0.5 * np.sin(2 * np.pi * 7 * t) ** 2) * np.exp(-t / 1.5)
    place(x, fl, 0.25)
    place(x, hit("kars", 95, 50, 0.3, 0.1), 0.02, 0.05)
    return room(x, 0.8, "room")


def candle_out():
    x = silence(1.71)
    place(x, swoosh(0.3, 500, 3500, 0.2, 0.7), 0.0)                               # sopro
    n = int(1.2 * SR); t = tt(n)
    place(x, bp(RNG.standard_normal(n), 2500, 8000, 2) * 0.1 * np.exp(-t / 0.5), 0.2)   # fumaça chiando
    place(x, burst(0.02, 400, 3000, 0.001, 0.008, 2, 0.5), 0.3)
    return room(x, 0.6, "room")


def chapel_bell():
    x = silence(10.24)
    place(x, hit("rippler", 55, 127, 3.0, 1.0, dur=6.0), 0.0, 1.0)
    place(x, hit("rippler", 67, 100, 2.5, 1.0, dur=5.0), 0.01, 0.45)
    place(x, burst(0.03, 1500, 7000, 0.0003, 0.01, 2, 0.8), 0.0)
    y = chain(x, [("hall", None)], tail=5.0, name="bell")
    return y[: int(10.3 * SR)]


RECIPES = {n: globals()[n] for n in (
    "door door_creak drawer_open cabinet_open box_open safe_open secret_wall chrysalis_open elevator_arrive freight_elevator "
    "fuse_insert valve_turn power_up phone_dead vhs_insert vhs_eject vhs_rewind vhs_hiss candle_light candle_out chapel_bell").split()}
LOOPS = {"vhs_rewind", "vhs_hiss"}

if __name__ == "__main__":
    for nm in (sys.argv[1:] or list(RECIPES)):
        save(nm, RECIPES[nm](), trim=nm not in ("chapel_bell",), lufs_target=(None))
