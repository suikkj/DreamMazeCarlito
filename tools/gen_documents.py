"""Texturas dos documentos do DreamMaze (papel envelhecido + conteúdo).

Gera, só com Pillow (sem numpy):
  assets/textures/note_sheet.png      folha do leitor de notas (RGBA, borda irregular)
  assets/textures/paper_document.png  folha datilografada dos papéis do mundo (A4)
  assets/textures/paper_detail.png    papel envelhecido genérico (material)
  assets/textures/house_plan.png      planta baixa da casa (Quarto?)
  assets/props/partitura.png          partitura da estante do Escritório
  assets/textures/map_board.png       mapa-mural (envelhecimento sobre tools/map_board_base.png)

Uso: python tools/gen_documents.py   (a partir da raiz do projeto)
"""
from __future__ import annotations

import math
import random
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[1]
TEX = ROOT / "assets" / "textures"
PROPS = ROOT / "assets" / "props"
FONTS = ROOT / "assets" / "fonts"
WINF = Path("C:/Windows/Fonts")


def font(name: str, size: int) -> ImageFont.FreeTypeFont:
    for p in (FONTS / name, WINF / name):
        if p.exists():
            return ImageFont.truetype(str(p), size)
    return ImageFont.load_default(size=size)


TYPE = "SpecialElite-Regular.ttf"
SERIF = "CormorantGaramond.ttf"
SERIF_I = "CormorantGaramond-Italic.ttf"
MONO = "IBMPlexMono-Medium.ttf"
HAND = "Inkfree.ttf"
SYM = "seguisym.ttf"


# ------------------------------------------------------------------ papel base

def _noise(w: int, h: int, cell: int, sigma: float, rng: random.Random) -> Image.Image:
    """Ruído suave em L (centro 128): ruído gaussiano pequeno ampliado."""
    sw, sh = max(2, w // cell), max(2, h // cell)
    small = Image.effect_noise((sw, sh), sigma)
    # desloca aleatoriamente para não repetir entre chamadas
    small = small.rotate(rng.choice([0, 90, 180, 270]), expand=False)
    return small.resize((w, h), Image.BICUBIC)


def aged_paper(w: int, h: int, seed: int, base=(228, 216, 186), dark=(170, 148, 108),
               blotch=0.55, fibers=1.0, foxing=1.0) -> Image.Image:
    rng = random.Random(seed)
    random.seed(seed)
    img = Image.new("RGB", (w, h), base)
    darkimg = Image.new("RGB", (w, h), dark)
    # manchas grandes + médias (variação de tom do papel)
    n1 = _noise(w, h, max(8, w // 6), 60, rng)
    n2 = _noise(w, h, max(4, w // 40), 45, rng)
    mix = ImageChops.add(n1, n2, scale=2.0)
    mask = mix.point(lambda v: max(0, min(255, int((v - 118) * 2.2 * blotch))))
    mask = mask.filter(ImageFilter.GaussianBlur(max(1, w // 300)))
    img = Image.composite(darkimg, img, mask.point(lambda v: v // 3))
    # grão fino
    grain = Image.effect_noise((w, h), 22).point(lambda v: v)
    grain_rgb = Image.merge("RGB", (grain, grain, grain))
    img = Image.blend(img, ImageChops.overlay(img, grain_rgb), 0.35)
    # fibras
    d = ImageDraw.Draw(img, "RGBA")
    nfib = int(w * h / 2200 * fibers)
    for _ in range(nfib):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        ln = rng.uniform(4, 22) * (w / 1024)
        a = rng.uniform(0, math.pi)
        pts = []
        for k in range(4):
            t = k / 3
            pts.append((x + math.cos(a) * ln * t + rng.uniform(-1, 1), y + math.sin(a) * ln * t + rng.uniform(-1, 1)))
        if rng.random() < 0.6:
            col = (110, 92, 64, rng.randint(14, 34))
        else:
            col = (250, 244, 226, rng.randint(20, 46))
        d.line(pts, fill=col, width=1)
    # foxing (pintinhas de ferrugem)
    for _ in range(int(w * h / 60000 * foxing)):
        x, y = rng.uniform(0, w), rng.uniform(0, h)
        r = rng.uniform(1.0, 4.5) * (w / 1024)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(150, 104, 58, rng.randint(25, 70)))
    return img


def edge_burn(img: Image.Image, strength=110, width_frac=0.08, color=(120, 92, 52)) -> Image.Image:
    w, h = img.size
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    steps = 24
    bw = int(min(w, h) * width_frac)
    for i in range(steps):
        a = int(strength * (1 - i / steps) ** 2.2)
        inset = int(bw * i / steps)
        d.rectangle([inset, inset, w - 1 - inset, h - 1 - inset], outline=a, width=max(1, bw // steps + 1))
    m = m.filter(ImageFilter.GaussianBlur(bw / 4))
    return Image.composite(Image.new("RGB", (w, h), color), img, m)


def fold(img: Image.Image, horizontal: bool, pos: float, strength=1.0) -> Image.Image:
    """Vinco: faixa escura fina + realce claro do lado de cima."""
    w, h = img.size
    over = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    rng = random.Random(int(pos * 1000) + (7 if horizontal else 3))
    if horizontal:
        y = int(h * pos)
        pts = [(x, y + rng.uniform(-1.5, 1.5)) for x in range(0, w + 40, 40)]
        d.line(pts, fill=(80, 62, 40, int(70 * strength)), width=max(2, w // 700))
        d.line([(x, yy - max(2, w // 600)) for x, yy in pts], fill=(255, 250, 235, int(60 * strength)), width=max(2, w // 500))
        band = [(0, y - h * 0.02), (w, y + h * 0.02)]
    else:
        x = int(w * pos)
        pts = [(x + rng.uniform(-1.5, 1.5), y) for y in range(0, h + 40, 40)]
        d.line(pts, fill=(80, 62, 40, int(70 * strength)), width=max(2, w // 700))
        d.line([(xx - max(2, w // 600), y) for xx, y in pts], fill=(255, 250, 235, int(60 * strength)), width=max(2, w // 500))
    over = over.filter(ImageFilter.GaussianBlur(max(1, w // 900)))
    base = img.convert("RGBA")
    base.alpha_composite(over)
    return base.convert("RGB")


def coffee_ring(img: Image.Image, cx: float, cy: float, r: float, seed: int, alpha=90) -> Image.Image:
    rng = random.Random(seed)
    w, h = img.size
    over = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    # anel irregular
    for k in range(3):
        rr = r * (1 + rng.uniform(-0.03, 0.03))
        pts = []
        for i in range(90):
            a = i / 90 * math.tau
            jitter = 1 + 0.035 * math.sin(a * 3 + rng.uniform(0, 6)) + rng.uniform(-0.01, 0.01)
            pts.append((cx + math.cos(a) * rr * jitter, cy + math.sin(a) * rr * jitter * 0.96))
        d.line(pts + [pts[0]], fill=(122, 78, 36, alpha), width=max(2, int(r * 0.05)))
    # mancha interna leve
    d.ellipse([cx - r * 0.95, cy - r * 0.92, cx + r * 0.95, cy + r * 0.92], fill=(140, 96, 50, alpha // 5))
    over = over.filter(ImageFilter.GaussianBlur(max(1.5, r * 0.02)))
    base = img.convert("RGBA")
    base.alpha_composite(over)
    return base.convert("RGB")


def deckle_alpha(w: int, h: int, seed: int, margin: int) -> Image.Image:
    rng = random.Random(seed)
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    pts = []
    step = max(12, w // 70)

    def j():
        return rng.uniform(-margin * 0.22, margin * 0.22)

    for x in range(0, w, step):
        pts.append((x, margin + j()))
    for y in range(0, h, step):
        pts.append((w - margin + j(), y))
    for x in range(w, 0, -step):
        pts.append((x, h - margin + j()))
    for y in range(h, 0, -step):
        pts.append((margin + j(), y))
    d.polygon(pts, fill=255)
    # canto superior direito dobrado/rasgado
    d.polygon([(w - margin * 4.2, 0), (w, 0), (w, margin * 4.0)], fill=0)
    return m.filter(ImageFilter.GaussianBlur(2.2))


def text_center(d: ImageDraw.ImageDraw, xy, txt, f, fill):
    bb = d.textbbox((0, 0), txt, font=f)
    d.text((xy[0] - (bb[2] - bb[0]) / 2 - bb[0], xy[1] - (bb[3] - bb[1]) / 2 - bb[1]), txt, font=f, fill=fill)


def rotated_text(img: Image.Image, xy, txt, f, fill, angle: float):
    tmp = Image.new("RGBA", (int(f.size * len(txt) * 0.9) + 40, int(f.size * 1.8)), (0, 0, 0, 0))
    ImageDraw.Draw(tmp).text((20, f.size * 0.3), txt, font=f, fill=fill)
    tmp = tmp.rotate(angle, expand=True, resample=Image.BICUBIC)
    img.alpha_composite(tmp, (int(xy[0] - tmp.width / 2), int(xy[1] - tmp.height / 2))) if img.mode == "RGBA" else img.paste(tmp, (int(xy[0] - tmp.width / 2), int(xy[1] - tmp.height / 2)), tmp)


# ------------------------------------------------------------------ 1) folha do leitor

def note_sheet() -> None:
    w, h = 1960, 1640
    img = aged_paper(w, h, 11, base=(232, 222, 194), dark=(196, 176, 136), blotch=0.42, foxing=0.6)
    img = fold(img, True, 0.335, 0.8)
    img = fold(img, True, 0.668, 0.8)
    img = coffee_ring(img, w * 0.93, h * 0.90, 150, 5, alpha=70)
    img = edge_burn(img, strength=55, width_frac=0.045)
    # marca de clipe enferrujado no canto superior esquerdo (dentro da margem)
    d = ImageDraw.Draw(img, "RGBA")
    d.rounded_rectangle([46, 30, 76, 150], radius=14, outline=(120, 74, 38, 90), width=4)
    d.rounded_rectangle([54, 44, 70, 126], radius=8, outline=(120, 74, 38, 60), width=3)
    img = img.filter(ImageFilter.GaussianBlur(0.4))
    rgba = img.convert("RGBA")
    rgba.putalpha(deckle_alpha(w, h, 3, 22))
    rgba.save(TEX / "note_sheet.png")


# ------------------------------------------------------------------ 2) papel datilografado do mundo

DOC_LINES = [
    "Turno da noite. Nível -3 sem energia entre 02h10 e 02h45.",
    "Os corredores do setor leste foram lacrados por ordem do Dr. Linus.",
    "Nenhum funcionário deve permanecer no labirinto após o sinal.",
    "Relatório de manutenção: válvulas 2 e 4 apresentam vazamento.",
    "O elevador de serviço voltou a parar no andar 7 sem chamado.",
    "Pedido de reposição: fusíveis de porcelana (3), fita VHS (12).",
    "Observação: o guia C-13 respondeu bem ao procedimento.",
    "Memória recente estável. Repetir a sessão em 48 horas.",
    "Arquivar cópia no Arquivo Morto, caixa 13.",
]


def paper_document() -> None:
    w, h = 1024, 1448
    img = aged_paper(w, h, 21, base=(232, 224, 200), dark=(190, 172, 134), blotch=0.38, foxing=0.5)
    img = fold(img, True, 0.333, 0.7)
    img = fold(img, True, 0.667, 0.7)
    d = ImageDraw.Draw(img, "RGBA")
    ink = (34, 30, 26, 225)
    f_head = font(MONO, 30)
    f_sub = font(MONO, 20)
    f_type = font(TYPE, 24)
    f_hand = font(HAND, 40)
    # cabeçalho
    d.text((86, 88), "T.U.R.", font=font(TYPE, 54), fill=ink)
    d.text((86, 152), "TACTICAL UNIT FOR RESTORATION  ·  ESTAÇÃO -3", font=f_sub, fill=(60, 50, 40, 210))
    d.line([(86, 190), (w - 86, 190)], fill=(50, 40, 32, 200), width=3)
    d.line([(86, 197), (w - 86, 197)], fill=(50, 40, 32, 140), width=1)
    d.text((86, 230), "RELATÓRIO INTERNO  Nº 0417", font=f_head, fill=ink)
    d.text((86, 276), "DE: L. LYNNUS     PARA: ARQUIVO     DATA: 12/07/5913", font=f_sub, fill=(52, 44, 36, 215))
    # corpo datilografado (com leve irregularidade de tinta)
    rng = random.Random(4)
    y = 350
    max_w = w - 86 * 2
    wrapped: list[str] = []
    for line in DOC_LINES:
        cur = ""
        for word in line.split(" "):
            test = (cur + " " + word).strip()
            if d.textlength(test, font=f_type) > max_w and cur:
                wrapped.append(cur)
                cur = word
            else:
                cur = test
        wrapped.append(cur)
    for line in wrapped:
        x = 86
        for ch in line:
            a = rng.randint(150, 235)
            d.text((x, y + rng.uniform(-0.8, 0.8)), ch, font=f_type, fill=(30, 26, 22, a))
            x += d.textlength(ch, font=f_type)
        y += 46
        if y > 900:
            break
    # frase riscada: o traço passa no meio das letras
    struck = "Não repetir com a O. Narciso."
    d.text((86, y), struck, font=f_type, fill=(30, 26, 22, 200))
    sw = d.textlength(struck, font=f_type)
    bb = d.textbbox((86, y), struck, font=f_type)
    mid = (bb[1] + bb[3]) / 2
    d.line([(80, mid + 1), (86 + sw + 6, mid - 2)], fill=(28, 24, 20, 215), width=3)
    # assinatura e carimbo (sem se tocarem)
    d.text((690, 1130), "L. Lynnus", font=f_hand, fill=(30, 40, 90, 200))
    d.line([(680, 1185), (950, 1180)], fill=(40, 34, 28, 180), width=2)
    stamp = Image.new("RGBA", (520, 150), (0, 0, 0, 0))
    sd = ImageDraw.Draw(stamp)
    sd.rounded_rectangle([6, 6, 514, 144], radius=10, outline=(150, 30, 26, 190), width=7)
    text_center(sd, (260, 75), "CONFIDENCIAL", font(MONO, 64), (150, 30, 26, 190))
    # desgaste do carimbo
    holes = Image.effect_noise((520, 150), 90).point(lambda v: 255 if v > 150 else 0).filter(ImageFilter.GaussianBlur(1))
    stamp.putalpha(ImageChops.subtract(stamp.getchannel("A"), holes.point(lambda v: v // 2)))
    stamp = stamp.rotate(9, expand=True, resample=Image.BICUBIC)
    img = img.convert("RGBA")
    img.alpha_composite(stamp, (90, 1060))
    img = img.convert("RGB")
    img = coffee_ring(img, w * 0.82, h * 0.16, 95, 9, alpha=60)
    img = edge_burn(img, strength=100, width_frac=0.05)
    img.save(TEX / "paper_document.png")


# ------------------------------------------------------------------ 3) papel genérico

def paper_detail() -> None:
    w = h = 1024
    img = aged_paper(w, h, 31, base=(226, 214, 184), dark=(184, 162, 120), blotch=0.36, foxing=0.8)
    img = edge_burn(img, strength=60, width_frac=0.04)
    img.save(TEX / "paper_detail.png")


# ------------------------------------------------------------------ 4) planta da casa

def house_plan() -> None:
    W, H = 2048, 1494
    img = aged_paper(W, H, 41, base=(234, 228, 210), dark=(196, 182, 150), blotch=0.30, foxing=0.4)
    d = ImageDraw.Draw(img, "RGBA")
    # papel quadriculado (5 mm), azul claro
    for x in range(0, W, 24):
        major = (x // 24) % 5 == 0
        d.line([(x, 0), (x, H)], fill=(90, 130, 170, 60 if major else 26), width=2 if major else 1)
    for y in range(0, H, 24):
        major = (y // 24) % 5 == 0
        d.line([(0, y), (W, y)], fill=(90, 130, 170, 60 if major else 26), width=2 if major else 1)

    M = 150.0               # pixels por metro (escala do desenho)
    X0, Y0 = 250.0, 250.0  # canto NO externo
    HW, HH = 9.2, 5.6
    ink = (36, 36, 46, 255)
    wall_ext = 0.18 * M
    wall_int = 0.11 * M

    def P(x: float, y: float) -> tuple[float, float]:
        return (X0 + x * M, Y0 + y * M)

    def hatch_rect(x0, y0, x1, y1):
        a, b = P(x0, y0), P(x1, y1)
        d.rectangle([a[0], a[1], b[0], b[1]], fill=(70, 70, 80, 255))

    # paredes externas (cheias), com vãos
    t = 0.18
    walls = [
        (0, 0, HW, t), (0, HH - t, HW, HH), (0, 0, t, HH), (HW - t, 0, HW, HH),
        (5.0, 0, 5.0 + 0.11, 1.0),            # sala | cozinha (trecho norte)
        (5.0, 2.6, 5.0 + 0.11, HH),           # sala | quarto
        (5.0, 2.6, HW, 2.6 + 0.11),           # cozinha | quarto
    ]
    for wdef in walls:
        hatch_rect(*wdef)

    def clear(x0, y0, x1, y1):
        a, b = P(x0, y0), P(x1, y1)
        d.rectangle([a[0], a[1], b[0], b[1]], fill=(234, 228, 210, 255))

    def window(x0, y0, x1, y1, vertical: bool):
        clear(x0, y0, x1, y1)
        a, b = P(x0, y0), P(x1, y1)
        d.rectangle([a[0], a[1], b[0], b[1]], outline=ink, width=3)
        if vertical:
            mx = (a[0] + b[0]) / 2
            d.line([(mx, a[1]), (mx, b[1])], fill=(40, 70, 130, 255), width=3)
            d.line([(mx - 6, a[1]), (mx - 6, b[1])], fill=(40, 70, 130, 200), width=1)
        else:
            my = (a[1] + b[1]) / 2
            d.line([(a[0], my), (b[0], my)], fill=(40, 70, 130, 255), width=3)
            d.line([(a[0], my - 6), (b[0], my - 6)], fill=(40, 70, 130, 200), width=1)

    def door(hinge, length, wall_dir, swing_dir, x0, y0, x1, y1):
        clear(x0, y0, x1, y1)
        hx, hy = P(*hinge)
        L = length * M
        # folha
        ex = hx + swing_dir[0] * L
        ey = hy + swing_dir[1] * L
        d.line([(hx, hy), (ex, ey)], fill=ink, width=4)
        # arco de abertura
        a0 = math.degrees(math.atan2(swing_dir[1], swing_dir[0]))
        a1 = math.degrees(math.atan2(wall_dir[1], wall_dir[0]))
        start, end = sorted([a0, a1])
        if end - start > 180:
            start, end = end, start + 360
        d.arc([hx - L, hy - L, hx + L, hy + L], start, end, fill=(36, 36, 46, 200), width=2)

    # janelas: 2 na sala (norte, oeste), 1 na cozinha (norte), 1 no quarto (leste)
    window(1.2, 0, 2.5, t, False)
    window(0, 1.6, t, 2.9, True)
    window(6.3, 0, 7.6, t, False)
    window(HW - t, 3.6, HW, 4.9, True)
    # sala ↔ cozinha: passagem aberta, sem porta (tracejado)
    clear(5.0, 1.0, 5.11, 2.6)
    a, b = P(5.0, 1.0), P(5.11, 2.6)
    for yy in range(int(a[1]), int(b[1]), 22):
        d.line([(a[0] + 8, yy), (a[0] + 8, yy + 11)], fill=(36, 36, 46, 180), width=2)
    # entrada (oeste) e porta do quarto
    door((0.0, 4.9), 0.9, (0, -1), (1, 0), 0, 4.0, t, 4.9)
    door((5.0, 3.1), 0.8, (0, 1), (-1, 0), 5.0, 3.1, 5.11, 3.9)
    # porta da parede sul (a que a maquete não mostra)
    door((6.4, HH), 0.85, (1, 0), (0, -1), 6.4, HH - t, 7.25, HH)

    # rótulos
    f_room = font(TYPE, 46)
    f_area = font(TYPE, 30)
    for name, area, cx, cy in [("SALA", "28,0 m²", 2.5, 2.9), ("COZINHA", "10,9 m²", 7.1, 1.3), ("QUARTO", "12,6 m²", 7.1, 4.1)]:
        x, y = P(cx, cy)
        text_center(d, (x, y - 20), name, f_room, (30, 30, 40, 240))
        text_center(d, (x, y + 30), area, f_area, (60, 60, 70, 220))
    f_small = font(TYPE, 26)
    x, y = P(0.0, 4.45)
    d.text((x - 175, y - 16), "ENTRADA", font=f_small, fill=(30, 30, 40, 230))

    # cotas
    f_dim = font(MONO, 30)
    ya = Y0 - 90
    d.line([P(0, 0)[0], ya, P(HW, 0)[0], ya], fill=ink, width=2)
    for xx in (0, 5.0, HW):
        px = P(xx, 0)[0]
        d.line([px, ya - 18, px, ya + 18], fill=ink, width=2)
        d.line([px - 10, ya + 10, px + 10, ya - 10], fill=ink, width=3)
    text_center(d, ((P(0, 0)[0] + P(HW, 0)[0]) / 2, ya - 30), "9,20 m", f_dim, (30, 30, 40, 255))
    text_center(d, ((P(0, 0)[0] + P(5.0, 0)[0]) / 2, ya + 30), "5,00", font(MONO, 24), (60, 60, 70, 230))
    text_center(d, ((P(5.0, 0)[0] + P(HW, 0)[0]) / 2, ya + 30), "4,20", font(MONO, 24), (60, 60, 70, 230))
    xa = X0 - 110
    d.line([xa, P(0, 0)[1], xa, P(0, HH)[1]], fill=ink, width=2)
    for yy in (0, HH):
        py = P(0, yy)[1]
        d.line([xa - 18, py, xa + 18, py], fill=ink, width=2)
        d.line([xa - 10, py + 10, xa + 10, py - 10], fill=ink, width=3)
    tmp = Image.new("RGBA", (260, 60), (0, 0, 0, 0))
    text_center(ImageDraw.Draw(tmp), (130, 30), "5,60 m", f_dim, (30, 30, 40, 255))
    tmp = tmp.rotate(90, expand=True)
    img = img.convert("RGBA")
    img.alpha_composite(tmp, (int(xa - 70), int((P(0, 0)[1] + P(0, HH)[1]) / 2 - tmp.height / 2)))
    d = ImageDraw.Draw(img, "RGBA")

    # norte
    nx, ny = 1880, 200
    d.polygon([(nx, ny - 70), (nx - 26, ny + 30), (nx, ny + 12), (nx + 26, ny + 30)], fill=(36, 36, 46, 255))
    text_center(d, (nx, ny + 64), "N", font(TYPE, 44), (30, 30, 40, 255))

    # escala gráfica
    sx, sy = X0, P(0, HH)[1] + 120
    for i in range(4):
        fill = (36, 36, 46, 255) if i % 2 == 0 else (234, 228, 210, 255)
        d.rectangle([sx + i * M, sy, sx + (i + 1) * M, sy + 16], fill=fill, outline=(36, 36, 46, 255), width=2)
        text_center(d, (sx + i * M, sy + 42), str(i), font(MONO, 24), (40, 40, 50, 255))
    text_center(d, (sx + 4 * M, sy + 42), "4 m", font(MONO, 24), (40, 40, 50, 255))
    d.text((sx + 4 * M + 60, sy - 8), "ESCALA 1:50", font=font(TYPE, 34), fill=(30, 30, 40, 255))

    # carimbo/legenda (title block)
    bx0, by0, bx1, by1 = 1430, 1170, 1970, 1420
    d.rectangle([bx0, by0, bx1, by1], outline=(30, 30, 40, 255), width=4)
    d.line([bx0, by0 + 80, bx1, by0 + 80], fill=(30, 30, 40, 255), width=2)
    d.line([bx0, by0 + 150, bx1, by0 + 150], fill=(30, 30, 40, 255), width=2)
    d.line([bx0, by0 + 210, bx1, by0 + 210], fill=(30, 30, 40, 255), width=2)
    d.line([bx0 + 330, by0 + 150, bx0 + 330, by1], fill=(30, 30, 40, 255), width=2)
    d.text((bx0 + 18, by0 + 22), "PLANTA BAIXA — CASA DE MADEIRA", font=font(TYPE, 30), fill=(30, 30, 40, 255))
    d.text((bx0 + 18, by0 + 100), "TÉRREO  ·  UNID.: METROS", font=font(TYPE, 28), fill=(40, 40, 50, 255))
    d.text((bx0 + 18, by0 + 164), "ESCALA 1:50", font=font(TYPE, 26), fill=(40, 40, 50, 255))
    d.text((bx0 + 348, by0 + 164), "FOLHA 01/01", font=font(TYPE, 26), fill=(40, 40, 50, 255))
    d.text((bx0 + 18, by0 + 224), "DES.:", font=font(TYPE, 24), fill=(40, 40, 50, 255))
    d.text((bx0 + 348, by0 + 224), "REV.:  —", font=font(TYPE, 24), fill=(40, 40, 50, 255))
    d.text((bx0 + 100, by0 + 210), "C. Pascoal", font=font(HAND, 40), fill=(28, 36, 80, 230))

    # lápis vermelho: círculo na porta sul + "?"
    cx, cy = P(6.82, HH)
    for k in range(2):
        r = 95 + k * 6
        d.arc([cx - r * 1.25, cy - r, cx + r * 1.25, cy + r], 8 + k * 20, 345 + k * 10, fill=(170, 34, 30, 200), width=5)
    d.text((cx + 120, cy - 40), "?", font=font(HAND, 96), fill=(170, 34, 30, 215))

    img = img.convert("RGB")
    img = fold(img, False, 0.5, 0.9)
    img = fold(img, True, 0.5, 0.9)
    img = coffee_ring(img, 150, H - 140, 120, 13, alpha=75)
    img = edge_burn(img, strength=110, width_frac=0.05)
    img.save(TEX / "house_plan.png")


# ------------------------------------------------------------------ 5) partitura

def partitura() -> None:
    W, H = 920, 1300
    img = aged_paper(W, H, 51, base=(230, 220, 190), dark=(186, 166, 126), blotch=0.42, foxing=0.7)
    img = img.convert("RGBA")
    d = ImageDraw.Draw(img, "RGBA")
    ink = (26, 22, 20, 255)
    text_center(d, (W / 2, 96), "Canção de ninar", font(SERIF, 78), (34, 28, 22, 255))
    text_center(d, (W / 2, 160), "para caixa de música", font(SERIF_I, 38), (64, 52, 40, 255))
    d.text((70, 214), "Andante, dolce", font=font(SERIF_I, 34), fill=(50, 42, 32, 255))

    gap = 26
    x0, x1 = 64, W - 64
    sym = font(SYM, 190)
    f_sig = font(SERIF, 70)

    def staff(top: float, notes: list[tuple[float, float, str]], final_bar: bool):
        for i in range(5):
            d.line([(x0, top + i * gap), (x1, top + i * gap)], fill=ink, width=3)
        d.line([(x0, top), (x0, top + 4 * gap)], fill=ink, width=3)
        # clave de sol (glifo musical, não desenhada à mão)
        d.text((x0 + 4, top - 2.35 * gap), "\U0001D11E", font=sym, fill=ink)
        # 3/4
        text_center(d, (x0 + 132, top + 1.0 * gap), "3", f_sig, ink)
        text_center(d, (x0 + 132, top + 3.0 * gap), "4", f_sig, ink)
        # barras de compasso
        for bx in (x0 + 470, x1):
            d.line([(bx, top), (bx, top + 4 * gap)], fill=ink, width=3)
        if final_bar:
            d.line([(x1 - 12, top), (x1 - 12, top + 4 * gap)], fill=ink, width=3)
            d.rectangle([x1 - 6, top, x1, top + 4 * gap], fill=ink)
        for nx, step, label in notes:
            # step: 0 = linha de baixo (Mi), cada +1 = meia linha acima; -2 = Dó (suplementar)
            ny = top + 4 * gap - step * gap / 2
            if step <= -2:
                d.line([(nx - 30, top + 5 * gap), (nx + 30, top + 5 * gap)], fill=ink, width=3)
            head = Image.new("RGBA", (70, 50), (0, 0, 0, 0))
            ImageDraw.Draw(head).ellipse([8, 10, 62, 40], fill=ink)
            head = head.rotate(22, resample=Image.BICUBIC)
            img.alpha_composite(head, (int(nx - 35), int(ny - 25)))
            d.line([(nx + 24, ny - 4), (nx + 24, ny - 3.4 * gap)], fill=ink, width=4)
            if label:
                text_center(d, (nx, top + 6.6 * gap), label, font(HAND, 74), (150, 28, 22, 235))

    # Dó=1: 3 = Mi (linha de baixo), 1 = Dó (suplementar), 4 = Fá (1º espaço)
    staff(380, [(x0 + 250, 0, "3"), (x0 + 350, -2, "1"), (x0 + 560, 1, "4")], False)
    staff(760, [], True)
    d.text((x0 + 260, 760 + 6.0 * gap), "p", font=font(SERIF_I, 58), fill=ink)
    d.text((W - 360, H - 170), "para a caixa", font=font(HAND, 60), fill=(56, 44, 30, 235))
    d.text((70, H - 98), "— anônimo —", font=font(SERIF_I, 30), fill=(80, 66, 50, 220))

    img = img.convert("RGB")
    img = fold(img, True, 0.5, 0.8)
    img = coffee_ring(img, W * 0.12, H * 0.92, 90, 17, alpha=60)
    img = edge_burn(img, strength=120, width_frac=0.06)
    img.save(PROPS / "partitura.png")


# ------------------------------------------------------------------ 6) mapa-mural

def map_board() -> None:
    base_path = ROOT / "tools" / "map_board_base.png"
    if not base_path.exists():
        # primeira execução: guarda o original limpo para não envelhecer em cima de envelhecido
        Image.open(TEX / "map_board.png").convert("RGB").save(base_path)
    img = Image.open(base_path).convert("RGB")
    w, h = img.size
    paper = aged_paper(w, h, 61, base=(236, 226, 196), dark=(190, 170, 130), blotch=0.35, foxing=0.6)
    # multiplica a textura de papel sobre o desenho (mantém as linhas)
    aged = ImageChops.multiply(img, paper.point(lambda v: min(255, int(v * 1.12))))
    img = Image.blend(img, aged, 0.45)
    img = fold(img, False, 0.5, 0.55)
    img = fold(img, True, 0.5, 0.55)
    img = edge_burn(img, strength=50, width_frac=0.025)
    img.save(TEX / "map_board.png")


if __name__ == "__main__":
    note_sheet()
    paper_document()
    paper_detail()
    house_plan()
    partitura()
    map_board()
    print("ok")
