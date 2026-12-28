# -*- coding: utf-8 -*-
"""Cartazes e papéis do Fliperama (andar 3). Saída: assets/fita02/ui/fli_*.jpg     C:/Python312/python.exe tools/fita02/gerar_arte_fliperama.py"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops, ImageEnhance
import numpy as np, os, math
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; UI = R + "/assets/fita02/ui/"; REF = "C:/dm-work/f02/ajud/cri4/"
os.makedirs(UI, exist_ok=True); g = np.random.default_rng(4)
def fo(n, t): return ImageFont.truetype(F + n, t)
def meio(d, y, t, f, c, L, borda=0, cb=None): w = d.textlength(t, font=f); d.text(((L - w) / 2, y), t, font=f, fill=c, stroke_width=borda, stroke_fill=cb)
def velho(im, forca=1.0):
    a = np.asarray(im.convert("RGB")).astype(float); h, w, _ = a.shape; r = np.asarray(Image.fromarray((g.random((h // 48 + 2, w // 48 + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0; a *= (1 - 0.16 * forca * r)[..., None]; a += g.normal(0, 4.5 * forca, a.shape[:2])[..., None]
    for x in (w // 2,): a[:, x - 1:x + 2] = a[:, x - 1:x + 2] * 0.90 + 18
    for y in (h // 3, 2 * h // 3): a[y - 1:y + 2] = a[y - 1:y + 2] * 0.90 + 18
    a[..., 2] *= 1 - 0.10 * forca; return Image.fromarray(np.clip(a, 0, 255).astype("uint8"))

# ---- cartaz da fachada
L, H = 900, 1270; im = Image.new("RGB", (L, H), "#2a7f97"); d = ImageDraw.Draw(im); c = (L // 2, 690)
for i in range(28): a0, a1 = i * math.tau / 28, (i + 0.5) * math.tau / 28; d.polygon([c, (c[0] + 1500 * math.cos(a0), c[1] + 1500 * math.sin(a0)), (c[0] + 1500 * math.cos(a1), c[1] + 1500 * math.sin(a1))], fill="#358fa6")
d.ellipse((c[0] - 330, c[1] - 330, c[0] + 330, c[1] + 330), fill="#f2c14a"); d.ellipse((c[0] - 300, c[1] - 300, c[0] + 300, c[1] + 300), fill="#f6d57c")
m = Image.open(REF + "retrato_mascote.png"); m = m.crop(m.getbbox()); m = m.resize((int(m.width * 830 / m.height), 830), 1); s = Image.new("RGBA", m.size, (20, 40, 50, 0)); s.putalpha(m.split()[3].point(lambda v: v * 0.45)); im.paste(s.filter(ImageFilter.GaussianBlur(9)), (c[0] - m.width // 2 + 16, 268), s.filter(ImageFilter.GaussianBlur(9))); im.paste(m, (c[0] - m.width // 2, 250), m); d = ImageDraw.Draw(im)
meio(d, 40, "DIVERSÃO", fo("LuckiestGuy.ttf", 158), "#fff3d6", L, 9, "#8a1f34"); d.rectangle((0, 1040, L, H), fill="#8a1f34"); d.rectangle((0, 1040, L, 1050), fill="#f2c14a"); meio(d, 1068, "PARA PACIENTES", fo("LuckiestGuy.ttf", 82), "#fff3d6", L); meio(d, 1150, "DE 1 A 14 ANOS", fo("LuckiestGuy.ttf", 66), "#f2c14a", L); meio(d, 1228, "PGPM · ALA INFANTIL · PEÇA SUA FICHA AO ENFERMEIRO", fo("IBMPlexMono-Medium.ttf", 22), "#e8c9b0", L)
velho(im).save(UI + "fli_cartaz.jpg", quality=90)

# ---- mapa de altura
L, H = 420, 1500; im = Image.new("RGB", (L, H), "#efe3c4"); d = ImageDraw.Draw(im); d.rectangle((10, 10, L - 10, H - 10), outline="#8a1f34", width=8)
for i in range(16): y = H - 60 - i * 90; d.line((30, y, 150 if i % 2 == 0 else 100, y), fill="#8a1f34", width=5); (d.text((165, y - 24), "%d cm" % (60 + i * 10), font=fo("Oswald.ttf", 40), fill="#4a3a30") if i % 2 == 0 else None)
d.rectangle((20, 200, L - 20, 330), fill="#8a1f34"); meio(d, 208, "PASSOU DAQUI?", fo("LuckiestGuy.ttf", 46), "#fff3d6", L); meio(d, 262, "ALA ADULTA.", fo("LuckiestGuy.ttf", 52), "#f2c14a", L)
velho(im, 0.8).save(UI + "fli_altura.jpg", quality=88)

# ---- lista de convidados
L, H = 900, 1200; im = Image.new("RGB", (L, H), "#f3ead2"); d = ImageDraw.Draw(im)
for i, (x, y, k) in enumerate(((90, 80, "#d8452e"), (800, 110, "#2f6aa8"), (60, 1090, "#e0ae34"), (830, 1080, "#3f8a4e"))): d.ellipse((x - 46, y - 56, x + 46, y + 56), fill=k); d.line((x, y + 56, x + 14, y + 150), fill="#6a5a4a", width=3)
meio(d, 60, "FESTA!", fo("LuckiestGuy.ttf", 118), "#8a1f34", L); meio(d, 190, "lista de convidados", fo("Caveat.ttf", 56), "#4a3a30", L); f1 = fo("SpecialElite-Regular.ttf", 38); f2 = fo("Caveat.ttf", 50)
for i in range(1, 13):
    y = 270 + (i - 1) * 66; d.text((130, y), "PACIENTE %03d" % i, font=f1, fill="#2a241e"); d.line((120, y + 50, 780, y + 50), fill="#c9b894", width=2)
    d.text((560, y - 8), "veio!" if i == 9 else "alta" if i in (2, 5) else "não veio", font=f2, fill="#2f7a3a" if i == 9 else "#9a8a78")
d.ellipse((108, 270 + 8 * 66 - 12, 800, 270 + 8 * 66 + 58), outline="#d8452e", width=5); d.text((150, 1080), "sobrou bolo.", font=fo("Caveat.ttf", 64), fill="#23283a"); velho(im).save(UI + "fli_convidados.jpg", quality=90)

# ---- cartão de ponto do Mascote
L, H = 620, 1240; im = Image.new("RGB", (L, H), "#e6d3a2"); d = ImageDraw.Draw(im); d.rectangle((24, 24, L - 24, H - 24), outline="#7a5a3a", width=4); meio(d, 50, "CARTÃO DE PONTO", fo("Oswald.ttf", 56), "#4a2f1e", L); f = fo("SpecialElite-Regular.ttf", 34)
for i, (a, b) in enumerate((("CARGO", "MASCOTE"), ("NOME", "———————"), ("SETOR", "RECREAÇÃO"), ("ADMISSÃO", "03/03/79"))): d.text((56, 150 + i * 52), a + ":", font=f, fill="#7a5a3a"); d.text((270, 150 + i * 52), b, font=f, fill="#2a1c14")
y0 = 390; d.line((40, y0, L - 40, y0), fill="#7a5a3a", width=3); [d.text((x, y0 + 12), t, font=f, fill="#7a5a3a") for x, t in ((60, "DIA"), (190, "ENTRADA"), (410, "SAÍDA"))]
for i in range(15): y = y0 + 70 + i * 48; d.line((40, y + 40, L - 40, y + 40), fill="#cbb27c", width=2); d.text((66, y), "%02d" % (3 + i), font=f, fill="#2a1c14"); d.text((200, y), "08:00", font=f, fill="#2f3f7a"); (d.text((420, y), "18:00", font=f, fill="#2f3f7a") if i == 0 else None)
velho(im, 0.8).save(UI + "fli_ponto.jpg", quality=90); print("ok")
