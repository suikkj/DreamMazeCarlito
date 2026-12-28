# -*- coding: utf-8 -*-
"""O vao dentro da Crisalida tem a forma dela. Campo de distancia do contorno da Oribela, lido por shaders/fita02/molde.gdshader.
  blender -b --factory-startup --python tools/fita02/blender/retrato.py -- molde      e depois      C:/Python312/python.exe tools/fita02/gerar_molde.py
Quadro: 1,20 m de largura (centro em 0) por 2,40 m (de -0,30 a 2,10, pes em 0). valor = 0,5 + 0,5 * sinal * raiz(|d| / 0,6), d em metros, negativo dentro."""
from PIL import Image, ImageDraw
from scipy import ndimage as nd
import numpy as np, os
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); a = np.asarray(Image.open("C:/dm-work/f02/ref/cinco/molde.png").convert("RGBA"))[..., 3] > 110
ys, xs = np.nonzero(a); ALT = 1.70; m = ALT / (ys.max() - ys.min()); a = nd.binary_opening(a, nd.generate_binary_structure(2, 1), iterations=4); lab, n = nd.label(a); a = lab == 1 + int(np.argmax(nd.sum(a, lab, range(1, n + 1))))      # fio solto some
pe = ys.max(); cx = (xs[ys < pe - 0.8 * (pe - ys.min())].min() + xs[ys < pe - 0.8 * (pe - ys.min())].max()) / 2; b = np.zeros((int(2.40 / m), int(1.20 / m)), bool); oy, ox = int(round(2.10 / m)) - pe, int(round(0.60 / m - cx)); y0, x0 = np.nonzero(a); b[np.clip(y0 + oy, 0, b.shape[0] - 1), np.clip(x0 + ox, 0, b.shape[1] - 1)] = True
o = Image.fromarray(b); q = ImageDraw.Draw(o); [q.polygon([((0.60 + s * x) / m, (2.10 - z) / m) for x, z in ((0.090, 1.530), (0.128, 1.556), (0.172, 1.618), (0.118, 1.594), (0.090, 1.592))], fill=1) for s in (1, -1)]; b = np.asarray(o)      # as orelhas, um pouco maiores: e por elas que se reconhece
d = (nd.distance_transform_edt(~b) - nd.distance_transform_edt(b)) * m; d = nd.gaussian_filter(d, 2.2); v = 0.5 + 0.5 * np.sign(d) * np.sqrt(np.clip(np.abs(d) / 0.6, 0, 1)); im = Image.fromarray(v.astype(np.float32), "F").resize((384, 768), Image.LANCZOS); im = Image.fromarray(np.clip(np.asarray(im) * 255 + 0.5, 0, 255).astype("uint8"), "L").convert("RGB"); im.save(R + "/assets/fita02/tex/campo_molde.png"); print("ok", im.size, "dentro %.3f m2" % (b.sum() * m * m))
