#!/usr/bin/env python3.12
"""Gera a textura da porta metálica do Arquivo (albedo + normal)."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "assets" / "textures"
S = 512
rng = np.random.default_rng(19740612)

# Base: metal pintado, verde-cinza sujo.
base = np.zeros((S, S, 3), dtype=np.float32)
base[..., 0] = 0.28
base[..., 1] = 0.33
base[..., 2] = 0.29

# Variação de pintura e brush vertical.
noise = rng.normal(0.0, 0.025, (S, S, 1))
brushed = rng.normal(0.0, 0.018, (S, 8, 1))
brushed = np.repeat(brushed, S // 8, axis=1)[:, :S]
base += noise + brushed

img = Image.fromarray(np.clip(base * 255, 0, 255).astype(np.uint8), "RGB")
d = ImageDraw.Draw(img)

# Painéis rebaixados: dois retângulos grandes.
panels = [(58, 62, 454, 238), (58, 274, 454, 450)]
for (x0, y0, x1, y1) in panels:
    d.rectangle((x0, y0, x1, y1), fill=(68, 78, 70))
    d.rectangle((x0, y0, x1, y1), outline=(16, 19, 17), width=5)
    d.line((x0 + 5, y0 + 5, x1 - 5, y0 + 5), fill=(150, 156, 136), width=3)
    d.line((x0 + 5, y0 + 5, x0 + 5, y1 - 5), fill=(118, 126, 110), width=3)
    d.line((x0 + 5, y1 - 5, x1 - 5, y1 - 5), fill=(18, 21, 19), width=3)
    d.line((x1 - 5, y0 + 5, x1 - 5, y1 - 5), fill=(20, 23, 21), width=3)

# Rebites nos cantos dos painéis.
for (x0, y0, x1, y1) in panels:
    for x in (x0 + 18, x1 - 18):
        for y in (y0 + 18, y1 - 18):
            d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=(112, 116, 102))
            d.ellipse((x - 3, y - 3, x + 3, y + 3), fill=(46, 52, 47))
            d.arc((x - 5, y - 5, x + 5, y + 5), 200, 340, fill=(160, 160, 142), width=1)

# Placa central e fechadura.
d.rounded_rectangle((196, 224, 316, 288), radius=3, fill=(58, 64, 58), outline=(14, 16, 14), width=3)
d.rectangle((238, 238, 274, 274), fill=(32, 36, 33), outline=(96, 101, 90), width=2)
d.ellipse((246, 246, 266, 266), fill=(12, 14, 12), outline=(120, 124, 108), width=2)

# Riscos, sujeira e desgaste nas bordas.
for _ in range(70):
    x = int(rng.integers(10, S - 10))
    y = int(rng.integers(10, S - 10))
    ln = int(rng.integers(8, 90))
    dx = int(rng.integers(-2, 3))
    v = int(rng.integers(35, 105))
    d.line((x, y, x + dx, y + ln), fill=(v, v + 5, v - 2), width=1)

for _ in range(18):
    x = int(rng.integers(0, S))
    y = int(rng.integers(0, S))
    r = int(rng.integers(2, 9))
    d.ellipse((x - r, y - r, x + r, y + r), fill=(20, 24, 21))

# Escorrido de ferrugem/umidade no rodapé.
for x in range(0, S, 7):
    h = int(rng.integers(0, 48))
    d.line((x, S - 1, x + int(rng.integers(-2, 3)), S - h), fill=(52, 39, 27), width=1)

img = img.filter(ImageFilter.GaussianBlur(0.35))
img.save(OUT / "door_metal.png")

# Normal map simples a partir do brilho: painéis e rebites ganham relevo.
gray = np.asarray(img.convert("L"), dtype=np.float32) / 255.0
gy, gx = np.gradient(gray)
strength = 3.5
nx = -gx * strength
ny = -gy * strength
nz = np.ones_like(nx)
ln = np.sqrt(nx * nx + ny * ny + nz * nz)
normal = np.stack([nx / ln, ny / ln, nz / ln], axis=-1)
normal = (normal * 0.5 + 0.5) * 255.0
Image.fromarray(np.clip(normal, 0, 255).astype(np.uint8), "RGB").save(OUT / "door_metal_normal.png")
print("wrote", OUT / "door_metal.png", OUT / "door_metal_normal.png")
