# -*- coding: utf-8 -*-
"""Arte da Praia (andar 10).  Saida: assets/fita02/tex/pra_*.jpg|png
  C:/Python312/python.exe tools/fita02/gerar_arte_praia.py [nomes]"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageOps
from scipy import ndimage as nd
import numpy as np, os, math, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"; S5 = R + "/assets/fita02/setor05/"
g = np.random.default_rng(10); PI, TAU = math.pi, math.tau
def fo(n, t): return ImageFont.truetype(F + n, int(t))
def img(a): return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def passo(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def meio(d, xy, t, f, c, **k): d.multiline_text(xy, t, font=f, fill=c, anchor="mm", align="center", **k)
def cabe(t, fonte, larg, alt): w = fo(fonte, alt).getlength(t); return fo(fonte, alt * min(1, larg / w))
def rampa(x, p, *cs): return np.stack([np.interp(x, p, [c[k] for c in cs]) for k in range(3)], -1)


def onda(h, w, nu, nv, s, o=5, k=0.5):
    """fbm periodico em x. nu, nv = celulas na largura e na altura; -1..1"""
    out = np.zeros((h, w), np.float32); tot = 0
    for i in range(o):
        cu, cv = nu << i, nv << i; q = np.random.default_rng(s + i).random((cv + 3, cu)).astype(np.float32); yy, xx = np.arange(h) / h * cv, np.arange(w) / w * cu
        y0, x0 = yy.astype(int), xx.astype(int); fy, fx = yy - y0, xx - x0; fy, fx = (fy * fy * (3 - 2 * fy))[:, None], (fx * fx * (3 - 2 * fx))[None]; x1 = (x0 + 1) % cu; x0 = x0 % cu
        out += ((q[y0][:, x0] * (1 - fx) + q[y0][:, x1] * fx) * (1 - fy) + (q[y0 + 1][:, x0] * (1 - fx) + q[y0 + 1][:, x1] * fx) * fy) * k ** i; tot += k ** i
    return out / tot * 2 - 1


def pinceladas(a, w, h, var, s, forca=1.0):
    """troca cada pixel pela cor do centro da pincelada (elipse w x h) mais proxima"""
    H, W = a.shape[:2]; q = np.random.default_rng(s); nx, ny = W // w, H // h + 2; jx, jy = q.random((ny, nx)), q.random((ny, nx)); tom = q.normal(0, var, (ny, nx)); yy, xx = np.arange(H)[:, None] / h, np.arange(W)[None] / (W / nx); cy, cx = yy.astype(int), xx.astype(int); best = np.full((H, W), 9e9, np.float32); iy, ix = np.zeros((H, W), np.int32), np.zeros((H, W), np.int32)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            gy, gx = np.clip(cy + dy, 0, ny - 1), (cx + dx) % nx; d = ((cx + dx + jx[gy, gx] - xx) ** 2 + (cy + dy + jy[gy, gx] - yy) ** 2).astype(np.float32); m = d < best; best = np.where(m, d, best); iy = np.where(m, gy, iy); ix = np.where(m, gx, ix)
    py = np.clip(((iy + jy[iy, ix]) * h).astype(int), 0, H - 1); px = ((ix + jx[iy, ix]) * (W / nx)).astype(int) % W
    return a * (1 - forca) + (a[py, px] * (1 + tom[iy, ix])[..., None]) * forca


# ------------------------------------------------------------------ ciclorama: u = azimute (0 leste, .25 sul/mar, .5 oeste, .75 norte), v = -3 a 90 graus
def ceu(W=8192, H=2048):
    el = 90 - (np.arange(H) + 0.5) / H * 93; el = el[:, None] * np.ones((1, W)); az = (np.arange(W) + 0.5) / W * 360; az = az[None] * np.ones((H, 1)); da = lambda c: np.abs((az - c + 180) % 360 - 180)
    lua = np.exp(-(da(88) / 46) ** 2); a = rampa(np.clip(el, 0, 90), [0, 5, 13, 26, 48, 90], (66, 98, 112), (38, 70, 96), (22, 46, 78), (12, 27, 56), (7, 16, 38), (4, 9, 24)); a += lua[..., None] * np.exp(-(el / 15) ** 2)[..., None] * np.array([74, 80, 62]); a += (np.exp(-(da(268) / 60) ** 2) * np.exp(-(el / 11) ** 2))[..., None] * np.array([34, 12, 22])
    # nuvens: bancos deitados perto do horizonte e fiapos no alto, com luz do lado da lua
    dob = onda(H, W, 14, 9, 70, 4) * 0.5; dens = onda(H, W, 26, 34, 11, 6) + 0.55 * onda(H, W, 9, 15, 31, 3); alt_ = np.exp(-((el - 9 - 5 * dob) / 6.5) ** 2) * 1.0 + np.exp(-((el - 26 - 9 * dob) / 7) ** 2) * 0.62 + np.exp(-((el - 50) / 13) ** 2) * 0.26
    c = passo(dens + 0.66 * alt_, 0.40, 0.84); cs = nd.gaussian_filter(c, (3, 4), mode=("nearest", "wrap")); rol = lambda m, k: np.roll(m, k, 1); lado = np.where(((az - 88 + 180) % 360 - 180) > 0, 1, -1); luz = np.where(lado > 0, cs - rol(cs, 22), cs - rol(cs, -22)); luz = luz + (cs - np.roll(cs, -10, 0)) * -0.5; bril = np.clip(0.42 + 1.5 * luz, 0, 1.3) * (0.40 + 0.75 * np.exp(-(da(88) / 85) ** 2))
    cor = rampa(bril, [0, 0.45, 0.9, 1.3], (16, 28, 50), (52, 78, 104), (142, 164, 168), (226, 226, 200)); a = a * (1 - 0.88 * c[..., None]) + cor * 0.88 * c[..., None]
    # clarao em volta da lua (o disco de verdade fica pendurado na frente)
    dl = np.hypot(da(88) * np.cos(np.radians(el)), el - 17.5); a += (np.exp(-(dl / 7.5) ** 1.3) * 62)[..., None] * np.array([1, 0.98, 0.80])
    # mar pintado e a trilha da lua
    mar = el < 0; t = onda(H, W, 180, 260, 91, 3); b = rampa(-el, [0, 1, 3], (44, 78, 92), (20, 46, 66), (10, 26, 44)) * (1 + 0.30 * t[..., None]); br = np.exp(-(da(88) / 4.6) ** 2) * passo(onda(H, W, 300, 420, 95, 2), -0.05, 0.35); b = b + br[..., None] * np.array([150, 156, 130]); a = np.where(mar[..., None], b, a); a *= (1 - 0.35 * np.exp(-(el / 0.18) ** 2))[..., None]
    # morros do lado de tras
    pe = 2.2 + 2.6 * onda(1, W, 11, 1, 44, 5)[0] + 1.4 * onda(1, W, 40, 1, 48, 3)[0]; n_ = np.clip(1 - da(270)[0] / 86, 0, 1); mo = el < (pe * passo(n_, 0.0, 0.30))[None]; a = np.where((mo & ~mar)[..., None], np.array([12, 20, 32]) + 10 * onda(H, W, 60, 90, 66, 3)[..., None], a)
    a = pinceladas(a, 34, 11, 0.055, 1); a = pinceladas(a, 17, 6, 0.060, 2, 0.62)
    # estrelas: respingo de pincel, com as grandes riscadas em cruz
    im = Image.new("L", (W, H), 0); d = ImageDraw.Draw(im); q = np.random.default_rng(5)
    for i in range(1500):
        x, e = q.uniform(0, W), math.degrees(math.asin(q.uniform(0.17, 1))); y = (90 - e) / 93 * H; k = 1 / max(0.12, math.cos(math.radians(e))); rr = 0.9 + 2.0 * q.random() ** 5; d.ellipse([x - rr * k, y - rr, x + rr * k, y + rr], fill=int(q.uniform(70, 255)))
        if rr > 2.35: [d.line([x - u * k, y - v, x + u * k, y + v], fill=200, width=2) for u, v in ((9, 0), (0, 9))]
    es = np.asarray(im).astype(float)[..., None] / 255 * (1 - 0.95 * c[..., None]); a = a * (1 - es) + np.array([236, 236, 214]) * es
    # emendas das chapas, pregos e marca de rolo
    ps = W // 56; ux = np.arange(W) % ps; em = np.exp(-(np.minimum(ux, ps - ux) / 1.3) ** 2); a *= (1 - 0.40 * em)[None, :, None]; lado_ = np.exp(-((ux - 5) / 2.0) ** 2); a *= (1 + 0.10 * lado_)[None, :, None]; a *= (1 + 0.035 * g.normal(0, 1, W // ps + 1)[np.arange(W) // ps])[None, :, None]
    for e in (9.2, 27.0): y = int((90 - e) / 93 * H); a[y - 1:y + 2] *= 0.72
    # o trecho que o pintor nao terminou: fundo branco, quadriculado a lapis, amostras de tinta e escorridos
    dx = ((az - 166 + 180) % 360 - 180) / 9.5; dy = (el - 4.5) / 9.5; fo_ = np.hypot(dx, dy) + 0.34 * onda(H, W, 90, 60, 81, 4); m = passo(fo_, 1.06, 0.94); lis = passo(onda(H, W, 34, 300, 83, 2), -0.1, 0.25) * passo(fo_, 1.35, 0.92); m = np.maximum(m, lis * 0.92); pr = np.array([196, 190, 174]) * (1 + 0.05 * onda(H, W, 200, 200, 85, 3))[..., None]
    qx, qy = (az * W / 360) % 48, (np.arange(H)[:, None] * np.ones((1, W))) % 48; lap = np.maximum(np.exp(-(np.minimum(qx, 48 - qx) / 0.9) ** 2), np.exp(-(np.minimum(qy, 48 - qy) / 0.9) ** 2)); pr = pr * (1 - 0.36 * lap[..., None]); a = a * (1 - m[..., None]) + pr * m[..., None]; f = img(a); d = ImageDraw.Draw(f); X = lambda z_: z_ / 360 * W; Y = lambda e: (90 - e) / 93 * H
    for i, h in enumerate(("0c1b38", "16304e", "264a62", "42627a", "8ea4a8", "e2e0c8")): x, y = X(161.5) + i * 40, Y(2.2); d.rectangle([x, y - 26, x + 34, y], fill=tuple(int(v) for v in rgb(h))); [d.line([x + 6 + 9 * j, y, x + 6 + 9 * j, y + 6 + 26 * ((i * 7 + j * 5) % 5) / 5], fill=tuple(int(v) for v in rgb(h)), width=3) for j in range(3)]
    d.arc([X(165), Y(11), X(171), Y(4)], 180, 330, fill=(96, 92, 90), width=3); d.arc([X(168), Y(9.5), X(175), Y(3)], 190, 350, fill=(96, 92, 90), width=3); d.text((X(163.2), Y(7.6)), "NUVEM AQUI", font=fo("PatrickHand.ttf", 30), fill=(92, 88, 86)); f.save(T + "pra_ceu.jpg", quality=91)


# ------------------------------------------------------------------ onda de compensado (recorte com alfa), 8 m x 2 m por repeticao
def bez(a, b, c, n=26): t = np.linspace(0, 1, n)[:, None]; a, b, c = map(np.array, (a, b, c)); return (1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c


def ondas(W=2048, H=512):
    for n, s, k in ((1, 3, 2), (2, 9, 3)):
        q = np.random.default_rng(s); w = W / k; m2 = Image.new("L", (W * 2, H * 2), 0); e2 = Image.new("L", (W * 2, H * 2), 0); dm, de = ImageDraw.Draw(m2), ImageDraw.Draw(e2)
        for i in range(k):
            am = 1 - 0.10 * q.random(); P = np.vstack([bez((0, .25), (.46, .27), (.66, .93 * am)), bez((.66, .93 * am), (.80, 1.09 * am), (1.00, .60)), bez((1.00, .60), (.95, .80 * am), (.86, .77 * am)), bez((.86, .77 * am), (.70, .72 * am), (.75, .47)), bez((.75, .47), (.80, .25), (1.06, .25)), [(1.06, -.1), (0, -.1)]]); bol = []
            for t in np.linspace(0.30, 1, 17): c = bez((.66, .93 * am), (.80, 1.09 * am), (1.00, .60), 101)[int(t * 100)]; bol.append((c[0] * w + q.normal(0, 5), c[1] * H + q.normal(0, 5), q.uniform(7, 19)))
            for t in np.linspace(0, 1, 9): c = bez((1.00, .60), (.95, .80 * am), (.86, .77 * am), 101)[int(t * 100)]; bol.append((c[0] * w + q.normal(0, 4), c[1] * H - q.uniform(0, 9), q.uniform(5, 13)))
            for o in (-W, 0, W):
                f = lambda x, y: ((x + i * w + o) * 2, (H - y) * 2); dm.polygon([f(x * w, y * H) for x, y in P], fill=255)
                for x, y, r_ in bol: a, b = f(x, y); [d.ellipse([a - r_ * 2, b - r_ * 2, a + r_ * 2, b + r_ * 2], fill=255) for d in (dm, de)]
        alfa = np.asarray(m2.resize((W, H), 3)).astype(float) / 255; esp0 = np.asarray(e2.resize((W, H), 3)).astype(float) / 255; tri = np.tile(alfa > 0.5, (1, 3)); tri = np.vstack([tri, np.ones((60, W * 3), bool)]); d = nd.distance_transform_edt(tri)[:H, W:2 * W]; y = 1 - np.arange(H)[:, None] / H; nz = onda(H, W, 24, 8, s, 4)
        a = rampa(np.clip(d / H, 0, 0.6), [0, 0.05, 0.16, 0.34, 0.6], (96, 158, 170), (52, 116, 146), (26, 74, 116), (14, 44, 84), (10, 28, 58)); lin = np.sin(d * 0.235 + 1.6 * nz); a += (np.clip(lin, 0, 1) ** 4 * 58 * np.exp(-d / 120))[..., None] * np.array([0.85, 1.05, 1.0]); a *= (0.72 + 0.42 * passo(y, 0.15, 0.85))[..., None]; a = pinceladas(a, 22, 8, 0.07, s, 0.7)
        cr = passo(y, 0.40, 0.80); ren = onda(H, W, 70, 26, s + 5, 3); esp = np.maximum(esp0, passo(d - 5 - 16 * cr - 13 * cr * ren - 4 * ren, 2.0, -2.0)); esp = np.maximum(esp, passo(onda(H, W, 120, 40, s + 8, 2), 0.42, 0.55) * passo(d, 60 * 1.0, 20) * cr); som = nd.gaussian_filter(esp, 5, mode=("nearest", "wrap")); a *= (1 - 0.35 * np.clip(som - esp, 0, 1))[..., None]; br = np.array([226, 232, 220]) * (0.93 + 0.09 * onda(H, W, 160, 60, s + 11, 2))[..., None]; a = a * (1 - esp[..., None]) + br * esp[..., None]
        ps = W / 7; ux = np.arange(W) % ps; em = np.minimum(ux, ps - ux) < 1.6; a *= (1 - 0.45 * em)[None, :, None]; im = img(a); dd = ImageDraw.Draw(im); [dd.ellipse([j * ps + sx - 2, yy - 2, j * ps + sx + 2, yy + 2], fill=(70, 74, 78)) for j in range(8) for sx in (-9, 9) for yy in range(150, H, 74)]
        o = np.zeros((H, W, 4)); o[..., :3] = np.asarray(im); o[..., 3] = alfa * 255; img(o).save(T + "pra_onda_%d.png" % n)


def mao(n=512):
    """a mão dela arrastada na tinta fresca do horizonte: cinco dedos puxados para baixo, com a chapa aparecendo"""
    im = Image.new("L", (n, n), 0); d = ImageDraw.Draw(im); q = np.random.default_rng(3)
    for x, y0, y1, w in ((120, 150, 400, 27), (188, 84, 452, 31), (254, 62, 476, 33), (320, 92, 440, 30), (404, 216, 372, 30)): dx = q.normal(0, 7); [d.ellipse([x + dx * t - w / 2, y0 + (y1 - y0) * t - w / 2, x + dx * t + w / 2, y0 + (y1 - y0) * t + w / 2], fill=int(255 * (1 - 0.75 * t ** 1.6))) for t in np.linspace(0, 1, 160)]
    d.ellipse([150, 250, 350, 420], fill=190); a = np.asarray(im.filter(ImageFilter.GaussianBlur(4))).astype(float) / 255; cer = onda(n, n, 70, 5, 5, 3); a = np.clip(a * (0.72 + 0.75 * cer), 0, 1); b = nd.gaussian_filter(a, 6); aro = np.clip(b * 1.5 - a, 0, 1) * (a < 0.3); o = np.zeros((n, n, 4)); m = (aro * 0.9 > a)[..., None]; o[..., :3] = np.where(m, np.array([12, 26, 42]), np.array([176, 166, 142]) * (0.9 + 0.14 * onda(n, n, 40, 40, 8, 3))[..., None]); o[..., 3] = np.clip(np.maximum(a * 0.95, aro * 0.55), 0, 1) * 255; img(o).save(T + "pra_mao.png")


# ------------------------------------------------------------------ calcadao: onda de pedra portuguesa, 4 m x 4 m
def calcada(n=2048):
    c = 30; m = n // c; c = n / m; y, x = np.mgrid[0:n, 0:n]; jx, jy = g.uniform(0.18, 0.82, (m, m)), g.uniform(0.18, 0.82, (m, m)); cy, cx = (y / c).astype(int), (x / c).astype(int); b1 = np.full((n, n), 9.0); b2 = b1.copy(); iy, ix = np.zeros((n, n), int), np.zeros((n, n), int)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            gy, gx = (cy + dy) % m, (cx + dx) % m; ex, ey = np.abs(cx + dx + jx[gy, gx] - x / c), np.abs(cy + dy + jy[gy, gx] - y / c); d = 0.55 * np.maximum(ex, ey) + 0.45 * np.hypot(ex, ey); k = d < b1; b2 = np.where(k, b1, np.minimum(b2, d)); b1 = np.where(k, d, b1); iy, ix = np.where(k, gy, iy), np.where(k, gx, ix)
    px, py = (ix + jx[iy, ix]) / m, (iy + jy[iy, ix]) / m; pr = np.sin(TAU * (py * 2 + 0.34 * np.sin(TAU * px))) > 0; t = g.normal(0, 1, (m, m))[iy, ix]; t2 = g.random((m, m))[iy, ix]; br, es = np.array([190, 180, 158]), np.array([44, 44, 48]); a = np.where(pr[..., None], br * (1 + 0.075 * t[..., None]) + np.array([8, 0, -12]) * (t2[..., None] - 0.5) * 2, es * (1 + 0.20 * t[..., None]))
    ju = passo(b2 - b1, 0.02, 0.13); fi = nd.gaussian_filter(g.normal(0, 1, (n, n)), 1.2, mode="wrap") * 3; a = a * (1 + 0.035 * fi[..., None]) * (0.34 + 0.66 * ju[..., None]) + np.array([70, 62, 48]) * (1 - ju[..., None]) * 0.45; mancha = onda(n, n, 4, 4, 5, 4)
    a *= (1 - 0.13 * passo(mancha, 0.05, 0.5))[..., None]; fal = (t2 > 0.992); a = np.where(fal[..., None], np.array([92, 82, 64]) * (1 + 0.05 * fi[..., None]), a); img(a).save(T + "pra_calcada.jpg", quality=92)
    h = ju * (0.8 + 0.25 * t) * (1 - 0.8 * fal) + 0.05 * fi; h = nd.gaussian_filter(h, 1.0, mode="wrap"); dx, dy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 1.6, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 1.6; nn = np.stack([-dx, dy, np.ones_like(h)], -1); nn /= np.linalg.norm(nn, axis=-1, keepdims=True); img((nn * 0.5 + 0.5) * 255).save(T + "pra_calcada_n.png")


def lua(n=1024):
    y, x = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1; r = np.hypot(x, y); q = onda(n, n, 5, 5, 3, 6); a = np.array([238, 232, 204]) * (1 + 0.10 * q[..., None]); mar = passo(onda(n, n, 3, 3, 21, 4) + 0.35 * np.exp(-((x + 0.25) ** 2 + (y + 0.25) ** 2) / 0.12), 0.10, 0.34); a = a * (1 - 0.30 * mar[..., None]); d_ = np.random.default_rng(8)
    for _ in range(46): cx, cy, c = d_.uniform(-0.85, 0.85), d_.uniform(-0.85, 0.85), 0.02 + 0.10 * d_.random() ** 3; e = np.hypot(x - cx, y - cy) / c; a *= (1 - 0.20 * np.exp(-((e - 0.85) / 0.18) ** 2) * (1 + 0.8 * ((x - cx) + (y - cy)) / c / 2).clip(0, 2) + 0.10 * np.exp(-(e / 0.7) ** 4))[..., None]
    a = pinceladas(a, 26, 12, 0.05, 4, 0.7); a *= (1 - 0.35 * passo(r, 0.86, 1.0))[..., None]; a *= (1 - 0.5 * np.exp(-((np.abs(x) - 0.0) / 0.0025) ** 2))[..., None]; o = np.zeros((n, n, 4)); o[..., :3] = a; o[..., 3] = passo(r, 0.997, 0.99) * 255; img(o).save(T + "pra_lua.png")


# ------------------------------------------------------------------ RAM-507 no vidro (so o risco) e a copia lida por fora
def risco():
    b = Image.open(S5 + "507/RAM-507_garrancho.png").convert("L"); a = np.asarray(b).astype(float); f = nd.gaussian_filter(a, 38); k = np.clip((f - nd.gaussian_filter(a, 0.8) - 16) / 46, 0, 1); o = np.zeros(a.shape + (4,)); o[..., :3] = (232, 236, 226); o[..., 3] = k * 240; img(o).resize((1400, 1400), 3).save(T + "pra_risco.png"); ImageOps.mirror(Image.open(S5 + "507/RAM-507_garrancho.png").convert("RGB")).resize((1200, 1200), 3).save(T + "pra_garrancho_fora.jpg", quality=90)
    n = 1024; q = onda(n, n, 7, 7, 61, 6); cr = np.abs(onda(n, n, 22, 22, 71, 4)); a = np.array([214, 214, 206]) * (0.86 + 0.16 * q[..., None] - 0.25 * passo(cr, 0.05, 0.0)[..., None]); y, x = (np.mgrid[0:n, 0:n] + 0.5) / n * 2 - 1; e = np.maximum(np.abs(x), np.abs(y)); o = np.zeros((n, n, 4)); o[..., :3] = a; o[..., 3] = passo(0.62 + 0.55 * q - 0.75 * passo(e, 0.62, 1.05), 0.10, 0.34) * 246; img(o).save(T + "pra_sal.png")


# ------------------------------------------------------------------ RAM-508 deitada, com alfa e quina iluminada (janela de encaixe)
def lascas():
    for i in range(1, 9):
        a = np.asarray(Image.open(S5 + "508/RAM-508_lasca_%d.jpg" % i).convert("RGB")).astype(float); m = nd.binary_opening(nd.binary_closing(np.pad(a.max(-1) > 60, 12), iterations=6)[12:-12, 12:-12], iterations=2); rot, k = nd.label(m); m = rot == 1 + np.argmax(nd.sum(m, rot, range(1, k + 1))); m = nd.binary_fill_holes(m); a[~m] = np.median(a[m], 0)
        ys, xs = np.where(m); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1; a, m = a[y0:y1, x0:x1], m[y0:y1, x0:x1]; s = nd.gaussian_filter(m.astype(float), 0.8); b = nd.gaussian_filter(np.pad(m, 12).astype(float), 5)[12:-12, 12:-12]; gy, gx = np.gradient(b); a = a * np.array([1.06, 1.0, 0.92]) * (1 - np.clip((gx * 0.6 + gy) * -1, -0.09, 0.09)[..., None] * 5.0); o = np.dstack([a, np.clip(s * 1.6 - 0.3, 0, 1) * 255])
        img(o).transpose(Image.ROTATE_90).save(T + "pra_lasca_%d.png" % i); print(i, "pedra", (x1 - x0, y1 - y0))


def pegada(n=256):
    im = Image.new("L", (n, n), 0); d = ImageDraw.Draw(im); d.ellipse([88, 14, 170, 132], fill=255); d.polygon([(96, 84), (164, 84), (154, 176), (106, 176)], fill=255); d.ellipse([100, 156, 158, 240], fill=255); a = np.asarray(im.filter(ImageFilter.GaussianBlur(3))).astype(float) / 255; y = np.arange(n)[:, None]; tr = (np.sin(y / 256 * TAU * 11) > -0.1) * 0.5 + 0.5; b = nd.gaussian_filter(a, 9); aro = np.clip(b * 1.6 - a, 0, 1) * (a < 0.4); o = np.zeros((n, n, 4)); o[..., :3] = np.where((a > 0.35)[..., None], (38, 30, 20), (236, 220, 188)); o[..., 3] = np.clip(a * 0.62 * tr + aro * 0.34, 0, 1) * 255; img(o).save(T + "pra_pegada.png")


# ------------------------------------------------------------------ placas
def suja(im, s, k=0.12): a = np.asarray(im.convert("RGB")).astype(float); h, w = a.shape[:2]; a *= (1 - k * passo(onda(h, w, 5, 4, s, 5), -0.05, 0.5))[..., None]; e = np.minimum(np.minimum(np.arange(w)[None], w - 1 - np.arange(w)[None]), np.minimum(np.arange(h)[:, None], h - 1 - np.arange(h)[:, None])); fer = passo(e + 24 * onda(h, w, 14, 12, s + 9, 4), 14, 2); return img(a * (1 - 0.75 * fer[..., None]) + np.array([96, 52, 28]) * 0.75 * fer[..., None])


def placas():
    im = Image.new("RGB", (1024, 1400), (232, 224, 200)); d = ImageDraw.Draw(im); d.rectangle([0, 0, 1024, 250], fill=(168, 44, 34)); meio(d, (512, 128), "QUIOSQUE DO MAR", cabe("QUIOSQUE DO MAR", "Oswald.ttf", 940, 130), (244, 236, 212)); y = 330
    for a_, b_ in (("ÁGUA DE COCO", "6"), ("PASTEL DE VENTO", "4"), ("MILHO COZIDO", "5"), ("CALDO DE CANA", "7"), ("PICOLÉ DE SAL", "2"), ("CADEIRA (DIA)", "8"), ("CADEIRA (NOITE)", "—")): d.text((70, y), a_, font=fo("Oswald.ttf", 78), fill=(34, 40, 52)); d.text((950, y), b_, font=fo("Oswald.ttf", 78), fill=(168, 44, 34), anchor="ra"); [d.ellipse([x, y + 74, x + 6, y + 80], fill=(120, 112, 96)) for x in range(int(90 + fo("Oswald.ttf", 78).getlength(a_)), 860, 22)]; y += 128
    d.line([60, 1246, 964, 1246], fill=(34, 40, 52), width=5); meio(d, (512, 1312), "ONDA É GRÁTIS. NÃO DEVOLVEMOS O MAR.", cabe("ONDA É GRÁTIS. NÃO DEVOLVEMOS O MAR.", "Oswald.ttf", 890, 56), (34, 40, 52)); suja(im, 3).save(T + "pra_cardapio.jpg", quality=90)
    im = Image.new("RGB", (1024, 1024), (236, 230, 212)); d = ImageDraw.Draw(im); d.rectangle([24, 24, 1000, 1000], outline=(176, 30, 28), width=26); d.ellipse([292, 110, 732, 550], outline=(176, 30, 28), width=46); d.ellipse([560, 230, 624, 294], fill=(26, 34, 46)); d.line([(392, 372), (520, 300), (590, 372)], fill=(26, 34, 46), width=40, joint="curve"); [d.arc([330 + 90 * k, 400, 430 + 90 * k, 460], 0, 180, fill=(26, 34, 46), width=16) for k in range(4)]; d.line([358, 176, 666, 484], fill=(176, 30, 28), width=46); meio(d, (512, 684), "PROIBIDO NADAR", cabe("PROIBIDO NADAR", "Oswald.ttf", 860, 150), (26, 34, 46)); meio(d, (512, 846), "TINTA FRESCA", cabe("TINTA FRESCA", "Oswald.ttf", 860, 170), (176, 30, 28)); suja(im, 5).save(T + "pra_proibido.jpg", quality=90)
    im = Image.new("RGB", (1400, 700), (30, 66, 88)); d = ImageDraw.Draw(im); d.rectangle([26, 26, 1374, 674], outline=(228, 222, 200), width=10); meio(d, (700, 150), "CONDIÇÕES DO MAR", cabe("CONDIÇÕES DO MAR", "Oswald.ttf", 1200, 130), (228, 222, 200)); [(d.text((90, 270 + 116 * i), a_, font=fo("Oswald.ttf", 78), fill=(150, 186, 190)), d.text((1310, 270 + 116 * i), b_, font=fo("PatrickHand.ttf", 92), fill=(240, 236, 220), anchor="ra")) for i, (a_, b_) in enumerate((("ONDAS", "fita 3, lado B"), ("MARÉ", "parada desde ontem"), ("VENTO", "ligado às 19h")))]; suja(im, 8).save(T + "pra_condicoes.jpg", quality=90)
    im = Image.new("RGB", (1200, 420), (232, 224, 200)); d = ImageDraw.Draw(im); meio(d, (600, 150), "FIM DA ORLA", cabe("FIM DA ORLA", "Oswald.ttf", 1080, 200), (168, 44, 34)); meio(d, (600, 320), "O RESTO É PINTURA", cabe("O RESTO É PINTURA", "Oswald.ttf", 1000, 110), (34, 40, 52)); suja(im, 9).save(T + "pra_fim.jpg", quality=90)


ARTE = dict(ceu=ceu, ondas=ondas, calcada=calcada, lua=lua, risco=risco, lascas=lascas, pegada=pegada, placas=placas, mao=mao)
if __name__ == "__main__":
    for k in (sys.argv[1:] or list(ARTE)): ARTE[k](); print("ok", k, flush=True)
