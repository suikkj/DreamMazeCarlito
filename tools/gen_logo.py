"""Logo do DreamMaze (v2): labirinto quadrado concêntrico + o Drifter no vão central.

Gera em docs/logo/:
  dreammaze_logo_icon_1024.png   ícone quadrado (Discord, app icon) — sem texto
  dreammaze_logo_wordmark.png    ícone + nome (capa, README, título)
Uso:  python3.12 tools/gen_logo.py
"""
from pathlib import Path
import random
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "logo"
FONTS = ROOT / "assets" / "fonts"

BG = (10, 10, 9)
BONE = (214, 205, 184)
OLIVE = (92, 98, 78)
RED = (214, 28, 24)


def maze_rings(d: ImageDraw.ImageDraw, cx: int, cy: int, rings: int, step: int, w: int, seed: int) -> None:
    rnd = random.Random(seed)
    for i in range(rings):
        r = step * (i + 1) + step // 2
        x0, y0, x1, y1 = cx - r, cy - r, cx + r, cy + r
        sides = [((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))]
        gap_side = rnd.randrange(4)
        col = BONE if i < rings - 1 else OLIVE
        for s, (a, b) in enumerate(sides):
            if s == gap_side:
                # parede com abertura (porta) em posição sorteada
                t = rnd.uniform(0.25, 0.75)
                g = step * 0.55 / (2 * r)
                p = lambda u: (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u)
                d.line([p(0), p(t - g)], fill=col, width=w)
                d.line([p(t + g), p(1)], fill=col, width=w)
            else:
                d.line([a, b], fill=col, width=w)
        # cantos cheios
        for c in [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]:
            d.rectangle([c[0] - w // 2, c[1] - w // 2, c[0] + w // 2, c[1] + w // 2], fill=col)
        # travessas radiais entre anéis (becos), exceto no anel interno
        if i > 0:
            for _ in range(2):
                side = rnd.randrange(4)
                t = rnd.uniform(0.15, 0.85)
                rr = r - step
                if side == 0:
                    pa, pb = (x0 + (x1 - x0) * t, y0), (x0 + (x1 - x0) * t, cy - rr)
                elif side == 1:
                    pa, pb = (x1, y0 + (y1 - y0) * t), (cx + rr, y0 + (y1 - y0) * t)
                elif side == 2:
                    pa, pb = (x0 + (x1 - x0) * t, y1), (x0 + (x1 - x0) * t, cy + rr)
                else:
                    pa, pb = (x0, y0 + (y1 - y0) * t), (cx - rr, y0 + (y1 - y0) * t)
                d.line([pa, pb], fill=col, width=w)


def drifter(img: Image.Image, cx: int, cy: int, s: float) -> None:
    """Vão do elevador escuro, silhueta e dois olhos vermelhos com brilho."""
    d = ImageDraw.Draw(img)
    dw, dh = int(118 * s), int(170 * s)
    # vão (porta aberta) com luz âmbar fraca vazando
    leak = Image.new("RGB", img.size, (0, 0, 0))
    ld = ImageDraw.Draw(leak)
    ld.rectangle([cx - dw // 2 - 6, cy - dh // 2 - 6, cx + dw // 2 + 6, cy + dh // 2 + 6], fill=(70, 46, 18))
    leak = leak.filter(ImageFilter.GaussianBlur(18 * s))
    img.paste(ImageChops.add(img, leak), (0, 0))
    d = ImageDraw.Draw(img)
    # interior do vão: luz âmbar suja (a silhueta precisa de fundo para ler)
    for k in range(dh):
        f = k / max(1, dh - 1)
        col = (int(120 - 70 * f), int(80 - 50 * f), int(32 - 20 * f))
        d.line([(cx - dw // 2, cy - dh // 2 + k), (cx + dw // 2, cy - dh // 2 + k)], fill=col)
    # batente de aço
    fw = max(3, int(7 * s))
    d.rectangle([cx - dw // 2 - fw, cy - dh // 2 - fw, cx + dw // 2 + fw, cy + dh // 2], outline=BONE, width=fw)
    # silhueta: cabeça + ombros
    hr = int(26 * s)
    hy = cy - int(28 * s)
    d.ellipse([cx - hr, hy - hr, cx + hr, hy + hr], fill=(0, 0, 0))
    d.polygon([(cx - int(52 * s), cy + dh // 2), (cx - int(40 * s), cy + int(10 * s)), (cx, cy - int(6 * s)),
               (cx + int(40 * s), cy + int(10 * s)), (cx + int(52 * s), cy + dh // 2)], fill=(0, 0, 0))
    # olhos com brilho
    glow = Image.new("RGB", img.size, (0, 0, 0))
    gd = ImageDraw.Draw(glow)
    ex, er = int(10 * s), max(3, int(5 * s))
    for sx in (-1, 1):
        gd.ellipse([cx + sx * ex - er * 3, hy - er * 3, cx + sx * ex + er * 3, hy + er * 3], fill=(150, 10, 8))
    glow = glow.filter(ImageFilter.GaussianBlur(9 * s))
    img.paste(ImageChops.add(img, glow), (0, 0))
    d = ImageDraw.Draw(img)
    for sx in (-1, 1):
        d.ellipse([cx + sx * ex - er, hy - er, cx + sx * ex + er, hy + er], fill=(255, 70, 60))


def vhs(img: Image.Image, seed: int, strength: float = 1.0) -> Image.Image:
    w, h = img.size
    r, g, b = img.split()
    off = max(1, int(3 * strength * w / 1024))
    r = ImageChops.offset(r, off, 0)
    b = ImageChops.offset(b, -off, 0)
    out = Image.merge("RGB", (r, g, b))
    # scanlines
    sl = Image.new("L", (w, h), 255)
    sd = ImageDraw.Draw(sl)
    for y in range(0, h, 4):
        sd.line([(0, y), (w, y)], fill=int(255 - 38 * strength))
    out = ImageChops.multiply(out, Image.merge("RGB", (sl, sl, sl)))
    # grão
    rnd = random.Random(seed)
    noise = Image.effect_noise((w, h), 28 * strength).convert("RGB")
    out = Image.blend(out, ImageChops.add(out, noise, scale=6.0), 0.5)
    # vinheta
    vig = Image.new("L", (w, h), 0)
    vd = ImageDraw.Draw(vig)
    m = int(w * 0.08)
    vd.ellipse([-m, -m, w + m, h + m], fill=255)
    vig = vig.filter(ImageFilter.GaussianBlur(w * 0.12))
    out = Image.composite(out, Image.new("RGB", (w, h), (0, 0, 0)), vig)
    _ = rnd
    return out


def icon(size: int = 1024, seed: int = 7, post: bool = True) -> Image.Image:
    S = 2  # supersample
    W = size * S
    img = Image.new("RGB", (W, W), BG)
    d = ImageDraw.Draw(img)
    cx = cy = W // 2
    maze_rings(d, cx, cy, rings=3, step=int(W * 0.112), w=int(W * 0.024), seed=seed)
    drifter(img, cx, cy + int(W * 0.01), s=W / 1024 * 1.05)
    # REC no canto
    d = ImageDraw.Draw(img)
    rr = int(W * 0.018)
    d.ellipse([int(W * 0.05) - rr, int(W * 0.05) - rr, int(W * 0.05) + rr, int(W * 0.05) + rr], fill=RED)
    img = img.resize((size, size), Image.LANCZOS)
    return vhs(img, seed, strength=0.9) if post else img


def wordmark(seed: int = 7) -> Image.Image:
    W, H = 2000, 760
    base = Image.new("RGB", (W, H), BG)
    ic = icon(640, seed, post=False)   # o VHS vai no quadro todo (sem caixa em volta do ícone)
    base.paste(ic, (60, 60))
    d = ImageDraw.Draw(base)
    title = ImageFont.truetype(str(FONTS / "Cinzel.ttf"), 210)
    sub = ImageFont.truetype(str(FONTS / "IBMPlexMono-Medium.ttf"), 54)
    tx = 760
    d.text((tx, 170), "DREAM", font=title, fill=BONE)
    d.text((tx, 380), "MAZE", font=title, fill=BONE)
    # traço vermelho e legenda de fita
    d.rectangle([tx + 4, 618, tx + 70, 626], fill=RED)
    d.text((tx + 90, 592), "REC  ·  FITA 01", font=sub, fill=(170, 160, 140))
    return vhs(base, seed + 1, strength=0.55)


def cover(seed: int = 7) -> Image.Image:
    """Capa 16:9 (1024x576) — pedida pelo portal do Discord (PNG/JPG/WEBP, máx. 10 MB)."""
    S = 2
    W, H = 1024 * S, 576 * S
    base = Image.new("RGB", (W, H), BG)
    ic = icon(int(H * 0.86), seed, post=False)
    base.paste(ic, (int(W * 0.035), (H - ic.size[1]) // 2))
    d = ImageDraw.Draw(base)
    title = ImageFont.truetype(str(FONTS / "Cinzel.ttf"), int(100 * S))
    sub = ImageFont.truetype(str(FONTS / "IBMPlexMono-Medium.ttf"), int(26 * S))
    tx = int(W * 0.55)
    d.text((tx, int(H * 0.22)), "DREAM", font=title, fill=BONE)
    d.text((tx, int(H * 0.45)), "MAZE", font=title, fill=BONE)
    y = int(H * 0.73)
    d.rectangle([tx + 4, y + 14 * S, tx + 40 * S, y + 18 * S], fill=RED)
    d.text((tx + 52 * S, y), "REC  ·  FITA 01", font=sub, fill=(170, 160, 140))
    base = base.resize((1024, 576), Image.LANCZOS)
    return vhs(base, seed + 2, strength=0.6)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    i = icon()
    i.save(OUT / "dreammaze_logo_icon_1024.png")
    i.resize((256, 256), Image.LANCZOS).save(OUT / "dreammaze_logo_icon_256.png")
    wordmark().save(OUT / "dreammaze_logo_wordmark.png")
    cover().save(OUT / "dreammaze_cover_1024x576.png")
    print("ok:", sorted(p.name for p in OUT.glob("*.png")))
