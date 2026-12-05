#!/usr/bin/env python3.12
"""Gera a prancha de arte GUI/HUD v3 (procedural, determinística).

Não usa IA: PIL + numpy. O resultado é um conjunto de PNGs em assets/ui/v3/,
um contact sheet e um manifest. A arte é original; não copia Outlast/SOMA.
"""
from __future__ import annotations

import json
import math
import random
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "ui" / "v3"
FONTS = ROOT / "assets" / "fonts"
BONE = (221, 216, 199)
BONE_DIM = (164, 160, 147)
AMBER = (199, 155, 75)
RED = (179, 38, 30)
INK = (8, 10, 8)
GREEN = (74, 125, 78)
W, H = 1920, 1080
RNG = np.random.default_rng(0xB3261E)


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(str(FONTS / name), size)


def ensure(path: Path) -> Path:
    path.parent.mkdir(parents=True, exist_ok=True)
    return path


def save(img: Image.Image, rel: str) -> None:
    path = ensure(OUT / rel)
    img.save(path, "PNG")
    print("wrote", path.relative_to(ROOT))


def noise_rgba(size: tuple[int, int], seed: int, alpha: int = 32) -> Image.Image:
    rng = np.random.default_rng(seed)
    n = rng.integers(0, 256, (size[1], size[0], 4), dtype=np.uint8)
    n[:, :, :3] = n[:, :, :3] // 2 + 44
    n[:, :, 3] = alpha
    return Image.fromarray(n, "RGBA")


def vignette(size: tuple[int, int], strength: float = 0.78) -> Image.Image:
    w, h = size
    yy, xx = np.mgrid[0:h, 0:w]
    nx = (xx - w / 2) / (w / 2)
    ny = (yy - h / 2) / (h / 2)
    r = np.sqrt(nx * nx + ny * ny)
    a = np.clip((r - 0.30) / 0.85, 0, 1) ** 1.35 * strength
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[:, :, 3] = (a * 255).astype(np.uint8)
    return Image.fromarray(rgba, "RGBA")


def scanlines(size: tuple[int, int], every: int = 4, alpha: int = 16) -> Image.Image:
    w, h = size
    rgba = np.zeros((h, w, 4), dtype=np.uint8)
    rgba[::every, :, 3] = alpha
    return Image.fromarray(rgba, "RGBA")


def text(draw: ImageDraw.ImageDraw, xy: tuple[int, int], s: str, f: ImageFont.FreeTypeFont,
         fill: tuple[int, int, int, int] = (*BONE, 230), anchor: str | None = None) -> None:
    draw.text(xy, s, font=f, fill=fill, anchor=anchor)


def distress_text(base: Image.Image, seed: int, amount: int = 40) -> Image.Image:
    """Pequenos cortes horizontais e grão no texto, sem destruir a leitura."""
    rng = random.Random(seed)
    d = ImageDraw.Draw(base)
    w, h = base.size
    for _ in range(amount):
        y = rng.randrange(h)
        x = rng.randrange(max(1, w - 30))
        d.line((x, y, x + rng.randrange(8, 40), y), fill=(0, 0, 0, 0), width=1)
    return base


def cover_hud(im: Image.Image) -> Image.Image:
    """Cobre as faixas onde o HUD de gameplay fica no screenshot de origem."""
    w, h = im.size
    veil = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(veil)
    for y in range(0, 190):
        if y < 145:
            a = 255
        else:
            a = int(255 * (1 - (y - 145) / 45) ** 0.55)
        d.rectangle((0, y, w, y + 1), fill=(0, 0, 0, a))
    for y in range(h - 240, h):
        if y > h - 90:
            a = 255
        else:
            a = int(255 * ((y - (h - 240)) / 150) ** 0.55)
        d.rectangle((0, y, w, y + 1), fill=(0, 0, 0, a))
    return Image.alpha_composite(im, veil)


def title_bg() -> Image.Image:
    src = ROOT / "shots" / "final_ingame_1920" / "f00000000.png"
    im = Image.open(src).convert("RGB")
    # Remove a HUD de gameplay pelo recorte; o fundo é autoral (captura do próprio jogo).
    im = im.crop((140, 70, 1780, 1010)).resize((W, H), Image.Resampling.LANCZOS)
    im = cover_hud(im.convert("RGBA"))
    a = np.asarray(im).astype(np.float32) / 255.0
    lum = a[:, :, 0] * 0.2126 + a[:, :, 1] * 0.7152 + a[:, :, 2] * 0.0722
    lum = np.clip(lum * 0.92, 0, 1) ** 1.08
    a[:, :, 0] = lum * 0.56 + a[:, :, 0] * 0.12
    a[:, :, 1] = lum * 0.72 + a[:, :, 1] * 0.12
    a[:, :, 2] = lum * 0.61 + a[:, :, 2] * 0.10
    im = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    # Escurece a esquerda para o menu; a direita guarda o corredor.
    shade = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shade)
    for x in range(0, 920, 2):
        t = x / 920
        sd.rectangle((x, 0, x + 2, H), fill=(0, 0, 0, int(188 * (1 - t) ** 0.55)))
    for y in range(0, H, 2):
        t = y / H
        sd.rectangle((0, y, W, y + 2), fill=(0, 0, 0, int(48 * t ** 2)))
    im = Image.alpha_composite(im, shade)

    # Faixas de glitch horizontais (só na metade direita, onde fica a figura).
    for y in [170, 438, 702, 884]:
        ww = random.Random(y).randrange(180, 390)
        x = random.Random(y + 1).randrange(1000, 1500)
        band = im.crop((x, y, x + ww, y + 3)).transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        im.paste(band, (x + 4, y), band)
    im = Image.alpha_composite(im, scanlines((W, H), 4, 10))
    im = Image.alpha_composite(im, noise_rgba((W, H), 7, 22))
    im = Image.alpha_composite(im, vignette((W, H), 0.88))
    return im


def figure() -> Image.Image:
    """Silhueta alta do 'Ele', sem rosto reconhecível; arte original."""
    w, h = 620, 940
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    body = (16, 18, 16, 240)
    edge = (76, 82, 68, 110)
    # cabeça, pescoço, ombros e torso estreito
    d.ellipse((238, 60, 372, 210), fill=body, outline=edge, width=2)
    d.rectangle((282, 190, 330, 262), fill=body)
    d.polygon([(190, 280), (430, 280), (466, 700), (150, 700)], fill=body, outline=edge)
    d.polygon([(190, 300), (135, 640), (156, 690), (210, 360)], fill=body)
    d.polygon([(430, 300), (490, 640), (468, 690), (410, 360)], fill=body)
    # pernas longas, quase fora do quadro
    d.polygon([(214, 690), (294, 690), (276, 940), (196, 940)], fill=body)
    d.polygon([(326, 690), (406, 690), (428, 940), (348, 940)], fill=body)
    # olhos: dois pontos pálidos, o único reflexo do IR
    d.ellipse((274, 126, 300, 142), fill=(188, 210, 174, 235))
    d.ellipse((318, 126, 344, 142), fill=(188, 210, 174, 235))
    d.line((282, 160, 334, 160), fill=(8, 8, 8, 210), width=3)
    im = im.filter(ImageFilter.GaussianBlur(1.2))
    # ruído de borda e fatias deslocadas
    for y in [160, 248, 520, 706, 812]:
        band = im.crop((0, y, w, y + 4))
        im.paste(band, (random.Random(y).randrange(-7, 8), y))
    return im


def title_bg_final() -> Image.Image:
    bg = title_bg()
    fig = figure()
    # Silhueta quase absorvida pelo escuro: não é um personagem legível, é uma presença.
    fig = fig.filter(ImageFilter.GaussianBlur(2.2))
    alpha = fig.getchannel("A").point(lambda a: int(a * 0.44))
    fig.putalpha(alpha)
    bg.alpha_composite(fig, (1490, 18))
    bg = Image.alpha_composite(bg, scanlines((W, H), 3, 8))
    return bg


def title_logo() -> Image.Image:
    im = Image.new("RGBA", (1100, 300), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f1 = font("Cinzel.ttf", 84)
    f2 = font("Cinzel.ttf", 84)
    f3 = font("IBMPlexMono-Medium.ttf", 28)
    text(d, (0, 8), "ENTRE MONSTROS", f1, (*BONE, 242))
    text(d, (0, 96), "E MÁQUINAS", f2, (*BONE, 242))
    text(d, (4, 204), "AS  FITAS", f3, (*AMBER, 235))
    d.line((0, 190, 780, 190), fill=(*AMBER, 120), width=2)
    # duplicação cromática sutil e desgaste
    shifted = Image.new("RGBA", im.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shifted)
    text(sd, (-3, 8), "ENTRE MONSTROS", f1, (130, 25, 18, 70))
    text(sd, (3, 96), "E MÁQUINAS", f2, (40, 90, 70, 55))
    im = Image.alpha_composite(shifted, im)
    return distress_text(im, 21, 34)


def title_logo_dreammaze() -> Image.Image:
    im = Image.new("RGBA", (1100, 300), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f1 = font("Cinzel.ttf", 104)
    f3 = font("IBMPlexMono-Medium.ttf", 28)
    text(d, (0, 20), "DREAMMAZE", f1, (*BONE, 242))
    text(d, (4, 170), "AS  FITAS  //  ARQUIVO 01", f3, (*AMBER, 235))
    d.line((0, 146, 780, 146), fill=(*AMBER, 120), width=2)
    shifted = Image.new("RGBA", im.size, (0, 0, 0, 0))
    sd = ImageDraw.Draw(shifted)
    text(sd, (-3, 20), "DREAMMAZE", f1, (130, 25, 18, 70))
    im = Image.alpha_composite(shifted, im)
    return distress_text(im, 31, 24)


def title_panel() -> Image.Image:
    im = Image.new("RGBA", (780, 620), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x in range(780):
        t = x / 780
        d.line((x, 0, x, 620), fill=(4, 5, 4, int(180 * (1 - t) ** 0.7)))
    # poeira e riscos
    r = random.Random(3)
    for _ in range(80):
        x, y = r.randrange(780), r.randrange(620)
        d.line((x, y, x + r.randrange(3, 18), y + 1), fill=(*BONE, 20), width=1)
    return im


def select_bar() -> Image.Image:
    im = Image.new("RGBA", (760, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    for x in range(760):
        t = x / 760
        c = (int(80 + 35 * t), int(18 + 6 * t), int(12 + 4 * t), 220)
        d.line((x, 0, x, 64), fill=c)
    d.rectangle((0, 0, 760, 64), outline=(*AMBER, 150), width=1)
    d.polygon([(10, 21), (10, 43), (26, 32)], fill=(*BONE, 220))
    # desgaste
    r = random.Random(19)
    for _ in range(24):
        x = r.randrange(760)
        d.line((x, 0, x + r.randrange(1, 4), 64), fill=(0, 0, 0, 35))
    return im


def hud_frame() -> Image.Image:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    m, ln, th = 58, 86, 2
    ink = (*BONE, 160)
    dim = (*BONE, 58)
    for x, y, sx, sy in [(m, m, 1, 1), (W - m, m, -1, 1), (m, H - m, 1, -1), (W - m, H - m, -1, -1)]:
        d.line((x, y, x + sx * ln, y), fill=ink, width=th)
        d.line((x, y, x, y + sy * ln), fill=ink, width=th)
        d.line((x, y, x + sx * 12, y + sy * 12), fill=dim, width=1)
    for x in range(300, W - 260, 96):
        d.line((x, m, x + 26, m), fill=dim, width=1)
        d.line((x, H - m, x + 26, H - m), fill=dim, width=1)
    for y in (270, 810):
        d.line((m, y, m + 18, y), fill=dim, width=1)
        d.line((W - m - 18, y, W - m, y), fill=dim, width=1)
    # poeira de lente / riscos de fita
    r = random.Random(44)
    for _ in range(52):
        x, y = r.randrange(W), r.randrange(H)
        d.line((x, y, x + r.randrange(2, 14), y + r.randrange(0, 2)), fill=(*BONE, 24), width=1)
    for _ in range(10):
        x, y = r.randrange(W), r.randrange(H)
        d.line((x, y, x + r.randrange(0, 2), y + r.randrange(8, 30)), fill=(*BONE, 16), width=1)
    # marca de corte no canto inferior, discreta
    d.rectangle((m + 8, H - m - 34, m + 140, H - m - 18), outline=(*AMBER, 45), width=1)
    return im


def reticle() -> Image.Image:
    s = 128
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = (*BONE, 180)
    for x, y, sx, sy in [(20, 20, 1, 1), (108, 20, -1, 1), (20, 108, 1, -1), (108, 108, -1, -1)]:
        d.line((x, y, x + sx * 15, y), fill=c, width=1)
        d.line((x, y, x, y + sy * 15), fill=c, width=1)
    d.line((64, 50, 64, 58), fill=(*BONE, 120), width=1)
    d.line((64, 70, 64, 78), fill=(*BONE, 120), width=1)
    d.line((50, 64, 58, 64), fill=(*BONE, 120), width=1)
    d.line((70, 64, 78, 64), fill=(*BONE, 120), width=1)
    d.ellipse((61, 61, 67, 67), fill=(*BONE, 130))
    return im


def rec(on: bool) -> Image.Image:
    im = Image.new("RGBA", (180, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f = font("IBMPlexMono-Medium.ttf", 24)
    color = (*RED, 235) if on else (*BONE_DIM, 150)
    if on:
        d.ellipse((4, 15, 20, 31), fill=color)
        d.ellipse((7, 18, 17, 28), fill=(230, 100, 86, 180))
    else:
        d.ellipse((4, 15, 20, 31), outline=color, width=2)
    text(d, (32, 6), "REC", f, color)
    return im


def battery_atlas() -> Image.Image:
    cell_w, cell_h, segs = 100, 48, 10
    im = Image.new("RGBA", (cell_w * 12, cell_h), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f = font("IBMPlexMono-Medium.ttf", 14)
    for n in range(12):
        ox = n * cell_w
        y0, y1 = 8, 40
        d.rectangle((ox + 4, y0, ox + 88, y1), outline=(*BONE, 170), width=1)
        d.rectangle((ox + 88, 18, ox + 93, 30), fill=(*BONE, 170))
        filled = max(0, min(10, n if n <= 10 else 0))
        for i in range(filled):
            x = ox + 8 + i * 7.8
            col = (*RED, 220) if filled <= 2 else (*BONE, 190)
            d.rectangle((int(x), y0 + 4, int(x + 5), y1 - 4), fill=col)
        text(d, (ox + 46, 19), str(filled), f, (*BONE, 190), "mm")
    return im


def digits() -> Image.Image:
    chars = "0123456789:/ -"
    cw, ch = 32, 50
    im = Image.new("RGBA", (cw * len(chars), ch), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f = font("IBMPlexMono-Medium.ttf", 34)
    for i, ch in enumerate(chars):
        text(d, (i * cw + cw // 2, 24), ch, f, (*BONE, 230), "mm")
    return im


def icon_tape() -> Image.Image:
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((8, 18, 56, 48), outline=(*BONE, 210), width=2)
    d.ellipse((17, 25, 29, 37), outline=(*BONE, 210), width=2)
    d.ellipse((35, 25, 47, 37), outline=(*BONE, 210), width=2)
    d.line((14, 44, 50, 44), fill=(*BONE, 130), width=1)
    return im


def icon_eye() -> Image.Image:
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.arc((8, 18, 56, 48), 200, 340, fill=(*BONE, 210), width=2)
    d.arc((8, 16, 56, 46), 20, 160, fill=(*BONE, 210), width=2)
    d.ellipse((27, 29, 37, 39), outline=(*BONE, 230), width=2)
    d.ellipse((31, 33, 33, 35), fill=(*BONE, 220))
    return im


def icon_mic() -> Image.Image:
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((25, 8, 39, 36), radius=7, outline=(*BONE, 210), width=2)
    d.arc((16, 25, 48, 50), 0, 180, fill=(*BONE, 210), width=2)
    d.line((32, 50, 32, 58), fill=(*BONE, 210), width=2)
    d.line((23, 58, 41, 58), fill=(*BONE, 210), width=2)
    return im


def osd_left() -> Image.Image:
    im = Image.new("RGBA", (340, 132), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    f = font("IBMPlexMono-Medium.ttf", 23)
    small = font("IBMPlexMono-Regular.ttf", 16)
    d.rectangle((0, 4, 4, 120), fill=(*AMBER, 120))
    text(d, (16, 0), "HD", f, (*BONE, 210))
    text(d, (16, 38), "AUTO", small, (*BONE, 170))
    text(d, (16, 66), "F2.4", small, (*BONE, 170))
    d.line((16, 94, 180, 94), fill=(*BONE, 60), width=1)
    text(d, (16, 103), "T.U.R. // CAM 01", small, (*AMBER, 150))
    return im


def key() -> Image.Image:
    im = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((4, 4, 60, 60), outline=(*BONE, 190), width=2)
    d.rectangle((9, 9, 55, 55), outline=(*BONE, 55), width=1)
    f = font("IBMPlexMono-Medium.ttf", 28)
    text(d, (32, 29), "E", f, (*BONE, 230), "mm")
    return im


def laptop_bezel() -> Image.Image:
    im = Image.new("RGBA", (1600, 1200), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # plástico externo
    d.rounded_rectangle((0, 0, 1600, 1200), radius=40, fill=(13, 14, 14, 255), outline=(53, 56, 50, 255), width=2)
    # tela vazada (o SubViewport aparece atrás)
    d.rectangle((160, 120, 1440, 1080), fill=(0, 0, 0, 0))
    d.rectangle((160, 120, 1440, 1080), outline=(44, 47, 42, 255), width=5)
    d.rectangle((168, 128, 1432, 1072), outline=(4, 5, 4, 255), width=2)
    # câmera, parafusos, adesivos
    d.ellipse((780, 58, 812, 90), fill=(5, 6, 5, 255), outline=(76, 80, 70, 255), width=2)
    d.ellipse((789, 67, 803, 81), fill=(9, 14, 12, 255))
    for x, y in [(38, 38), (1562, 38), (38, 1162), (1562, 1162)]:
        d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=(55, 58, 52, 255), outline=(92, 96, 84, 255), width=1)
    d.polygon([(1240, 1060), (1510, 1020), (1525, 1160), (1270, 1170)], fill=(58, 42, 28, 255))
    text(d, (1262, 1078), "T.U.R.", font("IBMPlexMono-Medium.ttf", 24), (*BONE, 160))
    text(d, (1262, 1110), "PATRIMÔNIO", font("IBMPlexMono-Regular.ttf", 14), (*BONE, 100))
    # desgaste
    r = random.Random(8)
    for _ in range(100):
        x, y = r.randrange(1600), r.randrange(1200)
        if 160 < x < 1440 and 120 < y < 1080:
            continue
        d.line((x, y, x + r.randrange(2, 22), y + r.randrange(0, 2)), fill=(*BONE, 18), width=1)
    return im


def wallpaper() -> Image.Image:
    im = Image.open(ROOT / "shots" / "final_ingame_1920" / "f00000000.png").convert("RGB")
    im = im.crop((140, 70, 1780, 1010)).resize((1280, 960), Image.Resampling.LANCZOS)
    a = np.asarray(im).astype(np.float32) / 255.0
    lum = a[:, :, 0] * 0.2126 + a[:, :, 1] * 0.7152 + a[:, :, 2] * 0.0722
    lum = np.clip(lum * 0.62, 0, 1)
    a[:, :, 0] = lum * 0.56
    a[:, :, 1] = lum * 0.66
    a[:, :, 2] = lum * 0.52
    im = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8), "RGB").convert("RGBA")
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 1280, 960), fill=(0, 0, 0, 70))
    # watermark do sistema
    text(d, (60, 700), "KALI-OS", font("IBMPlexMono-Medium.ttf", 66), (*BONE, 28))
    d.line((60, 780, 420, 780), fill=(*AMBER, 55), width=2)
    text(d, (60, 800), "T.U.R. // ARQUIVO PESSOAL", font("IBMPlexMono-Regular.ttf", 16), (*BONE, 70))
    return im


def crt_overlay() -> Image.Image:
    im = Image.alpha_composite(scanlines((1280, 960), 3, 22), vignette((1280, 960), 0.50))
    d = ImageDraw.Draw(im)
    # reflexo de vidro
    glass = Image.new("RGBA", (1280, 960), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glass)
    for y in range(960):
        a = int(16 * max(0, 1 - abs(y - 280) / 500))
        gd.line((0, y, 1280, y), fill=(190, 220, 190, a))
    im = Image.alpha_composite(im, glass.filter(ImageFilter.GaussianBlur(18)))
    return im


def window_9slice() -> Image.Image:
    im = Image.new("RGBA", (192, 192), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 192, 192), fill=(18, 20, 18, 235), outline=(*BONE, 90), width=2)
    d.rectangle((0, 0, 192, 32), fill=(47, 48, 40, 245))
    d.line((0, 32, 192, 32), fill=(*BONE, 80), width=1)
    d.rectangle((8, 8, 22, 22), outline=(*AMBER, 140), width=1)
    d.line((14, 8, 14, 22), fill=(*AMBER, 100), width=1)
    return im


def taskbar() -> Image.Image:
    im = Image.new("RGBA", (1280, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 1280, 40), fill=(10, 11, 10, 232))
    d.line((0, 0, 1280, 0), fill=(*BONE, 45), width=1)
    d.rectangle((8, 7, 112, 33), fill=(25, 27, 23, 210), outline=(*BONE, 40), width=1)
    text(d, (18, 10), "KALI-OS", font("IBMPlexMono-Medium.ttf", 16), (*BONE, 175))
    for i in range(4):
        c = (*GREEN, 220) if i < 3 else (0, 0, 0, 0)
        d.rectangle((1090 + i * 14, 14, 1098 + i * 14, 26), fill=c, outline=(*BONE, 60), width=1)
    return im


def boot_logo() -> Image.Image:
    im = Image.new("RGBA", (900, 300), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    text(d, (0, 40), "KALI-OS", font("IBMPlexMono-Medium.ttf", 74), (*BONE, 230))
    text(d, (4, 130), "0.13  //  T.U.R. FIELD UNIT", font("IBMPlexMono-Regular.ttf", 23), (*AMBER, 200))
    d.line((0, 180, 760, 180), fill=(*AMBER, 90), width=2)
    for i in range(24):
        d.rectangle((0 + i * 30, 206, 20 + i * 30, 214), fill=(*BONE, 40 + i * 6))
    return im


def icons_atlas() -> Image.Image:
    im = Image.new("RGBA", (576, 96), (0, 0, 0, 0))
    icons = [icon_tape(), icon_eye(), icon_mic()]
    for i, ic in enumerate(icons):
        im.alpha_composite(ic.resize((64, 64), Image.Resampling.LANCZOS), (i * 96 + 16, 16))
    # play
    d = ImageDraw.Draw(im)
    d.polygon([(330, 24), (330, 72), (368, 48)], fill=(*BONE, 210))
    # gear
    d.ellipse((412, 28, 452, 68), outline=(*BONE, 210), width=3)
    for a in range(0, 360, 45):
        x = 432 + 22 * math.cos(math.radians(a))
        y = 48 + 22 * math.sin(math.radians(a))
        d.rectangle((x - 3, y - 3, x + 3, y + 3), fill=(*BONE, 190))
    # trash
    d.rectangle((504, 26, 540, 70), outline=(*BONE, 210), width=2)
    d.line((498, 26, 546, 26), fill=(*BONE, 210), width=2)
    d.line((514, 20, 530, 20), fill=(*BONE, 210), width=2)
    d.line((520, 32, 520, 62), fill=(*BONE, 100), width=1)
    d.line((532, 32, 532, 62), fill=(*BONE, 100), width=1)
    return im


def note_paper() -> Image.Image:
    base = Image.open(ROOT / "assets" / "textures" / "paper_detail.png").convert("RGB")
    base = ImageOps.fit(base, (1200, 900), method=Image.Resampling.LANCZOS).convert("RGBA")
    a = np.asarray(base).astype(np.float32) / 255.0
    a[:, :, 0] = np.clip(a[:, :, 0] * 0.92 + 0.06, 0, 1)
    a[:, :, 1] = np.clip(a[:, :, 1] * 0.88 + 0.04, 0, 1)
    a[:, :, 2] = np.clip(a[:, :, 2] * 0.76 + 0.02, 0, 1)
    base = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8), "RGBA")
    d = ImageDraw.Draw(base)
    d.rectangle((0, 0, 1200, 900), outline=(60, 47, 28, 130), width=4)
    d.line((600, 0, 600, 900), fill=(0, 0, 0, 30), width=2)
    d.line((0, 450, 1200, 450), fill=(0, 0, 0, 25), width=1)
    for _ in range(14):
        r = random.Random(23 + _)
        x, y = r.randrange(1200), r.randrange(900)
        d.ellipse((x, y, x + r.randrange(20, 90), y + r.randrange(10, 40)), fill=(75, 44, 25, 20))
    return base


def keypad() -> Image.Image:
    im = Image.new("RGBA", (480, 640), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((8, 8, 472, 632), radius=18, fill=(20, 22, 19, 245), outline=(*BONE, 70), width=2)
    text(d, (36, 34), "ACESSO", font("IBMPlexMono-Medium.ttf", 22), (*AMBER, 200))
    text(d, (36, 68), "T.U.R. // PORTA 04", font("IBMPlexMono-Regular.ttf", 14), (*BONE, 90))
    d.line((36, 96, 444, 96), fill=(*BONE, 50), width=1)
    keys = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "OK"]
    for i, k in enumerate(keys):
        cx, cy = 36 + (i % 3) * 140, 128 + (i // 3) * 112
        d.rounded_rectangle((cx, cy, cx + 116, cy + 88), radius=8, fill=(32, 34, 29, 240), outline=(*BONE, 60), width=1)
        text(d, (cx + 58, cy + 42), k, font("IBMPlexMono-Medium.ttf", 30), (*BONE, 210), "mm")
    text(d, (36, 586), "3 TENTATIVAS  //  BLOQUEIO 60 S", font("IBMPlexMono-Regular.ttf", 13), (*RED, 190))
    return im


def pause_panel() -> Image.Image:
    im = Image.new("RGBA", (640, 900), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((12, 12, 628, 888), fill=(15, 17, 15, 238), outline=(*BONE, 55), width=2)
    text(d, (42, 36), "||  PAUSA", font("IBMPlexMono-Medium.ttf", 34), (*BONE, 210))
    d.line((42, 94, 598, 94), fill=(*AMBER, 70), width=1)
    # dois carretéis e janela de fita
    for x in (170, 470):
        d.ellipse((x - 78, 150, x + 78, 306), outline=(*BONE, 55), width=2)
        d.ellipse((x - 24, 204, x + 24, 252), outline=(*AMBER, 80), width=2)
    d.rectangle((170, 350, 470, 510), fill=(4, 5, 4, 230), outline=(*BONE, 50), width=1)
    for i in range(8):
        d.line((190, 380 + i * 16, 450, 380 + i * 16), fill=(*BONE, 20), width=1)
    # botões
    for i, lab in enumerate(["RETOMAR", "OPÇÕES", "DESLIGAR"]):
        y = 580 + i * 78
        d.rectangle((42, y, 598, y + 54), fill=(28, 30, 25, 220), outline=(*BONE, 50), width=1)
        text(d, (64, y + 14), lab, font("IBMPlexMono-Regular.ttf", 18), (*BONE, 170))
    text(d, (42, 846), "FITA 01  //  00:00:00:00", font("IBMPlexMono-Regular.ttf", 13), (*BONE, 80))
    return im


def nv_after() -> Image.Image:
    src = ROOT / "shots" / "final_ingame_1920" / "f00000000.png"
    im = Image.open(src).convert("RGB")
    # recorte tira o HUD de gameplay; a cena é usada só como teste técnico.
    im = im.crop((170, 90, 1750, 990)).resize((W, H), Image.Resampling.LANCZOS)
    im = cover_hud(im.convert("RGBA")).convert("RGB")
    a = np.asarray(im).astype(np.float32) / 255.0
    lum = 0.2126 * a[:, :, 0] + 0.7152 * a[:, :, 1] + 0.0722 * a[:, :, 2]
    # curva deliberadamente escura: pretos ficam pretos, luzes sobem para um verde pálido
    g = np.clip((lum - 0.001) * 2.7, 0, 1) ** 0.92
    g = np.clip(g * 1.20, 0, 1)
    # remapeamento por faixas, sem verde fluorescente
    dark = np.array([0.004, 0.012, 0.006], dtype=np.float32)
    mid = np.array([0.050, 0.32, 0.10], dtype=np.float32)
    high = np.array([0.66, 0.88, 0.62], dtype=np.float32)
    out = np.zeros_like(a)
    for c in range(3):
        lo = np.where(g < 0.48, dark[c] + (mid[c] - dark[c]) * (g / 0.48), 0)
        hi = np.where(g >= 0.48, mid[c] + (high[c] - mid[c]) * ((g - 0.48) / 0.52), 0)
        out[:, :, c] = lo + hi
    # bloom limitado nos pontos claros, sem lavar a cena
    mask = (g > 0.58).astype(np.float32)
    glow = Image.fromarray((mask * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(28))
    gnp = np.asarray(glow).astype(np.float32) / 255.0
    for c, wgt in enumerate((0.22, 0.30, 0.19)):
        out[:, :, c] += gnp * wgt
    # grão temporal, scanlines, vinheta
    rng = np.random.default_rng(0x4D4D)
    grain = rng.normal(0, 0.032, (H, W, 1)).astype(np.float32)
    out = np.clip(out + grain, 0, 1)
    scan = ((np.arange(H, dtype=np.float32)[:, None, None] // 3) % 2)
    out *= (1.0 - 0.042 * scan)
    yy, xx = np.mgrid[0:H, 0:W]
    nx = (xx - W / 2) / (W / 2)
    ny = (yy - H / 2) / (H / 2)
    r = np.sqrt(nx * nx + ny * ny)
    v = np.clip(1.0 - (r - 0.34) / 0.80 * 0.78, 0, 1) ** 1.5
    out *= v[:, :, None]
    # chroma discreto
    out[:, :, 0] = np.roll(out[:, :, 0], 1, axis=1)
    out[:, :, 2] = np.roll(out[:, :, 2], -1, axis=1)
    rgb = (np.clip(out, 0, 1) * 255).astype(np.uint8)
    return Image.fromarray(rgb, "RGB")


def nv_compare(after: Image.Image) -> Image.Image:
    before = Image.open(ROOT / "shots" / "final_ingame_1920" / "f00000000.png").convert("RGB")
    before = before.crop((170, 90, 1750, 990)).resize((960, 540), Image.Resampling.LANCZOS)
    aft = after.resize((960, 540), Image.Resampling.LANCZOS)
    im = Image.new("RGB", (1920, 1080), (5, 6, 5))
    im.paste(before, (0, 0))
    im.paste(aft, (960, 0))
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 960, 540), outline=(*BONE, 100), width=2)
    d.rectangle((960, 0, 1920, 540), outline=(*AMBER, 140), width=2)
    text(d, (24, 20), "ANTES  //  VHS", font("IBMPlexMono-Medium.ttf", 24), (*BONE, 220))
    text(d, (984, 20), "ALVO  //  NV v3", font("IBMPlexMono-Medium.ttf", 24), (*AMBER, 230))
    # faixa de legenda
    d.rectangle((0, 540, 1920, 1080), fill=(7, 9, 7))
    text(d, (60, 610), "VISÃO NOTURNA  //  PRETO PRESERVADO, VERDE BAIXO, LUZ PÁLIDA", font("IBMPlexMono-Medium.ttf", 30), (*BONE, 210))
    text(d, (60, 680), "sem lanterna; alcance por profundidade; grão temporal; vinheta forte", font("IBMPlexMono-Regular.ttf", 18), (*BONE, 120))
    for i, s in enumerate(["lum*2.7", "pow 0.92", "verde (0.050, 0.32, 0.10)", "high (0.66, 0.88, 0.62)", "bloom 0.22"]):
        text(d, (60 + (i % 3) * 560, 800 + (i // 3) * 60), s, font("IBMPlexMono-Regular.ttf", 17), (*AMBER, 155))
    # histograma simples antes/depois
    for k, arr in enumerate([np.asarray(before.convert("L")), np.asarray(aft.convert("L"))]):
        hist, _ = np.histogram(arr, bins=64, range=(0, 256))
        hist = hist / max(1, hist.max())
        x0 = 60 + k * 960
        hist_col = BONE if k == 0 else AMBER
        for i, v in enumerate(hist):
            d.line((x0 + i * 12, 1020, x0 + i * 12, 1020 - int(v * 100)), fill=(*hist_col, 90), width=3)
    return im


def mockups() -> None:
    # HUD normal: prova de contraste sobre a cena real (o HUD antigo é coberto).
    base = Image.open(ROOT / "shots" / "final_ingame_1920" / "f00000000.png").convert("RGBA")
    base = cover_hud(base)
    base = Image.alpha_composite(base, hud_frame())
    base = Image.alpha_composite(base, vignette((W, H), 0.46))
    base = Image.alpha_composite(base, noise_rgba((W, H), 31, 20))
    d = ImageDraw.Draw(base)
    base.alpha_composite(rec(True), (72, 64))
    text(d, (254, 72), "FITA 01", font("IBMPlexMono-Regular.ttf", 18), (*BONE, 155))
    text(d, (1600, 72), "SP 00:13:47", font("IBMPlexMono-Medium.ttf", 18), (*BONE, 175))
    # bateria: frame 7 do atlas
    bat = Image.open(OUT / "hud" / "hud_battery_atlas.png").crop((700, 0, 800, 48))
    base.alpha_composite(bat, (1480, 60))
    text(d, (1514, 112), "BAT", font("IBMPlexMono-Regular.ttf", 12), (*BONE, 95))
    osd = Image.open(OUT / "hud" / "hud_osd_left.png")
    base.alpha_composite(osd, (72, 828))
    ret = Image.open(OUT / "hud" / "hud_reticle_128.png")
    base.alpha_composite(ret, (896, 476))
    key = Image.open(OUT / "hud" / "hud_prompt_key.png")
    base.alpha_composite(key, (892, 938))
    text(d, (970, 950), "ABRIR", font("IBMPlexMono-Medium.ttf", 19), (*BONE, 190))
    text(d, (630, 118), "CORREDOR DE PEDRA", font("IBMPlexMono-Regular.ttf", 17), (*BONE, 100))
    text(d, (72, 1000), "T.U.R. // CAM 01", font("IBMPlexMono-Regular.ttf", 12), (*AMBER, 115))
    save(base, "mockups/hud_mock_1920.png")

    # HUD sobre o grade NV.
    nv = nv_after().convert("RGBA")
    nv = Image.alpha_composite(nv, hud_frame())
    nv = Image.alpha_composite(nv, vignette((W, H), 0.58))
    nvd = ImageDraw.Draw(nv)
    nv.alpha_composite(rec(True), (72, 64))
    text(nvd, (254, 72), "FITA 01  //  NV", font("IBMPlexMono-Regular.ttf", 18), (*BONE, 155))
    nv.alpha_composite(Image.open(OUT / "hud" / "hud_battery_atlas.png").crop((700, 0, 800, 48)), (1480, 60))
    nv.alpha_composite(Image.open(OUT / "hud" / "hud_reticle_128.png"), (896, 476))
    save(nv, "mockups/hud_nv_mock_1920.png")

    # Menu SOMA-like: logo e lista à esquerda, corredor/figura à direita.
    bg = title_bg_final()
    bg.alpha_composite(Image.open(OUT / "title" / "title_panel_780.png"), (64, 320))
    bg.alpha_composite(Image.open(OUT / "title" / "title_logo_1100.png").resize((935, 255), Image.Resampling.LANCZOS), (86, 88))
    bg.alpha_composite(Image.open(OUT / "title" / "title_select_760.png"), (86, 356))
    td = ImageDraw.Draw(bg)
    text(td, (86, 38), "T.U.R.  //  ARQUIVO 01", font("IBMPlexMono-Regular.ttf", 13), (*BONE, 90))
    text(td, (1680, 38), "03:13  //  13%", font("IBMPlexMono-Regular.ttf", 13), (*BONE, 90))
    menu = ["NOVO JOGO", "CONTINUAR", "OPÇÕES", "CRÉDITOS", "SAIR"]
    for i, item in enumerate(menu):
        y = 372 + i * 66
        col = (*BONE, 235) if i == 0 else (*BONE, 140)
        text(td, (150, y), item, font("IBMPlexMono-Medium.ttf", 25), col)
    text(td, (86, 980), "AVISO: distorção, som alto e perseguição. Use fones.", font("IBMPlexMono-Regular.ttf", 12), (*BONE, 75))
    text(td, (1700, 980), "4º ANDAR  //  FITA 01", font("IBMPlexMono-Regular.ttf", 12), (*BONE, 75))
    save(bg, "mockups/title_mock_1920.png")

    # Laptop: bezel + wallpaper + CRT + uma janela de arquivo.
    lap = Image.new("RGBA", (1920, 1080), (5, 6, 5, 255))
    bez = Image.open(OUT / "laptop" / "laptop_bezel_1600.png").resize((1360, 1020), Image.Resampling.LANCZOS)
    wall = Image.open(OUT / "laptop" / "wallpaper_1280x960.png").resize((1088, 816), Image.Resampling.LANCZOS)
    lap.alpha_composite(wall, (416, 132))
    lap.alpha_composite(Image.open(OUT / "laptop" / "crt_overlay_1280x960.png").resize((1088, 816), Image.Resampling.LANCZOS), (416, 132))
    win = Image.open(OUT / "laptop" / "window_9slice_192.png").resize((480, 300), Image.Resampling.LANCZOS)
    lap.alpha_composite(win, (540, 250))
    ld = ImageDraw.Draw(lap)
    text(ld, (558, 262), "FITAS", font("IBMPlexMono-Medium.ttf", 18), (*BONE, 180))
    for i, f in enumerate(["FITA_01 — C. PASCOAL", "FITA_02 — O. NARCISO", "FITA_03 — K. MINERVA [GRAVANDO]"]):
        text(ld, (570, 310 + i * 42), f, font("IBMPlexMono-Regular.ttf", 14), (*BONE, 160))
    lap.alpha_composite(bez, (280, 30))
    save(lap, "mockups/laptop_mock_1920.png")


def contact_sheet() -> Image.Image:
    files = sorted([p for p in OUT.rglob("*.png") if p.name != "contact_sheet.png"])
    cols, cw, chh = 4, 420, 250
    rows = math.ceil(len(files) / cols)
    im = Image.new("RGB", (1920, 130 + rows * chh), (7, 8, 7))
    d = ImageDraw.Draw(im)
    text(d, (52, 38), "M&M  //  GUI + HUD v3  //  PRANCHA DE CONCEITO (NÃO FINAL)", font("IBMPlexMono-Medium.ttf", 30), (*BONE, 230))
    text(d, (52, 82), "assets/ui/v3  ·  procedural PIL/numpy  ·  mockups e atlas; arte final exige render/IA", font("IBMPlexMono-Regular.ttf", 15), (*BONE, 95))
    for i, p in enumerate(files):
        x = 52 + (i % cols) * cw
        y = 130 + (i // cols) * chh
        d.rectangle((x, y, x + 392, y + 210), fill=(13, 15, 13), outline=(*BONE, 35), width=1)
        src = Image.open(p).convert("RGBA")
        thumb = ImageOps.contain(src, (372, 168), Image.Resampling.LANCZOS)
        # xadrez para alfa
        for yy in range(0, 168, 16):
            for xx in range(0, 372, 16):
                if ((xx // 16) + (yy // 16)) % 2 == 0:
                    d.rectangle((x + 10 + xx, y + 10 + yy, x + 10 + xx + 16, y + 10 + yy + 16), fill=(22, 24, 22))
        im.paste(thumb, (x + 10 + (372 - thumb.width) // 2, y + 10 + (168 - thumb.height) // 2), thumb)
        rel = str(p.relative_to(OUT)).replace("\\", "/")
        text(d, (x + 12, y + 184), rel, font("IBMPlexMono-Regular.ttf", 12), (*BONE, 120))
        text(d, (x + 12, y + 208), f"{src.width}×{src.height}", font("IBMPlexMono-Regular.ttf", 11), (*AMBER, 110))
    return im


def manifest() -> dict:
    return {
        "version": 3,
        "generated_by": "tools/gen_ui_v3.py",
        "source": "procedural PIL/numpy; title/wallpaper/NV derived from the project's own screenshots",
        "reference_policy": "Outlast and SOMA are style references only; no assets copied",
        "note": "This is a visual asset board, not runtime implementation.",
        "assets": sorted(str(p.relative_to(OUT)).replace("\\", "/") for p in OUT.rglob("*.png") if p.name != "contact_sheet.png"),
    }


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    save(title_bg_final(), "title/title_bg_1920.png")
    save(title_logo(), "title/title_logo_1100.png")
    save(title_panel(), "title/title_panel_780.png")
    save(select_bar(), "title/title_select_760.png")
    save(figure(), "title/title_figure_620.png")
    save(hud_frame(), "hud/hud_frame_1920.png")
    save(reticle(), "hud/hud_reticle_128.png")
    save(rec(True), "hud/hud_rec_on.png")
    save(rec(False), "hud/hud_rec_off.png")
    save(battery_atlas(), "hud/hud_battery_atlas.png")
    save(digits(), "hud/hud_digits_atlas.png")
    save(icon_tape(), "hud/hud_tape_icon.png")
    save(icon_eye(), "hud/hud_nv_icon.png")
    save(icon_mic(), "hud/hud_mic_icon.png")
    save(osd_left(), "hud/hud_osd_left.png")
    save(key(), "hud/hud_prompt_key.png")
    save(noise_rgba((512, 512), 11, 26), "hud/hud_grain_512.png")
    save(scanlines((512, 512), 4, 16), "hud/hud_scanlines_512.png")
    save(vignette((W, H), 0.84), "hud/hud_vignette_1920.png")
    save(laptop_bezel(), "laptop/laptop_bezel_1600.png")
    save(wallpaper(), "laptop/wallpaper_1280x960.png")
    save(crt_overlay(), "laptop/crt_overlay_1280x960.png")
    save(window_9slice(), "laptop/window_9slice_192.png")
    save(taskbar(), "laptop/taskbar_1280x40.png")
    save(boot_logo(), "laptop/boot_logo_900.png")
    save(icons_atlas(), "laptop/icons_atlas_576x96.png")
    save(note_paper(), "paper/note_paper_1200x900.png")
    save(keypad(), "paper/keypad_panel_480x640.png")
    save(pause_panel(), "pause/pause_panel_640x900.png")
    after = nv_after()
    save(after, "nv/nv_grade_after_1920.png")
    save(nv_compare(after), "nv/nv_grade_compare_1920.png")
    mockups()
    save(contact_sheet(), "contact_sheet.png")
    (OUT / "manifest.json").write_text(json.dumps(manifest(), ensure_ascii=False, indent=2), encoding="utf-8")
    print("done")


if __name__ == "__main__":
    main()
