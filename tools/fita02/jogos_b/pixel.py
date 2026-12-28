"""Caixa de ferramentas da pixel art dos jogos Invasão, Encaixe e Quebra-Céu.
Tudo em matriz RGBA de 8 bits (altura, largura, 4), alfa só 0 ou 255. Cor sempre de paleta fechada."""
import json, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
SAIDA = os.path.join(RAIZ, "assets", "fita02", "jogos")
FONTE = os.path.join(RAIZ, "assets", "fonts", "PressStart2P.ttf")
IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=0
compress/high_quality=false
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=false
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""


def cor(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)] + [255], np.uint8)


def vazio(w, h, c=None):
    a = np.zeros((h, w, 4), np.uint8)
    if c is not None: a[:] = cor(c)
    return a


def sprite(txt, pal):
    """Desenho em letras: uma linha por linha, '.' = vazio."""
    ls = [l for l in txt.strip("\n").split("\n")]
    w = max(map(len, ls))
    a = vazio(w, len(ls))
    for y, l in enumerate(ls):
        for x, c in enumerate(l):
            if c not in ". ": a[y, x] = cor(pal[c])
    return a


def cola(dst, src, x, y):
    """Põe src sobre dst (com recorte). Devolve dst."""
    h, w = src.shape[:2]; H, W = dst.shape[:2]
    x0, y0, x1, y1 = max(0, x), max(0, y), min(W, x + w), min(H, y + h)
    if x1 <= x0 or y1 <= y0: return dst
    s = src[y0 - y:y1 - y, x0 - x:x1 - x]; m = s[..., 3] > 0
    dst[y0:y1, x0:x1][m] = s[m]
    return dst


def contorno(a, c, quina=False):
    """Aumenta 1 px de cada lado e fecha a silhueta com a cor c."""
    h, w = a.shape[:2]; o = vazio(w + 2, h + 2); o[1:-1, 1:-1] = a
    m = o[..., 3] > 0; v = np.zeros_like(m)
    v[1:] |= m[:-1]; v[:-1] |= m[1:]; v[:, 1:] |= m[:, :-1]; v[:, :-1] |= m[:, 1:]
    if quina:
        v[1:, 1:] |= m[:-1, :-1]; v[:-1, :-1] |= m[1:, 1:]; v[1:, :-1] |= m[:-1, 1:]; v[:-1, 1:] |= m[1:, :-1]
    o[v & ~m] = cor(c)
    return o


def espelha(a): return a[:, ::-1].copy()
def gira(a, k=1): return np.rot90(a, -k).copy()          # k quartos de volta no sentido do relógio
def amplia(a, k): return a.repeat(k, 0).repeat(k, 1)


def bayer(w, h, n=4):
    m = np.array([[0]])
    while m.shape[0] < n: m = np.block([[4 * m, 4 * m + 2], [4 * m + 3, 4 * m + 1]])
    m = (m + 0.5) / m.size
    return np.tile(m, (h // n + 1, w // n + 1))[:h, :w]


def rampa(v, cores, mistura=1.0, n=4):
    """Valor 0..1 -> cor da rampa, com pontilhado ordenado entre vizinhas."""
    h, w = v.shape; k = len(cores)
    i = np.clip(v, 0, 1) * (k - 1) + (bayer(w, h, n) - 0.5) * mistura
    i = np.clip(np.round(i), 0, k - 1).astype(int)
    return np.array([cor(c) for c in cores], np.uint8)[i]


def ruido(w, h, passo, semente, oitavas=4, tx=False, ty=False, sx=1.0, sy=1.0):
    """Ruído suave 0..1. passo = tamanho da mancha em px; tx/ty = emenda nas bordas."""
    r = np.random.default_rng(semente); t = np.zeros((h, w)); amp = 1.0; tot = 0.0
    for _ in range(oitavas):
        nx = max(1, int(round(w / (passo * sx)))); ny = max(1, int(round(h / (passo * sy))))
        g = r.random((ny + 2, nx + 2))
        if tx: g[:, nx] = g[:, 0]; g[:, nx + 1] = g[:, 1]
        if ty: g[ny] = g[0]; g[ny + 1] = g[1]
        X = np.arange(w) / w * nx; Y = np.arange(h) / h * ny
        ix, iy = X.astype(int), Y.astype(int)
        fx = (X - ix); fy = (Y - iy); fx = fx * fx * (3 - 2 * fx); fy = (fy * fy * (3 - 2 * fy))[:, None]
        a = g[iy][:, ix] * (1 - fx) + g[iy][:, ix + 1] * fx
        b = g[iy + 1][:, ix] * (1 - fx) + g[iy + 1][:, ix + 1] * fx
        t += amp * (a * (1 - fy) + b * fy); tot += amp; amp *= 0.5; passo = max(1.0, passo / 2)
    t /= tot
    return (t - t.min()) / max(1e-9, t.max() - t.min())


def mascara_texto(t, tam=8):
    """Letras da Press Start 2P como matriz de bits, sem serrilhado cinza. Acento sobe da linha."""
    f = ImageFont.truetype(FONTE, tam)
    im = Image.new("L", (tam * (len(t) + 1), tam * 3), 0); d = ImageDraw.Draw(im); d.fontmode = "1"
    d.text((0, tam), t, font=f, fill=255)
    m = np.array(im) > 127
    ys, xs = np.where(m)
    return m[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def acentuado(t):
    """Como mascara_texto, mas com o acento num andar próprio (a fonte espreme o til na letra)."""
    import unicodedata
    linhas = []
    for ch in t:
        base = unicodedata.normalize("NFD", ch)
        m = np.zeros((11, 8), bool)
        if base[0] != " ":
            f = ImageFont.truetype(FONTE, 8); im = Image.new("L", (8, 8), 0); d = ImageDraw.Draw(im); d.fontmode = "1"
            d.text((0, 0), base[0], font=f, fill=255); m[3:11] = np.array(im) > 127
        if len(base) > 1:
            a = {"\u0303": ["..##.#..", ".#.##..."], "\u0301": ["....##..", "...##..."], "\u0302": ["...##...", "..#..#.."], "\u0327": None}[base[1]]
            if a:
                for y, l in enumerate(a):
                    for x, c in enumerate(l): m[y, x] = c == "#"
        linhas.append(m)
    r = np.concatenate(linhas, 1); ys, xs = np.where(r)
    return r[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def monta_atlas(nome, itens, larg=256, folga=1):
    """Empacota {nome: matriz} em prateleiras; grava <nome>.png e <nome>.json com [x, y, l, a]."""
    ordem = sorted(itens, key=lambda k: (-itens[k].shape[0], k)); x = y = alt = 0; reg = {}
    for k in ordem:
        h, w = itens[k].shape[:2]
        if x + w > larg: x = 0; y += alt + folga; alt = 0
        reg[k] = [x, y, w, h]; x += w + folga; alt = max(alt, h)
    a = vazio(larg, y + alt)
    for k, (x, y, w, h) in reg.items(): a[y:y + h, x:x + w] = itens[k]
    salva(nome, a)
    with open(os.path.join(SAIDA, nome + ".json"), "w", encoding="utf-8", newline="\n") as f:
        f.write("{\n" + ",\n".join(' %s: %s' % (json.dumps(k), json.dumps(reg[k])) for k in sorted(reg)) + "\n}\n")
    return a


def salva(nome, a, como_imagem=False):
    """Grava o PNG e o .import. como_imagem = o jogo lê e escreve pixel (Image, não textura)."""
    os.makedirs(SAIDA, exist_ok=True)
    p = os.path.join(SAIDA, nome + ".png")
    Image.fromarray(a, "RGBA").save(p, optimize=True)
    if not os.path.exists(p + ".import"):
        open(p + ".import", "w", encoding="utf-8", newline="\n").write(IMPORT)


def folha(arrs, caminho, k=4, fundo="30304a", col=8, folga=4):
    """Prova para olhar: matrizes lado a lado, ampliadas."""
    lw = max(a.shape[1] for a in arrs) + folga; lh = max(a.shape[0] for a in arrs) + folga
    n = len(arrs); f = vazio(lw * min(col, n) + folga, lh * ((n + col - 1) // col) + folga, fundo)
    for i, a in enumerate(arrs): cola(f, a, folga + (i % col) * lw, folga + (i // col) * lh)
    Image.fromarray(amplia(f, k), "RGBA").convert("RGB").save(caminho)


def cores_de(*arrs):
    s = set()
    for a in arrs:
        p = a[a[..., 3] > 0]
        s |= {tuple(int(v) for v in c) for c in np.unique(p.reshape(-1, 4), axis=0)}
    return s


def epx(m):
    """Dobra uma máscara arredondando as escadas (Scale2x)."""
    p = np.pad(m, 1)
    c, a, b, l, r = p[1:-1, 1:-1], p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]
    o = np.zeros((m.shape[0] * 2, m.shape[1] * 2), bool)
    o[0::2, 0::2] = np.where((l == a) & (l != b) & (a != r), a, c)
    o[0::2, 1::2] = np.where((a == r) & (a != l) & (r != b), r, c)
    o[1::2, 0::2] = np.where((l == b) & (l != a) & (b != r), l, c)
    o[1::2, 1::2] = np.where((b == r) & (b != l) & (r != a), r, c)
    return o


def desloca(m, dx, dy):
    o = np.zeros_like(m); h, w = m.shape
    o[max(0, dy):h + min(0, dy), max(0, dx):w + min(0, dx)] = m[max(0, -dy):h + min(0, -dy), max(0, -dx):w + min(0, -dx)]
    return o


def letreiro(m, cores, luz, sombra, linha, extrusao=(), dx=0, brilho=None):
    """Máscara grande -> letra com degradê, quina clara, quina escura, profundidade e contorno.
    extrusao = cores de cada passo para baixo; brilho = (y0, y1, cor) faz a faixa cromada."""
    n = len(extrusao); mg = 2
    m = np.pad(m, ((mg, mg + n), (mg + n * abs(dx), mg + n * abs(dx)))); h, w = m.shape
    ys = np.where(m.any(1))[0]; y0, y1 = ys[0], ys[-1]
    a = vazio(w, h)
    for i in range(n, 0, -1): a[desloca(m, dx * i, i)] = cor(extrusao[i - 1])
    v = np.repeat(((np.arange(h) - y0) / max(1, y1 - y0))[:, None], w, 1)
    a[m] = rampa(v, cores, 0.9)[m]
    if brilho:
        f = m.copy(); f[:y0 + brilho[0]] = False; f[y0 + brilho[1]:] = False; a[f] = cor(brilho[2])
    a[m & ~desloca(m, 0, 1)] = cor(luz); a[m & ~desloca(m, 1, 0)] = cor(luz)
    a[m & ~desloca(m, 0, -1)] = cor(sombra); a[m & ~desloca(m, -1, 0)] = cor(sombra)
    return contorno(a, linha, True)


def volume(m, raio, cores, luz=(-0.55, -0.75, 0.55), mistura=0.8, ganho=1.0, base=0.0, suave=1.2, grao=None):
    """Sombreia uma silhueta como se fosse inchada: distância até a borda vira altura, altura vira luz."""
    from scipy.ndimage import distance_transform_edt, gaussian_filter
    d = np.clip(distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1] / raio, 0, 1)
    z = gaussian_filter(np.sqrt(1 - (1 - d) ** 2) * raio, suave)
    if grao is not None: z = z + grao
    gy, gx = np.gradient(z); l = np.array(luz) / np.linalg.norm(luz)
    n = np.dstack([-gx, -gy, np.ones_like(z)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    v = np.clip((n @ l) * ganho + base, 0, 1)
    a = rampa(v, cores, mistura); a[~m] = 0
    return a


def poligono(w, h, pts, curva=True, passos=10):
    """Máscara de um contorno fechado; com curva=True passa liso pelos pontos (Catmull-Rom)."""
    if curva:
        n = len(pts); q = []
        for i in range(n):
            p0, p1, p2, p3 = (np.array(pts[(i + k) % n], float) for k in (-1, 0, 1, 2))
            for t in np.linspace(0, 1, passos, endpoint=False):
                q.append(tuple(0.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3)))
        pts = q
    im = Image.new("L", (w * 4, h * 4), 0)
    ImageDraw.Draw(im).polygon([(x * 4 + 2, y * 4 + 2) for x, y in pts], fill=255)
    return np.array(im.resize((w, h), Image.BOX)) > 127
