# -*- coding: utf-8 -*-
"""Placas do PSX Labs Pack em portugues. Os modelos do pacote trazem uma marca em ingles (BLACKPINE RESEARCH STATION, QUARANTINE ZONE...);
res://psx_kit/scripts/psx_post_import.gd usa psx_<material>[_<modelo>].png daqui no lugar da textura original. A grade de cada atlas e a mesma.
  C:/Python312/python.exe tools/fita02/gerar_placas_psx.py      Saida: assets/fita02/tex/psx_lb_*.png (+ .import sem perda, com mipmaps)
Depois de mudar, os .glb precisam ser reimportados (apague o .scn deles em .godot/imported)."""
from PIL import Image, ImageDraw, ImageFont
import numpy as np, os, math
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); F = R + "/assets/fonts/"; T = R + "/assets/fita02/tex/"
ORIG = R + "/assets_sourced/isberg_labs/psx_labs_pack/PSX_Labs_Pack/psx_labs/textures/"
AZ, VM, AM, VD, BR, PR = "1b3054", "a5201c", "d2a01c", "1f7a3c", "d9dde2", "14161a"
IMPORT = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=0
compress/normal_map=0
mipmaps/generate=true
mipmaps/limit=-1
process/fix_alpha_border=true
detect_3d/compress_to=0
"""


def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))
def fo(n, t): return ImageFont.truetype(F + n, int(t))


def cabe(d, t, larg, tam, fonte):
    f = fo(fonte, tam)
    while d.textlength(t, font=f) > larg: tam -= 1; f = fo(fonte, tam)
    return f


def meio(d, cx, cy, t, larg, tam, cor, fonte="Oswald.ttf"): d.text((cx, cy), t, font=cabe(d, t, larg, tam, fonte), fill=cor, anchor="mm")


def salva(im, nome, forca=9, s=0):
    a = np.asarray(im.convert("RGB")).astype(float); g = np.random.default_rng(s); h, w = a.shape[:2]
    n = np.asarray(Image.fromarray((g.random((h // 24 + 2, w // 24 + 2)) * 255).astype("uint8")).resize((w, h), 3)) / 255.0
    a = a * (0.90 + 0.14 * n)[..., None] + (g.random((h, w, 1)) - 0.5) * forca
    Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(T + "psx_%s.png" % nome); open(T + "psx_%s.png.import" % nome, "w", encoding="utf-8", newline="\n").write(IMPORT) if not os.path.exists(T + "psx_%s.png.import" % nome) else None; print("ok", nome, im.size)


def principal(nome, titulo, sub, icone):
    W, H = 512, 128; o = Image.new("RGB", (W, H), rgb(AZ)); d = ImageDraw.Draw(o); d.rectangle((3, 3, W - 4, H - 4), outline=rgb(BR), width=4); c = rgb(BR)
    if icone == "cabide": d.arc((52, 18, 78, 44), 150, 90, fill=c, width=6); d.line([(65, 44), (65, 54)], fill=c, width=6); d.line([(65, 54), (22, 92), (108, 92), (65, 54)], fill=c, width=8, joint="curve")
    elif icone == "sino": d.pieslice((28, 26, 102, 128), 180, 360, fill=c); d.rectangle((20, 82, 110, 94), fill=c); d.ellipse((58, 16, 72, 30), fill=c)
    else: d.ellipse((26, 26, 102, 102), outline=c, width=8); d.line([(64, 40), (64, 88)], fill=c, width=8); d.line([(42, 48), (86, 48)], fill=c, width=8)
    meio(d, 316, 45, titulo, 356, 58, c); meio(d, 316, 102, sub, 356, 25, c, "BarlowCondensed-SemiBold.ttf"); salva(o, nome)


def grandes():
    W, H = 512, 256; o = Image.new("RGB", (W, H)); d = ImageDraw.Draw(o)
    for k, (t, fu, tx) in enumerate([("NÃO ULTRAPASSE", AM, PR), ("EM MANUTENÇÃO", BR, AZ), ("ENTRADA PROIBIDA", VM, BR), ("PONTO DE ENCONTRO", VD, BR)]):
        y = k * 64; d.rectangle((0, y, W, y + 63), fill=rgb(fu))
        if k == 0:
            for x in range(-20, W + 20, 28): d.polygon([(x, y + 8), (x + 8, y), (x + 22, y), (x + 14, y + 8)], fill=rgb(PR)); d.polygon([(x, y + 63), (x + 8, y + 55), (x + 22, y + 55), (x + 14, y + 63)], fill=rgb(PR))
        else: d.rectangle((2, y + 2, W - 3, y + 61), outline=tuple(int(v * 0.8) for v in rgb(fu)), width=2)
        meio(d, W / 2, y + 31, t, W - 40, 46 if k else 42, rgb(tx))
    salva(o, "lb_signs_big", s=1)


PEQ = [(("ESCRITÓRIOS", "ADMINISTRAÇÃO A1", AZ), ("ESTOQUE", "SUBSOLO B2", AZ)), (("COZINHA", "SÓ FUNCIONÁRIOS", AZ), ("ROUPARIA", "ARMÁRIOS D1", AZ)), (("CÂMARA FRIA", "SÓ AUTORIZADOS", AZ), ("CONTROLE", "BATA ANTES DE ENTRAR", AZ)),
       (("MÁQUINAS", "NÃO ENTRE", AZ), ("ARQUIVO", "SÓ COM CARTÃO", AZ)), (("ISOLADO", "DESDE DOMINGO", VM), ("SEGURANÇA", "PLANTÃO 24 H", AZ)), (("REJEITO", "NÃO ABRA", AM), ("FRÁGIL", "ESTE LADO PARA CIMA", AM)),
       (("INCÊNDIO", "QUEBRE O VIDRO", VM), ("SOCORRO", "LAVA-OLHOS", VD)), (("CUIDADO", "PISO MOLHADO", AM), ("EMERGÊNCIA", "DISQUE 9", VM))]


def pequenas():
    W, H = 512, 512; o = Image.new("RGB", (W, H), rgb(BR)); d = ImageDraw.Draw(o)
    for j, l in enumerate(PEQ):
        for i, (t, s, c) in enumerate(l):
            x, y = i * 256, j * 64; d.rectangle((x + 2, y + 2, x + 253, y + 61), fill=rgb(c)); tx = rgb(PR if c == AM else BR); meio(d, x + 128, y + 22, t, 236, 31, tx); meio(d, x + 128, y + 52, s, 236, 16, tx, "BarlowCondensed-SemiBold.ttf")
    salva(o, "lb_signs_small", s=2)


def cartazes():
    o = Image.new("RGB", (512, 512), rgb("cfccc2")); d = ImageDraw.Draw(o); B = "BarlowCondensed-SemiBold.ttf"; p = rgb(PR); linha = lambda x, y, t, tam=21, c=p: d.text((x, y), t, font=fo(B, tam), fill=c, anchor="lm")
    for i, j in ((0, 0), (1, 0), (0, 1), (1, 1)): d.rectangle((i * 256 + 1, j * 256 + 1, i * 256 + 254, j * 256 + 254), outline=rgb("a8a498"), width=2)
    d.rectangle((12, 10, 243, 58), fill=rgb(AM)); meio(d, 128, 33, "ATENÇÃO", 210, 36, p); d.polygon([(128, 74), (184, 170), (72, 170)], outline=p, width=9); d.rectangle((124, 104, 132, 140), fill=p); d.ellipse((123, 148, 133, 158), fill=p); meio(d, 128, 198, "OLHE ANTES DE PISAR", 224, 24, p, B); meio(d, 128, 226, "TEM UM DEGRAU A MAIS", 224, 20, p, B)
    d.rectangle((264, 10, 499, 58), fill=rgb("2352a0")); meio(d, 382, 33, "LAVE AS MÃOS", 216, 36, rgb(BR)); [linha(280, 86 + k * 32, "%d   %s" % (k + 1, t), 25) for k, t in enumerate(("MOLHE", "SABÃO, 20 SEGUNDOS", "ENXÁGUE", "SEQUE BEM", "CONTE OS DEDOS"))]
    d.rectangle((12, 268, 243, 312), fill=rgb(VD)); meio(d, 128, 289, "ROTA DE FUGA", 210, 32, rgb(BR)); d.rectangle((28, 330, 228, 494), outline=p, width=4); d.line((120, 330, 120, 450), fill=p, width=4); d.line((120, 400, 228, 400), fill=p, width=4)      # a rota da a volta e termina onde comecou
    v = rgb(VD); d.line([(176, 436), (176, 474), (74, 474), (74, 360)], fill=v, width=7); d.line([(74, 360), (74, 418), (150, 418)], fill=v, width=7); d.polygon([(150, 406), (172, 418), (150, 430)], fill=v); d.ellipse((168, 427, 184, 443), fill=rgb(VM)); meio(d, 176, 386, "VOCÊ ESTÁ AQUI", 100, 17, rgb(VM), B)
    meio(d, 382, 290, "AVISO", 216, 38, p); [linha(276, 328 + k * 25, t, 21) for k, t in enumerate(("A ESCALA DA NOITE", "MUDOU.", "QUEM NÃO ACHAR O", "PRÓPRIO NOME VOLTA", "AO COMEÇO DA LISTA.", "", "DÚVIDAS: RAMAL 214"))]
    salva(o, "lb_int_posters", 7, 3)


def telas():
    o = Image.open(ORIG + "lb_int_screens.png").convert("RGB"); fundo = o.getpixel((130, 66)); d = ImageDraw.Draw(o); c = rgb("5d9fb4"); d.rectangle((129, 65, 190, 126), fill=fundo)      # no lugar do pinheiro, um olho
    for k in range(-24, 25): h = 15 * math.sqrt(max(0.0, 1 - (k / 25) ** 2)) ** 1.6; d.point((160 + k, 96 - h), fill=c); d.point((160 + k, 95 - h), fill=c); d.point((160 + k, 96 + h), fill=c); d.point((160 + k, 97 + h), fill=c)
    d.ellipse((152, 88, 168, 104), outline=c, width=2); d.rectangle((158, 94, 162, 98), fill=c); o.save(T + "psx_lb_int_screens.png"); open(T + "psx_lb_int_screens.png.import", "w", encoding="utf-8", newline="\n").write(IMPORT) if not os.path.exists(T + "psx_lb_int_screens.png.import") else None; print("ok lb_int_screens", o.size)


def miudas():
    o = Image.new("RGB", (128, 32), rgb("d8d6c8")); d = ImageDraw.Draw(o); d.rectangle((0, 0, 127, 31), outline=rgb("6a6a62"), width=2); meio(d, 64, 15, "TUR 4471", 112, 27, rgb(PR), "BarlowCondensed-SemiBold.ttf"); salva(o, "lb_car_plate", 5, 4)
    o = Image.new("RGB", (128, 128), rgb(AM)); d = ImageDraw.Draw(o); d.rectangle((5, 5, 122, 122), outline=rgb(PR), width=5); d.polygon([(74, 18), (36, 70), (60, 70), (50, 110), (92, 54), (66, 54)], fill=rgb(PR)); salva(o, "lb_sign_radiation", 7, 5)


if __name__ == "__main__":
    principal("lb_sign_main", "T.U.R.", "CONSERVAÇÃO E REPAROS", "t"); principal("lb_sign_main_box_truck", "T.U.R. MODAS", "UNIFORMES PARA TODA OCASIÃO", "cabide"); principal("lb_sign_main_lab_reception_desk", "RECEPÇÃO", "TOQUE O SINO UMA VEZ", "sino")
    grandes(); pequenas(); cartazes(); telas(); miudas()
