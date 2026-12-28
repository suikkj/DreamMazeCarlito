# -*- coding: utf-8 -*-
"""Arte da Escola noturna (andar 7).  Saída: assets/fita02/tex/esc_*.jpg|png
  C:/Python312/python.exe tools/fita02/gerar_arte_escola.py [nomes]
Os retratos da Professora, da turma e dos operadores vêm de C:/dm-work/f02/tmp_esc (tools/fita02/blender/retrato.py)."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps, ImageChops
from scipy import ndimage as nd
import numpy as np, os, math, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; REC = "C:/dm-work/f02/tmp_esc/"; g = np.random.default_rng(7); PI, TAU = math.pi, math.tau
def fo(n, t): return ImageFont.truetype(F + n, int(t))
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def passo(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def ruido(h, w, e, s=None): q = g if s is None else np.random.default_rng(s); return np.asarray(Image.fromarray((q.random((h // e + 3, w // e + 3)) * 255).astype("uint8")).resize((w + 2 * e, h + 2 * e), 3)).astype(float)[e:e + h, e:e + w] / 255.0
def fbm(h, w, e, n=4, s=None): return sum(ruido(h, w, max(1, e >> i), None if s is None else s + i) * 0.5 ** i for i in range(n)) / sum(0.5 ** i for i in range(n))
def meio(d, xy, t, f, c, **k): d.multiline_text(xy, t, font=f, fill=c, anchor="mm", align="center", **k)
def cabe(t, fonte, larg, alt): s = alt; f = fo(fonte, s); w = f.getlength(t); return fo(fonte, s * min(1, larg / w))


# ------------------------------------------------------------------ o céu pintado: mapa azimutal (centro = zênite, borda = horizonte)
def ceu(n=4096):
    m = n // 2; y, x = (np.mgrid[0:m, 0:m] + 0.5) / m * 2 - 1; r = np.hypot(x, y); az = np.arctan2(y, x)
    vx, vy = -y / (r + 0.05), x / (r + 0.05)                                           # pincelada: roda em volta do zênite e da lua
    la, lr = math.radians(-13), 0.735; lx, ly = lr * math.cos(la), lr * math.sin(la)
    for cx, cy, k, e in [(lx, ly, 3.4, 0.17), (-0.25, 0.35, 2.0, 0.16), (0.20, -0.62, -2.2, 0.15), (-0.55, -0.35, 2.2, 0.17), (0.42, 0.55, -2.0, 0.14)]: dx, dy = x - cx, y - cy; q = np.hypot(dx, dy) + 1e-3; w = k * np.exp(-(q / e) ** 2); vx, vy = vx - dy / q * w, vy + dx / q * w
    q = np.hypot(vx, vy) + 1e-6; vx, vy = vx / q, vy / q; base = g.random((m, m)); base = nd.gaussian_filter(base, 1.1); base = (base - base.min()) / (base.max() - base.min()); ac = np.zeros((m, m)); px, py = [np.arange(m)[None, :] * np.ones((m, 1)), np.arange(m)[:, None] * np.ones((1, m))]; jx, jy = px.copy(), py.copy(); kx, ky = px.copy(), py.copy()
    for _ in range(20):
        for (ax, ay), s in (((jx, jy), 1.0), ((kx, ky), -1.0)): ix, iy = np.clip(ax, 0, m - 1).astype(int), np.clip(ay, 0, m - 1).astype(int); ac += base[iy, ix]; ax += s * vx[iy, ix] * 1.6; ay += s * vy[iy, ix] * 1.6
    ac = (ac - ac.mean()) / ac.std(); tr = np.tanh(ac * 0.8); gr = np.stack([np.interp(r, [0, 0.35, 0.62, 0.80, 0.90, 0.97, 1.0], v) for v in ([9, 14, 24, 36, 52, 84, 104], [15, 26, 44, 60, 70, 80, 84], [42, 62, 92, 106, 104, 90, 78])], -1)
    a = gr * (1 + 0.24 * tr[..., None]) + np.array([4, 7, 13]) * tr[..., None]; nv = fbm(m, m, 210, 5, 3); faixa = np.exp(-((r - 0.80) / 0.10) ** 2) + 0.6 * np.exp(-((r - 0.52) / 0.07) ** 2); nu = passo(nv + 0.05 * tr, 0.53, 0.66) * faixa; cn = np.stack([np.interp(r, [0.4, 0.75, 1.0], v) for v in ([54, 92, 156], [70, 92, 120], [110, 108, 96])], -1) * (1 + 0.22 * tr[..., None]); a = a * (1 - 0.72 * nu[..., None]) + cn * 0.72 * nu[..., None]
    dl = np.hypot(x - lx, y - ly); L = 0.052
    for k in range(1, 6): h = np.exp(-((dl - L * (1 + 0.62 * k)) / 0.011) ** 2) * (0.62 - 0.10 * k) * (0.55 + 0.45 * np.sin(np.arctan2(y - ly, x - lx) * (9 + 5 * k) + k * 2)) ; a += h[..., None] * np.array([120, 118, 84])
    a += (np.exp(-(dl / 0.16) ** 2) * 34)[..., None] * np.array([1, 1, 0.8]); lu = passo(L - dl, -0.002, 0.002)[..., None]; cr = fbm(m, m, 26, 3, 8); a = a * (1 - lu) + lu * (np.array([246, 238, 202]) * (1 - 0.20 * passo(cr, 0.52, 0.60)[..., None]) * (1 + 0.05 * tr[..., None]))
    a = np.asarray(img(a).resize((n, n), 3)).astype(float); im = img(a); d = ImageDraw.Draw(im); c = n / 2
    for _ in range(430):
        rr, an = math.sqrt(g.random()) * 0.90, g.random() * TAU; px_, py_ = c + rr * c * math.cos(an), c + rr * c * math.sin(an)
        if math.hypot(px_ / c - 1 - lx, py_ / c - 1 - ly) < 0.20: continue
        s = float(g.choice([2.4, 3.4, 5.0, 8.0], p=[0.46, 0.32, 0.16, 0.06])); cor = tuple(int(v) for v in np.array([244, 236, 206]) * g.uniform(0.72, 1.0)); gi = g.random() * PI
        if s > 4.5: [d.line([px_ - s * 2.3 * math.cos(gi + k * PI / 2), py_ - s * 2.3 * math.sin(gi + k * PI / 2), px_ + s * 2.3 * math.cos(gi + k * PI / 2), py_ + s * 2.3 * math.sin(gi + k * PI / 2)], fill=cor, width=2) for k in (0, 1)]
        d.ellipse([px_ - s, py_ - s * 0.9, px_ + s, py_ + s * 0.9], fill=cor)
    a = np.asarray(im).astype(float); Y, X = np.mgrid[0:n, 0:n]; X, Y = (X + 0.5) / c - 1, (Y + 0.5) / c - 1; r = np.hypot(X, Y); az = np.arctan2(Y, X)             # emendas da lona, rebites e um pedaço que descolou
    ng = 26; u = az / TAU * ng; du = np.abs(u - np.round(u)) * TAU / ng * r * c; se = np.where((r > 0.05), np.exp(-(du / 2.6) ** 2), 0); so = np.exp(-((du - 6) / 5.0) ** 2)
    for q in (0.24, 0.48, 0.70, 0.88): dr = np.abs(r - q) * c; se = np.maximum(se, np.exp(-(dr / 2.6) ** 2)); so = np.maximum(so, np.exp(-((dr - 6) / 5.0) ** 2))
    a = a * (1 - 0.60 * se[..., None]) + so[..., None] * 9; reb = np.exp(-(((du - 13) / 2.6) ** 2 + ((np.mod(r * c, 74) - 37) / 2.6) ** 2)); a += reb[..., None] * 46
    # um pano que descolou: sarrafos no escuro atrás, a lona crua enrolada na beira do rasgo e a sombra dela na pintura
    k = 5; a0, a1 = k * TAU / ng, (k + 1.35) * TAU / ng; t = (az - a0) / (a1 - a0); s_ = (r - 0.70) / 0.17; ru = ruido(n, n, 34, 77) - 0.5; e_ = 0.10 + 0.66 * np.clip(t, 0, 1) ** 1.25 + 0.035 * np.sin(t * 8) + 0.05 * ru
    dent = (t > 0) & (t < 1) & (s_ > 0); furo = dent & (s_ < e_); prof_ = np.minimum(np.minimum(t * 1.0, (1 - t) * 1.0), np.minimum(s_ * 0.9, (e_ - s_) * 1.2)); lz = passo(prof_, 0.0, 0.16)
    sar = np.mod((r - 0.70) * c + 14, 92) < 30; cai = np.mod(t * 3.0 + 0.2, 1.0) < 0.10; tab = np.array([112, 84, 56]) * (0.66 + 0.45 * ruido(n, n, 5, 2)[..., None]); esc_ = np.where(cai[..., None], tab * 0.62, np.where(sar[..., None], tab * 0.86, np.array([13, 11, 10])))
    a = np.where(furo[..., None], esc_ * (0.16 + 0.60 * lz[..., None]), a); w_ = 0.17 + 0.05 * np.sin(t * 5.0 + 1) ; q = (s_ - e_) / w_; rolo = dent & (q >= 0) & (q < 1); som = dent & (q >= 1) & (q < 2.0); a = np.where(som[..., None], a * (0.45 + 0.55 * np.clip(q - 1, 0, 1))[..., None], a)
    tr_ = 0.90 + 0.10 * np.sin(r * c * 1.6) * np.sin(az * r * c * 1.6); a = np.where(rolo[..., None], np.array([176, 164, 136]) * ((0.30 + 0.75 * np.sin(np.clip(q, 0, 1) * PI) ** 0.7) * tr_)[..., None], a)
    esc = passo(fbm(n, n, 60, 3, 5), 0.60, 0.74) * passo(r, 0.6, 0.98); a *= (1 - 0.25 * esc)[..., None]; img(a).save(T + "esc_ceu.jpg", quality=90)


# ------------------------------------------------------------------ lousa a giz
def lousa(nome, w, h, desenha, suja=1.0):
    a = rgb("24382f") * (0.86 + 0.20 * fbm(h, w, 256, 4))[..., None]; b = nd.gaussian_filter(g.random((h // 2, w // 2)), (2, 60)); b = (b - b.mean()) / b.std(); b = np.asarray(Image.fromarray(b.astype("float32")).resize((w, h), 2)); m = fbm(h, w, 420, 3); a += (np.clip(b, -1, 2) * 7 * m * suja)[..., None] + (passo(m, 0.45, 0.8) * 16 * suja)[..., None]
    im = Image.new("L", (w, h), 0); cor = Image.new("RGB", (w, h), (236, 234, 222)); d, dc = ImageDraw.Draw(im), ImageDraw.Draw(cor); desenha(d, dc, w, h); k = np.asarray(im).astype(float) / 255; po = np.asarray(im.filter(ImageFilter.GaussianBlur(9))).astype(float) / 255
    gr = ruido(h, w, 2) * 0.6 + g.random((h, w)) * 0.4; k = k * passo(gr, 0.18, 0.46) * (0.80 + 0.20 * ruido(h, w, 40)); a = a * (1 - k[..., None]) + np.asarray(cor).astype(float) * k[..., None]; a += (po * 15)[..., None]; img(a).save(T + nome, quality=91)


def giz(d, pts, e=7, v=255, n=1):
    for _ in range(n): q = [(x + g.normal(0, e * 0.12), y + g.normal(0, e * 0.12)) for x, y in pts]; d.line(q, fill=v, width=int(e), joint="curve"); [d.ellipse([x - e / 2, y - e / 2, x + e / 2, y + e / 2], fill=v) for x, y in (q[0], q[-1])]


def lousas():
    W, H = 3584, 1008
    def a_(d, dc, w, h):
        f = fo("PatrickHand.ttf", 190); d.text((130, 34), "Hoje: leitura.", font=f, fill=255); d.text((w - 1010, 60), "Página 09", font=fo("PatrickHand.ttf", 150), fill=245); giz(d, [(130, 236), (1130, 246)], 8); f = fo("Caveat.ttf", 116)
        for i in range(6): d.text((130 + g.integers(-6, 8), 268 + i * 116), "Eu não viro para trás enquanto ela escreve.", font=f, fill=int(255 - i * 6)); d.text((2080 + g.integers(-6, 8), 268 + i * 116), "Eu não viro para trás en" + ("quanto ela" if i < 5 else ""), font=f, fill=int(250 - i * 8))
    def b_(d, dc, w, h):
        f = fo("Caveat.ttf", 104)
        for i in range(9): e = 1 + 0.10 * i; d.text((60 - i * 3, 14 + i * 106), "Eu não viro. " * 7, font=fo("Caveat.ttf", 104 + 5 * (i % 3)), fill=int(236 - 10 * (i % 4)))
        o = (2620, 520); d.ellipse([o[0] - 330, o[1] - 330, o[0] + 330, o[1] + 330], fill=0); [giz(d, [(o[0] + s * 150 + 118 * math.cos(t), o[1] + 118 * math.sin(t)) for t in np.linspace(0, TAU, 60)], 13, 255, 2) for s in (-1, 1)]; giz(d, [(o[0] - 34, o[1] - 8), (o[0], o[1] - 30), (o[0] + 34, o[1] - 8)], 12); [d.ellipse([o[0] + s * 150 - 20, o[1] - 20, o[0] + s * 150 + 20, o[1] + 20], fill=255) for s in (-1, 1)]
    def c_(d, dc, w, h):
        d.text((110, 40), "Chamada", font=fo("PatrickHand.ttf", 200), fill=255); d.text((1010, 84), "15 de fevereiro de 5912", font=fo("Caveat.ttf", 124), fill=245); f = fo("PatrickHand.ttf", 128)
        for i, n_ in enumerate(("Bento", "Clara", "Damião", "Helena", "Ícaro")): d.text((150, 270 + i * 138), n_, font=f, fill=250); [giz(d, [(760 + k * 60, 300 + i * 138), (752 + k * 60, 382 + i * 138)], 9) for k in range([3, 5, 2, 9, 4][i])]
        c = (2520, 610); giz(d, [(c[0] + 190 * math.cos(t), c[1] + 190 * math.sin(t)) for t in np.linspace(0, TAU, 60)], 12, 255, 2); [giz(d, [(c[0] + 235 * math.cos(t), c[1] + 235 * math.sin(t)), (c[0] + 320 * math.cos(t), c[1] + 320 * math.sin(t))], 12) for t in np.arange(12) * TAU / 12 if abs(t - 3 * PI / 2) > 0.1]
        giz(d, [(c[0], c[1] - 190), (c[0] + 6, c[1] - 360), (c[0] - 20, 200), (c[0] + 120, 130), (c[0] + 330, 160)], 9); d.rounded_rectangle([c[0] + 330, 128, c[0] + 400, 196], 10, outline=255, width=9); [giz(d, [(c[0] + 400, y), (c[0] + 436, y)], 9) for y in (146, 178)]; d.text((c[0] - 90, c[1] - 74), "sol", font=fo("Caveat.ttf", 130), fill=250); d.text((2960, 700), "quem acende?", font=fo("Caveat.ttf", 104), fill=215)
    def e_(d, dc, w, h):
        d.text((90, 24), "Mistura do solvente", font=fo("PatrickHand.ttf", 178), fill=255); giz(d, [(90, 220), (1450, 232)], 8); f = fo("PatrickHand.ttf", 134); [d.text((110, 262 + i * 176), t, font=f, fill=250) for i, t in enumerate(("1º  esmalte de unha", "2º  tinta de crachá", "3º  sal de vidro"))]; d.text((110, 838), "aquecer só no fim. não beber.", font=fo("Caveat.ttf", 128), fill=255); giz(d, [(850, 984), (1260, 978)], 8)
        for k, (cx, cor, nv) in enumerate(((1990, (226, 130, 120), 0.25), (2560, (120, 170, 226), 0.5), (3130, (150, 214, 150), 0.8))):
            by = 800; pf = [(cx - 52, 330), (cx - 46, 520), (cx - 190, by - 20), (cx - 170, by), (cx + 170, by), (cx + 190, by - 20), (cx + 46, 520), (cx + 52, 330)]; giz(d, pf, 11, 255, 2); giz(d, [(cx - 74, 326), (cx + 74, 326)], 11); yl = by - (by - 520) * nv; lw = 46 + 144 * (yl - 520) / (by - 540) if yl > 520 else 46
            for q in range(int(yl) + 14, by - 6, 22): z = 46 + 144 * max(0, q - 520) / (by - 540); dc.line([(cx - z, q - 20), (cx + z, q + 26)], fill=cor, width=16); giz(d, [(cx - z + 16, q), (cx + z - 16, q)], 8, 210)
            giz(d, [(cx - lw + 8, yl), (cx + lw - 8, yl)], 9); d.text((cx - 28, 836), "%d" % (k + 1), font=fo("PatrickHand.ttf", 130), fill=250)
            if k < 2: giz(d, [(cx + 240, 640), (cx + 330, 640)], 11); giz(d, [(cx + 300, 612), (cx + 332, 640), (cx + 300, 668)], 11)
    lousa("esc_lousa_a.jpg", W, H, a_); lousa("esc_lousa_b.jpg", W, H, b_, 1.4); lousa("esc_lousa_7b.jpg", W, H, c_, 0.9); lousa("esc_lousa_lab.jpg", W, H, e_, 1.2)


# ------------------------------------------------------------------ desenhos de criança (atlas 4 x 3)
class Cera:
    def __init__(s, w, h, fundo="f4eedd"): s.w, s.h = w, h; s.a = np.ones((h, w, 3)) * rgb(fundo); s.a += ((ruido(h, w, 2) - 0.5) * 8)[..., None] + ((ruido(h, w, 90) - 0.5) * 12)[..., None]
    def _ap(s, m, cor, f=0.92): k = np.asarray(m).astype(float) / 255 * passo(ruido(s.h, s.w, 2) * 0.55 + g.random((s.h, s.w)) * 0.45, 0.24, 0.52) * f; s.a = s.a * (1 - k[..., None]) + rgb(cor) * k[..., None]
    def linha(s, pts, cor, e=7, n=2):
        m = Image.new("L", (s.w, s.h), 0); d = ImageDraw.Draw(m)
        for _ in range(n): d.line([(x + g.normal(0, 1.3), y + g.normal(0, 1.3)) for x, y in pts], fill=255, width=e, joint="curve")
        s._ap(m, cor); return s
    def cheio(s, pts, cor, e=8, ang=0.6, dens=0.86):
        m = Image.new("L", (s.w, s.h), 0); ImageDraw.Draw(m).polygon([tuple(p) for p in pts], fill=255); h_ = Image.new("L", (s.w, s.h), 0); d = ImageDraw.Draw(h_); q = int(math.hypot(s.w, s.h)); c, n = math.cos(ang), math.sin(ang)
        for k in range(-q, q, max(3, int(e / dens))): j = g.normal(0, 1.6); d.line([(s.w / 2 + k * -n - q * c + j, s.h / 2 + k * c - q * n), (s.w / 2 + k * -n + q * c, s.h / 2 + k * c + q * n + j)], fill=230, width=e)
        s._ap(ImageChops.multiply(m, h_), cor); return s
    def bola(s, x, y, r, cor, cheia=True, e=7, ry=None): p = [(x + r * math.cos(t), y + (ry or r) * math.sin(t)) for t in np.linspace(0, TAU, 30)]; (s.cheio(p, cor) if cheia else None); s.linha(p, cor, e); return s
    def texto(s, xy, t, tam, cor="2a2a34", fonte="PatrickHand.ttf", giro=0): m = Image.new("L", (s.w, s.h), 0); ImageDraw.Draw(m).text(xy, t, font=fo(fonte, tam), fill=255); m = m.rotate(giro, center=xy) if giro else m; s._ap(m, cor, 0.95); return s
    def gente(s, x, y, h, cor, cab="3a2a20", bracos=0.0, saia=False, rosto=True): r = h * 0.14; s.linha([(x, y - h * 0.62), (x, y - h * 0.30)], cor, 9); (s.cheio([(x, y - h * 0.62), (x - h * 0.17, y - h * 0.24), (x + h * 0.17, y - h * 0.24)], cor) if saia else None); s.linha([(x, y - h * 0.30), (x - h * 0.10, y)], cor, 7); s.linha([(x, y - h * 0.30), (x + h * 0.10, y)], cor, 7); s.linha([(x - h * 0.22, y - h * (0.42 + bracos)), (x, y - h * 0.55), (x + h * 0.22, y - h * (0.42 + bracos))], cor, 7); s.bola(x, y - h * 0.76, r, "f0cfae"); s.linha([(x + r * 1.05 * math.cos(t), y - h * 0.76 + r * 1.05 * math.sin(t)) for t in np.linspace(PI * 1.05, TAU * 0.975, 14)], cab, 9); (s.linha([(x - r * 0.4, y - h * 0.79), (x - r * 0.38, y - h * 0.785)], "1a1a20", 5), s.linha([(x + r * 0.4, y - h * 0.79), (x + r * 0.42, y - h * 0.785)], "1a1a20", 5), s.linha([(x - r * 0.4, y - h * 0.72), (x, y - h * 0.70), (x + r * 0.4, y - h * 0.72)], "a83a34", 4)) if rosto else None; return s


def desenhos(W=640, H=480):
    L = []
    def novo(): c = Cera(W, H); L.append(c); return c
    c = novo(); c.cheio([(0, 0), (430, 0), (400, 150), (0, 170)], "4a8ad0", 12, 0.1).cheio([(0, 400), (W, 380), (W, H), (0, H)], "5aa04a", 10, 1.4).cheio([(180, 230), (360, 230), (360, 400), (180, 400)], "e0803c").cheio([(150, 236), (270, 130), (390, 236)], "a83a30").cheio([(250, 310), (296, 310), (296, 400), (250, 400)], "6a3a24").linha([(470, 380), (470, 250), (550, 250), (550, 380), (470, 380)], "8a9098", 7).cheio([(476, 270), (544, 270), (544, 374), (476, 374)], "4a8ad0").linha([(510, 250), (420, 110)], "8a5a34", 10).texto((420, 30), "o céu ainda", 44).texto((420, 70), "tá secando", 44).texto((14, 430), "Bento 7B", 40)
    c = novo(); c.cheio([(0, 392), (W, 392), (W, H), (0, H)], "6aa85a", 10, 1.3).cheio([(430, 392), (530, 250), (630, 392)], "e0a03c").linha([(430, 392), (530, 250), (630, 392)], "8a5a24"); [c.gente(60 + i * 84, 400, [150, 140, 128, 156, 134][i], ["6a7a4a", "c89a3a", "2a2a34", "7a4a5a", "4a6a8a"][i], bracos=0.03, saia=i in (2, 3)) for i in range(5)]; c.bola(228 - 14, 286, 7, "c02a2a").bola(228 + 14, 286, 7, "c02a2a").texto((40, 40), "o grupo da moça", 60).texto((206, 188), "?", 78, "c02a2a").texto((500, 430), "Clara", 42)
    c = novo(); c.bola(320, 240, 178, "e8d04a").bola(320, 240, 178, "3a3a40", False, 12); [c.linha([(320 + 150 * math.sin(k * TAU / 12), 240 - 150 * math.cos(k * TAU / 12)), (320 + 168 * math.sin(k * TAU / 12), 240 - 168 * math.cos(k * TAU / 12))], "2a2a34", 8) for k in range(12)]; c.linha([(320, 240), (320 + 84 * math.sin(math.radians(216)), 240 - 84 * math.cos(math.radians(216)))], "2a2a34", 14).linha([(320, 240), (320 + 132 * math.sin(math.radians(78)), 240 - 132 * math.cos(math.radians(78)))], "2a2a34", 10).texto((20, 20), "sempre 7:13", 58).texto((490, 420), "Ícaro", 44)
    c = novo(); c.cheio([(0, 0), (W, 0), (W, 190), (0, 190)], "2f5a48", 12, 0.05); x = 350; c.linha([(x, 200), (x, 330)], "9ab08a", 34).cheio([(x - 22, 320), (x + 22, 320), (x + 58, 452), (x - 58, 452)], "4a4640").linha([(x - 8, 215), (x - 170, 120), (x - 196, 70)], "9ab08a", 14).linha([(x + 8, 215), (x + 150, 330), (x + 176, 420)], "9ab08a", 14).bola(x, 130, 46, "ece4d8").bola(x, 70, 20, "6a6258").bola(x - 19, 128, 16, "1a1a20", False, 7).bola(x + 19, 128, 16, "1a1a20", False, 7).linha([(x - 18, 156), (x + 18, 156)], "1a1a20", 5); [c.gente(60 + 64 * i, 460, 66, "3a4a7a", rosto=False) for i in range(3)]; c.texto((20, 24), "a a a a a", 70, "f0ede0").texto((450, 430), "ela é alta", 46)
    c = novo(); c.cheio([(0, 86), (W, 86), (W, H), (0, H)], "1a2040", 14, 0.5).cheio([(90, 150), (560, 150), (560, 430), (90, 430)], "3a3a48"); [c.linha([(130 + 88 * i, 190 + 84 * j), (180 + 88 * i, 190 + 84 * j), (180 + 88 * i, 240 + 84 * j), (130 + 88 * i, 240 + 84 * j), (130 + 88 * i, 190 + 84 * j)], "8a8a98", 5) for i in range(5) for j in range(3)]; c.cheio([(306, 274), (356, 274), (356, 324), (306, 324)], "ffd84a", 9).cheio([(326, 324), (322, 290), (331, 280), (340, 290), (338, 324)], "1a1a20", 6).texto((60, 14), "tem alguém acordado", 58).texto((500, 14), "Helena", 40)
    c = novo(); c.cheio([(0, 330), (W, 310), (W, H), (0, H)], "4a9a44", 11, 1.4).cheio([(0, 0), (W, 0), (W, 200), (0, 210)], "7ab8e8", 12, 0.05).linha([(330, 350), (330, 120)], "6a4a30", 26).linha([(330, 150), (220, 110)], "6a4a30", 14).linha([(330, 140), (470, 96), (500, 130)], "6a4a30", 14).linha([(480, 112), (480, 160)], "e8e4d0", 6).bola(480, 226, 38, "f0ecd8", True, 7, 66); [c.linha([(446, 186 + 20 * k), (480, 194 + 20 * k), (514, 184 + 20 * k)], "a89a70", 5) for k in range(5)]; c.gente(140, 410, 130, "c02a2a", saia=True).texto((20, 24), "ela mora aqui dentro", 52).texto((520, 430), "009", 50)
    c = novo(); c.linha([(0, 90), (260, 90)], "8a8a90", 12).linha([(380, 90), (W, 90)], "8a8a90", 12).cheio([(264, 0), (376, 0), (430, 440), (210, 440)], "ffe88a", 12, 1.5, 0.6).linha([(320 + 24 * math.sin(k / 3), 430 - k * 12) for k in range(37)], "3f8a3a", 16); [c.cheio([(320, 410 - 44 * k), (320 + s * 60, 380 - 44 * k), (320 + s * 30, 420 - 44 * k)], "5aa84a") for k, s in zip(range(8), (1, -1) * 4)]; c.cheio([(280, 400), (360, 400), (346, 462), (294, 462)], "b0603a").texto((20, 130), "furou!!", 78, "c02a2a").texto((440, 420), "Damião", 46)
    c = novo(); c.cheio([(0, 380), (W, 380), (W, H), (0, H)], "8a6a44", 10, 0.2).cheio([(270, 160), (360, 160), (322, 384)], "e8b020").linha([(300, 210), (336, 204)], "a87a10", 5).linha([(296, 260), (330, 254)], "a87a10", 5); [c.linha([(315, 160), (315 + s, 60)], "4a9a3a", 12) for s in (-50, -16, 20, 54)]; [c.bola(x, 340, 30, "e8e4dc", True, 7, 40).linha([(x - 10, 306), (x - 14, 256)], "e8e4dc", 14).linha([(x + 10, 306), (x + 14, 256)], "e8e4dc", 14).linha([(x - 9, 336), (x - 8, 337)], "1a1a20", 6).linha([(x + 9, 336), (x + 10, 337)], "1a1a20", 6) for x in (110, 520)]; c.texto((20, 18), "a cenoura que não estraga", 46).texto((480, 432), "Clara", 42)
    c = novo(); c.cheio([(0, 0), (W, 0), (W, 330), (0, 330)], "7ab8e8", 13, 0.05).cheio([(0, 330), (W, 330), (W, H), (0, H)], "5aa04a", 10, 1.4).bola(330, 170, 74, "f0b820"); [c.linha([(330 + 90 * math.cos(t), 170 + 90 * math.sin(t)), (330 + 124 * math.cos(t), 170 + 124 * math.sin(t))], "f0b820", 10) for t in np.arange(10) * TAU / 10]; c.linha([(330, 244), (340, 330), (420, 380), (520, 360), (580, 400)], "2a2a34", 9).cheio([(572, 384), (616, 384), (616, 424), (572, 424)], "e8e4dc").texto((20, 392), "tem que ligar na tomada", 50).texto((20, 18), "Bento", 42)
    c = novo(); c.cheio([(190, 250), (450, 250), (490, 390), (150, 390)], "c03a30").cheio([(130, 190), (510, 190), (510, 250), (450, 260), (430, 230), (210, 230), (190, 260), (130, 250)], "a02a24").bola(320, 318, 52, "f0ecd8").bola(302, 308, 6, "1a1a20").bola(338, 308, 6, "1a1a20").linha([(292, 334), (320, 350), (348, 334)], "1a1a20", 7).texto((40, 30), "a moça do telefone", 58).texto((40, 90), "é legal", 58).texto((480, 420), "Ícaro", 44)
    c = novo(); cs = ["c83a34", "e08a30", "e8c030", "5aa04a", "3a8ab0", "4a5ab0", "8a4a9a"]
    for k in range(15): x, y = 74 + (k % 5) * 124, 158 + (k // 5) * 116; cor = cs[k % 7]; p = [(x + 26 * math.cos(t) * (1.0), y + 24 * math.sin(t)) for t in np.linspace(0, TAU, 18)]; (c.cheio(p, cor), [c.linha([(x + 18 * math.cos(q), y + 18 * math.sin(q)), (x + 48 * math.cos(q), y + 48 * math.sin(q))], cor, 13) for q in (-2.6, -2.05, -1.55, -1.05, -0.1)]) if k < 14 else (c.linha(p, "8a8a90", 5, 1), [c.linha([(x + 22 * math.cos(q), y + 22 * math.sin(q)), (x + 48 * math.cos(q), y + 48 * math.sin(q))], "8a8a90", 4, 1) for q in (-2.6, -2.05, -1.55, -1.05, -0.1)])
    c.texto((30, 14), "falta um", 60)
    c = novo(); c.cheio([(0, 380), (W, 380), (W, H), (0, H)], "6a6a72", 11, 0.1).cheio([(60, 150), (580, 150), (580, 370), (60, 370)], "e0b030"); [c.cheio([(90 + 94 * i, 180), (164 + 94 * i, 180), (164 + 94 * i, 250), (90 + 94 * i, 250)], "a8d0e8") for i in range(5)]; [c.bola(x, 376, 36, "2a2a34") for x in (170, 470)]; c.texto((250, 268), "13", 90).texto((20, 24), "nunca chega", 62).texto((500, 432), "Helena", 42)
    s = Image.new("RGB", (W * 4, H * 3)); [s.paste(img(q.a), (i % 4 * W, i // 4 * H)) for i, q in enumerate(L)]; s.save(T + "esc_desenhos.jpg", quality=91)


# ------------------------------------------------------------------ cartazes (atlas 4 x 2, cada um 640 x 906)
def cartazes(w=640, h=906):
    L = []
    def base(cor): a = np.ones((h, w, 3)) * rgb(cor); return img(a)
    def fim(im): a = np.asarray(im).astype(float); a += ((fbm(h, w, 120, 3) - 0.5) * 34)[..., None] + ((g.random((h, w)) - 0.5) * 12)[..., None]; [a.__setitem__((slice(None), slice(int(w * q) - 2, int(w * q) + 2)), a[:, int(w * q) - 2:int(w * q) + 2] * 0.90 + 14) for q in (0.5,)]; a[int(h * 0.5) - 2:int(h * 0.5) + 2] = a[int(h * 0.5) - 2:int(h * 0.5) + 2] * 0.90 + 14; L.append(img(a * 0.94 + 8))
    im = base("e8dcc0"); d = ImageDraw.Draw(im); d.rectangle([28, 28, w - 28, h - 28], outline="#2f5a48", width=10); meio(d, (w / 2, 120), "SILÊNCIO", cabe("SILÊNCIO", "Oswald.ttf", 520, 150), "#2f5a48"); d.ellipse([170, 240, 470, 540], fill="#2f5a48"); d.line([(250, 470), (392, 316)], fill="#f0ead6", width=30); d.polygon([(238, 484), (230, 452), (262, 480)], fill="#f0ead6"); [d.line([(216, 498 + 10 * k), (300 + 30 * k, 500 + 9 * k)], fill="#f0ead6", width=5) for k in range(2)]; meio(d, (w / 2, 640), "ELA ESTÁ", cabe("ELA ESTÁ", "Oswald.ttf", 420, 110), "#7a2a24"); meio(d, (w / 2, 756), "ESCREVENDO", cabe("ESCREVENDO", "Oswald.ttf", 520, 120), "#7a2a24"); fim(im)
    im = base("d8b448"); d = ImageDraw.Draw(im); d.ellipse([120, 130, 520, 530], outline="#a82a20", width=36); q = [(300, 238), (262, 330), (330, 384), (276, 470)]; d.ellipse([292, 176, 344, 228], fill="#22201c"); d.line([(312, 232), (290, 344)], fill="#22201c", width=34); d.line([(292, 340), (352, 392), (330, 464)], fill="#22201c", width=22, joint="curve"); d.line([(288, 340), (244, 400), (196, 392)], fill="#22201c", width=22, joint="curve"); d.line([(312, 246), (372, 290), (408, 262)], fill="#22201c", width=18, joint="curve"); d.line([(306, 246), (246, 284), (238, 330)], fill="#22201c", width=18, joint="curve"); d.line([(182, 192), (458, 468)], fill="#a82a20", width=36); meio(d, (w / 2, 640), "NÃO CORRA", cabe("NÃO CORRA", "Oswald.ttf", 540, 150), "#22201c"); meio(d, (w / 2, 770), "ela odeia corrida", cabe("ela odeia corrida", "SpecialElite-Regular.ttf", 460, 60), "#22201c"); fim(im)
    im = base("2f4a6a"); d = ImageDraw.Draw(im); meio(d, (w / 2, 110), "CAMPEONATO DE", fo("Oswald.ttf", 62), "#e8dcc0"); meio(d, (w / 2, 214), "LEITURA", cabe("LEITURA", "Oswald.ttf", 520, 160), "#e8c050"); c = (w / 2, 470); d.polygon([(c[0] - 90, c[1] - 130), (c[0] + 90, c[1] - 130), (c[0] + 62, c[1] + 20), (c[0] + 16, c[1] + 60), (c[0] + 16, c[1] + 104), (c[0] + 64, c[1] + 128), (c[0] - 64, c[1] + 128), (c[0] - 16, c[1] + 104), (c[0] - 16, c[1] + 60), (c[0] - 62, c[1] + 20)], fill="#e8c050"); [d.arc([c[0] + s * 96 - 46, c[1] - 112, c[0] + s * 96 + 46, c[1] - 10], 0, 360, fill="#e8c050", width=16) for s in (-1, 1)]; meio(d, (w / 2, 690), "14 já venceram.", fo("SpecialElite-Regular.ttf", 50), "#e8dcc0"); meio(d, (w / 2, 762), "Falta você.", fo("SpecialElite-Regular.ttf", 62), "#e8dcc0"); fim(im)
    im = base("101c3a"); d = ImageDraw.Draw(im); [d.ellipse([x - s, y - s, x + s, y + s], fill="#f0e6b8") for x, y, s in zip(g.uniform(30, w - 30, 60), g.uniform(20, 520, 60), g.uniform(1.5, 5, 60))]; d.pieslice([60, 470, w - 60, 990], 180, 360, fill="#4a8ad0"); d.rectangle([0, 726, w, h], fill="#101c3a"); d.line([(430, 160), (300, 500)], fill="#a8744a", width=20); d.polygon([(280, 490), (322, 508), (296, 580), (262, 566)], fill="#4a8ad0"); meio(d, (w / 2, 786), "O CÉU DE TINTA", cabe("O CÉU DE TINTA", "Oswald.ttf", 560, 110), "#f0e6b8"); meio(d, (w / 2, 858), "peça em um ato  ·  sexta  ·  07h13", fo("SpecialElite-Regular.ttf", 32), "#f0e6b8"); fim(im)
    im = base("f0ead8"); d = ImageDraw.Draw(im); meio(d, (w / 2, 60), "HORÁRIO  ·  7B", fo("Oswald.ttf", 62), "#2a2a2a"); dias = ("SEG", "TER", "QUA", "QUI", "SEX"); x0, y0, cw, ch = 40, 116, 112, 96; [meio(d, (x0 + cw * (i + 0.5), y0 + 20), k, fo("Oswald.ttf", 32), "#7a2a24") for i, k in enumerate(dias)]
    for i in range(6): d.line([(x0 + i * cw, y0), (x0 + i * cw, y0 + 44 + 7 * ch)], fill="#4a4a4a", width=3)
    for j in range(8): d.line([(x0, y0 + 44 + j * ch), (x0 + 5 * cw, y0 + 44 + j * ch)], fill="#4a4a4a", width=3)
    [meio(d, (x0 + cw * (i + 0.5), y0 + 44 + ch * (j + 0.5)), m_ + "\nProfª Ela", fo("BarlowCondensed-SemiBold.ttf", 25), "#2a2a2a") for j in range(7) for i, m_ in enumerate([("PORT.", "MAT.", "CIÊN.", "HIST.", "GEO.")[(i + j) % 5] for i in range(5)])]; meio(d, (w / 2, 866), "recreio: suspenso", fo("Caveat.ttf", 50), "#7a2a24"); fim(im)
    im = base("c8d4c0"); d = ImageDraw.Draw(im); d.rectangle([0, 0, w, 250], fill="#2f5a48"); meio(d, (w / 2, 125), "VOCÊ JÁ DISSE", cabe("VOCÊ JÁ DISSE", "Oswald.ttf", 540, 110), "#f0ead6"); f = cabe("PRESENTE", "Oswald.ttf", 580, 190); meio(d, (w / 2, 400), "PRESENTE", f, "#7a2a24"); meio(d, (w / 2, 540), "hoje?", fo("Caveat.ttf", 150), "#22201c"); [d.rectangle([150 + (i % 5) * 72, 660 + (i // 5) * 78, 204 + (i % 5) * 72, 714 + (i // 5) * 78], outline="#22201c", width=5) for i in range(10)]; [d.line([(156 + (i % 5) * 72, 690 + (i // 5) * 78), (174 + (i % 5) * 72, 708 + (i // 5) * 78), (208 + (i % 5) * 72, 650 + (i // 5) * 78)], fill="#7a2a24", width=9) for i in (0, 1, 2, 3, 4, 5, 6, 7)]; fim(im)
    im = base("e4d8bc"); d = ImageDraw.Draw(im); meio(d, (w / 2, 90), "ACHADOS E", fo("Oswald.ttf", 84), "#22201c"); meio(d, (w / 2, 190), "PERDIDOS", fo("Oswald.ttf", 104), "#22201c"); [d.text((70, 290 + 66 * i), t, font=fo("SpecialElite-Regular.ttf", 38), fill="#2a2a2a") for i, t in enumerate(("1 tênis (pé esquerdo)", "1 lancheira", "2 óculos", "3 nomes", "1 mãe", "14 mochilas", "1 moça de laço"))]; d.line([(66, 640), (430, 636)], fill="#7a2a24", width=6); meio(d, (w / 2, 836), "retirar na secretaria", fo("Caveat.ttf", 58), "#7a2a24"); fim(im)
    im = base("7a2a24"); d = ImageDraw.Draw(im); d.ellipse([110, 200, 530, 520], fill="#f0ead6"); d.ellipse([236, 276, 404, 444], fill="#2f5a48"); d.ellipse([286, 326, 354, 394], fill="#0c0c0c"); d.ellipse([336, 300, 366, 330], fill="#ffffff"); meio(d, (w / 2, 110), "OLHOS NO LIVRO", cabe("OLHOS NO LIVRO", "Oswald.ttf", 560, 100), "#f0ead6"); meio(d, (w / 2, 640), "que os dela", fo("SpecialElite-Regular.ttf", 58), "#f0ead6"); meio(d, (w / 2, 720), "estão em você", fo("SpecialElite-Regular.ttf", 66), "#f0ead6"); fim(im)
    s = Image.new("RGB", (w * 4, h * 2)); [s.paste(q, (i % 4 * w, i // 4 * h)) for i, q in enumerate(L)]; s.save(T + "esc_cartazes.jpg", quality=91)


# ------------------------------------------------------------------ grafites do muro (PNG com transparência, 2048 x 512 = 16 x 4 m)
def grafite(nome, fn, W=2048, H=512):
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); fn(im, ImageDraw.Draw(im), W, H); a = np.asarray(im).astype(float).copy(); gasto = passo(fbm(H, W, 70, 5), 0.20, 0.33) * passo(ruido(H, W, 2) * 0.5 + ruido(H, W, 7) * 0.5, 0.10, 0.28); a[..., 3] *= 0.94 * gasto; a[..., :3] *= (0.80 + 0.30 * fbm(H, W, 40, 3))[..., None]; img(a).save(T + nome)


def bolha(im, t, xy, tam, cor, borda, fonte="LuckiestGuy.ttf", inc=0.0, pinga=True):
    """letra gorda de spray: sombra, contorno, miolo em degradê, brilho e escorridos"""
    W, H = im.size; m = Image.new("L", (W, H), 0); d = ImageDraw.Draw(m); f = fo(fonte, tam); x = xy[0]
    for i, c in enumerate(t):
        q = Image.new("L", (int(tam * 1.3), int(tam * 1.5)), 0); ImageDraw.Draw(q).text((tam * 0.12, tam * 0.1), c, font=f, fill=255); q = q.rotate(float(g.uniform(-7, 7)) + inc, 3); m.paste(255, (int(x), int(xy[1] + g.uniform(-0.05, 0.05) * tam)), q); x += f.getlength(c) * 0.94
    gor = m.filter(ImageFilter.MaxFilter(9)); co = gor.filter(ImageFilter.MaxFilter(19)); so = ImageChops.offset(co, 16, 16); a = np.zeros((H, W, 4)); y = np.linspace(0, 1, H)[:, None]
    for q, k in ((so, rgb("101014")), (co, rgb(borda))): w = np.asarray(q).astype(float)[..., None] / 255; a[..., :3] = a[..., :3] * (1 - w) + k * w; a[..., 3:] = np.maximum(a[..., 3:], w * 255)
    w = np.asarray(gor).astype(float)[..., None] / 255; gr = rgb(cor[0]) * (1 - y[..., None]) + rgb(cor[1]) * y[..., None]; a[..., :3] = a[..., :3] * (1 - w) + gr * w; br = np.asarray(ImageChops.subtract(gor, ImageChops.offset(gor, 7, 9)).filter(ImageFilter.GaussianBlur(1.5))).astype(float)[..., None] / 255; a[..., :3] = a[..., :3] * (1 - 0.55 * br) + 255 * 0.55 * br
    q = img(a).convert("RGBA"); d = ImageDraw.Draw(q); ys = np.asarray(co)
    if pinga:
        for _ in range(16): px = int(g.uniform(xy[0], x)); col = np.nonzero(ys[:, min(px, W - 1)] > 128)[0]; (d.line([(px, col[-1] - 4), (px, col[-1] + g.uniform(20, 110))], fill=tuple(int(v) for v in rgb(borda)) + (255,), width=int(g.integers(4, 9))) if len(col) else None)
    im.alpha_composite(q)


def grafites():
    grafite("esc_graf_1.png", lambda im, d, W, H: bolha(im, "NÃO CORRA", (90, 90), 290, ("f0c040", "d8502c"), "1a2a5a"))
    def turma(im, d, W, H):
        cs = ["b0483c", "3a6a9a", "d8a838", "4a8a5a", "8a5a9a"]
        for i in range(15):
            x = 80 + i * 134; h = 330 + 26 * math.sin(i * 1.7)
            if i == 8: d.line([(x - 40, 480), (x - 40, 200), (x, 160), (x + 40, 200), (x + 40, 480)], fill=(240, 236, 220, 220), width=5); meio(d, (x, 330), "9", fo("SpecialElite-Regular.ttf", 90), (240, 236, 220, 235)); continue
            c = tuple(int(v) for v in rgb(cs[i % 5])) + (255,); d.rounded_rectangle([x - 46, 500 - h * 0.62, x + 46, 512], 26, fill=c); d.ellipse([x - 40, 500 - h * 0.62 - 92, x + 40, 500 - h * 0.62 - 4], fill=(232, 200, 168, 255)); d.pieslice([x - 44, 500 - h * 0.62 - 98, x + 44, 500 - h * 0.62 - 8], 180, 360, fill=(44, 32, 26, 255)); y = 500 - h * 0.62; d.polygon([(x - 56, y - 40), (x, y - 26), (x + 56, y - 40), (x + 56, y + 34), (x, y + 46), (x - 56, y + 34)], fill=(236, 228, 206, 255)); d.line([(x, y - 26), (x, y + 46)], fill=(120, 110, 96, 255), width=4); d.line([(x - 56, y - 40), (x, y - 26), (x + 56, y - 40)], fill=(20, 20, 24, 255), width=5)
    grafite("esc_graf_2.png", turma)
    def vira(im, d, W, H):
        for s, x in ((-1, 300), (1, 640)): d.ellipse([x - 150, 106, x + 150, 406], fill=(14, 14, 18, 255)); d.ellipse([x - 124, 132, x + 124, 380], fill=(236, 232, 214, 255)); d.ellipse([x - 40, 216, x + 40, 296], fill=(14, 14, 18, 255)); [d.line([(x + 60 * math.cos(t), 256 + 60 * math.sin(t)), (x + 112 * math.cos(t), 256 + 112 * math.sin(t))], fill=(168, 60, 48, 255), width=4) for t in g.uniform(0, TAU, 9)]
        d.line([(446, 240), (494, 240)], fill=(14, 14, 18, 255), width=26); bolha(im, "ELA VIRA", (900, 20), 210, ("ece4cc", "b0b0a8"), "7a2a24"); bolha(im, "PRA VOCÊ", (960, 250), 190, ("ece4cc", "b0b0a8"), "7a2a24", pinga=True)
    grafite("esc_graf_3.png", vira)
    def nove(im, d, W, H):
        for i in range(10):
            x = 90 + i * 128; c = (240, 236, 220, 235)
            if i == 8: d.rectangle([x, 330, x + 116, 446], fill=(20, 20, 24, 255)); d.line([(x + 14, 344), (x + 102, 432)], fill=(176, 60, 48, 255), width=12); d.line([(x + 102, 344), (x + 14, 432)], fill=(176, 60, 48, 255), width=12); continue
            d.rectangle([x, 330, x + 116, 446], outline=c, width=8); meio(d, (x + 58, 388), str(i + 1), fo("PatrickHand.ttf", 96), c)
        bolha(im, "PULEI O 9", (120, 60), 210, ("8ad0e8", "3a6ab0"), "18203a"); d.arc([1040, 120, 1270, 420], 200, 340, fill=(240, 236, 220, 235), width=8)
    grafite("esc_graf_4.png", nove)
    def acaba(im, d, W, H):
        y = 6                                                                     # eco: cada volta menor, mais fraca e mais para a direita, sem uma linha pisar na outra
        for i, (s, o) in enumerate(((140, 255), (108, 200), (82, 150), (62, 104), (46, 64))): t = "A ESCOLA NÃO ACABA"; f = fo("Oswald.ttf", s); b = d.textbbox((0, 0), t, font=f); d.text((60 + 190 * i, y - b[1]), t, font=f, fill=(232, 224, 200, o)); y += b[3] - b[1] + 6
    grafite("esc_graf_5.png", acaba)
    def tags(im, d, W, H):
        for t, x, y, s, c, fn in (("7B", 60, 40, 330, (200, 70, 56, 255), "ReenieBeanie.ttf"), ("07:13", 420, 150, 220, (90, 150, 200, 255), "SpecialElite-Regular.ttf"), ("quem apagou o Ícaro?", 930, 50, 142, (236, 230, 208, 255), "Caveat.ttf"), ("ela não respira", 1130, 250, 160, (216, 176, 60, 255), "Caveat.ttf")): d.text((x, y), t, font=fo(fn, s), fill=c)
        d.line([(80, 420), (330, 404)], fill=(200, 70, 56, 255), width=12)
    grafite("esc_graf_6.png", tags)


# ------------------------------------------------------------------ chão, brasão, quadra, amarelinha
def pisos():
    n = 2048; y, x = np.mgrid[0:n, 0:n]; k = n // 8; i, j = x // k, y // k; b = g.random((8, 8))[j, i]; cl = (i + j) % 2 == 0; a = np.where(cl[..., None], rgb("d9d2b8"), rgb("5f7f6c")) * (0.93 + 0.12 * b)[..., None]; ve = sum(ruido(n, n, e) * q for e, q in ((4, 0.4), (17, 0.35), (60, 0.25))); a *= (0.88 + 0.24 * ve)[..., None]; e = np.minimum(np.minimum(x % k, k - 1 - x % k), np.minimum(y % k, k - 1 - y % k)); a = np.where((e < 2)[..., None], a * 0.62, a)
    im = img(a); d = ImageDraw.Draw(im); [d.line([(px, py), (px + g.normal(0, 60), py + g.normal(0, 60))], fill=(60, 60, 54), width=int(g.integers(1, 3))) for px, py in g.uniform(0, n, (260, 2))]; a = np.asarray(im).astype(float) * (0.90 + 0.12 * fbm(n, n, 256, 3))[..., None]; m = 64
    for ax in (0, 1): t = np.linspace(0, 1, m); s = [slice(None)] * 3; s[ax] = slice(0, m); r_ = np.roll(a, m, ax); sh = [1, 1, 1]; sh[ax] = m; a[tuple(s)] = a[tuple(s)] * t.reshape(sh) + a[tuple(s)] * (1 - t.reshape(sh)) * 0.5 + r_[tuple(s)] * (1 - t.reshape(sh)) * 0.5
    img(a).save(T + "esc_piso.jpg", quality=90)
    n = 2048; c = n / 2; y, x = np.mgrid[0:n, 0:n]; dx, dy = x + 0.5 - c, y + 0.5 - c; r = np.hypot(dx, dy) / c; t = np.arctan2(dy, dx); gr = lambda h, s: rgb(h) * (0.86 + 0.28 * passo(ruido(n, n, 5, s) * 0.6 + g.random((n, n)) * 0.4, 0.3, 0.7))[..., None]; a = gr("d8cfb4", 1); est = np.abs(((t / TAU * 16) % 1) - 0.5) * 2; pt = r < 0.30 + 0.30 * est; a = np.where((r < 0.98)[..., None], gr("3f6a58", 2), a); a = np.where((r < 0.80)[..., None], gr("d8cfb4", 3), a); a = np.where((pt & (r < 0.62))[..., None], gr("8a3a30", 4), a); a = np.where((r < 0.34)[..., None], gr("e4dcc4", 5), a)
    for q in (0.98, 0.80, 0.34): a = np.where((np.abs(r - q) < 0.006)[..., None], rgb("b08a3c"), a)
    im = img(a); d = ImageDraw.Draw(im); d.polygon([(c - 250, c + 130), (c, c + 180), (c, c - 40), (c - 250, c - 90)], fill="#2f5a48"); d.polygon([(c + 250, c + 130), (c, c + 180), (c, c - 40), (c + 250, c - 90)], fill="#2f5a48"); d.polygon([(c - 226, c + 104), (c - 8, c + 150), (c - 8, c - 34), (c - 226, c - 78)], fill="#efe6cc"); d.polygon([(c + 226, c + 104), (c + 8, c + 150), (c + 8, c - 34), (c + 226, c - 78)], fill="#efe6cc"); d.ellipse([c - 150, c - 240, c + 150, c - 70], fill="#efe6cc", outline="#22201c", width=10); d.ellipse([c - 62, c - 218, c + 62, c - 94], fill="#22201c")
    tx = "ESCOLA PGPM  ·  LER SEM ERRAR  ·  DESDE 5899  ·  "; f = fo("Oswald.ttf", 128); tot = sum(f.getlength(q) for q in tx); an = -PI / 2
    for q in tx: w = f.getlength(q); an += w / tot * PI; s = Image.new("L", (260, 260), 0); ImageDraw.Draw(s).text((130, 130), q, font=f, fill=255, anchor="mm"); s = s.rotate(-math.degrees(an + PI / 2), 3); im.paste((239, 230, 204), (int(c + 0.89 * c * math.cos(an) - 130), int(c + 0.89 * c * math.sin(an) - 130)), s); an += w / tot * PI
    im.save(T + "esc_brasao.jpg", quality=91)
    W, H = 3072, 1756; im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im); e = W / 28.0; b, am = (236, 232, 218, 255), (224, 176, 60, 255); d.rectangle([4, 4, W - 5, H - 5], outline=b, width=11); d.line([(W / 2, 0), (W / 2, H)], fill=b, width=9); d.ellipse([W / 2 - 1.8 * e, H / 2 - 1.8 * e, W / 2 + 1.8 * e, H / 2 + 1.8 * e], outline=b, width=9)
    for s in (0, 1): X = lambda q: q * e if s == 0 else W - q * e; bb = lambda x0, y0, x1, y1: [min(x0, x1), y0, max(x0, x1), y1]; d.rectangle(bb(X(0), H / 2 - 2.45 * e, X(5.8), H / 2 + 2.45 * e), outline=am, width=9); d.ellipse([X(5.8) - 1.8 * e, H / 2 - 1.8 * e, X(5.8) + 1.8 * e, H / 2 + 1.8 * e], outline=am, width=9); d.arc([X(1.2) - 6.25 * e, H / 2 - 6.25 * e, X(1.2) + 6.25 * e, H / 2 + 6.25 * e], *((-90, 90) if s == 0 else (90, 270)), fill=am, width=9)
    a = np.asarray(im).astype(float).copy(); a[..., 3] *= passo(fbm(H, W, 120, 5) + 0.25 * ruido(H, W, 3), 0.34, 0.50) * 0.92; img(a).save(T + "esc_quadra.png")
    W, H = 768, 2048; im = Image.new("L", (W, H), 0); d = ImageDraw.Draw(im); L_ = 210; f = fo("PatrickHand.ttf", 170); yb = H - 30; pos = [(0, 0), (0, 1), (-0.5, 2), (0.5, 2), (0, 3), (-0.5, 4), (0.5, 4), (0, 5), (0, 6)]          # amarelinha: giz no chão, a casa 9 borrada
    for k, (u, v) in enumerate(pos): x0, y0 = W / 2 + u * L_ - L_ / 2, yb - (v + 1) * L_; giz(d, [(x0, y0), (x0 + L_, y0), (x0 + L_, y0 + L_), (x0, y0 + L_), (x0, y0)], 13, 235, 2); meio(d, (x0 + L_ / 2, y0 + L_ / 2 - 8), str(k + 1), f, 240 if k < 8 else 120)
    y0 = yb - 7 * L_; giz(d, [(W / 2 + 250 * math.cos(t), y0 + 260 * math.sin(t)) for t in np.linspace(PI, TAU, 30)], 13, 240, 2); giz(d, [(W / 2 - 250, y0), (W / 2 + 250, y0)], 13); meio(d, (W / 2, y0 - 110), "CÉU", fo("PatrickHand.ttf", 180), 245); a = np.asarray(im).astype(float); s = np.asarray(im.filter(ImageFilter.GaussianBlur(22))).astype(float); m = np.zeros((H, W)); yy = np.arange(H); m[(yy > yb - 7 * L_ - 0) & (yy < yb - 6 * L_)] = 1; m = nd.gaussian_filter(m, 20); a = a * (1 - 0.75 * m) + s * 1.3 * m; a *= passo(ruido(H, W, 2) * 0.55 + g.random((H, W)) * 0.45, 0.24, 0.52); o = np.zeros((H, W, 4)); o[..., :3] = (238, 234, 222); o[..., 3] = np.clip(a, 0, 255) * 0.92; img(o).save(T + "esc_amarelinha.png")


# ------------------------------------------------------------------ pano de fundo do teatro: o campo do fim da fita, pintado
def pano(W=3584, H=1792):
    y, x = np.mgrid[0:H, 0:W]; u, v = x / W, y / H; a = np.stack([np.interp(v, [0, 0.5, 0.66], c) for c in ([64, 128, 196], [124, 178, 214], [196, 222, 226])], -1); st = nd.gaussian_filter(g.random((H // 2, W // 2)), (2.2, 34)); st = (st - st.mean()) / st.std(); st = np.asarray(Image.fromarray(st.astype("float32")).resize((W, H), 2)); a += st[..., None] * np.array([9, 9, 7])
    nv = fbm(H, W, 360, 5, 21); k = passo(nv, 0.50, 0.62) * passo(0.60 - v, 0, 0.14) * passo(v, 0.02, 0.10); so = passo(np.roll(nv, -46, 0), 0.50, 0.66) * k; a = a * (1 - k[..., None]) + (np.array([248, 246, 238]) - np.array([46, 34, 16]) * (so[..., None] * 0.75) + st[..., None] * 5) * k[..., None]
    hz = 0.655 + 0.020 * np.sin(u * 5.1 + 0.6) + 0.010 * np.sin(u * 13); ch = passo(v - hz, 0, 0.004); gr = nd.gaussian_filter(g.random((H, W)), (13, 1.3)); gr = (gr - gr.mean()) / gr.std(); pf = np.clip((v - hz) / (1 - hz), 0, 1); vd = np.stack([np.interp(pf, [0, 0.25, 1], c) for c in ([150, 116, 60], [178, 154, 96], [92, 74, 44])], -1) + gr[..., None] * np.array([14, 17, 9]) * (0.35 + 0.9 * pf[..., None]); a = a * (1 - ch[..., None]) + vd * ch[..., None]
    im = img(a); d = ImageDraw.Draw(im)
    for _ in range(900): px, py = g.random() * W, H * (0.70 + 0.30 * g.random() ** 0.7); s = 1.5 + 5 * (py / H - 0.68) / 0.32; d.ellipse([px - s, py - s * 0.7, px + s, py + s * 0.7], fill=[(246, 240, 214), (238, 206, 92), (226, 134, 120)][int(g.integers(0, 3))])
    cx, by = W * 0.5, H * 0.775; m = Image.new("L", (W, H), 0); dm = ImageDraw.Draw(m); al, la = H * 0.33, H * 0.088; dm.polygon([(cx + la * math.sin(t) * (1 - 0.20 * math.cos(t)), by - al / 2 - al / 2 * math.cos(t)) for t in np.linspace(0, TAU, 80)], fill=255); k = np.asarray(m.filter(ImageFilter.GaussianBlur(3))).astype(float)[..., None] / 255; q = (x - cx) / la; w = (y - (by - al)) / al; fio = 0.5 + 0.5 * np.sin((w * 26 + np.abs(q) * 1.6 * np.sign(np.sin(w * 9))) * 3.2); cz = np.array([244, 236, 212]) * (1.0 - 0.46 * passo(q, -0.3, 1.0))[..., None] * (0.84 + 0.18 * fio)[..., None]; sb = np.exp(-(((x - cx - la * 0.9) / (la * 2.4)) ** 2 + ((y - by) / (H * 0.016)) ** 2)) * 0.62; a = np.asarray(im).astype(float) * (1 - sb[..., None]); ha = np.exp(-(((x - cx) / (la * 3.0)) ** 2 + ((y - by + al / 2) / (al * 0.95)) ** 2)) * 0.30; a = a * (1 - ha[..., None]) + 255 * ha[..., None]; a = a * (1 - k) + cz * k
    a *= (0.90 + 0.14 * fbm(H, W, 420, 3, 5))[..., None]; a = np.where((np.abs(x % (W // 7) - 3) < 3)[..., None], a * 0.84, a); a += ((ruido(H, W, 2) - 0.5) * 9)[..., None]; img(a).save(T + "esc_pano.jpg", quality=90)


# ------------------------------------------------------------------ gente: silhuetas, sombras queimadas, foto da turma, funcionários
def abre(n): return Image.open(REC + n).convert("RGBA")
def corta(im, folga=0): b = im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox(); return im.crop((b[0] - folga, b[1] - folga, b[2] + folga, b[3] + folga))


def sombras():
    s = Image.new("L", (1024, 1024), 0)                                                # atlas: esquerda = escreve, direita = de frente (com os óculos vazados)
    for i, n in enumerate(("prof_escreve.png", "prof_frente.png")): p = corta(abre(n)); k = 980 / p.height; p = p.resize((int(p.width * k), 980)); m = p.getchannel("A"); s.paste(m, (i * 512 + 256 - p.width // 2, 30), m)
    s = s.filter(ImageFilter.GaussianBlur(3)); d = ImageDraw.Draw(s); a = np.asarray(s); col = np.nonzero(a[60:130, 512:].max(0) > 128)[0]; cx = 512 + (col[0] + col[-1]) / 2; esc = 980 / 1.932; yo = 30 + (1.932 - 1.783) * esc; [d.ellipse([cx + q * 0.034 * esc - 12, yo - 12, cx + q * 0.034 * esc + 12, yo + 12], fill=0) for q in (-1, 1)]; Image.merge("RGBA", (Image.new("L", s.size, 0),) * 3 + (s,)).save(T + "esc_silhueta.png")
    o = np.zeros((1024, 1024))
    for i, n in enumerate(("op1.png", "op2.png")): p = corta(abre(n)); k = min(960 / p.height, 500 / p.width); p = p.resize((int(p.width * k), int(p.height * k))); m = Image.new("L", (1024, 1024), 0); m.paste(p.getchannel("A"), (i * 512 + 256 - p.width // 2, 1000 - p.height)); b = np.asarray(m).astype(float) / 255; o = np.maximum(o, nd.gaussian_filter(b, 5) * 0.86 + nd.gaussian_filter(b, 34) * 0.5)
    o = np.clip(o, 0, 1) * (0.55 + 0.55 * passo(fbm(1024, 1024, 60, 5), 0.25, 0.6)); a = np.zeros((1024, 1024, 4)); a[..., :3] = (16, 13, 11); a[..., 3] = np.clip(o * 235, 0, 240); img(a).save(T + "esc_queimado.png")
    alt = Image.new("L", (1024, 512), 0)                                              # sombras de criança no vidro fosco: carteira, mão levantada
    for i in range(5): p = corta(abre("aluno_%d.png" % (i + 1))); h = 400 + 8 * i; p = p.resize((int(p.width * h / p.height), h)); m = p.getchannel("A"); alt.paste(255, (60 + i * 190, 150), m)
    alt = alt.filter(ImageFilter.GaussianBlur(9)); Image.merge("RGBA", (Image.new("L", alt.size, 0),) * 3 + (alt.point(lambda v: int(v * 0.86)),)).save(T + "esc_criancas.png")


def velha(im, sepia=0.8, grao=16):
    a = np.asarray(im.convert("RGB").filter(ImageFilter.GaussianBlur(1.3))).astype(float); h, w = a.shape[:2]; l = a @ np.array([0.30, 0.59, 0.11]); l = 255 * passo(l / 255, -0.06, 1.05); s = np.stack([l * 1.02 + 10, l * 0.92 + 4, l * 0.74], -1); a = a * (1 - sepia) + s * sepia; y, x = np.mgrid[0:h, 0:w]; v = 1 - 0.42 * (((x / w - 0.5) * 1.5) ** 2 + ((y / h - 0.5) * 1.5) ** 2); a = a * v[..., None] + ((g.random((h, w)) - 0.5) * grao)[..., None]; r = passo(fbm(h, w, 90, 4), 0.62, 0.74); a = a * (1 - 0.16 * r[..., None]) + 236 * 0.16 * r[..., None]; q = img(a); d = ImageDraw.Draw(q); [d.line([(px, py), (px + g.normal(0, 40), py + g.normal(0, 40))], fill=(226, 214, 186), width=1) for px, py in g.uniform(0, 1, (26, 2)) * [w, h]]; return q


def turma(W=1600, H=1200):
    y, x = np.mgrid[0:H, 0:W]; a = np.where((y < 780)[..., None], rgb("b8ae94"), rgb("6a6456")) * (0.88 + 0.2 * fbm(H, W, 120, 4))[..., None]; im = img(a); d = ImageDraw.Draw(im)
    for i in range(4): x0 = 40 + i * 410; d.rectangle([x0, 60, x0 + 290, 600], fill="#33383a"); d.rectangle([x0 - 16, 44, x0 + 306, 616], outline="#e0d8c0", width=18); [d.line([(x0 + 97 * k, 60), (x0 + 97 * k, 600)], fill="#e0d8c0", width=8) for k in (1, 2)]; [d.line([(x0, 60 + 180 * k), (x0 + 290, 60 + 180 * k)], fill="#e0d8c0", width=8) for k in (1, 2)]
    im = im.filter(ImageFilter.GaussianBlur(7)); d = ImageDraw.Draw(im); caras = {}
    for i, cx, h, pe in ((1, 250, 860, 1075), (2, 520, 820, 1085), (4, 1075, 890, 1075), (5, 1340, 800, 1088), (3, 800, 840, 1110)):
        p = corta(abre("aluno_%d.png" % i)); k = h / p.height; p = p.resize((int(p.width * k), h)); q = Image.new("L", im.size, 0); ImageDraw.Draw(q).ellipse([cx - 150, pe - 26, cx + 150, pe + 26], fill=170); im.paste((40, 38, 34), (0, 0), q.filter(ImageFilter.GaussianBlur(14))); im.paste(p, (cx - p.width // 2, pe - h), p); m = np.asarray(p.getchannel("A")); topo = int(h * 0.02); c = np.nonzero(m[int(h * 0.10)] > 120)[0]; caras[i] = (cx - p.width // 2 + (c[0] + c[-1]) / 2, pe - h + h * 0.122, h)
    im = velha(im, 0.86); d = ImageDraw.Draw(im)
    for i, (cx, cy, h) in caras.items():
        if i == 3: continue
        l = h * 0.086; q = [(cx - l + g.normal(0, 5), cy - l * 1.05 + g.normal(0, 5)), (cx + l + g.normal(0, 5), cy - l * 1.0 + g.normal(0, 5)), (cx + l * 0.98 + g.normal(0, 5), cy + l * 1.1 + g.normal(0, 5)), (cx - l * 1.02 + g.normal(0, 5), cy + l * 1.08 + g.normal(0, 5))]; so = Image.new("L", im.size, 0); ImageDraw.Draw(so).polygon([(u + 6, v + 8) for u, v in q], fill=130); im.paste((20, 18, 16), (0, 0), so.filter(ImageFilter.GaussianBlur(5))); d.polygon(q, fill="#0b0b0d"); d.line([q[0], q[1]], fill="#2a2a2e", width=3)
    f = Image.new("RGB", (W + 120, H + 260), "#e9e0ca"); f = img(np.asarray(f).astype(float) + (fbm(H + 260, W + 120, 200, 4) - 0.5)[..., None] * 30); f.paste(im, (60, 60)); d = ImageDraw.Draw(f); d.text((70, H + 76), "7B  ·  5912", font=fo("SpecialElite-Regular.ttf", 62), fill="#3a3228"); fo_ = fo("Caveat.ttf", 82); [d.text((60 + caras[i][0], H + 190), n, font=fo_, fill="#2c3454", anchor="mm") for i, n in ((1, "Bento"), (2, "Clara"), (3, "Helena"), (4, "Damião"), (5, "Ícaro"))]; f.save(T + "esc_foto_7b.jpg", quality=92)


def funcionarios(W=2048, H=1024):
    a = rgb("4a3222") * (0.75 + 0.4 * nd.gaussian_filter(g.random((H, W)), (1, 40)) / 0.5)[..., None]; im = img(a); d = ImageDraw.Draw(im); d.rectangle([44, 44, W - 44, H - 44], fill="#e4dac0"); meio(d, (W / 2, 118), "QUADRO DE FUNCIONÁRIOS", fo("Oswald.ttf", 84), "#2f4a3e"); mt = ("PORTUGUÊS", "MATEMÁTICA", "CIÊNCIAS", "HISTÓRIA", "GEOGRAFIA", "INGLÊS", "ED. FÍSICA"); b = abre("prof_busto.png"); fu = ["8a8474", "7a8088", "887a6a", "6a7a72", "84786a", "76727e", "7e8474"]; w, h = 250, 330
    for i, m in enumerate(mt):
        x0 = 92 + i * 268; q = Image.new("RGB", b.size, "#" + fu[i]); p = b.transpose(Image.FLIP_LEFT_RIGHT) if i % 2 else b; q.paste(p, (0, 0), p); e = 1.0 + 0.06 * ((i * 5) % 3); cw = 560 / e; q = q.crop((int(450 - cw / 2), 235, int(450 + cw / 2), int(235 + cw * h / w))).resize((w, h), 1); q = velha(q, [1.0, 0.95, 0.85, 0.65, 0.45, 0.25, 0.10][i], 14); q = q.rotate(float(g.normal(0, 0.7)), 3, fillcolor=(228, 218, 192)); d.rectangle([x0 - 12, 226, x0 + w + 12, 226 + h + 24], fill="#2a2018"); im.paste(q, (x0, 238)); d.rectangle([x0 - 6, 616, x0 + w + 6, 676], fill="#b8944a"); meio(d, (x0 + w / 2, 645), m, cabe(m, "Oswald.ttf", w - 14, 42), "#241a10"); meio(d, (x0 + w / 2, 712), str(5899 + [0, 2, 4, 6, 8, 11, 13][i]), fo("SpecialElite-Regular.ttf", 38), "#4a4030")
    meio(d, (W / 2, 850), "a mesma, desde 5899", fo("SpecialElite-Regular.ttf", 66), "#5a2a24"); a = np.asarray(im).astype(float); a *= (0.90 + 0.18 * fbm(H, W, 260, 3))[..., None]; img(a).save(T + "esc_funcionarios.jpg", quality=92)


# ------------------------------------------------------------------ papéis
def folha(w, h, cor="efe7d2", pauta=0, forca=14): a = np.ones((h, w, 3)) * rgb(cor) + ((fbm(h, w, 180, 4) - 0.5) * forca * 2)[..., None] + ((ruido(h, w, 2) - 0.5) * 7)[..., None]; im = img(a); d = ImageDraw.Draw(im); [d.line([(0, y), (w, y)], fill="#a8bccc", width=2) for y in range(150, h, pauta)] if pauta else None; return im


def chamada():
    W, H = 1800, 1180; im = folha(W, H, "f0e8d2", 74); d = ImageDraw.Draw(im); d.line([(W / 2, 0), (W / 2, H)], fill="#8a7a60", width=5); a = np.asarray(im).astype(float); x = np.abs(np.arange(W) - W / 2); a *= (1 - 0.30 * np.exp(-(x / 46) ** 2))[None, :, None]; im = img(a); d = ImageDraw.Draw(im); f, c, t = fo("SpecialElite-Regular.ttf", 46), fo("Caveat.ttf", 78), "#26304e"
    d.text((70, 62), "EXPEDIÇÃO  ·  visitantes", font=f, fill="#5a2a24"); d.text((W / 2 + 70, 62), "TURMA 7B  ·  15/02/5912", font=f, fill="#5a2a24")
    for i, (n, p) in enumerate((("Jericó", "AUSENTE"), ("Sunny Dantas", "AUSENTE"), ("Dottir Canvas", "AUSENTE"), ("Kevin Carballo", "AUSENTE"), ("Oribela Narciso", ""))):
        y = 210 + i * 148; d.text((90, y - 30), n, font=c, fill=t)
        if p: s = Image.new("RGBA", (330, 92), (0, 0, 0, 0)); e = ImageDraw.Draw(s); e.rectangle([5, 5, 324, 86], outline=(160, 40, 32, 220), width=7); e.text((165, 47), p, font=fo("SpecialElite-Regular.ttf", 54), fill=(160, 40, 32, 220), anchor="mm"); s = s.rotate(float(g.uniform(-8, 8)), 3, expand=True); im.paste(s, (540, y - 38), s)
        else: d.line([(560, y + 40), (850, y + 40)], fill="#26304e", width=4)
    for i, n in enumerate(("Bento", "Clara", "Damião", "Helena", "Ícaro")): y = 210 + i * 148; d.text((W / 2 + 90, y - 30), n, font=c, fill=t); d.line([(W / 2 + 480, y + 40), (W / 2 + 800, y + 40)], fill="#26304e", width=4)
    d.text((W / 2 + 90, 1010), "só responde quem está na sala", font=fo("Caveat.ttf", 62), fill="#7a2a24"); im.save(T + "esc_chamada.jpg", quality=92)


MAPA = ["###############.###", "#.........#.......#", "#.###.#.###.#####.#", "#...#.............#", "#.#.#.##...######..", "..#.#.#...#.......#", "#.#.###.#.#.###.#.#", "#...........#.....#", "#.###########.#####", "#.#.........#.#...#", "#.#.#.#######.#.#.#", "#...#.............#", "###########.#######"]
def planta(W=1500, H=1300):
    im = folha(W, H, "e6e2d0"); d = ImageDraw.Draw(im); d.rectangle([24, 24, W - 24, H - 24], outline="#a8281e", width=9); meio(d, (W / 2, 82), "PLANO DE EVACUAÇÃO  ·  TÉRREO", fo("Oswald.ttf", 66), "#a8281e"); e = 9.4; ox, oy = 330, 200; P = lambda x, z: (ox + (x + 6) * e, oy + (z - 40) * e)
    def sala(x0, z0, x1, z1, n, c="#f4f0e2", t=30): d.rectangle([*P(x0, z0), *P(x1, z1)], fill=c, outline="#2a2a2a", width=5); meio(d, P((x0 + x1) / 2, (z0 + z1) / 2), n, fo("Oswald.ttf", t), "#2a2a2a")
    sala(42, 40, 72, 62, ""); meio(d, P(57, 46), "SAGUÃO", fo("Oswald.ttf", 30), "#2a2a2a"); sala(72, 44, 88, 56, "SECRETARIA", t=24); sala(-24, 64, -6, 76, "LABORATÓRIO", t=24); sala(-24, 76, -6, 90, "SALA DE\nRUÍDO", t=26); sala(70, 76, 82, 86, "7B", t=34); sala(16, 114, 56, 138, "REFEITÓRIO"); sala(70, 86, 106, 126, "TEATRO")
    d.rectangle([*P(-6, 62), *P(70, 114)], fill="#c4bca4")
    for r, l in enumerate(MAPA):
        for c, q in enumerate(l):
            if q == ".": d.rectangle([*P(-6 + c * 4, 62 + r * 4), *P(-2 + c * 4, 66 + r * 4)], fill="#f7f4e8")
    d.rectangle([*P(26, 74), *P(38, 82)], fill="#f0d2a0"); meio(d, P(32, 78), "EM AULA", fo("Oswald.ttf", 26), "#7a2a24")
    for a, b in (((56, 60), (56, 66)), ((-7, 84), (-4, 84)), ((69, 80), (71, 80)), ((40, 113), (40, 116)), ((76, 85), (76, 87)), ((71, 50), (73, 50)), ((-15, 75), (-15, 77))): d.line([P(*a), P(*b)], fill="#f7f4e8", width=20)
    rt = [(56, 58), (56, 68), (40, 68), (40, 76), (42, 84), (40, 92), (0, 92), (0, 84), (0, 68), (16, 68), (16, 76), (40, 76)]; q = [P(*p) for p in rt]                    # a rota de fuga anda em círculo
    for a, b in zip(q[:-1], q[1:]):
        n = max(1, int(math.dist(a, b) / 24)); [d.line([(a[0] + (b[0] - a[0]) * k / n, a[1] + (b[1] - a[1]) * k / n), (a[0] + (b[0] - a[0]) * (k + 0.55) / n, a[1] + (b[1] - a[1]) * (k + 0.55) / n)], fill="#2f7a4a", width=8) for k in range(n)]
    v = P(56, 58); d.ellipse([v[0] - 15, v[1] - 15, v[0] + 15, v[1] + 15], fill="#a8281e"); d.text((v[0] + 24, v[1] - 24), "VOCÊ", font=fo("Oswald.ttf", 30), fill="#a8281e"); meio(d, (W / 2 - 330, H - 120), "Em caso de incêndio,\npermaneça em silêncio.", fo("SpecialElite-Regular.ttf", 34), "#3a3a3a"); im.save(T + "esc_planta.jpg", quality=92)


def placas():
    im = folha(560, 900, "e8e2cc"); d = ImageDraw.Draw(im); d.rectangle([0, 0, 560, 150], fill="#2f5a48"); meio(d, (280, 74), "LINHA 13", fo("Oswald.ttf", 96), "#f0ead6"); f = fo("IBMPlexMono-Medium.ttf", 44); [meio(d, (160 + 240 * (i // 8), 214 + 70 * (i % 8)), "07:13", f, "#26262a") for i in range(16)]; meio(d, (280, 822), "sábados e feriados: 07:13", fo("SpecialElite-Regular.ttf", 28), "#7a2a24"); im.save(T + "esc_linha13.jpg", quality=91)
    im = folha(1100, 760, "26382f", forca=9); d = ImageDraw.Draw(im); meio(d, (550, 78), "CARDÁPIO", fo("PatrickHand.ttf", 100), "#f0ede0"); [d.text((90, 170 + 82 * i), t, font=fo("PatrickHand.ttf", 72), fill="#e8e4d4") for i, t in enumerate(("seg   arroz, feijão, carne moída", "ter   arroz, feijão, carne moída", "qua   arroz, feijão, carne moída", "qui   arroz, feijão, carne moída", "sex   arroz, feijão, carne moída"))]; meio(d, (550, 668), "300 porções.  comeu: 1", fo("Caveat.ttf", 88), "#e8c86a"); im.save(T + "esc_cardapio.jpg", quality=91)
    W, H = 900, 1240; im = folha(W, H, "efe9d8"); d = ImageDraw.Draw(im); meio(d, (W / 2, 90), "FOLHA DE TREINO  ·  009", fo("SpecialElite-Regular.ttf", 48), "#26262a"); d.line([(80, 140), (W - 80, 140)], fill="#26262a", width=4); [d.line([(80, 220 + 62 * k), (W - 80 - (k % 3) * 60, 220 + 62 * k)], fill="#6a6a6a", width=12) for k in range(13)]; im.save(T + "esc_treino.jpg", quality=90)


def lambri(n=2048):
    """tábua vertical envernizada, 2 m x 2 m, junta em V a cada 10 cm"""
    y, x = np.mgrid[0:n, 0:n]; k = n // 20; i = x // k; u = (x % k) / k; b = g.random(20)[i % 20]; d_ = g.random(20)[(i + 7) % 20]
    fi = nd.gaussian_filter(g.random((n, n)), (46, 1.1), mode="wrap"); fi = (fi - fi.mean()) / fi.std(); on = nd.gaussian_filter(g.random((n, n)), (150, 9), mode="wrap"); on = (on - on.mean()) / on.std()
    a = (rgb("9c6a40") * (0.80 + 0.34 * b)[..., None] + np.array([10, 2, -6]) * (d_ - 0.5)[..., None] * 2) * (1 + 0.070 * fi + 0.060 * on)[..., None]; v = np.minimum(u, 1 - u) * k; a *= (1 - 0.72 * np.exp(-(v / 2.6) ** 2) - 0.16 * np.exp(-(v / 9.0) ** 2))[..., None]; a += (np.exp(-((v - 7) / 2.4) ** 2) * 13)[..., None]
    im = img(a); d = ImageDraw.Draw(im)
    for _ in range(26): cx, cy = (int(g.integers(0, 20)) + g.uniform(0.3, 0.7)) * k, g.uniform(40, n - 40); [d.ellipse([cx - q, cy - q * 1.7, cx + q, cy + q * 1.7], outline=(92, 56, 32) if q % 4 else (70, 42, 24), width=2) for q in range(3, int(g.integers(8, 15)), 3)]
    im.filter(ImageFilter.GaussianBlur(0.7)).save(T + "esc_lambri.jpg", quality=90)


def caracol(W=2048):
    """caracol de giz no pátio, casas 1 a 15; a do 9 foi esfregada"""
    im = Image.new("L", (W, W), 0); d = ImageDraw.Draw(im); c = W / 2; n = 15; volta = 2.35; f0 = "PatrickHand.ttf"
    def P(t, ex=0.0): a = -PI / 2 + t * volta * TAU; q = 170 + 760 * t + ex; return c + q * math.cos(a), c + q * math.sin(a)
    L_ = 760 / volta; giz(d, [P(t) for t in np.linspace(0, 1, 300)], 13, 238, 2); giz(d, [P(t, -L_) for t in np.linspace(1 / volta, 1 + 0.0, 200)], 13, 60, 1); m = np.zeros((W, W))
    ts = [((k + 0.0) / n) ** 0.72 for k in range(n + 1)]
    for k in range(n):
        if k: giz(d, [P(ts[k], 0), P(ts[k], -min(L_, 170 + 760 * ts[k] - 30))], 12, 235, 2)
        tm = (ts[k] + ts[k + 1]) / 2; q = P(tm, -L_ * 0.50) if tm > 0.16 else P(tm, -78); meio(d, q, str(k + 1), fo(f0, 118 if tm > 0.2 else 84), 240)
        if k == 8: yy, xx = np.mgrid[0:W, 0:W]; m = np.exp(-(((xx - q[0]) / 120) ** 2 + ((yy - q[1]) / 105) ** 2) ** 2)
    giz(d, [P(1.0), P(1.0, -L_)], 13, 238, 2); s_ = np.asarray(im.filter(ImageFilter.GaussianBlur(24))).astype(float); a = np.asarray(im).astype(float); a = a * (1 - 0.86 * m) + s_ * 1.4 * m; a *= passo(ruido(W, W, 2) * 0.55 + g.random((W, W)) * 0.45, 0.24, 0.52)
    o = np.zeros((W, W, 4)); o[..., :3] = (238, 234, 222); o[..., 3] = np.clip(a, 0, 255) * 0.92; img(o).save(T + "esc_caracol.png")


def maquete(n=2048):
    """compensado de maquete (chapas de 2,44 x 1,22 m, riscos de lápis) e a mancha de caneca"""
    y, x = np.mgrid[0:n, 0:n]; fi = nd.gaussian_filter(g.random((n, n)), (1.6, 60), mode="wrap"); fi = (fi - fi.mean()) / fi.std(); on = nd.gaussian_filter(g.random((n, n)), (26, 180), mode="wrap"); on = (on - on.mean()) / on.std(); ch = (y // (n // 2)); a = rgb("c9a878") * (1 + 0.035 * fi + 0.050 * on + np.where(ch == 0, 0.03, -0.04))[..., None]
    for e in (np.minimum(y % (n // 2), n // 2 - 1 - y % (n // 2)), np.minimum((x + ch * (n // 2)) % n, n - 1 - (x + ch * (n // 2)) % n)): a *= (1 - 0.70 * np.exp(-(e / 3.2) ** 2))[..., None]
    im = img(a); d = ImageDraw.Draw(im); [d.ellipse([px_ - 5, py_ - 5, px_ + 5, py_ + 5], fill=(84, 72, 58)) for j in (0, 1) for px_ in range(60, n, 214) for py_ in (j * n // 2 + 34, (j + 1) * n // 2 - 34)]; [d.line([(q[0], q[1]), (q[0] + q[2], q[1] + q[3])], fill=(118, 104, 88), width=3) for q in ((300, 300, 900, 0), (300, 300, 0, 500), (1200, 1300, 560, 420), (1500, 200, 0, 640))]; im.save(T + "esc_compensado.jpg", quality=88)
    m = 1024; y, x = np.mgrid[0:m, 0:m]; dx, dy = x - m / 2, y - m / 2; q = np.hypot(dx, dy) / (m / 2); an = np.arctan2(dy, dx); rr = 0.78 + 0.012 * np.sin(an * 3 + 1); k = np.exp(-((q - rr) / 0.030) ** 2) * (0.55 + 0.45 * np.sin(an + 0.6)) + 0.30 * np.exp(-((q - rr - 0.012) / 0.010) ** 2) + 0.10 * passo(rr - q, 0.0, 0.10) * fbm(m, m, 90, 3); go = sum(np.exp(-(np.hypot(x - cx, y - cy) / s_) ** 4) for cx, cy, s_ in ((930, 610, 22), (965, 660, 12), (900, 700, 9)))
    o = np.zeros((m, m, 4)); o[..., :3] = (78, 44, 22); o[..., 3] = np.clip((k + go * 0.8) * (0.75 + 0.4 * ruido(m, m, 9)), 0, 1) * 220; img(o).save(T + "esc_mancha.png")


ARTE = dict(maquete=maquete, lambri=lambri, caracol=caracol, ceu=ceu, lousas=lousas, desenhos=desenhos, cartazes=cartazes, grafites=grafites, pisos=pisos, pano=pano, sombras=sombras, turma=turma, funcionarios=funcionarios, chamada=chamada, planta=planta, placas=placas)
for k in (sys.argv[1:] or list(ARTE)): ARTE[k](); print("ok", k, flush=True)
