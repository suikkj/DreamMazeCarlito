"""Texturas de parede/mesa do Escritório: calendário (JULHO 5913, dia 12
circulado), foto do peixe (Piedade — 1998–2004), foto da equipe, mapa da
estação com o nível -3 riscado e recorte de jornal.

Gera em assets/props/: calendar.png, fish_photo.png, cork_team.png,
cork_map.png, cork_news.png. Uso: python tools/gen_office_wall.py
"""
from __future__ import annotations

import math
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from gen_documents import aged_paper, font, text_center  # noqa: E402

OUT = ROOT / "assets" / "props"
TYPE = "SpecialElite-Regular.ttf"
MONO = "IBMPlexMono-Medium.ttf"
SERIF = "CormorantGaramond.ttf"
HAND = "Inkfree.ttf"


def _photo_base(w: int, h: int, seed: int, top=(196, 186, 160), bottom=(120, 104, 80)):
    """Fundo de fotografia velha: gradiente sépia + grão + borda clara."""
    img = Image.new("RGB", (w, h))
    px = img.load()
    for y in range(h):
        t = y / max(1, h - 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(w):
            px[x, y] = c
    grain = Image.effect_noise((w, h), 22).convert("L")
    img = Image.blend(img, Image.merge("RGB", (grain, grain, grain)), 0.16)
    return img


def _vignette(img: Image.Image, strength=0.55):
    w, h = img.size
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    steps = 20
    for i in range(steps):
        a = int(255 * strength * (1 - i / steps) ** 2)
        inset = int(min(w, h) * 0.22 * i / steps)
        d.rectangle([inset, inset, w - 1 - inset, h - 1 - inset], outline=a, width=max(1, int(min(w, h) * 0.22 / steps) + 1))
    m = m.filter(ImageFilter.GaussianBlur(min(w, h) * 0.02))
    return Image.composite(Image.new("RGB", (w, h), (30, 24, 16)), img, m)


def _border(img: Image.Image, pad=14, paper=(226, 214, 188)) -> Image.Image:
    w, h = img.size
    out = Image.new("RGB", (w + pad * 2, h + pad * 2), paper)
    out.paste(img, (pad, pad))
    d = ImageDraw.Draw(out)
    d.rectangle([pad - 1, pad - 1, pad + w, pad + h], outline=(60, 50, 38), width=2)
    return out


def _pin(d: ImageDraw.ImageDraw, x: float, y: float):
    d.ellipse([x - 7, y - 8, x + 7, y + 6], fill=(140, 34, 28), outline=(60, 16, 12), width=2)
    d.ellipse([x - 3, y - 5, x + 1, y - 1], fill=(220, 120, 100))


# ------------------------------------------------------------------ calendário
def calendar() -> None:
    W, H = 440, 560
    img = aged_paper(W, H, 71, base=(232, 224, 202), dark=(196, 180, 144), blotch=0.3)
    d = ImageDraw.Draw(img, "RGBA")
    ink = (34, 30, 26, 240)
    red = (128, 26, 22, 240)
    d.rectangle([0, 0, W, 96], fill=(128, 26, 22, 235))
    text_center(d, (W / 2, 36), "JULHO", font(SERIF, 44), (238, 226, 200, 255))
    text_center(d, (W / 2, 74), "5913", font(MONO, 26), (232, 214, 176, 255))
    days = ["D", "S", "T", "Q", "Q", "S", "S"]
    x0, y0, cw, ch = 26, 118, (W - 52) / 7, 70
    for i, nm in enumerate(days):
        text_center(d, (x0 + (i + 0.5) * cw, y0 + 10), nm, font(MONO, 16), (150, 40, 34, 255))
    # julho de 5913: começa num domingo (arbitrário, fiel ao layout da folha)
    for day in range(1, 32):
        idx = day - 1
        r, c = divmod(idx, 7)
        cx = x0 + (c + 0.5) * cw
        cy = y0 + 34 + r * ch + 26
        d.rectangle([x0 + c * cw + 4, y0 + 34 + r * ch, x0 + (c + 1) * cw - 4, y0 + 34 + (r + 1) * ch - 2],
                    outline=(150, 138, 112, 90), width=1)
        text_center(d, (cx, cy), str(day), font(MONO, 24), ink)
    # dia 12 circulado a caneta + "ENTREGA"
    r, c = divmod(11, 7)
    dx = x0 + (c + 0.5) * cw
    dy = y0 + 34 + r * ch + 26
    for k in range(2):
        rr = 22 + k * 3
        d.ellipse([dx - rr, dy - rr, dx + rr, dy + rr], outline=red, width=3)
    # "ENTREGA" no espaço livre da última linha (dias 29–31 ocupam 3 colunas)
    hx = x0 + 3 * cw + 10
    hy = y0 + 34 + 4 * ch + 34
    d.text((hx, hy), "ENTREGA", font=font(HAND, 34), fill=red)
    d.line([(hx + 2, hy + 40), (hx + 112, hy + 36)], fill=red, width=3)
    img.save(OUT / "calendar.png")


# ------------------------------------------------------------------ foto do peixe
def fish_photo() -> None:
    W, H = 360, 440
    img = _photo_base(W, H - 70, 81, top=(206, 196, 170), bottom=(126, 112, 88))
    d = ImageDraw.Draw(img, "RGBA")
    # Linus: cabeça, ombros e mãos segurando o aquário
    cx, cy = W * 0.42, 118
    d.ellipse([cx - 34, cy - 40, cx + 34, cy + 36], fill=(50, 42, 34, 255))
    d.polygon([(cx - 90, 240), (cx - 74, 150), (cx, 122), (cx + 74, 150), (cx + 90, 240)], fill=(64, 56, 46, 255))
    # aquário (tigela) com peixe dourado
    bx, by = W * 0.66, 172
    d.ellipse([bx - 62, by - 48, bx + 62, by + 54], fill=(170, 200, 196, 150), outline=(60, 80, 80, 230), width=4)
    d.ellipse([bx - 52, by - 6, bx + 52, by + 46], fill=(120, 156, 150, 160))
    d.ellipse([bx - 18, by + 4, bx + 10, by + 28], fill=(214, 130, 40, 255))
    d.polygon([(bx + 8, by + 16), (bx + 28, by + 4), (bx + 28, by + 28)], fill=(214, 130, 40, 255))
    d.ellipse([bx - 10, by + 10, bx - 4, by + 16], fill=(30, 24, 18, 255))
    # mão do Linus na tigela
    d.ellipse([bx - 78, by + 30, bx - 40, by + 64], fill=(50, 42, 34, 255))
    img = _vignette(img)
    img = img.filter(ImageFilter.GaussianBlur(0.6))
    out = Image.new("RGB", (W, H), (228, 216, 190))
    out.paste(img, (10, 10))
    d2 = ImageDraw.Draw(out, "RGBA")
    d2.rectangle([9, 9, W - 10, H - 61], outline=(60, 50, 38, 255), width=2)
    # legenda centralizada e reduzida ate caber: em HAND 34 a partir de x=22 o "4" de 2004
    # (a pista do ano da senha) ficava cortado na borda direita da foto
    cap = "Piedade — 1998–2004"
    cf = font(HAND, 34)
    cw = d2.textlength(cap, font=cf)
    while cw > W - 44 and cf.size > 16:
        cf = font(HAND, cf.size - 2)
        cw = d2.textlength(cap, font=cf)
    d2.text(((W - cw) / 2, H - 52), cap, font=cf, fill=(34, 44, 96, 240))
    out = out.filter(ImageFilter.GaussianBlur(0.3))
    out.save(OUT / "fish_photo.png")


# ------------------------------------------------------------------ equipe
def cork_team() -> None:
    W, H = 380, 280
    img = _photo_base(W, H, 91, top=(200, 190, 166), bottom=(118, 102, 80))
    d = ImageDraw.Draw(img, "RGBA")
    base_y = 190
    for i, (x, sc) in enumerate([(60, 0.86), (120, 0.96), (178, 1.0), (238, 0.94), (304, 0.88)]):
        cx = x
        hh = int(60 * sc)
        d.ellipse([cx - 15 * sc, base_y - 96 * sc - 30 * sc, cx + 15 * sc, base_y - 96 * sc + 30 * sc], fill=(50, 42, 34, 255))
        d.polygon([(cx - 26 * sc, base_y), (cx - 22 * sc, base_y - 98 * sc), (cx, base_y - 116 * sc),
                   (cx + 22 * sc, base_y - 98 * sc), (cx + 26 * sc, base_y)], fill=(60 + i * 4, 52 + i * 3, 42, 255))
    d.rectangle([0, base_y, W, H], fill=(118, 102, 80, 255))
    img = _vignette(img)
    img = img.filter(ImageFilter.GaussianBlur(0.6))
    out = _border(img, 10)
    d2 = ImageDraw.Draw(out, "RGBA")
    d2.text((22, out.size[1] - 30), "EQUIPE  ·  SETOR 04", font=font(MONO, 16), fill=(40, 34, 26, 230))
    out.save(OUT / "cork_team.png")


# ------------------------------------------------------------------ mapa da estação
def cork_map() -> None:
    W, H = 420, 320
    img = Image.new("RGB", (W, H), (226, 216, 190))
    d = ImageDraw.Draw(img, "RGBA")
    ink = (40, 34, 28, 240)
    d.text((18, 12), "ESTAÇÃO  ·  SETORES", font=font(MONO, 20), fill=ink)
    # blocos de andares (níveis 1, 2, 3 e -3)
    levels = [("1", 230), ("2", 186), ("3", 142), ("-3", 86)]
    for nm, y in levels:
        is_target = nm == "-3"
        d.rectangle([90, y, 380, y + 38], outline=ink, width=3, fill=(206, 196, 168, 255) if not is_target else (196, 150, 140, 255))
        d.text((100, y + 7), f"NÍVEL {nm}", font=font(MONO, 20), fill=ink)
        for k in range(5):
            d.line([(156 + k * 44, y + 6), (156 + k * 44, y + 32)], fill=ink, width=1)
    # ligação sul com o elevador
    d.line([(235, 86), (235, 60)], fill=ink, width=3)
    d.rectangle([212, 40, 258, 60], outline=ink, width=2)
    d.text((216, 43), "EL", font=font(MONO, 14), fill=ink)
    # X vermelho sobre o nível -3
    red = (150, 30, 24, 230)
    for off in (-6, 0, 6):
        d.line([(96, 90 + off), (374, 128 + off)], fill=red, width=4)
        d.line([(96, 128 + off), (374, 90 + off)], fill=red, width=4)
    red_stamp = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ds = ImageDraw.Draw(red_stamp)
    ds.text((100, 54), "NÍVEL -3  RISCADO", font=font(HAND, 26), fill=(150, 30, 24, 220))
    img = Image.alpha_composite(img.convert("RGBA"), red_stamp).convert("RGB")
    img = img.filter(ImageFilter.GaussianBlur(0.4))
    out = _border(img, 10)
    out.save(OUT / "cork_map.png")


# ------------------------------------------------------------------ jornal
def cork_news() -> None:
    W, H = 300, 360
    img = aged_paper(W, H, 101, base=(224, 214, 186), dark=(188, 172, 136), blotch=0.3, fibers=0.5, foxing=0.4)
    d = ImageDraw.Draw(img, "RGBA")
    ink = (34, 30, 26, 240)
    d.text((16, 10), "O CORREIO DA ESTAÇÃO", font=font(MONO, 13), fill=(90, 76, 56, 240))
    d.line([(12, 28), (W - 12, 28)], fill=ink, width=2)
    d.text((16, 36), "DESAPARECIMENTOS", font=font(SERIF, 34), fill=ink)
    d.text((16, 72), "NO SUBTERRÂNEO", font=font(SERIF, 34), fill=ink)
    d.line([(12, 114), (W - 12, 114)], fill=ink, width=1)
    rng = random.Random(5)
    # colunas de pseudo-texto
    for col in range(2):
        x = 16 + col * 136
        y = 124
        for line in range(30):
            if y > H - 44:
                break
            ln = rng.randint(70, 126)
            d.line([(x, y), (x + ln, y)], fill=(46, 40, 34, 180), width=2)
            y += 9
        if col == 0:
            d.rectangle([16, 124, 146, 196], outline=ink, width=2)
            d.rectangle([16, 124, 146, 196], fill=(200, 190, 164, 255))
            d.ellipse([62, 138, 100, 172], fill=(60, 50, 40, 255))
    d.line([(12, H - 36), (W - 12, H - 36)], fill=(90, 80, 60, 200), width=1)
    d.text((16, H - 30), "pág. 2  ·  subterrâneo, nível -3", font=font(MONO, 12), fill=(80, 68, 52, 230))
    img = img.filter(ImageFilter.GaussianBlur(0.3))
    img.save(OUT / "cork_news.png")


if __name__ == "__main__":
    calendar()
    fish_photo()
    cork_team()
    cork_map()
    cork_news()
    print("ok")
