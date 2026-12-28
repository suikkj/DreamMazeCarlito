"""Arte do INVASÃO: gente de expedição com botas de ouro, nave, disco, abrigos, chefe, céus e letreiro.
  python3.12 tools/fita02/jogos_b/arte_invasao.py [--prova=<pasta>]"""
import sys
import numpy as np
from PIL import Image, ImageDraw
from pixel import *

P = {
    "K": "0a0916", "n": "1a1733", "N": "2f2a5c", "v": "4d4291", "V": "7a6cc4",
    "w": "f6f1e4", "W": "c3c3d6", "g": "8486a3", "G": "4d4f6e",
    "h": "fff4b8", "y": "ffd84f", "Y": "e0a02b", "o": "9c5f1c", "O": "5a3212",
    "x": "f7ddd2", "s": "f2c08e", "S": "c98a5c", "d": "7d4a30",
    "r": "e2483c", "R": "94222e", "b": "4fa3e0", "B": "2a5a9e", "t": "57c2a2", "T": "23746a",
    "e": "8fce4a", "E": "3f7d35", "a": "f08a35", "A": "a8481f", "c": "9ce8f4",
}
CONT = P["K"]

# ------------------------------------------------------------------ os cinco da cordada
CABECA = [
"""
....rrrr....
..rrrhhrrr..
.rrrryyrrrr.
.RRRRRRRRRR.
..ssssssss..
..sKssssKs..
..sKssssKs..
...sSddSs...
""", """
....YYYY....
...YhYYYo...
...RRRRRR...
oYYYYYYYYYYo
..SSSSSSSS..
..SKSSSSKS..
..SKSSSSKS..
..SOOOOOOS..
""", """
...tttttt...
..tttttttt..
.ttwwwwwwtt.
.tKKccccKKt.
.twsKccKswt.
.twssssssWt.
.twwsddswwt.
..tttttttt..
""", """
eEOeeeeeeOEe
EeOEEEEEEOeE
..aaaaaaaa..
..AaAaAaAa..
..dddddddd..
..dKddddKd..
..dKddddKd..
...dSwwSd...
""", """
...nnnnnn...
..nNNnnnnn..
.nnNnnnnnnn.
.nnxnnnxnnn.
.nxrxxxxrxn.
.nxrxxxxrxn.
.nnxxxxxxnn.
.nnnxrrxnnn.
"""]
TRONCO = [
"""
..EeeeeeeE..
.seEeeeeEes.
.sEOOyyOOEs.
""", """
..oYYwwYYo..
.SoYwwYYYoS.
.SoOOyyOOoS.
""", """
.TttTttTttT.
.TtyTttTytT.
.wTtTttTtTw.
""", """
.eRrrrrrrRe.
.dRyrrrryRd.
.dRRrrrrRRd.
""", """
.GgnrRRrngG.
.GgnnrrnngG.
..xnnnnnnx..
"""]
CALCA = ["B", "O", "G", "E", "n"]
PERNA = """
...qq..yY...
...yY..yyyh.
.hyyY..oYYY.
.YYYo.......
"""
# de perfil, correndo para a direita, braços para o alto
PERFIL = [
"""
....rrrrr...
..rrrrrrhh..
..rrrrrrhyy.
..RRRRRRRR..
...ssssssS..
...sssssKs..
...sssssKss.
...Sssssdd..
""", """
....YYYYY...
...oYYYhY...
...RRRRRR...
oYYYYYYYYYY.
...SSSSSS...
...SSSSSKS..
...SSSSSKSS.
...SSSOOOO..
""", """
...tttttt...
..tttttttt..
..tttWwwww..
..tKKKKcccK.
..ttwwscccs.
..tttWsssss.
...ttwWsdd..
....tttww...
""", """
eEe.aaaaa...
EeEaaaaaaa..
OOOAaAaAaA..
eEe.ddddddd.
eee.dddddKd.
eEe.dddddKdd
eEe.dddddww.
EEe..ddddd..
""", """
...nnnnnn...
..nnNNnnnnn.
.nnNnnnnnnn.
.nnnnnnxxn..
nnnnnnxxrx..
nnnnnxxxrxx.
nn.nnxxxxx..
n...nnxRR...
"""]
CORRE_TRONCO = [
"""
s..EeeeeE..s
.ssEeeeeess.
...EOOyyE...
""", """
S..oYYwYo..S
.SSoYwYYYSS.
...oOOyyo...
""", """
w..TttttT..w
.ttTttwttt..
...TttttT...
""", """
dEeRrrrrR..d
.ddRyrrrddd.
.EERRrrrR...
""", """
x..GgnnrR..x
.xgGnnnrrgg.
...nnnnnn...
"""]
CORRE_PERNA = ["""
..qqq..qqq..
.yq......qyh
hyY......yYo
.Yo......Y..
""", """
....qqqq....
...Yqqyh....
...YYqyyh...
.....oYYY...
""", """
...qqq.qq...
..Yy...qqy..
.hYY....yYh.
..o.....oY..
"""]


def _soma(partes, w=12):
    ls = []
    for p in partes: ls += p.strip("\n").split("\n")
    return "\n".join(l.ljust(w, ".") for l in ls)


def gente():
    r = {}
    for i in range(5):
        pal = dict(P); pal["q"] = P[CALCA[i]]
        a = sprite(_soma([CABECA[i], TRONCO[i], PERNA]), pal)
        b = sprite(_soma([CABECA[i], TRONCO[i]]), pal)
        pe = espelha(sprite(PERNA, pal))
        b = np.concatenate([b, pe], 0)
        r["g%d_0" % i] = contorno(a, CONT); r["g%d_1" % i] = contorno(b, CONT)
        for k in range(3):
            c = sprite(_soma([PERFIL[i], CORRE_TRONCO[i], CORRE_PERNA[k]]), pal)
            r["f%d_%d" % (i, k)] = contorno(c, CONT)
    r["bota"] = contorno(sprite("""
.yY...
.yY...
.yyY..
hyyyyh
YYYYYo
""", P), CONT)
    return r


def simetrico(txt, pal):
    a = sprite(txt, pal)                       # a última coluna é o eixo
    return np.concatenate([a, a[:, -2::-1]], 1)


def coisas():
    r = {}
    r["nave"] = contorno(simetrico("""
........w
........w
.......Ww
.......wc
......Wwc
......wcb
.....Wwcb
r....wwwB
r....Wwww
rR..WwwWw
rrR.WwWgW
rrrRWWgGg
R.RRRWGyG
...R.gGaa
""", P), CONT)
    fogo = ["""
yhy
yhy
aya
.a.
""", """
yhy
aya
.a.
...
""", """
aha
yhy
yhy
aya
"""]
    for i, f in enumerate(fogo): r["fogo_%d" % i] = sprite(f, P)
    r["tiro"] = sprite("""
.w.
cwc
cwc
cwc
bcb
bcb
.b.
.B.
""", P)
    r["sinal_0"] = sprite("""
..G..
..G..
..R..
..r..
.rar.
rayar
ayhya
rayar
.rar.
""", P)
    r["sinal_1"] = sprite("""
..G..
..G..
..R..
..r..
..a..
.aya.
.yhy.
.aya.
..a..
""", P)
    pic = sprite("""
..WWwWW..
.Wg.o.gW.
gg..Y..gg
....o....
....Y....
....o....
....Y....
....o....
....O....
""", P)
    for k in range(4): r["pico_%d" % k] = contorno(gira(pic, k), CONT)
    gan = sprite("""
wg.gw
W...W
gW.Wg
.gWg.
..w..
.w...
..w..
...w.
..w..
.w...
""", P)
    r["gancho_0"] = gan; r["gancho_1"] = espelha(gan)
    # disco: um LP de vinil visto de lado, girando
    for k in range(6):
        w, h = 27, 12; a = vazio(w, h); yy, xx = np.mgrid[0:h, 0:w]
        def el(cx, cy, rx, ry): return ((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2
        a[el(13, 6.6, 13, 4.6) <= 1] = cor(P["G"])
        e = el(13, 5.0, 13, 4.6); ang = np.arctan2((yy - 5.0) * 2.7, xx - 13)
        a[e <= 1] = cor(P["n"]); a[(e <= 1) & (e > 0.80)] = cor(P["V"])
        a[(e <= 0.62) & (e > 0.45)] = cor(P["N"])
        for off, c in ((0, "V"), (np.pi, "v")):
            da = np.abs((ang - k * np.pi / 6 - off + np.pi) % (2 * np.pi) - np.pi)
            a[(e <= 0.86) & (da < 0.30)] = cor(P[c])
        a[el(13, 5.0, 4.8, 1.9) <= 1] = cor(P["r"])
        da = np.abs((ang - k * np.pi / 6 + np.pi) % (2 * np.pi) - np.pi)
        a[(el(13, 5.0, 4.8, 1.9) <= 1) & (da < 0.9)] = cor(P["y"])
        a[5, 13] = cor(P["K"])
        r["disco_%d" % k] = contorno(a, CONT)
    # abrigo: arco de pedra com musgo; o jogo o come pixel a pixel
    w, h = 32, 22; yy, xx = np.mgrid[0:h, 0:w]
    m = np.ones((h, w), bool)
    for k in range(6): m[k, :6 - k] = False; m[k, w - 6 + k:] = False
    arco = (np.hypot(xx - 15.5, (yy - 21.5) * 0.9) < 7.2); m &= ~arco
    tij = np.zeros((h, w), bool)
    for y in range(h):
        if y % 5 == 4: tij[y] = True
        else: tij[y, (np.arange(w) + (0 if (y // 5) % 2 else 5)) % 10 == 9] = True
    n = ruido(w, h, 7, 5, 3)
    v = 0.62 - yy / h * 0.45 + (n - 0.5) * 0.5
    a = rampa(v, [P["T"], P["E"], P["t"], P["e"]], 0.7)
    a[tij & (n < 0.62)] = cor("17443f")
    topo = m & ~desloca(m, 0, 1); a[topo] = cor("d6f08c")
    beira = m & ~desloca(m, 0, -1); a[beira] = cor("17443f")
    a[~m] = 0; r["abrigo"] = a
    # estouros
    r["puf_0"] = sprite("""
...w...
.w.h.w.
..hwh..
whwwwhw
..hwh..
.w.h.w.
...w...
""", P)
    r["puf_1"] = sprite("""
....h....
.h..y..h.
..y...y..
.........
hy.....yh
.........
..y...y..
.h..y..h.
....h....
""", P)
    r["puf_2"] = sprite("""
.....Y.....
.Y.......Y.
...........
...........
...........
Y.........Y
...........
...........
...........
.Y.......Y.
.....Y.....
""", P)
    r["vida"] = simetrico("""
....w
...Ww
...wc
..Wwc
r.Www
rRWwW
.RRgG
""", P)
    r["bota_i"] = sprite("""
.hY...
.yY...
.yYy..
hyyyyY
YYYYYo
""", P)
    r["exc"] = contorno(sprite("""
yy
yy
yy
..
yy
""", P), CONT)
    return r


# ------------------------------------------------------------------ chefe
OURO = ["2e1608", "5a3212", "9c5f1c", "c98322", "e0a02b", "ffd84f", "fff4b8"]


def chefe():
    from scipy.ndimage import gaussian_filter
    w, h = 104, 96; r = {}
    a = vazio(w, h)
    couro = (ruido(w, h, 5, 9, 3) - 0.5) * 1.6
    def parte(pts, raio, ganho=1.0, base=0.0, curva=True, cores=OURO, grao=couro, linha="2e1608"):
        m = poligono(w, h, pts, curva); p = volume(m, raio, cores, ganho=ganho, base=base, grao=grao)
        borda = m & ~(desloca(m, 0, 1) & desloca(m, 0, -1) & desloca(m, 1, 0) & desloca(m, -1, 0))
        p[borda] = cor(linha); cola(a, p, 0, 0); return m
    # lingueta, cano, gáspea, biqueira, contraforte, gola
    parte([(58, 3), (70, 1), (80, 6), (70, 40), (54, 42), (52, 22)], 9, 0.85)
    parte([(62, 9), (84, 7), (94, 12), (95, 34), (93, 54), (96, 70), (90, 76), (56, 76), (46, 60), (55, 40), (59, 24)], 15)
    parte([(6, 62), (12, 52), (26, 46), (40, 44), (52, 34), (60, 44), (62, 60), (60, 76), (30, 78), (6, 76)], 15)
    parte([(3, 66), (8, 55), (20, 50), (28, 54), (31, 66), (28, 78), (6, 78)], 11, 1.1, 0.04)
    parte([(74, 54), (88, 50), (97, 56), (98, 77), (72, 77), (70, 66)], 9, 0.92)
    parte([(60, 6), (72, 9), (86, 6), (95, 9), (95, 18), (84, 17), (70, 19), (60, 16)], 6, 1.0, 0.02)
    # costuras
    for x0, y0, x1, y1 in ((66, 26, 62, 46), (68, 26, 64, 46), (90, 24, 88, 48)):
        for t in np.linspace(0, 1, 12):
            x, y = int(x0 + (x1 - x0) * t), int(y0 + (y1 - y0) * t); a[y, x] = cor(OURO[1]); a[y + 1, x] = cor(OURO[5])
    # cadarço vermelho em zigue-zague e ilhoses
    for k in range(5):
        x0, y0 = 52 - k * 4.2 + 4, 24 + k * 6.2
        for t in np.linspace(0, 1, 26):
            x = int(x0 - 3 + 13 * t); y = int(y0 + 3.2 * np.sin(t * np.pi) + (2.5 * t))
            if 0 <= y < h - 2: a[y, x] = cor("ff8a6a"); a[y + 1, x] = cor(P["r"]); a[y + 2, x] = cor("5c1220")
        cola(a, sprite("KKK\nKyK\nKKK", P), int(x0) + 9, int(y0) + 1)
    # sola grossa com tacos
    BOR = ["0a0916", "1a1733", "34305a", "565488", "8486a3"]
    m = poligono(w, h, [(1, 76), (6, 73), (60, 74), (100, 74), (101, 80), (101, 92), (68, 92), (66, 85), (50, 85), (46, 88), (10, 88), (2, 84)], False)
    p = volume(m, 5, BOR, ganho=0.95, base=0.02); p[m & ~desloca(m, 0, 1)] = cor("a9a8cc"); cola(a, p, 0, 0)
    for x in list(range(8, 46, 6)) + list(range(70, 100, 6)):
        y1 = 87 if x < 50 else 91
        for y in range(y1 - 4, y1 + 1): a[y, x] = cor(P["K"]); a[y, x + 1] = cor("565488")
    a = contorno(a, CONT, True)
    r["bota_0"] = a
    # rachaduras: a mesma bota, cada vez pior
    rg = np.random.default_rng(4)
    b = a.copy()
    for nivel in (1, 2):
        for _ in range(7):
            x, y = rg.integers(14, 92), rg.integers(14, 70); d = rg.uniform(0, 6.28)
            for _ in range(rg.integers(10, 22)):
                xi, yi = int(x), int(y)
                if 1 < yi < h - 22 and 1 < xi < w and b[yi, xi, 3] and tuple(b[yi, xi, :3]) != tuple(cor(CONT)[:3]):
                    b[yi, xi] = cor("2e1608")
                    if b[yi + 1, xi + 1, 3]: b[yi + 1, xi + 1] = cor("fff4b8") if rg.random() < 0.5 else b[yi + 1, xi + 1]
                d += rg.uniform(-0.7, 0.7); x += np.cos(d); y += np.sin(d)
        r["bota_%d" % nivel] = b.copy()
    cr = """
.hhhh.
hyyyyY
hyyyYY
yyYYYo
.YYoo.
.oYYo.
..oo..
"""
    r["cravo_0"] = contorno(sprite(cr, P), CONT)
    r["cravo_1"] = contorno(sprite(cr.replace("Y", "a").replace("o", "r").replace("h", "w"), P), CONT)
    r["cravo_2"] = contorno(sprite("""
.KKKK.
KnnnnK
KnKKnK
.KnnK.
""", P), CONT)
    r["tacha_0"] = sprite("""
hyY
.Y.
.Y.
.Y.
.o.
.o.
""", P)
    r["tacha_1"] = sprite("""
hyo
.y.
.Y.
.Y.
.Y.
.o.
""", P)
    return r


# ------------------------------------------------------------------ céus
CEUS = {
    "inv_ceu_1": (["070613", "0f0c24", "1a1539", "2a2255", "3d3375"], ["0b0a1c", "15122e", "221d48", "332c66"], "6a5fb0", 11),
    "inv_ceu_2": (["040c14", "081a24", "0d2b36", "15424c", "1f5c60"], ["061018", "0b1d26", "12303a", "1c464e"], "3f8f8a", 23),
    "inv_ceu_3": (["0c0514", "1f0b28", "3a1638", "602545", "8c3d4a", "b85f4a"], ["0d0716", "1d0d24", "33173a", "4e2549"], "d98a5a", 37),
    "inv_ceu_4": (["0b0503", "1e0c06", "3a180a", "5e2c10", "8a4a18", "b87326"], ["0b0604", "1b0d07", "33190c", "512b12"], "e0a02b", 41),
}


def ceu(cores, serra, lua, sem):
    W, H = 240, 320; yy, xx = np.mgrid[0:H, 0:W]
    n = ruido(W, H, 90, sem, 5, sx=1.5, sy=0.8); n2 = ruido(W, H, 40, sem + 1, 4, sx=2.0, sy=0.6)
    v = (yy / 270.0) ** 1.7 * 0.92 + (n - 0.5) * 0.36 + np.clip(n2 - 0.62, 0, 1) * 0.7 - 0.05
    a = rampa(v, cores, 1.0)
    # lua baixa, meio comida pela serra
    cx, cy, R = 182, 176, 26; d = np.hypot(xx - cx, yy - cy)
    m = d <= R; lum = np.clip(0.75 - (xx - cx + yy - cy) / (2.6 * R) + (ruido(W, H, 12, sem + 2, 3) - 0.5) * 0.8, 0, 1)
    a[m] = rampa(lum, [cores[-2], cores[-1], lua, lua], 0.8)[m]
    halo = (d > R) & (d < R + 26); f = rampa(1 - (d - R) / 26, [cores[2], cores[3], cores[-1]], 1.0)
    pt = halo & (bayer(W, H) < 0.55 * (1 - (d - R) / 26)); a[pt] = f[pt]
    # duas serras com faces claras e escuras
    rg = np.random.default_rng(sem)
    for base, amp, pal, k in ((212, 44, serra[1:], 0.55), (250, 34, serra[:3], 0.8)):
        x = np.arange(-80, W + 80); hgt = np.zeros(len(x)); st = 64; am = amp
        while st >= 2:
            pts = rg.uniform(-1, 1, len(x) // st + 3); hgt += np.interp(x + 80, np.arange(len(pts)) * st, pts) * am; am *= 0.52; st //= 2
        topo = base - hgt
        for px in range(W):
            t = int(topo[px + 80])
            for y in range(max(0, t), H):
                q = px + 80 + int((y - t) * k * (1 if (px // 1) % 2 else 1))
                q = min(q, len(x) - 3); inc = topo[q + 2] - topo[q - 2]
                f = 0.45 + 0.28 * np.sign(inc) - (y - t) / 150.0
                a[y, px] = rampa(np.array([[f]]), pal, 0)[0, 0] if False else cor(pal[int(np.clip(round(f * (len(pal) - 1) + (((px * 2 + y * 3) % 4) / 4 - 0.4) * 0.7), 0, len(pal) - 1))])
            if t > 0: a[max(0, t), px] = cor(serra[-1])
    # pinheiros
    for _ in range(46):
        px = int(rg.integers(-4, W + 4)); alt = int(rg.integers(12, 34)); y0 = 292
        for j in range(alt):
            larg = 1 + int((j % 6) * 0.55 + j * 0.16)
            for x in range(px - larg, px + larg + 1):
                if 0 <= x < W: a[y0 - alt + j, x] = cor(serra[0])
    a[290:] = cor(serra[0])
    return a


def chao(pal):
    """Laje de pedra no rodapé, onde a nave pousa e o placar mora."""
    W, H = 240, 30; a = vazio(W, H); n = ruido(W, H, 14, 3, 3)
    v = 0.75 - np.mgrid[0:H, 0:W][0] / H * 0.8 + (n - 0.5) * 0.4
    a = rampa(v, [pal[0], pal[1], pal[2]], 0.8)
    rg = np.random.default_rng(8); x = 0
    while x < W:
        l = int(rg.integers(18, 34)); a[2:12, min(W - 1, x)] = cor(pal[0]); x += l
    a[12] = cor(pal[0]); a[0] = cor(pal[3]); a[1] = cor(pal[2])
    return a


if __name__ == "__main__":
    prova = next((a[8:] for a in sys.argv if a.startswith("--prova=")), None)
    g = gente(); c = coisas(); b = chefe()
    logo = letreiro(epx(epx(acentuado("INVASÃO"))), ["fff4b8", "ffd84f", "f0b838", "e0a02b", "b87326"], "fffbe0", "7a4312", CONT,
                    ["94222e", "94222e", "6b1626", "47101f"], 0, (24, 27, "7a4312"))
    ceus = {k: ceu(*v) for k, v in CEUS.items()}
    for k, v in ceus.items():
        cola(v, chao(CEUS[k][1]), 0, 290); salva(k, v)
    salva("inv_abrigo", c.pop("abrigo"), como_imagem=True)
    itens = {**g, **c, **b, "logo": logo}
    at = monta_atlas("inv_atlas", itens, 256)
    print("atlas", at.shape, "cores", len(cores_de(at)))
    if prova:
        folha([g[k] for k in sorted(g)], prova + "/inv_gente.png", 8, col=8)
        folha([c[k] for k in sorted(c)] , prova + "/inv_coisas.png", 8, col=8)
        folha([b[k] for k in ("bota_0", "bota_2", "cravo_0", "cravo_1", "cravo_2", "tacha_0")], prova + "/inv_chefe.png", 5, col=2)
        folha([logo], prova + "/inv_logo.png", 4)
        folha(list(ceus.values()), prova + "/inv_ceus.png", 2, col=4)
