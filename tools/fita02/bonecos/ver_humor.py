# -*- coding: utf-8 -*-
"""ver_humor.py <boneco> [giro] [cima+baixo ...]   folha de contato das expressoes: ref/hum_<boneco>.jpg"""
import sys, os, importlib
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
os.environ.setdefault("NUMBA_NUM_THREADS", "6")
from kit import *
import gente
from PIL import ImageDraw
n = sys.argv[1]; giro = float(sys.argv[2]) if len(sys.argv) > 2 else -14.0
pares = [x.split("+") for x in sys.argv[3:]] or [("neutro", "neutro"), ("neutro_meio", "neutro"), ("fechado", "neutro"), ("riso", "sorriso"), ("neutro", "sorriso_1"), ("triste_1", "triste_1"), ("triste", "triste"), ("triste", "sorriso_1"), ("triste_fechado", "triste"), ("chora", "chora"), ("baixo", "triste"), ("susto", "susto"), ("firme", "neutro"), ("firme", "fala_b"), ("triste", "triste_fala_b"), ("riso", "sorriso_fala")]
b = getattr(importlib.import_module(gente.ONDE[n]), n)(); b.assa(verbo=False); F = np.asarray(b.humor().convert("RGB")).astype(np.float32) / 255
if b.nomes_solta: m = np.array(b.solta) == 0; b.tri = b.tri[m]
import json
J = json.load(open(RAIZ + "/data/fita02/rostos.json", encoding="utf-8"))[n]; x, y, w, h = [int(round(q * b.lado)) for q in J["ret"]]; W, H = 1024, 768; T0 = b.tex.copy(); o = b.cab.O; e = b.cab.e / 0.001; saida = []
for ci, ba in pares:
    fa = lambda i: F[(i // 4) * H:(i // 4 + 1) * H, (i % 4) * W:(i % 4 + 1) * W]; A, B_ = fa(J["cima"][ci]), fa(J["baixo"][ba]); v = (np.arange(H) + 0.5) / H; k = passo(v, J["corte"] - 0.015, J["corte"] + 0.015)[:, None, None]; im = A * (1 - k) + B_ * k
    q = np.asarray(Image.fromarray((im * 255).astype(np.uint8)).resize((w, h), Image.LANCZOS)).astype(np.float32) / 255; b.tex = T0.copy(); b.tex[max(0, y):y + h, max(0, x):x + w] = q[max(0, -y):, max(0, -x):]; arq = DIR + "/_hum.jpg"; ver(b, arq, [(giro, 1, (0, o[1], o[2] - 0.022 * e), 0.27 * e)], (380, 400)); i = Image.open(arq).convert("RGB"); ImageDraw.Draw(i).text((6, 4), ci + " + " + ba, fill=(255, 255, 0)); saida.append(i)
C = 4; L = Image.new("RGB", (380 * C, 400 * ((len(saida) + C - 1) // C)))
for i, s in enumerate(saida): L.paste(s, ((i % C) * 380, (i // C) * 400))
L.save("C:/dm-work/f02/ref/hum_%s.jpg" % n, quality=93); print(L.size)
