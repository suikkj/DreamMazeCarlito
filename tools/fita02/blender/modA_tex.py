# -*- coding: utf-8 -*-
"""Texturas próprias dos modelos do modA (rótulos, telas, estampas, pétalas, desgaste). Python com numpy, scipy e PIL.
  python modA_tex.py nome [nome...]   |   python modA_tex.py --tudo
Saída no rascunho (MODA_RASCUNHO/tex); o Blender embute cada uma no .glb que a usa."""
import math, os, sys
import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage as nd

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(AQUI)))
FONTES = os.path.join(RAIZ, "assets", "fonts")
S05 = os.path.join(RAIZ, "assets", "fita02", "setor05")
TEX = os.path.join(os.environ.get("MODA_RASCUNHO", "C:/dm-work/f02/ajud/modA"), "tex")
os.makedirs(TEX, exist_ok=True)
_reg = {}


def gera(*nomes):
    def d(fn):
        for n in nomes: _reg[n] = fn
        return fn
    return d


# ------------------------------------------------------------------ ferramentas
def rgb(h):
    h = h.strip("#"); return tuple(int(h[i:i + 2], 16) for i in range(0, len(h), 2))


def ruido(n, beta=1.6, seed=0, m=None, kmin=0, ax=1.0, ay=1.0):
    """Ruído fractal periódico (emenda sem costura), 0..1 com média 0,5. ax/ay esticam."""
    m = m or n; g = np.random.default_rng(seed)
    f = np.fft.fft2(g.normal(size=(m, n)))
    k = np.hypot(np.fft.fftfreq(n)[None] * n * ax, np.fft.fftfreq(m)[:, None] * m * ay); k[0, 0] = 1
    f = f / k ** beta; f[k < kmin] = 0; f[0, 0] = 0
    a = np.real(np.fft.ifft2(f)); return np.clip(0.5 + a / (a.std() * 5), 0, 1)


def grau(a, lo, hi): return np.clip((a - lo) / (hi - lo), 0, 1)


def suave(t): return t * t * (3 - 2 * t)


def riscos(n, qtd, comp, larg=1.0, seed=0, curva=0.2, m=None, dirpref=None):
    """Máscara de riscos finos, periódica."""
    m = m or n; g = np.random.default_rng(seed); s = 2
    im = Image.new("L", (n * s, m * s), 0); d = ImageDraw.Draw(im)
    for _ in range(qtd):
        x, y = g.uniform(0, n), g.uniform(0, m); a = g.uniform(0, math.tau) if dirpref is None else dirpref + g.normal(0, 0.25)
        L = comp * g.uniform(0.2, 1) ** 1.5; q = 8; pts = [(x, y)]; c = g.normal(0, curva) / q
        for i in range(q):
            x += math.cos(a) * L / q; y += math.sin(a) * L / q; a += c; pts.append((x, y))
        v = int(g.uniform(60, 255)); w = max(1, int(round(larg * s * g.uniform(0.5, 1.2))))
        for ox in (-n, 0, n):
            for oy in (-m, 0, m): d.line([((px + ox) * s, (py + oy) * s) for px, py in pts], fill=v, width=w)
    return np.asarray(im.resize((n, m), Image.BOX), float) / 255


def normal(h, forca=2.0, volta=True):
    """Mapa normal (Y para cima) de um relevo 0..1."""
    md = "wrap" if volta else "nearest"
    dx = nd.sobel(h, 1, mode=md) / 8; dy = nd.sobel(h, 0, mode=md) / 8
    v = np.stack([-dx * forca * 10, dy * forca * 10, np.ones_like(h)], -1); v /= np.linalg.norm(v, axis=-1, keepdims=True)
    return v * 0.5 + 0.5


def salva(nome, a, q=92):
    """Matriz 0..1 (h,w,3|4) ou imagem -> .png se tem alfa, .jpg se não."""
    im = a if isinstance(a, Image.Image) else Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8))
    for e in (".png", ".jpg"):
        p = os.path.join(TEX, nome + e)
        if os.path.exists(p): os.remove(p)
    if im.mode in ("RGBA", "LA"): im.save(os.path.join(TEX, nome + ".png"), optimize=True)
    else: im.convert("RGB").save(os.path.join(TEX, nome + ".jpg"), quality=q, subsampling=0)


def fonte(nome, tam):
    return ImageFont.truetype(nome if os.path.isabs(nome) else os.path.join(FONTES, nome), int(tam))


def tinge(a, *paradas):
    """Mapa 0..1 -> cor por paradas (t, 'hex')."""
    t = [p[0] for p in paradas]; c = np.array([rgb(p[1]) for p in paradas], float) / 255
    return np.stack([np.interp(a, t, c[:, k]) for k in range(3)], -1)


def mistura(a, b, m):
    m = np.asarray(m)[..., None]; b = np.array(rgb(b)) / 255 if isinstance(b, str) else b
    return a * (1 - m) + b * m


def arr(im): return np.asarray(im.convert("RGB"), float) / 255


def orm(r, mt=0.0, ao=1.0):
    r = np.asarray(r); return np.stack([np.full_like(r, ao) if np.isscalar(ao) else ao, r, np.full_like(r, mt) if np.isscalar(mt) else mt], -1)


def escreve(d, xy, t, f, cor_, anc="mm", giro=0, im=None, espaco=0):
    """Texto com giro opcional (cola no im)."""
    if not giro:
        d.text(xy, t, font=f, fill=cor_, anchor=anc); return
    w = int(d.textlength(t, font=f) + f.size * 2); k = Image.new("RGBA", (w, int(f.size * 3)), (0, 0, 0, 0))
    ImageDraw.Draw(k).text((w / 2, k.size[1] / 2), t, font=f, fill=cor_, anchor="mm"); k = k.rotate(giro, Image.BICUBIC, expand=True)
    im.paste(k, (int(xy[0] - k.size[0] / 2), int(xy[1] - k.size[1] / 2)), k)


# ------------------------------------------------------------------ desgaste compartilhado
@gera("plastico", "plastico_sujo", "plastico_nor", "plastico_orm")
def plastico():
    n = 512; r1 = riscos(n, 260, 120, 0.8, 1); r2 = riscos(n, 26, 260, 1.6, 2, 0.5); r3 = riscos(n, 900, 26, 0.6, 3)
    nu = ruido(n, 1.5, 4); fi = ruido(n, 0.6, 5); mancha = grau(ruido(n, 1.9, 6), 0.58, 0.8)
    b = 0.93 + (nu - 0.5) * 0.10 + (fi - 0.5) * 0.05
    a = np.repeat(b[..., None], 3, 2)
    a = a * (1 - 0.10 * r1[..., None]) + 0.10 * r3[..., None] * (1 - a)
    a = mistura(a, "8d7f6b", 0.55 * r2); a = mistura(a, "b9ab93", 0.18 * mancha)
    salva("plastico", a)
    s = grau(ruido(n, 1.7, 8), 0.5, 0.78); pt = grau(ruido(n, 0.5, 9), 0.72, 0.85)
    c = mistura(a, "7c6c54", 0.45 * s); c = mistura(c, "4e4335", 0.6 * pt * grau(ruido(n, 1.6, 10), 0.4, 0.7)); c = mistura(c, "6b5a45", 0.5 * r2)
    salva("plastico_sujo", c)
    h = 0.5 + (fi - 0.5) * 0.12 - r1 * 0.25 - r2 * 0.5 - r3 * 0.12
    salva("plastico_nor", normal(h, 0.7))
    salva("plastico_orm", orm(np.clip(0.42 + (nu - 0.5) * 0.35 + r1 * 0.25 + r2 * 0.4 + mancha * 0.15, 0.2, 0.95)))


@gera("metal", "metal_gasto", "metal_nor", "metal_orm")
def metal():
    n = 512; r1 = riscos(n, 420, 150, 0.7, 11, 0.1); r2 = riscos(n, 40, 200, 1.4, 12, 0.4); nu = ruido(n, 1.5, 13); fi = ruido(n, 0.5, 14)
    dedo = grau(ruido(n, 1.8, 15), 0.52, 0.75)
    b = 0.90 + (nu - 0.5) * 0.18 + (fi - 0.5) * 0.06 + r1 * 0.06 - r2 * 0.12; a = np.repeat(b[..., None], 3, 2)
    a = mistura(a, "9a8c78", 0.22 * dedo); salva("metal", a)
    s = grau(ruido(n, 1.6, 16), 0.47, 0.72); pt = grau(ruido(n, 0.7, 17), 0.66, 0.8)
    c = mistura(a, "4a3f33", 0.62 * s); c = mistura(c, "2c241d", 0.75 * pt * s); salva("metal_gasto", c)
    salva("metal_nor", normal(0.5 + (fi - 0.5) * 0.1 - r1 * 0.2 - r2 * 0.5, 0.6))
    salva("metal_orm", orm(np.clip(0.34 + (nu - 0.5) * 0.4 + dedo * 0.14 + r1 * 0.18 + r2 * 0.3, 0.12, 0.95), 1.0))


@gera("corda", "corda_nor")
def corda():
    """u em volta (3 cordões), v ao longo (1 repetição = 1 passo de cordão)."""
    n = 256; v, u = np.mgrid[0:n, 0:n] / n
    x = (u * 3 + v * 3) % 1; h = np.sqrt(np.clip(1 - (2 * x - 1) ** 2, 0, 1))
    g = np.random.default_rng(3); fi = nd.gaussian_filter1d(g.normal(size=(n, n)), 9, axis=0, mode="wrap")
    yy, xx = np.mgrid[0:n, 0:n]; s = np.zeros((n, n))
    for i in range(n): s[i] = np.roll(fi[i % n], int(-i * 0.42))     # fibras correm quase ao longo do cordão
    s = (s - s.min()) / np.ptp(s); k = 0.45 + 0.55 * h; nu = ruido(n, 1.4, 5)
    b = np.clip(k * (0.74 + 0.36 * s) * (0.9 + 0.2 * nu), 0, 1); a = b[..., None] * np.array([1.0, 0.985, 0.955]); salva("corda", a)
    salva("corda_nor", normal(h * 0.85 + s * 0.22, 2.2))


@gera("barro", "barro_nor")
def barro():
    n = 512; a = ruido(n, 1.5, 21); f = ruido(n, 0.7, 22); s = grau(ruido(n, 1.7, 23), 0.5, 0.75); pt = grau(ruido(n, 0.25, 24), 0.8, 0.95)
    c = tinge(a, (0, "a8573a"), (0.5, "bd6b48"), (1, "cf8560")); c = c * (0.93 + 0.14 * f[..., None])
    c = mistura(c, "dcc7b2", 0.55 * s * grau(f, 0.35, 0.7)); c = mistura(c, "7c3d28", 0.5 * pt); salva("barro", c)
    salva("barro_nor", normal(0.5 + 0.25 * (f - 0.5) + 0.2 * (a - 0.5) - 0.3 * pt, 1.4))


if __name__ == "__main__":
    alvo = sys.argv[1:]
    if "--tudo" in alvo: alvo = list(_reg)
    feitos = set()
    for x in alvo:
        fn = _reg.get(x)
        if fn is None: sys.exit("textura desconhecida: " + x)
        if fn not in feitos: fn(); feitos.add(fn)
