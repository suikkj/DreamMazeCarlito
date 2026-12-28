# -*- coding: utf-8 -*-
"""Arte das Piscinas (andar 4).  Saida: assets/fita02/tex/pis_*.jpg|png e data/fita02/glifos.json
  C:/Python312/python.exe tools/fita02/gerar_arte_piscinas.py [grupos]     lousas tubos relevo mosaicos placas registro glifos"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys, json
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; S4 = R + "/assets/fita02/setor05/504/RAM-504_placa_%d.png"
PI, TAU = math.pi, math.tau
def fo(n, t): return ImageFont.truetype(F + n, int(t))
def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def passo(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def ruido(h, w, cel, s, o=4):
    out = np.zeros((h, w), np.float32); tot = 0
    for i in range(o):
        c = max(1, cel / 2 ** i); q = np.random.default_rng(s + i).random((int(h / c) + 3, int(w / c) + 3)).astype(np.float32); yy, xx = np.arange(h) / c, np.arange(w) / c; y0, x0 = yy.astype(int), xx.astype(int); fy, fx = yy - y0, xx - x0; fy, fx = (fy * fy * (3 - 2 * fy))[:, None], (fx * fx * (3 - 2 * fx))[None]
        out += ((q[y0][:, x0] * (1 - fx) + q[y0][:, x0 + 1] * fx) * (1 - fy) + (q[y0 + 1][:, x0] * (1 - fx) + q[y0 + 1][:, x0 + 1] * fx) * fy) * 0.5 ** i; tot += 0.5 ** i
    return out / tot


def tinta(n): return np.asarray(Image.open(S4 % n).convert("RGB")).astype(float)
def risco(a): return passo(a.mean(2), 118, 70)          # 1 = traco escuro
def normal(h, forca):
    gy, gx = np.gradient(h); n = np.stack([-gx * forca, gy * forca, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); return img((n * 0.5 + 0.5) * 255)


def lousas():
    """as onze frases do autor, cada uma na sua pedra: recorte da placa 2 sobre a propria pedra, com o texto entalhado"""
    a = tinta(2); m = risco(a)
    linhas = [i for i in range(11)]
    for i in linhas:
        y = 74 + 78 * i; faixa = a[max(0, y - 39):y + 39]; mk = m[max(0, y - 39):y + 39]; xs = np.where(mk.max(0) > 0.5)[0]; x0, x1 = xs.min(), xs.max(); W, H = 1024, 384
        k = min(900 / (x1 - x0), 3.0); r = Image.fromarray((mk * 255).astype("uint8")).crop((x0 - 4, 0, x1 + 5, faixa.shape[0])).resize((int((x1 - x0 + 9) * k), int(faixa.shape[0] * k)), Image.LANCZOS)
        t = np.zeros((H, W), np.float32); rx, ry = (W - r.width) // 2, (H - r.height) // 2; t[ry:ry + r.height, rx:rx + r.width] = np.asarray(r) / 255.0
        pd = np.array([232, 222, 198.0]) + (ruido(H, W, 90, 40 + i)[..., None] - 0.5) * 36 + (ruido(H, W, 6, 70 + i, 2)[..., None] - 0.5) * 22
        limo = passo(ruido(H, W, 130, 90 + i), 0.52, 0.80)[..., None]; pd = pd * (1 - 0.35 * limo) + np.array([104, 132, 108]) * 0.35 * limo
        t2 = np.clip(nd.gaussian_filter(t, 1.1) * 1.9, 0, 1)[..., None]; cor = pd * (1 - 0.94 * t2) + np.array([24, 20, 22]) * 0.94 * t2; img(cor).save(T + "pis_lousa_%02d.jpg" % (i + 1), quality=91)
        normal(nd.gaussian_filter(-t, 1.6) * 7 + ruido(H, W, 7, 11 + i, 2) * 1.2, 1.0).save(T + "pis_lousa_%02d_n.png" % (i + 1))


def tubos():
    """as quatro fileiras da placa 3, uma por tubo: so os sinais da esquerda, na pedra do autor. As molduras ficam na placa inteira."""
    a = tinta(3)
    for i, (x0, x1, y0, y1) in enumerate([(50, 332, 73, 143), (330, 510, 248, 311), (73, 238, 409, 479), (337, 510, 584, 647)]):
        W, H = 1024, 384; cx, cy = (x0 + x1) / 2, (y0 + y1) / 2; k = 2.55; w, h = W / k, H / k
        m = Image.fromarray((risco(a) * 255).astype("uint8")).crop((int(x0 - 6), int(y0 - 6), int(x1 + 6), int(y1 + 6))); m = m.resize((int(m.width * k), int(m.height * k)), Image.LANCZOS); t = np.zeros((H, W), np.float32); rx, ry = (W - m.width) // 2, (H - m.height) // 2; t[ry:ry + m.height, rx:rx + m.width] = np.asarray(m) / 255.0
        pd = np.array([206, 192, 160.0]) + (ruido(H, W, 90, 240 + i)[..., None] - 0.5) * 40 + (ruido(H, W, 6, 270 + i, 2)[..., None] - 0.5) * 20
        img(pd * (1 - 0.84 * t[..., None]) + np.array([50, 38, 32]) * 0.84 * t[..., None]).save(T + "pis_tubo_%d.jpg" % (i + 1), quality=92); normal(nd.gaussian_filter(-t, 2.0) * 9, 1.0).save(T + "pis_tubo_%d_n.png" % (i + 1))


def relevo():
    """relevo entalhado das placas 1 e 3 (a cor e a imagem do autor, sem retoque)"""
    for n in (1, 3):
        a = tinta(n); m = risco(a); h, w = m.shape; g = nd.gaussian_filter(-m, 1.7) * 9 + (a.mean(2) / 255.0 - 0.7) * 1.4 * (1 - m); normal(nd.gaussian_filter(g, 0.6), 1.0).save(T + "pis_placa_%d_n.png" % n)


# ------------------------------------------------------------------ mosaicos: um pixel = uma peca
def quant(im, nx, ny, pal, sem, mist=0.10):
    a = np.asarray(im.resize((nx, ny), Image.BOX)).astype(float); P = np.array([rgb(c) for c in pal], float); g = np.random.default_rng(sem); a += g.normal(0, 7, a.shape); d = ((a[:, :, None] - P[None, None]) ** 2).sum(-1); k = d.argsort(-1); q = np.where(g.random((ny, nx)) < mist * (d.min(-1) > 60), k[..., 1], k[..., 0]); c = P[q]; return img(c * (1 + g.normal(0, 0.045, (ny, nx, 1))))


def pato(d, x, y, s, vira, cor, olho_baixo=False):
    """patinho de lado, de frente para a esquerda (vira = -1) ou direita"""
    f = lambda px, py: (x + px * s * vira, y + py * s)
    def el(cx, cy, rx, ry, c): p = f(cx, cy); d.ellipse([p[0] - rx * s, p[1] - ry * s, p[0] + rx * s, p[1] + ry * s], fill=c)
    el(0, 0, 1.0, 0.62, cor); d.polygon([f(-0.7, -0.2), f(-1.35, -0.75), f(-0.5, -0.5)], fill=cor)
    if olho_baixo: el(0.98, -0.42, 0.42, 0.40, cor); d.polygon([f(0.62, -0.1), f(0.45, -0.62), f(1.0, -0.7), f(1.2, -0.2)], fill=cor); d.polygon([f(1.20, -0.30), f(1.45, 0.16), f(1.02, -0.02)], fill=rgb("e8822a")); el(1.10, -0.46, 0.085, 0.085, rgb("1a1c22"))
    else: el(0.78, -0.86, 0.45, 0.43, cor); d.polygon([f(0.30, -0.1), f(0.40, -0.95), f(1.05, -0.65), f(0.85, 0.1)], fill=cor); d.polygon([f(1.14, -1.02), f(1.72, -0.84), f(1.14, -0.68)], fill=rgb("e8822a")); el(0.90, -0.96, 0.085, 0.085, rgb("1a1c22"))
    el(-0.12, 0.02, 0.52, 0.30, tuple(int(c * 0.88) for c in cor))


def mosaicos():
    # 1) piscina infantil: campo, sol e cinco patos; quatro seguem, o quinto ficou olhando a agua.  26 x 3 m, peca de 5 cm
    nx, ny = 520, 60; K = 8; W, H = nx * K, ny * K; im = Image.new("RGB", (W, H), rgb("7cc4e4")); d = ImageDraw.Draw(im)
    for i in range(6): d.rectangle([0, i * H * 0.085, W, (i + 1) * H * 0.085], fill=tuple(int(a + (b - a) * i / 5) for a, b in zip(rgb("4f9ed0"), rgb("a4dcec"))))
    sx, sy = W * 0.80, H * 0.30
    for k in range(16): a = k * TAU / 16; b = TAU / 44; d.polygon([(sx + 74 * math.cos(a - b), sy + 74 * math.sin(a - b)), (sx + 132 * math.cos(a), sy + 132 * math.sin(a)), (sx + 74 * math.cos(a + b), sy + 74 * math.sin(a + b))], fill=rgb("f0a63a"))
    d.ellipse([sx - 72, sy - 72, sx + 72, sy + 72], fill=rgb("f8d048")); d.ellipse([sx - 48, sy - 48, sx + 48, sy + 48], fill=rgb("fbe27a"))
    for cx, cy, s in ((W * 0.10, H * 0.20, 1.0), (W * 0.33, H * 0.13, 0.8), (W * 0.55, H * 0.24, 1.1), (W * 0.93, H * 0.16, 0.8)):
        for ox, oy, rr in ((-70, 10, 34), (-30, -8, 46), (20, -14, 52), (66, 6, 38), (0, 18, 44)): d.ellipse([cx + (ox - rr) * s, cy + (oy - rr * 0.7) * s, cx + (ox + rr) * s, cy + (oy + rr * 0.7) * s], fill=rgb("f2f4ee"))
    x = np.linspace(0, W, 400); d.polygon([(0, H)] + [(a, H * 0.60 + 26 * math.sin(a / 260) + 12 * math.sin(a / 97)) for a in x] + [(W, H)], fill=rgb("8cc65a")); d.polygon([(0, H)] + [(a, H * 0.72 + 18 * math.sin(a / 200 + 2)) for a in x] + [(W, H)], fill=rgb("5fa84a")); d.rectangle([0, H * 0.86, W, H], fill=rgb("3f9ab4"))
    for a in range(0, W, 92): d.arc([a, H * 0.86 - 10, a + 92, H * 0.86 + 26], 0, 180, fill=rgb("a8e0e6"), width=9)
    g = np.random.default_rng(4)
    for k in range(70): a, b = g.uniform(0, W), g.uniform(H * 0.70, H * 0.83); c = rgb(("e8585a", "f4c93e", "f2f4ee", "d07ac8")[k % 4]); d.ellipse([a - 9, b - 9, a + 9, b + 9], fill=c)
    for k in range(4): pato(d, W * (0.12 + 0.115 * k), H * 0.70, 62, -1, rgb("f6cf3c"))
    pato(d, W * 0.665, H * 0.74, 62, 1, rgb("f6cf3c"), True)
    quant(im, nx, ny, "4f9ed0 7cc4e4 a4dcec f2f4ee f8d048 fbe27a f0a63a 8cc65a 5fa84a 3f7a3a 3f9ab4 a8e0e6 e8585a d07ac8 e8822a 1a1c22 d9b530".split(), 3).save(T + "pis_mosaico_patos.png")
    # 2) barra de ondas (repete a cada 3,2 m), 16 pecas de altura
    nx, ny = 32, 16; im = Image.new("RGB", (nx * 16, ny * 16), rgb("eef2ec")); d = ImageDraw.Draw(im); W, H = im.size
    for a in range(-1, 3): cx = a * W / 2 + W / 4; d.polygon([(cx - W / 4, H * 0.86)] + [(cx - W / 4 + W / 2 * t, H * 0.86 - H * 0.62 * math.sin(PI * t) ** 1.5) for t in np.linspace(0, 1, 24)] + [(cx + W / 4, H * 0.86)], fill=rgb("2f86ac")); d.ellipse([cx - 6, H * 0.20, cx + 54, H * 0.20 + 60], fill=rgb("2f86ac")); d.ellipse([cx + 10, H * 0.30, cx + 44, H * 0.30 + 34], fill=rgb("eef2ec"))
    d.rectangle([0, H * 0.86, W, H], fill=rgb("2f86ac")); quant(im, nx, ny, ["eef2ec", "2f86ac"], 5, 0.0).save(T + "pis_mosaico_onda.png")
    # 3) tanque olimpico: oito raias, oito nadadores; na raia 5 so os circulos na agua.  60 x 3,2 m, peca de 10 cm
    nx, ny = 600, 32; K = 14; W, H = nx * K, ny * K; im = Image.new("RGB", (W, H), rgb("3f93b8")); d = ImageDraw.Draw(im)
    for i in range(9): d.rectangle([0, i * H / 8 - 5, W, i * H / 8 + 5], fill=rgb("e8ece4"))
    for i in range(8):
        cy = (i + 0.5) * H / 8; cx = W * (0.20 + 0.075 * ((i * 5) % 8)) + 300
        if i == 4: [d.arc([cx - rr, cy - rr * 0.36, cx + rr, cy + rr * 0.36], 0, 360, fill=rgb("cfe8ec"), width=8) for rr in (60, 120, 190, 270)]; continue
        c = rgb("e6b48c"); d.ellipse([cx - 26, cy - 20, cx + 26, cy + 18], fill=c); d.pieslice([cx - 30, cy - 24, cx + 30, cy + 22], 180, 360, fill=rgb("d8403a")); d.polygon([(cx + 10, cy - 8), (cx + 200, cy - 14), (cx + 210, cy + 10), (cx + 10, cy + 14)], fill=c); d.line([(cx + 40, cy), (cx - 40, cy - 34), (cx - 130, cy - 6)], fill=c, width=16); d.polygon([(cx + 200, cy - 12), (cx + 330, cy - 6), (cx + 330, cy + 6), (cx + 200, cy + 10)], fill=rgb("cfe8ec"))
    quant(im, nx, ny, "3f93b8 57aac6 2f7aa0 e8ece4 e6b48c d8403a cfe8ec".split(), 7).save(T + "pis_mosaico_raias.png")


# ------------------------------------------------------------------ placas esmaltadas
def esmalte(W, H, fundo, borda, sem, raio=34):
    im = Image.new("RGB", (W, H), rgb(borda)); d = ImageDraw.Draw(im); d.rounded_rectangle([10, 10, W - 10, H - 10], raio, fill=rgb(fundo)); d.rounded_rectangle([26, 26, W - 26, H - 26], raio - 8, outline=rgb(borda), width=6); return im, d
def gasta(im, sem, pregos=True):
    a = np.asarray(im).astype(float); H, W = a.shape[:2]; n = ruido(H, W, 60, sem, 5); yy, xx = np.mgrid[0:H, 0:W]; b = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)) / 60.0; l = passo(n + 0.42 * np.exp(-b * 1.6), 0.74, 0.80)[..., None]; fer = np.array([104, 58, 34.0]) + (ruido(H, W, 5, sem + 9, 2)[..., None] - 0.5) * 70; a = a * (1 - l) + fer * l
    esc = np.zeros((H, W), np.float32); g = np.random.default_rng(sem)
    for k in range(5): x = int(g.uniform(0.05, 0.95) * W); y = int(g.uniform(0.02, 0.2) * H); h = int(g.uniform(0.2, 0.6) * H); esc[y:y + h, x - 5:x + 5] += np.linspace(0.35, 0, max(1, min(h, H - y)))[:, None]
    a = a * (1 - nd.gaussian_filter(esc, (6, 4))[..., None] * 0.6) + np.array([120, 74, 44]) * nd.gaussian_filter(esc, (6, 4))[..., None] * 0.6; a *= (0.93 + 0.12 * ruido(H, W, 200, sem + 3))[..., None]; im = img(a); d = ImageDraw.Draw(im)
    if pregos: [d.ellipse([x - 9, y - 9, x + 9, y + 9], fill=(120, 118, 110), outline=(60, 50, 44), width=2) for x in (44, W - 44) for y in (44, H - 44)]
    return im


def placas():
    az = "1f5d7a"
    im, d = esmalte(1024, 1360, "f0ece0", az, 1); d.text((512, 120), "REGULAMENTO", font=fo("Oswald.ttf", 112), fill=rgb(az), anchor="mm"); d.line([90, 200, 934, 200], fill=rgb(az), width=6); y = 262
    for t in ("1. Banho antes de entrar.", "2. Não corra.", "3. Não faça onda.", "4. Se fizer onda, pare.", "5. Parado, ninguém se afoga.", "6. O salva-vidas está", "    sempre de serviço.", "7. A cadeira nunca", "    fica vazia."): d.text((96, y), t, font=fo("BarlowCondensed-SemiBold.ttf", 82), fill=(34, 40, 46)); y += 100
    d.text((512, 1262), "A ADMINISTRAÇÃO", font=fo("Oswald.ttf", 50), fill=rgb(az), anchor="mm"); gasta(im, 21).save(T + "pis_regras.jpg", quality=91)
    im, d = esmalte(1024, 420, "f0ece0", "a8302a", 2); d.text((512, 160), "SEM ESCADA", font=fo("Oswald.ttf", 140), fill=rgb("a8302a"), anchor="mm"); d.text((512, 304), "8 METROS · PISCINA SECA", font=fo("BarlowCondensed-SemiBold.ttf", 78), fill=(34, 40, 46), anchor="mm"); gasta(im, 22).save(T + "pis_seca.jpg", quality=91)
    im, d = esmalte(1024, 420, "e8b836", "20242a", 3); d.text((512, 150), "TORRE INTERDITADA", font=fo("Oswald.ttf", 112), fill=(28, 30, 34), anchor="mm"); d.text((512, 290), "ENTRE POR BAIXO", font=fo("Oswald.ttf", 96), fill=(28, 30, 34), anchor="mm"); gasta(im, 23).save(T + "pis_torre.jpg", quality=91)
    im, d = esmalte(900, 1200, "f0ece0", az, 4); d.text((450, 110), "ESCALA DE SERVIÇO", font=fo("Oswald.ttf", 84), fill=rgb(az), anchor="mm"); y = 190
    for k, t in enumerate(("SEGUNDA", "TERÇA", "QUARTA", "QUINTA", "SEXTA", "SÁBADO", "DOMINGO", "FERIADO")): d.line([60, y, 840, y], fill=rgb(az), width=3); d.text((80, y + 58), t, font=fo("BarlowCondensed-SemiBold.ttf", 66), fill=(34, 40, 46), anchor="lm"); d.text((610, y + 58 + (k % 3 - 1) * 2), "o salva-vidas", font=fo("ReenieBeanie.ttf", 88), fill=(34, 54, 110), anchor="mm"); y += 116
    d.line([60, y, 840, y], fill=rgb(az), width=3); d.line([390, 190, 390, y], fill=rgb(az), width=3); gasta(im, 24).save(T + "pis_escala.jpg", quality=91)
    im, d = esmalte(900, 1200, "bfe3ea", "20566c", 5, 10); d.text((450, 120), "AULAS DE NATAÇÃO", font=fo("AlfaSlabOne.ttf", 66), fill=rgb("20566c"), anchor="mm"); [pato(d, 180 + 130 * k, 520 + 16 * (k % 2), 62, 1, rgb("f6cf3c")) for k in range(4)]; pato(d, 690, 760, 62, -1, rgb("f6cf3c"), True); d.rectangle([40, 830, 860, 846], fill=rgb("3f9ab4")); d.multiline_text((450, 980), "TURMAS DE CINCO\nFORMAM-SE QUATRO", font=fo("Oswald.ttf", 82), fill=rgb("a8302a"), anchor="mm", align="center", spacing=14); gasta(im, 25).save(T + "pis_aulas.jpg", quality=91)


def registro():
    """caderno da casa da bomba: quarenta anos da mesma linha, com a mesma mao (o mesmo recorte colado linha a linha)"""
    W, H = 1700, 1180; pap = np.array([226, 212, 178.0]) + (ruido(H, W, 160, 5)[..., None] - 0.5) * 40 + (ruido(H, W, 4, 6, 1)[..., None] - 0.5) * 10; yy, xx = np.mgrid[0:H, 0:W]; pap *= (1 - 0.42 * np.exp(-(np.abs(xx - W / 2) / 34.0) ** 1.1))[..., None]; im = img(pap); d = ImageDraw.Draw(im)
    for lado in (0, 1):
        x0 = 70 + lado * (W // 2 + 10); [d.line([x0 - 20, 150 + 62 * k, x0 + 740, 150 + 62 * k], fill=(150, 168, 180), width=2) for k in range(17)]; d.text((x0, 60), "TROCA DA ÁGUA", font=fo("BarlowCondensed-SemiBold.ttf", 52), fill=(120, 60, 50))
    li = Image.new("L", (760, 66), 0); q = ImageDraw.Draw(li); q.text((262, 30), "TROCA TOTAL.  1º tubo: 3", font=fo("ReenieBeanie.ttf", 58), fill=255, anchor="lm"); g = np.random.default_rng(2)
    for k in range(32):
        lado, l = divmod(k, 16); x0 = 70 + lado * (W // 2 + 10); y = 150 + 62 * (l + 1) - 52; ano = 5871 + k // 2; dt = "%02d/%02d/%d" % ((12, 4)[k % 2], (3, 9)[k % 2], ano); m = li.copy(); ImageDraw.Draw(m).text((4, 30), dt, font=fo("ReenieBeanie.ttf", 60), fill=255, anchor="lm"); im.paste(Image.new("RGB", m.size, (30, 44, 104)), (x0 - 10, y), m)
    a = np.asarray(im).astype(float); man = passo(ruido(H, W, 260, 77, 3), 0.62, 0.70)[..., None]; a = a * (1 - 0.13 * man); img(a).filter(ImageFilter.GaussianBlur(0.6)).save(T + "pis_registro.jpg", quality=92)


def glifos():
    """grade da placa 1: que sinal esta em cada casa (nome curto interno, nunca mostrado) e para onde a fileira olha"""
    L = [(0, "C T tu ce P"), (2, "N pe ve P se ra ma"), (0, "tu ce P do"), (0, "P ra tu vo ve nao P li se"), (0, "vo tu ra P ve pr N"), (3, "N ou P na li ce"), (0, "ce li na P T C"), (3, "C ou P ra tu vo"), (0, "C nao do"), (0, "pe nao ou"), (0, "vo li P ou ma ra se P")]
    m = risco(tinta(1)); cas = []
    for i, (c0, t) in enumerate(L):
        for k, n in enumerate(t.split()): c = c0 + k; x, y = 42 + 102 * c, 33 + 128 * i; assert m[y:y + 128, x:x + 102].sum() > 60, (i, c, n); cas.append([i, c, n])
    cheio = sum(m[33 + 128 * i:33 + 128 * i + 120, 42 + 102 * c:42 + 102 * c + 102].sum() > 60 for i in range(11) for c in range(9)); assert cheio == len(cas), (cheio, len(cas))
    json.dump({"casas": cas, "origem": [42, 33], "passo": [102, 128], "tam": [1000, 1498], "direita": [1, 3, 5, 7], "certo": "pr"}, open(R + "/data/fita02/glifos.json", "w", encoding="utf-8"), ensure_ascii=False); print("glifos", len(cas))


G = dict(lousas=lousas, tubos=tubos, relevo=relevo, mosaicos=mosaicos, placas=placas, registro=registro, glifos=glifos)
if __name__ == "__main__":
    for n in sys.argv[1:] or list(G): G[n](); print("ok", n)
