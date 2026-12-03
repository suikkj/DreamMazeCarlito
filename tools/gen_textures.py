"""Gera as texturas procedurais do DreamMaze: Carlito.

Tudo é tileable (FFT low-pass periódico) e reproduzível por seed.
Roda com python3.12 (numpy + Pillow):
    python3.12 tools/gen_textures.py
"""
from __future__ import annotations

import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

SIZE = 512
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
os.makedirs(OUT, exist_ok=True)


def fft_noise(size: int, cutoff: float, rng: np.random.Generator) -> np.ndarray:
    white = rng.normal(size=(size, size))
    fy = np.fft.fftfreq(size)[:, None]
    fx = np.fft.fftfreq(size)[None, :]
    r = np.sqrt(fx ** 2 + fy ** 2)
    filt = np.exp(-((r / max(cutoff, 1e-5)) ** 2))
    n = np.real(np.fft.ifft2(np.fft.fft2(white) * filt))
    n -= n.min()
    n /= max(n.max(), 1e-8)
    return n


def octaves(size: int, rng: np.random.Generator, base: float = 6.0, octaves_n: int = 5, gain: float = 0.55) -> np.ndarray:
    out = np.zeros((size, size))
    amp = 1.0
    total = 0.0
    for i in range(octaves_n):
        out += fft_noise(size, base * (2 ** i), rng) * amp
        total += amp
        amp *= gain
    out /= total
    out -= out.min()
    out /= max(out.max(), 1e-8)
    return out


def to_img(rgb: np.ndarray) -> Image.Image:
    rgb = np.clip(rgb, 0, 1)
    return Image.fromarray((rgb * 255).astype(np.uint8), "RGB")


def normal_from_height(h: np.ndarray, strength: float = 2.0) -> Image.Image:
    dx = np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)
    dy = np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)
    nx = -dx * strength
    ny = -dy * strength
    nz = np.ones_like(h)
    ln = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
    nx, ny, nz = nx / ln, ny / ln, nz / ln
    rgb = np.stack([nx * 0.5 + 0.5, ny * 0.5 + 0.5, nz * 0.5 + 0.5], axis=-1)
    return to_img(rgb)


def cracks_mask(size: int, rng: random.Random, count: int, width: int = 2, length: int = 90) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(m)
    for _ in range(count):
        x, y = rng.randrange(size), rng.randrange(size)
        ang = rng.uniform(0, math.tau)
        for _step in range(length):
            nx = x + math.cos(ang) * 2.0
            ny = y + math.sin(ang) * 2.0
            d.line((x, y, nx, ny), fill=rng.randrange(120, 255), width=max(1, width - 1))
            x, y = nx % size, ny % size
            ang += rng.uniform(-0.22, 0.22)
    return m.filter(ImageFilter.GaussianBlur(0.6))


def save(name: str, rgb: np.ndarray, height: np.ndarray | None = None) -> None:
    to_img(rgb).save(os.path.join(OUT, name + ".png"), optimize=True)
    if height is not None:
        normal_from_height(height).save(os.path.join(OUT, name + "_normal.png"), optimize=True)


def concrete(name: str, tint=(0.60, 0.61, 0.56), seed=1, stains=0.30, crack_count=10) -> None:
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    fine = octaves(SIZE, rng, 22.0, 4, 0.6)
    broad = octaves(SIZE, rng, 3.0, 4, 0.6)
    h = 0.65 * fine + 0.35 * broad
    base = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate(tint):
        base[..., i] = t
    v = (0.64 + 0.62 * (h - 0.5))
    rgb = base * v[..., None]
    # manchas de umidade
    stain = np.clip((broad - 0.50) * 2.8, 0, 1) ** 1.5 * stains
    rgb[..., 0] *= 1 - stain * 0.65
    rgb[..., 1] *= 1 - stain * 0.58
    rgb[..., 2] *= 1 - stain * 0.45
    # variação larga de tonalidade (reboco velho)
    patch = octaves(SIZE, rng, 2.2, 3, 0.6)
    rgb *= (0.80 + 0.40 * patch)[..., None]
    # trincas
    cm = np.asarray(cracks_mask(SIZE, r, crack_count, 2, 80)).astype(np.float32) / 255.0
    rgb *= (1 - cm[..., None] * 0.65)
    # speckles
    sp = rng.random((SIZE, SIZE)) < 0.004
    rgb[sp] *= 0.55
    # lodo nos cantos baixos
    yy, xx = np.mgrid[0:SIZE, 0:SIZE] / SIZE
    low = np.clip(1.0 - (yy * 0.8 + 0.2), 0, 1) * np.clip(broad - 0.45, 0, 1) * 0.25
    rgb[..., 1] += low * 0.10
    save(name, rgb, h)


def tiles(name: str, tint=(0.62, 0.68, 0.60), grout=(0.30, 0.31, 0.28), n=8, seed=2, metal=False) -> None:
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    h = octaves(SIZE, rng, 18.0, 4, 0.6) * 0.35
    rgb = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate(tint):
        rgb[..., i] = t
    cell = SIZE // n
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    cx = np.clip(xx // cell, 0, n - 1)
    cy = np.clip(yy // cell, 0, n - 1)
    tile_rand = rng.normal(0, 0.05, size=(n, n))
    rgb *= (1.0 + tile_rand[cy, cx])[..., None]
    # bisel: cantos mais escuros
    fx = (xx % cell) / cell
    fy = (yy % cell) / cell
    edge = np.minimum(np.minimum(fx, 1 - fx), np.minimum(fy, 1 - fy))
    bevel = np.clip(edge * 14.0, 0, 1)
    rgb *= (0.72 + 0.28 * bevel)[..., None]
    h += (1 - bevel) * 0.45
    # rejunte
    groutmask = (edge < 0.035).astype(np.float32)
    for i, g in enumerate(grout):
        rgb[..., i] = rgb[..., i] * (1 - groutmask) + g * groutmask
    # sujeira/manchas
    dirt = np.clip((octaves(SIZE, rng, 4.0, 4, 0.6) - 0.5) * 2.4, 0, 1) ** 2
    rgb *= (1 - dirt[..., None] * 0.35)
    # trincas em alguns azulejos
    cm = np.asarray(cracks_mask(SIZE, r, 6, 1, 40)).astype(np.float32) / 255.0
    rgb *= (1 - cm[..., None] * 0.5)
    if metal:
        brushed = octaves(SIZE, rng, 60.0, 3, 0.7)
        rgb *= (0.9 + 0.2 * brushed)[..., None]
    save(name, rgb, h)


def wood(name: str, tint=(0.38, 0.28, 0.18), planks=6, seed=3, horizontal=True) -> None:
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    n = octaves(SIZE, rng, 2.0, 4, 0.6)
    grain = np.zeros((SIZE, SIZE))
    for k in range(1, 10):
        grain += np.sin((np.mgrid[0:SIZE, 0:SIZE][1] / SIZE) * math.tau * k * 3.0 + n * 6.0) / k
    grain = (grain - grain.min()) / (grain.max() - grain.min())
    h = 0.5 * grain + 0.5 * n
    rgb = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate(tint):
        rgb[..., i] = t
    rgb *= (0.75 + 0.45 * grain)[..., None]
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    coord = yy if horizontal else xx
    idx = np.clip(coord // (SIZE // planks), 0, planks - 1)
    plank_tint = rng.normal(0, 0.07, size=planks)
    rgb *= (1 + plank_tint[idx])[..., None]
    seam = ((coord % (SIZE // planks)) < 3).astype(np.float32)
    rgb *= (1 - seam[..., None] * 0.55)
    h -= seam * 0.3
    # nós e riscos
    for _ in range(14):
        x, y = r.randrange(SIZE), r.randrange(SIZE)
        rr = r.randrange(3, 9)
        img = np.zeros((SIZE, SIZE))
        yy2, xx2 = np.mgrid[0:SIZE, 0:SIZE]
        img = np.clip(1 - (np.sqrt((xx2 - x) ** 2 + (yy2 - y) ** 2) / rr), 0, 1)
        rgb *= (1 - img[..., None] * 0.35)
    dirt = np.clip((octaves(SIZE, rng, 5.0, 4, 0.6) - 0.5) * 2.0, 0, 1)
    rgb *= (1 - dirt[..., None] * 0.22)
    save(name, rgb, h)


def metal(name: str, tint=(0.34, 0.36, 0.34), seed=4, rust=0.25, plate=False) -> None:
    rng = np.random.default_rng(seed)
    brushed = octaves(SIZE, rng, 70.0, 3, 0.7)
    broad = octaves(SIZE, rng, 4.0, 5, 0.55)
    h = 0.5 * brushed + 0.5 * broad
    rgb = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate(tint):
        rgb[..., i] = t
    rgb *= (0.82 + 0.3 * brushed)[..., None]
    # ferrugem
    rmask = np.clip((broad - 0.52) * 3.0, 0, 1) ** 2 * rust
    rust_col = np.array([0.42, 0.22, 0.10])
    rgb = rgb * (1 - rmask[..., None]) + rust_col * rmask[..., None]
    # chapas rebitadas
    if plate:
        yy, xx = np.mgrid[0:SIZE, 0:SIZE]
        step = SIZE // 4
        gx = (xx % step) < 2
        gy = (yy % step) < 2
        seam = (gx | gy).astype(np.float32)
        rgb *= (1 - seam[..., None] * 0.45)
        h -= seam * 0.2
        for _ in range(60):
            x = rng.integers(8, SIZE - 8)
            y = rng.integers(8, SIZE - 8)
            rgb[max(0, y - 2):y + 2, max(0, x - 2):x + 2] *= 0.68
    save(name, rgb, h)


def ceiling(name: str, seed=5) -> None:
    rng = np.random.default_rng(seed)
    n = octaves(SIZE, rng, 8.0, 4, 0.6)
    rgb = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate((0.52, 0.53, 0.48)):
        rgb[..., i] = t
    rgb *= (0.85 + 0.22 * n)[..., None]
    yy, xx = np.mgrid[0:SIZE, 0:SIZE]
    step = SIZE // 4
    seam = (((xx % step) < 3) | ((yy % step) < 3)).astype(np.float32)
    rgb *= (1 - seam[..., None] * 0.55)
    # manchas de infiltração
    stain = np.clip((octaves(SIZE, rng, 3.0, 4, 0.6) - 0.55) * 2.8, 0, 1) ** 1.4
    rgb[..., 0] *= 1 - stain * 0.35
    rgb[..., 1] *= 1 - stain * 0.40
    rgb[..., 2] *= 1 - stain * 0.30
    save(name, rgb, n - seam * 0.3)


def painted(name: str, paint: tuple[float, float, float], seed: int) -> None:
    """Parede pintada institucional com tinta descascando até o concreto."""
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    n = octaves(SIZE, rng, 4.0, 5, 0.55)
    fine = octaves(SIZE, rng, 30.0, 3, 0.6)
    h = 0.6 * n + 0.4 * fine
    concrete = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate((0.50, 0.51, 0.47)):
        concrete[..., i] = t
    concrete *= (0.75 + 0.35 * h)[..., None]
    # máscara de tinta: grandes áreas + bordas irregulares
    mask = np.clip((n - 0.30) * 3.2, 0, 1)
    mask *= np.clip((fine - 0.18) * 2.0, 0.2, 1.0)
    paint_col = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate(paint):
        paint_col[..., i] = t
    paint_col *= (0.82 + 0.30 * fine)[..., None]
    rgb = concrete * (1 - mask[..., None]) + paint_col * mask[..., None]
    # descascado nas bordas
    peel = np.clip((0.42 - n) * 4.0, 0, 1) * 0.8
    rgb = rgb * (1 - peel[..., None]) + concrete * peel[..., None]
    # rodapé escuro
    yy, xx = np.mgrid[0:SIZE, 0:SIZE] / SIZE
    base = np.clip((0.16 - yy) * 14.0, 0, 1)
    rgb = rgb * (1 - base[..., None]) + np.array([0.16, 0.17, 0.15]) * base[..., None]
    # manchas e trincas
    stain = np.clip((octaves(SIZE, rng, 3.0, 4, 0.6) - 0.52) * 3.0, 0, 1) ** 1.4
    rgb *= (1 - stain[..., None] * 0.35)
    cm = np.asarray(cracks_mask(SIZE, r, 7, 1, 70)).astype(np.float32) / 255.0
    rgb *= (1 - cm[..., None] * 0.55)
    save(name, rgb, h)


def decal(name: str, kind: str, seed: int) -> None:
    """Decalque RGBA: cartaz, seta, número, mancha ou mão."""
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    if kind == "poster":
        d.rectangle((70, 50, SIZE - 70, SIZE - 60), fill=(196, 188, 160, 255), outline=(70, 66, 56, 255), width=3)
        for i in range(9):
            y = 100 + i * 34
            w = r.randrange(190, SIZE - 180)
            d.line((110, y, 110 + w, y), fill=(60, 58, 50, 220), width=4)
        d.rectangle((SIZE - 210, SIZE - 190, SIZE - 120, SIZE - 120), outline=(130, 30, 26, 255), width=5)
        d.text((SIZE - 200, SIZE - 180), "04", fill=(130, 30, 26, 255))
    elif kind == "arrow":
        d.polygon([(90, 256), (330, 96), (330, 196), (430, 196), (430, 316), (330, 316), (330, 416)], fill=(210, 205, 180, 235))
    elif kind == "number":
        d.text((150, 130), "04", fill=(190, 40, 32, 235))
    elif kind == "stain":
        for _ in range(18):
            x, y = r.randrange(80, SIZE - 80), r.randrange(80, SIZE - 80)
            rr = r.randrange(20, 90)
            d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=(28, 24, 18, r.randrange(40, 110)))
    elif kind == "hand":
        d.ellipse((190, 210, 320, 350), fill=(120, 18, 12, 220))
        for i in range(5):
            x = 180 + i * 34
            d.line((x, 230, x - 20 + i * 8, 110), fill=(120, 18, 12, 210), width=24)
    # envelhece as bordas
    arr = np.asarray(img).astype(np.float32)
    alpha = arr[..., 3:4] / 255.0
    noise = octaves(SIZE, rng, 8.0, 4, 0.6)[..., None]
    arr[..., 3:4] = np.clip(alpha * (0.55 + 0.65 * noise), 0, 1) * 255
    Image.fromarray(arr.astype(np.uint8), "RGBA").save(os.path.join(OUT, name + ".png"), optimize=True)


def wallpaper(name: str, tint: tuple[float, float, float], seed: int) -> None:
    """Papel de parede velho, padrão discreto, manchas e tinta descascando."""
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32) / SIZE
    n = octaves(SIZE, rng, 4.0, 5, 0.55)
    fine = octaves(SIZE, rng, 26.0, 3, 0.6)
    # padrão de losangos/flores muito apagado
    motif = np.sin(xx * np.pi * 10.0) * np.sin(yy * np.pi * 7.0)
    motif = 0.5 + 0.5 * motif
    motif2 = 0.5 + 0.5 * np.sin((xx + yy) * np.pi * 8.0)
    pattern = np.clip((motif * 0.65 + motif2 * 0.35 - 0.55) * 1.8, 0.0, 1.0)
    base = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate(tint):
        base[..., i] = t
    base *= (0.72 + 0.45 * (0.6 * n + 0.4 * fine))[..., None]
    base *= (1.0 + (pattern - 0.5)[..., None] * 0.10)
    # listras verticais de papel
    stripe = 1.0 + 0.035 * np.sin(xx * np.pi * 28.0)
    base *= stripe[..., None]
    # manchas de umidade e fumaça
    stain = np.clip((octaves(SIZE, rng, 2.6, 4, 0.6) - 0.52) * 3.0, 0, 1) ** 1.6
    base *= (1.0 - stain[..., None] * 0.42)
    # descascado nas bordas / cantos
    edge = np.clip((np.abs(xx - 0.5) + np.abs(yy - 0.5) - 0.55) * 5.0, 0, 1)
    peel = np.clip((0.38 - n) * 4.0, 0, 1) * 0.7 + edge * 0.25
    concrete = np.zeros((SIZE, SIZE, 3))
    for i, t in enumerate((0.36, 0.36, 0.32)):
        concrete[..., i] = t
    concrete *= (0.75 + 0.35 * fine)[..., None]
    base = base * (1 - peel[..., None]) + concrete * peel[..., None]
    # trincas finas
    cm = np.asarray(cracks_mask(SIZE, r, 6, 1, 60)).astype(np.float32) / 255.0
    base *= (1 - cm[..., None] * 0.5)
    save(name, base, 0.5 * n + 0.5 * fine)


def grunge_overlay(name: str, seed: int) -> None:
    """Sujeira/arranhões de borda para overlay de fita (RGBA)."""
    rng = np.random.default_rng(seed)
    r = random.Random(seed)
    img = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for _ in range(80):
        edge = r.choice(["top", "bottom", "left", "right"])
        if edge == "top":
            x, y = r.randrange(0, SIZE), r.randrange(0, 80)
        elif edge == "bottom":
            x, y = r.randrange(0, SIZE), r.randrange(SIZE - 80, SIZE)
        elif edge == "left":
            x, y = r.randrange(0, 80), r.randrange(0, SIZE)
        else:
            x, y = r.randrange(SIZE - 80, SIZE), r.randrange(0, SIZE)
        rr = r.randrange(12, 70)
        d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=(18, 16, 12, r.randrange(30, 110)))
    for _ in range(6):
        x = r.randrange(0, SIZE)
        y0 = r.randrange(0, SIZE)
        y1 = min(SIZE, y0 + r.randrange(40, 200))
        d.line((x, y0, x + r.randrange(-2, 3), y1), fill=(180, 170, 145, r.randrange(8, 22)), width=1)
    arr = np.asarray(img).astype(np.float32)
    # vinheta de sujeira
    yy, xx = np.mgrid[0:SIZE, 0:SIZE] / SIZE
    edge = np.clip((np.abs(xx - 0.5) + np.abs(yy - 0.5) - 0.42) * 4.0, 0, 1)
    arr[..., 3] = np.maximum(arr[..., 3], edge * 120)
    Image.fromarray(arr.astype(np.uint8), "RGBA").save(os.path.join(OUT, name + ".png"), optimize=True)


def main() -> None:
    concrete("wall_concrete", (0.60, 0.61, 0.56), 11, 0.52, 12)
    concrete("wall_archive", (0.53, 0.58, 0.49), 12, 0.46, 9)
    concrete("wall_plaster", (0.68, 0.66, 0.58), 13, 0.58, 16)
    concrete("floor_concrete", (0.52, 0.53, 0.48), 14, 0.55, 8)
    painted("wall_paint_green", (0.44, 0.55, 0.48), 61)
    painted("wall_paint_ochre", (0.62, 0.50, 0.33), 62)
    painted("wall_paint_blue", (0.38, 0.47, 0.55), 63)
    wallpaper("wall_wallpaper", (0.50, 0.47, 0.38), 81)
    wallpaper("wall_wallpaper_b", (0.42, 0.44, 0.40), 82)
    decal("decal_poster", "poster", 71)
    decal("decal_arrow", "arrow", 72)
    decal("decal_number", "number", 73)
    decal("decal_stain", "stain", 74)
    decal("decal_hand", "hand", 75)
    grunge_overlay("grunge_overlay", 91)
    tiles("wall_tile", (0.60, 0.68, 0.60), (0.30, 0.31, 0.28), 8, 21)
    tiles("floor_tile", (0.55, 0.58, 0.53), (0.28, 0.29, 0.26), 6, 22)
    tiles("floor_stone", (0.46, 0.47, 0.43), (0.22, 0.23, 0.21), 4, 23)
    wood("wall_wood", (0.37, 0.27, 0.17), 6, 31, horizontal=False)
    wood("floor_wood", (0.34, 0.25, 0.16), 7, 32, horizontal=True)
    wood("door_wood", (0.30, 0.21, 0.13), 4, 33, horizontal=False)
    metal("metal", (0.34, 0.36, 0.34), 41, 0.28, False)
    metal("metal_floor", (0.30, 0.32, 0.31), 42, 0.35, True)
    ceiling("ceiling", 51)
    print("texturas em", OUT)


if __name__ == "__main__":
    main()
