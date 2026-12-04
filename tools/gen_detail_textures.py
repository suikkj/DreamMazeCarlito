#!/usr/bin/env python3.12
"""Texturas detalhadas para móveis, metal, papel, tecido e mapa."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "textures"
rng = np.random.default_rng(19740612)


def save_normal(gray: np.ndarray, path: Path, strength: float = 2.8) -> None:
    gy, gx = np.gradient(gray.astype(np.float32) / 255.0)
    nx, ny = -gx * strength, -gy * strength
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([nx / ln, ny / ln, nz / ln], -1) * 0.5 + 0.5
    Image.fromarray(np.clip(n * 255, 0, 255).astype(np.uint8), "RGB").save(path)


def wood() -> None:
    s = 512
    yy, xx = np.mgrid[0:s, 0:s].astype(np.float32)
    # veios longos com nós
    grain = np.sin(xx * 0.085 + 2.4 * np.sin(yy * 0.013) + rng.normal(0, 0.5, (s, s)))
    grain += 0.45 * np.sin(xx * 0.21 + yy * 0.012)
    grain = (grain + 1.0) * 0.5
    base = np.zeros((s, s, 3), dtype=np.float32)
    base[..., 0] = 0.20 + 0.12 * grain
    base[..., 1] = 0.13 + 0.09 * grain
    base[..., 2] = 0.075 + 0.05 * grain
    img = Image.fromarray(np.clip(base * 255, 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    # nós e riscos
    for _ in range(9):
        cx, cy = int(rng.integers(30, s - 30)), int(rng.integers(30, s - 30))
        for r in range(2, 12, 3):
            d.ellipse((cx - r, cy - r * 2, cx + r, cy + r * 2), outline=(45, 29, 17), width=1)
    for _ in range(55):
        x, y = int(rng.integers(0, s)), int(rng.integers(0, s))
        d.line((x, y, x + int(rng.integers(-8, 8)), y + int(rng.integers(8, 50))),
               fill=(30, 20, 12), width=1)
    # verniz e desgaste de borda
    arr = np.asarray(img).astype(np.float32)
    edge = np.minimum(np.minimum(xx, s - xx), np.minimum(yy, s - yy)) / 24.0
    arr *= np.clip(edge, 0.72, 1.0)[..., None]
    img = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB").filter(ImageFilter.GaussianBlur(0.25))
    img.save(OUT / "wood_detail.png")
    save_normal(np.asarray(img.convert("L")), OUT / "wood_detail_normal.png", 2.2)


def metal() -> None:
    s = 512
    base = np.zeros((s, s, 3), dtype=np.float32)
    base[..., 0], base[..., 1], base[..., 2] = 0.30, 0.33, 0.31
    # escovado horizontal
    for y in range(s):
        base[y] += rng.normal(0, 0.012, 3)
    base += rng.normal(0, 0.018, (s, s, 1))
    img = Image.fromarray(np.clip(base * 255, 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    for _ in range(80):
        x, y = int(rng.integers(0, s)), int(rng.integers(0, s))
        ln = int(rng.integers(12, 130))
        v = int(rng.integers(40, 95))
        d.line((x, y, x + ln, y + int(rng.integers(-2, 3))), fill=(v, v + 3, v), width=1)
    for _ in range(24):
        x, y = int(rng.integers(0, s)), int(rng.integers(0, s))
        r = int(rng.integers(3, 14))
        d.ellipse((x - r, y - r, x + r, y + r), fill=(24, 27, 25))
    img = img.filter(ImageFilter.GaussianBlur(0.3))
    img.save(OUT / "metal_detail.png")
    save_normal(np.asarray(img.convert("L")), OUT / "metal_detail_normal.png", 1.8)


def paper() -> None:
    s = 512
    base = np.zeros((s, s, 3), dtype=np.float32)
    base[..., 0], base[..., 1], base[..., 2] = 0.69, 0.65, 0.53
    base += rng.normal(0, 0.018, (s, s, 1))
    img = Image.fromarray(np.clip(base * 255, 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    for _ in range(180):
        x, y = int(rng.integers(0, s)), int(rng.integers(0, s))
        ln = int(rng.integers(2, 20))
        d.line((x, y, x + ln, y + int(rng.integers(-4, 5))), fill=(105, 96, 74), width=1)
    for _ in range(12):
        x, y = int(rng.integers(0, s)), int(rng.integers(0, s))
        r = int(rng.integers(8, 40))
        d.ellipse((x - r, y - r, x + r, y + r), fill=(113, 91, 55))
    img.save(OUT / "paper_detail.png")


def fabric() -> None:
    s = 512
    yy, xx = np.mgrid[0:s, 0:s]
    weave = (np.sin(xx * 1.2) * np.sin(yy * 1.2) * 0.5 + 0.5)
    base = np.zeros((s, s, 3), dtype=np.float32)
    base[..., 0] = 0.12 + 0.05 * weave
    base[..., 1] = 0.15 + 0.06 * weave
    base[..., 2] = 0.12 + 0.05 * weave
    base += rng.normal(0, 0.02, (s, s, 1))
    img = Image.fromarray(np.clip(base * 255, 0, 255).astype(np.uint8), "RGB")
    img.save(OUT / "fabric_detail.png")
    save_normal(np.asarray(img.convert("L")), OUT / "fabric_detail_normal.png", 1.2)


def map_paper() -> None:
    s = 1024
    yy, xx = np.mgrid[0:s, 0:s].astype(np.float32)
    base = np.zeros((s, s, 3), dtype=np.float32)
    base[..., 0], base[..., 1], base[..., 2] = 0.72, 0.66, 0.53
    base += (0.025 * np.sin(xx * 0.012) + 0.018 * np.sin(yy * 0.009))[..., None]
    base += rng.normal(0, 0.015, (s, s, 1))
    img = Image.fromarray(np.clip(base * 255, 0, 255).astype(np.uint8), "RGB")
    d = ImageDraw.Draw(img)
    for _ in range(12):
        x, y = int(rng.integers(0, s)), int(rng.integers(0, s))
        r = int(rng.integers(10, 42))
        d.ellipse((x - r, y - r, x + r, y + r), fill=(153, 136, 104))
    # dobras suaves
    for x in (s // 3, 2 * s // 3):
        d.line((x, 0, x + 10, s), fill=(112, 96, 68), width=2)
    for y in (s // 2,):
        d.line((0, y, s, y + 8), fill=(118, 100, 70), width=2)
    img = img.filter(ImageFilter.GaussianBlur(0.8))
    img.save(OUT / "map_paper.png")


wood()
metal()
paper()
fabric()
map_paper()
print("wrote detail textures")
