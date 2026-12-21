"""Lote A — interface, foley de mão e câmera (v6). Camadas: transiente + corpo + textura; sala curta no SoundCraft.
python3.12 tools/audio_v6/sfx_a.py [nome ...]
"""
import sys
from lib import *


def hit(plug, pitch, vel, keep, fade=0.03, dur=None, gain=1.0):
    x = synth(plug, [(pitch, 0.05, 0.4, vel)], dur=dur or (keep + 1.5))
    n = int(keep * SR); y = x[int(0.05 * SR) - 20: int(0.05 * SR) - 20 + n].copy()
    k = int(fade * SR); y[-k:] *= np.linspace(1, 0, k)
    return y * gain


def room(x, tail=0.8, kind="early"):
    return chain(x, [(kind, None)], tail=tail, name=kind)


def crinkle(dur, n_ev=40, lo=2500, hi=9000, seed=0, level=1.0):
    r = np.random.default_rng(seed); buf = silence(dur)
    for _ in range(n_ev):
        at = r.uniform(0, dur * 0.9); a = r.uniform(0.004, 0.02)
        place(buf, burst(a * 2.5, lo * r.uniform(0.8, 1.4), hi * r.uniform(0.6, 1.0), 0.0008, a, 2, r.uniform(0.3, 1.0)), at)
    t = np.linspace(0, 1, len(buf))
    return buf * np.sin(np.pi * t) ** 0.6 * level


def swoosh(dur, lo, hi, peak_at=0.4, level=1.0):
    n = int(dur * SR); t = np.linspace(0, 1, n)
    e = np.where(t < peak_at, (t / peak_at) ** 1.6, ((1 - t) / (1 - peak_at)) ** 1.3)
    return bp(RNG.standard_normal(n), lo, hi, 2) * e * level


# ------------------------------------------------------------------ interface (câmera/laptop do Carlito)
def ui_click():
    x = silence(0.4)
    place(x, burst(0.02, 1800, 7000, 0.0005, 0.006, 2, 1.0), 0.0)
    place(x, tone(190, 0.05, 0.0008, 0.02, 0.6), 0.0)
    place(x, burst(0.012, 4000, 9000, 0.0005, 0.003, 2, 0.35), 0.014)   # retorno da mola
    return room(lp(x, 9000, 2), 0.3)


def ui_hover():
    x = silence(0.36)
    place(x, burst(0.03, 2500, 6500, 0.002, 0.012, 2, 0.8), 0.0)
    place(x, tone(1200, 0.05, 0.002, 0.02, 0.15), 0.0)
    return lp(x, 7000, 2)


def ui_tick():
    x = silence(0.16)
    place(x, burst(0.015, 2200, 8000, 0.0004, 0.004, 2, 1.0), 0.0)
    return x


def ui_clunk():
    x = silence(0.52)
    place(x, hit("rippler", 38, 90, 0.5, 0.15), 0.0, 0.7)
    place(x, burst(0.05, 120, 900, 0.001, 0.02, 2, 0.9), 0.0)
    place(x, burst(0.01, 2500, 7000, 0.0005, 0.004, 2, 0.5), 0.0)
    return room(lp(x, 5000, 2), 0.4)


def ui_error():
    x = silence(0.6)
    for at, f in ((0.0, 170), (0.17, 118)):
        place(x, tone(f, 0.2, 0.004, 0.1, 0.7, harm=(1, 0, 0.4, 0, 0.25)), at)
    x = lp(x, 2200, 2)
    return chain(x, [("lofi", {"bits": 9, "sample_rate": 12000, "noise": 0, "mix": 60})], tail=0.2, name="uierr")


def keypad_beep():
    x = silence(0.30)
    place(x, tone(1350, 0.22, 0.003, 0.2, 0.7) + tone(1830, 0.22, 0.003, 0.2, 0.5), 0.0)
    x = lp(x, 4500, 2)
    return chain(x, [("lofi", {"bits": 10, "sample_rate": 16000, "noise": 0, "mix": 45})], tail=0.1, name="kbeep")


def switch():
    x = silence(0.40)
    place(x, burst(0.01, 1500, 7000, 0.0004, 0.003, 2, 1.0), 0.0)
    place(x, hit("rippler", 90, 100, 0.12, 0.05), 0.0, 0.18)
    place(x, burst(0.012, 2500, 8000, 0.0004, 0.004, 2, 0.8), 0.045)
    place(x, tone(140, 0.06, 0.001, 0.025, 0.5), 0.045)
    return room(x, 0.3)


def battery_low():
    x = silence(0.31)
    place(x, tone(2350, 0.26, 0.004, 0.25, 0.8), 0.0)
    x = lp(x, 5000, 2)
    return chain(x, [("lofi", {"bits": 10, "sample_rate": 14000, "noise": 0, "mix": 40})], tail=0.1, name="batlow")


def nv_on():
    n = int(0.6 * SR); t = np.linspace(0, 1, n)
    f = 900 * (7.0 ** t)
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * (t ** 0.8) * (1 - t) ** 0.4 * 0.5
    y += burst(0.6, 3000, 9000, 0.05, 0.4, 2, 0.12)
    y[:int(0.02 * SR)] *= np.linspace(0, 1, int(0.02 * SR))
    pop = burst(0.02, 200, 2500, 0.0005, 0.006, 2, 0.9)
    place(y, pop, 0.55)
    return y


def nv_off():
    n = int(0.35 * SR); t = np.linspace(0, 1, n)
    f = 5500 * (0.1 ** t)
    y = np.sin(2 * np.pi * np.cumsum(f) / SR) * (1 - t) ** 1.3 * 0.5
    place(y, burst(0.015, 300, 3000, 0.0005, 0.005, 2, 0.8), 0.0)
    return y


def zoom_servo():
    n = int(0.8 * SR); t = tt(n); u = t / 0.8
    f = 240 + 140 * np.sin(np.pi * u)
    mot = (2 * ((np.cumsum(f) / SR) % 1) - 1) * 0.5
    mot = lp(mot, 1800, 2) * (np.minimum(1, t / 0.08) * np.minimum(1, (0.8 - t) / 0.12))
    gear = bp(RNG.standard_normal(n), 1500, 5000, 2) * 0.12 * (0.6 + 0.4 * np.sin(2 * np.pi * 38 * t))
    y = mot + gear * (np.minimum(1, t / 0.08) * np.minimum(1, (0.8 - t) / 0.12))
    return room(y, 0.3)


def camera_on():
    x = silence(1.73)
    place(x, burst(0.02, 800, 6000, 0.0005, 0.006, 2, 1.0), 0.0)                    # relé
    place(x, hit("rippler", 45, 80, 0.3, 0.1), 0.0, 0.4)
    n = int(0.9 * SR); t = tt(n); u = t / 0.9
    f = 260 + 700 * u ** 1.4
    w = lp((2 * ((np.cumsum(f) / SR) % 1) - 1), 1600, 2) * 0.22 * np.minimum(1, t / 0.15) * np.minimum(1, (0.9 - t) / 0.2)
    place(x, w + bp(RNG.standard_normal(n), 1800, 6000, 2) * 0.05 * np.minimum(1, t / 0.2), 0.12)
    place(x, tone(1000, 0.09, 0.003, 0.08, 0.35), 1.2)                              # bip do REC
    place(x, tone(1000, 0.09, 0.003, 0.08, 0.35), 1.34)
    place(x, hit("rippler", 55, 70, 0.2, 0.08), 1.05, 0.25)                          # trava da fita
    return room(x, 0.5)


def gesture_door():
    x = swoosh(0.34, 300, 2200, 0.5, 0.5)
    place(x, tone(120, 0.1, 0.01, 0.06, 0.25), 0.0)
    return x


def gesture_turn():
    x = silence(0.22)
    for i in range(3):
        place(x, burst(0.01, 1500, 6000, 0.0004, 0.003, 2, 0.8), 0.03 + i * 0.05)
        place(x, tone(300 + 40 * i, 0.02, 0.001, 0.01, 0.2), 0.03 + i * 0.05)
    return x


def inventory_open():
    x = silence(0.69)
    place(x, swoosh(0.35, 500, 3500, 0.35, 0.6), 0.0)
    place(x, crinkle(0.25, 14, 1500, 6000, 3, 0.35), 0.05)
    place(x, hit("kars", 96, 70, 0.2, 0.08), 0.3, 0.12)                              # fivela
    place(x, burst(0.05, 150, 800, 0.003, 0.02, 2, 0.6), 0.02)
    return room(lp(x, 8000, 2), 0.4)


def inventory_close():
    x = silence(0.65)
    place(x, swoosh(0.3, 400, 2800, 0.6, 0.55), 0.0)
    place(x, burst(0.06, 120, 700, 0.003, 0.025, 2, 0.8), 0.28)
    place(x, hit("kars", 92, 65, 0.15, 0.06), 0.3, 0.1)
    return room(lp(x, 8000, 2), 0.4)


def pickup():
    x = silence(0.70)
    place(x, burst(0.14, 500, 3500, 0.01, 0.07, 2, 0.8), 0.0)
    place(x, crinkle(0.12, 8, 2000, 7000, 11, 0.3), 0.02)
    place(x, hit("kars", 100, 80, 0.4, 0.15), 0.12, 0.22)                           # tilintar
    return room(lp(x, 9000, 2), 0.6)


def paper():
    x = crinkle(0.7, 46, 2500, 9000, 1, 1.0)
    place(x, swoosh(0.18, 600, 3000, 0.4, 0.35), 0.0)
    return lp(x, 10000, 2)


def page_turn():
    x = silence(0.6)
    place(x, swoosh(0.28, 900, 5500, 0.35, 0.8), 0.0)
    place(x, crinkle(0.18, 10, 3000, 8000, 5, 0.5), 0.2)
    place(x, burst(0.012, 3000, 9000, 0.0005, 0.004, 2, 0.5), 0.3)
    return room(x, 0.3)


def map_paper():
    x = silence(1.3)
    place(x, swoosh(0.4, 400, 3500, 0.4, 0.7), 0.0)
    place(x, crinkle(0.55, 60, 2000, 8500, 2, 1.0), 0.15)
    place(x, swoosh(0.3, 700, 4500, 0.5, 0.5), 0.75)
    place(x, crinkle(0.3, 20, 2500, 8000, 9, 0.6), 0.85)
    return room(lp(x, 10000, 2), 0.5)


# ------------------------------------------------------------------ fechaduras
def lock_accept():
    x = silence(1.15)
    place(x, hit("rippler", 84, 100, 0.2, 0.05), 0.0, 0.5)
    place(x, burst(0.01, 2000, 8000, 0.0004, 0.003, 2, 1.0), 0.0)
    place(x, burst(0.01, 1500, 7000, 0.0004, 0.003, 2, 0.8), 0.14)
    place(x, hit("rippler", 43, 120, 0.5, 0.15), 0.3, 0.9)                           # trinco cai
    place(x, burst(0.04, 100, 1200, 0.002, 0.015, 2, 0.8), 0.3)
    place(x, hit("kars", 88, 70, 0.6, 0.2), 0.62, 0.22)                              # ping de sucesso (sutil)
    return room(x, 0.7, "room")


def lock_reject():
    x = silence(0.54)
    place(x, burst(0.02, 1800, 7000, 0.0004, 0.005, 2, 1.0), 0.0)
    place(x, hit("rippler", 55, 110, 0.3, 0.1), 0.0, 0.8)
    n = int(0.25 * SR); t = tt(n)
    buz = lp((2 * ((np.cumsum(np.full(n, 95.0)) / SR) % 1) - 1), 900, 2) * np.exp(-t / 0.1) * 0.5
    place(x, buz, 0.04)
    return room(x, 0.3)


def _rattle(seed, pitches):
    r = np.random.default_rng(seed); x = silence(0.72); t = 0.0
    for p in pitches:
        place(x, hit("rippler", p, int(r.integers(70, 110)), 0.15, 0.05), t, 0.45)
        place(x, burst(0.012, 1500, 6000, 0.0004, 0.004, 2, 0.9), t)
        t += r.uniform(0.07, 0.16)
    return room(x, 0.35)


def door_locked(): return _rattle(1, [62, 55, 62, 50])
def door_locked_b(): return _rattle(2, [58, 52, 60])
def door_locked_c(): return _rattle(3, [65, 57, 63, 55, 60])


RECIPES = {n: f for n, f in list(globals().items()) if callable(f) and n in (
    "ui_click ui_hover ui_tick ui_clunk ui_error keypad_beep switch battery_low nv_on nv_off zoom_servo camera_on gesture_door gesture_turn "
    "inventory_open inventory_close pickup paper page_turn map_paper lock_accept lock_reject door_locked door_locked_b door_locked_c").split()}

if __name__ == "__main__":
    for nm in (sys.argv[1:] or list(RECIPES)):
        save(nm, RECIPES[nm]())
