#!/usr/bin/env python3
"""Gera as texturas PBR procedurais do painel interno do elevador (b01_keypad).

Saida (em assets/textures/keypad/):
  steel_albedo.png   512x768  aco escovado: brilho em faixas, micro-riscos, manchas
  steel_rough.png    512x768  rugosidade relativa (0..1; multiplicada pela rugosidade do material)
  plastic_albedo.png 384x512  plastico tecnico: grao fino, riscos de uso, sujeira
  plastic_rough.png  384x512  rugosidade relativa do plastico
  shadow_soft.png    128x176  RGBA: sombra de contato (alpha) ao redor da carcaça
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

OUT = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
OUT.mkdir(parents=True, exist_ok=True)

rng = np.random.default_rng(20261220)


def blur1d(a: np.ndarray, k: int) -> np.ndarray:
    if k <= 1:
        return a
    ker = np.ones(k, dtype=np.float64) / k
    return np.convolve(a, ker, mode="same")


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def gauss_blob(xx, yy, cx, cy, rx, ry, angle=0.0):
    ca, sa = np.cos(angle), np.sin(angle)
    dx = xx - cx
    dy = yy - cy
    u = (dx * ca + dy * sa) / rx
    v = (-dx * sa + dy * ca) / ry
    return np.exp(-0.5 * (u * u + v * v))


def edge_region(w, h, margin, corner=0.0):
    """0 no centro, 1 na borda mais proxima (distancia euclidiana normalizada)."""
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    dx = np.minimum(xx, w - 1 - xx)
    dy = np.minimum(yy, h - 1 - yy)
    d = np.minimum(dx, dy)
    return 1.0 - smoothstep(0.0, margin, d)


# --------------------------------------------------------------------- aco
def make_steel(w=512, h=768):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    u = xx / (w - 1)
    v = yy / (h - 1)

    # escovado: faixas horizontais finas (1D em y) com correlacao em x
    row = rng.normal(0.0, 1.0, h)
    row = blur1d(row, 3) * 0.55 + blur1d(rng.normal(0.0, 1.0, h), 11) * 0.45
    row = row / (np.abs(row).max() + 1e-6)
    brush = np.repeat(row[:, None], w, axis=1)
    # quebra o brilho ao longo de x com um ruido bem suave (reflexo irregular)
    col = blur1d(rng.normal(0.0, 1.0, w), 90)
    col = col / (np.abs(col).max() + 1e-6)
    brush = brush * (0.82 + 0.18 * col[None, :])

    fine = rng.normal(0.0, 1.0, (h, w))
    fine = 0.5 * fine + 0.5 * np.roll(fine, 1, axis=1)

    # manchas grandes (maos/dedo): mais escuras e um pouco mais "alisadas"
    smudge = (
        0.55 * gauss_blob(xx, yy, 0.22 * w, 0.62 * h, 0.20 * w, 0.16 * h, 0.3)
        + 0.45 * gauss_blob(xx, yy, 0.78 * w, 0.34 * h, 0.17 * w, 0.20 * h, -0.2)
        + 0.35 * gauss_blob(xx, yy, 0.62 * w, 0.86 * h, 0.26 * w, 0.10 * h, 0.1)
        + 0.30 * gauss_blob(xx, yy, 0.30 * w, 0.10 * h, 0.22 * w, 0.08 * h, -0.1)
    )
    smudge = np.clip(smudge, 0.0, 1.0)

    # sujeira nas bordas (onde a mao encosta e onde a chapa encosta na parede)
    edge = edge_region(w, h, 0.085 * w)
    grime = edge * (0.55 + 0.45 * blur1d(rng.normal(0.0, 1.0, h), 5)[:, None] * 0.0 + 0.45 * rng.random((h, w)))

    base = 0.665
    val = base * (1.0 + 0.075 * brush + 0.028 * fine)
    val *= 1.0 - 0.085 * smudge
    val *= 1.0 - 0.16 * grime
    # leve luz de cima para baixo (o painel pega luz do topo)
    val *= 0.955 + 0.09 * (1.0 - v)

    # micro-riscos retos
    scratches = np.zeros((h, w), dtype=np.float64)
    for _ in range(46):
        x0 = rng.uniform(0, w)
        y0 = rng.uniform(0, h)
        ang = rng.normal(0.0, 0.28) + (0.0 if rng.random() < 0.8 else 1.2)
        ln = rng.uniform(18, 110)
        amp = rng.uniform(0.035, 0.10) * rng.choice([-1.0, 1.0])
        thr = rng.uniform(0.35, 0.8)
        for t in np.linspace(0.0, 1.0, int(ln)):
            p = t * ln
            px = int(round(x0 + np.cos(ang) * p))
            py = int(round(y0 + np.sin(ang) * p * 0.55))
            if 0 <= px < w and 0 <= py < h:
                scratches[py, px] = max(scratches[py, px], amp * (1.0 - 0.55 * t)) if amp > 0 else min(scratches[py, px], amp * (1.0 - 0.55 * t))
    val = val * (1.0 + scratches)

    albedo = np.clip(val, 0.0, 1.0)
    # aco: leve esverdeado/frio como o resto da cabine
    rgb = np.stack([albedo * 0.985, albedo * 1.0, albedo * 0.975], axis=-1)
    Image.fromarray((np.clip(rgb, 0, 1) * 255.0 + 0.5).astype(np.uint8), "RGB").save(OUT / "steel_albedo.png")

    # rugosidade relativa: 1.0 = rugosidade nominal; manchas alisam, sujeira/riscos asperizam
    r = 0.93 + 0.055 * brush + 0.02 * fine
    r = r * (1.0 - 0.30 * smudge) + 0.10 * smudge
    r = r + 0.10 * grime
    r = r + np.abs(scratches) * 0.9
    r = np.clip(r, 0.45, 1.15) / 1.15
    Image.fromarray((r * 255.0 + 0.5).astype(np.uint8), "L").save(OUT / "steel_rough.png")


# ----------------------------------------------------------------- plastico
def make_plastic(w=384, h=512):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)

    # grao fino de plastico moldado
    grain = rng.normal(0.0, 1.0, (h, w))
    grain = 0.55 * grain + 0.25 * np.roll(grain, 1, axis=1) + 0.20 * np.roll(grain, 1, axis=0)
    grain = blur1d(grain.reshape(h, w).mean(axis=1), 1)[:, None] * 0.0 + grain

    # marcas de uso: manchas onde os dedos passam (mais claras/oleosas) e sujeira
    dark = (
        0.9 * gauss_blob(xx, yy, 0.50 * w, 0.40 * h, 0.30 * w, 0.20 * h, 0.2)
        + 0.6 * gauss_blob(xx, yy, 0.18 * w, 0.80 * h, 0.20 * w, 0.14 * h, -0.3)
    )
    dark = np.clip(dark, 0.0, 1.0)
    light = (
        0.75 * gauss_blob(xx, yy, 0.80 * w, 0.22 * h, 0.16 * w, 0.12 * h, 0.5)
        + 0.55 * gauss_blob(xx, yy, 0.35 * w, 0.62 * h, 0.24 * w, 0.07 * h, 0.0)
    )
    light = np.clip(light, 0.0, 1.0)
    edge = edge_region(w, h, 0.10 * w)

    val = 0.92 + 0.045 * grain
    val *= 1.0 - 0.10 * dark
    val *= 1.0 + 0.12 * light
    val *= 1.0 - 0.12 * edge * (0.6 + 0.4 * rng.random((h, w)))

    # riscos curtos e claros (uso)
    sc = np.zeros((h, w))
    for _ in range(26):
        x0 = rng.uniform(0, w)
        y0 = rng.uniform(0, h)
        ang = rng.uniform(-1.0, 1.0) + (0.0 if rng.random() < 0.6 else 1.57)
        ln = rng.uniform(8, 40)
        amp = rng.uniform(0.05, 0.14)
        for t in np.linspace(0.0, 1.0, int(ln)):
            p = t * ln
            px = int(round(x0 + np.cos(ang) * p))
            py = int(round(y0 + np.sin(ang) * p))
            if 0 <= px < w and 0 <= py < h:
                sc[py, px] = max(sc[py, px], amp * (1.0 - 0.6 * t))
    val *= 1.0 + sc

    g = np.clip(val, 0.0, 1.0)
    rgb = np.stack([g, g, g], axis=-1)
    Image.fromarray((np.clip(rgb, 0, 1) * 255.0 + 0.5).astype(np.uint8), "RGB").save(OUT / "plastic_albedo.png")

    r = 0.94 + 0.03 * grain + 0.06 * edge + np.abs(sc) * 1.2 - 0.18 * dark - 0.10 * light
    r = np.clip(r, 0.55, 1.12) / 1.12
    Image.fromarray((r * 255.0 + 0.5).astype(np.uint8), "L").save(OUT / "plastic_rough.png")


# ------------------------------------------------------------------ sombra
def make_shadow(w=128, h=176):
    """Quad 0.78 x 1.04 m em volta da carcaça (0.56 x 0.82): alpha = sombra de contato."""
    quad_w, quad_h = 0.78, 1.04
    hw, hh = 0.56 * 0.5, 0.82 * 0.5
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    x = (xx / (w - 1) - 0.5) * quad_w
    y = (0.5 - yy / (h - 1)) * quad_h  # y para cima
    r = 0.02
    # distancia com sinal ate o retangulo arredondado da carcaça
    qx = np.abs(x) - (hw - r)
    qy = np.abs(y) - (hh - r)
    outside = np.sqrt(np.maximum(qx, 0.0) ** 2 + np.maximum(qy, 0.0) ** 2)
    inside = np.minimum(np.maximum(qx, qy), 0.0)
    sd = outside + inside - r  # >0 fora da carcaça
    # sombra mais longa embaixo (luz vinda de cima)
    down = smoothstep(-0.04, 0.10, -y + hh) * 0.5
    reach = 0.105 + 0.045 * down
    a = 0.80 * (1.0 - smoothstep(0.0, 1.0, np.clip(sd / reach, 0.0, 1.0))) ** 1.35
    a = np.where(sd <= 0.0, 0.80, a)
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[..., 0] = 0
    rgba[..., 1] = 0
    rgba[..., 2] = 0
    rgba[..., 3] = (np.clip(a, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(OUT / "shadow_soft.png")


if __name__ == "__main__":
    make_steel()
    make_plastic()
    make_shadow()
    print("ok ->", OUT)
