# -*- coding: utf-8 -*-
"""Paineis a oleo da coluna do carrossel (andar 3): cada um e um andar da fita. Partem de capturas limpas do proprio jogo.
  C:/Python312/python.exe tools/fita02/gerar_arte_fliperama2.py [1..7]        Saida: assets/fita02/tex/fli_painel_N.jpg
Capturas: C:/dm-work/f02/vistas_so_pin_<bloco>/ (so.sh <bloco> pin_<bloco> <vista> --sem=vhs,hud,vinheta)"""
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
import numpy as np, os, math, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar_arte_piscinas import rgb, img, passo, ruido, T
TAU = math.tau; B = "C:/dm-work/f02/"
#      origem, centro x, y0, y1, brilho, raspado (x, y, rx, ry) em fração da tela
P = {1: ("vistas_so_pin_a/a_a3_balanco.jpg", 0.47, 0.10, 0.92, 1.0, None), 2: ("vistas_so_pin_b/b_b1_chegada.jpg", 0.485, 0.12, 0.90, 1.5, None), 3: ("vistas_so_pin_c/c_c6_toboaguas.jpg", 0.42, 0.10, 0.80, 1.05, None),
     4: ("vistas_so_pin_e/e_e3_fachada.jpg", 0.165, 0.12, 0.86, 1.35, None), 5: ("vistas_so_pin_g/g_g2_farol.jpg", 0.53, 0.02, 0.98, 1.1, None), 6: ("vistas_so_pin_h/h_h1_saguao.jpg", 0.545, 0.10, 0.86, 1.15, None), 7: ("vistas_so_pin_l/l_l2_campo.jpg", 0.50, 0.40, 0.76, 1.0, (0.5, 0.30, 0.115, 0.095))}


def oleo(n, W=736, H=1200):
    f, cx, y0, y1, br, raspa = P[n]; o = Image.open(B + f).convert("RGB"); w0, h0 = o.size; h = (y1 - y0) * h0; w = h * W / H; x = min(max(cx * w0 - w / 2, 0), w0 - w); im = o.crop((int(x), int(y0 * h0), int(x + w), int(y1 * h0))).resize((W, H), Image.BICUBIC).filter(ImageFilter.GaussianBlur(2.0)); A = np.asarray(im).astype(float)
    m = A.mean() / 255; A = 255 * (A / 255) ** (math.log(0.44) / math.log(max(0.06, min(0.9, m * br ** 0.3)))); gr = A.mean(2, keepdims=True); A = np.clip(gr + (A - gr) * 1.45, 0, 255)
    g = np.random.default_rng(100 + n); cz = nd.gaussian_filter(A.mean(2), 3); gy, gx = np.gradient(cz); an0 = ruido(H, W, 150, 9 + n) * TAU; pin = Image.fromarray(nd.gaussian_filter(A, (4, 4, 0)).astype("uint8")); d = ImageDraw.Draw(pin); rel = Image.new("L", (W, H), 128); rd = ImageDraw.Draw(rel)
    for q, comp, larg in ((4200, 44, 15), (9500, 24, 8), (17000, 13, 4)):                       # da pincelada larga para a fina, seguindo a forma
        for _ in range(q):
            px, py = int(g.uniform(0, W)), int(g.uniform(0, H)); k = math.hypot(gx[py, px], gy[py, px])
            if larg < 6 and k < 0.8 and g.random() < 0.70: continue
            a = math.atan2(gx[py, px], -gy[py, px]) if k > 0.9 else an0[py, px]; c = A[py, px] * (1 + g.normal(0, 0.05)) + g.normal(0, 6, 3); L = comp * g.uniform(0.6, 1.2); s = (px - L / 2 * math.cos(a), py - L / 2 * math.sin(a), px + L / 2 * math.cos(a), py + L / 2 * math.sin(a)); d.line(s, fill=tuple(int(max(0, min(255, t))) for t in c), width=larg); rd.line(s, fill=int(g.uniform(70, 190)), width=larg)
    b = np.asarray(pin).astype(float); hh = nd.gaussian_filter(np.asarray(rel).astype(float), 1.1); b = b + ((np.gradient(hh)[0] + np.gradient(hh)[1]) * 1.0)[..., None]
    if raspa:                                                                                    # alguem raspou a tinta ate a madeira
        yy, xx = np.mgrid[0:H, 0:W]; u, v = (xx / W - raspa[0]) / raspa[2], (yy / H - raspa[1]) / raspa[3]; r = np.hypot(u, v) + (ruido(H, W, 40, 77) - 0.5) * 0.9; mk = Image.new("L", (W, H), 0); md = ImageDraw.Draw(mk)
        for _ in range(230): t = g.uniform(0, TAU); q = g.uniform(0, 0.95) ** 0.6; x0, y0_ = (raspa[0] + math.cos(t) * q * raspa[2]) * W, (raspa[1] + math.sin(t) * q * raspa[3]) * H; L = g.uniform(30, 95); a = g.normal(-1.1, 0.35); md.line([x0 - L / 2 * math.cos(a), y0_ - L / 2 * math.sin(a), x0 + L / 2 * math.cos(a), y0_ + L / 2 * math.sin(a)], fill=255, width=int(g.integers(2, 7)))
        k = np.maximum(np.asarray(mk).astype(float) / 255, passo(1.0 - r, 0.30, 0.42))[..., None]; k = nd.gaussian_filter(k, (0.8, 0.8, 0)); wood = np.array(rgb("9a7650")) * (0.75 + 0.40 * ruido(H, W, 6, 80, 3) * 0.6 + 0.25 * ruido(H, W, 60, 81))[..., None]; b = b * (1 - k) + wood * k
    cr = passo(ruido(H, W, 5, 70 + n, 2) + 0.12 * ruido(H, W, 90, 71), 0.80, 0.86); b = b * (1 - 0.32 * cr[..., None]); yy, xx = np.mgrid[0:H, 0:W]; e = np.minimum(np.minimum(xx, W - xx), np.minimum(yy, H - yy)) / 90.0; b *= (1 - 0.38 * np.exp(-e))[..., None]; b *= np.array([1.03, 0.97, 0.80]); img(b).save(T + "fli_painel_%d.jpg" % n, quality=92)


def escala():
    """revezamento da fantasia (salão de festas). Do dia 3 em diante é sempre a mesma pessoa, e o nome vai encurtando até virar "eu"."""
    from PIL import ImageFont; from gerar_arte_piscinas import R
    F = R + "/assets/fonts/"; fo = lambda n, t: ImageFont.truetype(F + n, t); L, H = 1240, 960; im = Image.new("RGB", (L, H), "#efe3c4"); d = ImageDraw.Draw(im); g = np.random.default_rng(40); NOME = "Nando"
    def meio(x, y, t, f, c): d.text((x, y), t, font=f, fill=c, anchor="mm")
    d.rectangle((0, 0, L, 132), fill="#8a1f34"); meio(L / 2, 56, "REVEZAMENTO DA FANTASIA", fo("LuckiestGuy.ttf", 70), "#fff3d6"); meio(L / 2, 108, "MASCOTE  ·  MARÇO/79", fo("Oswald.ttf", 27), "#f2c14a")
    meio(L / 2, 166, "MÁXIMO 40 MINUTOS POR PESSOA. TROQUE. BEBA ÁGUA. É QUENTE LÁ DENTRO.", fo("IBMPlexMono-Medium.ttf", 24), "#4a2f1e"); x0, y0, cw, ch = 40, 236, 1160 / 7, 132
    for i, t in enumerate(("SEG", "TER", "QUA", "QUI", "SEX", "SÁB", "DOM")): d.rectangle((x0 + i * cw, y0 - 40, x0 + (i + 1) * cw, y0), fill="#d8c596", outline="#7a5a3a", width=2); meio(x0 + (i + 0.5) * cw, y0 - 20, t, fo("Oswald.ttf", 25), "#4a2f1e")
    for k in range(35):
        x, y, dia = x0 + (k % 7) * cw, y0 + (k // 7) * ch, k - 2; d.rectangle((x, y, x + cw, y + ch), outline="#a58a60", width=2)
        if not 1 <= dia <= 31: d.rectangle((x + 2, y + 2, x + cw - 2, y + ch - 2), fill="#e0d2ac"); continue
        d.text((x + 9, y + 5), str(dia), font=fo("Oswald.ttf", 25), fill="#8a1f34")
        t, f, c = ("Nilza", fo("Pacifico.ttf", 34), "#2f6a4a") if dia == 1 else ("Beto", fo("SpecialElite-Regular.ttf", 38), "#7a2a2a") if dia == 2 else (NOME[:max(1, min(5, 5 - (dia - 5) // 2))], fo("Caveat.ttf", 60), "#23305e") if dia <= 14 else ("eu", fo("Caveat.ttf", 62 + (dia - 15) // 3 * 2), "#23305e")
        m = Image.new("L", (int(cw), int(ch) - 26), 0); ImageDraw.Draw(m).text((cw / 2, ch / 2 - 13), t, font=f, fill=int(g.integers(205, 255)), anchor="mm"); m = m.rotate(g.uniform(-5, 5), 3); im.paste(Image.new("RGB", m.size, c), (int(x + g.uniform(-4, 4)), int(y + 24 + g.uniform(-3, 3))), m)
    a = np.asarray(im).astype(float); a *= (1 - 0.15 * ruido(H, L, 60, 41))[..., None]; a += g.normal(0, 4, a.shape[:2])[..., None]
    for q in (L // 3, 2 * L // 3): a[:, q - 1:q + 2] = a[:, q - 1:q + 2] * 0.90 + 18
    a[..., 2] *= 0.92; img(a).save(T.replace("/tex/", "/ui/") + "fli_escala.jpg", quality=91); print("ok escala")


if __name__ == "__main__":
    if "escala" in sys.argv: escala(); sys.exit()
    for n in [int(q) for q in sys.argv[1:]] or list(P): oleo(n); print("ok", n)
