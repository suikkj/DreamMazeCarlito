#!/usr/bin/env python3
"""Escreve o .import das texturas 3D da Fita 02 antes do primeiro --import: comprimida na placa de vídeo, com
mipmaps, e mapa normal marcado como normal. Sem isso o Godot importa sem mipmap e a textura cintila de longe.
  python3.12 tools/fita02/preparar_import.py [pasta ...]   (padrão: assets/fita02/ph assets/fita02/mod assets/fita02/tex)"""
import os, sys
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODELO = """[remap]

importer="texture"
type="CompressedTexture2D"

[params]

compress/mode=2
compress/high_quality=%s
compress/lossy_quality=0.7
compress/hdr_compression=1
compress/normal_map=%d
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
"""
n = 0
for pasta in sys.argv[1:] or ["assets/fita02/ph", "assets/fita02/mod", "assets/fita02/tex"]:
    for d, _, fs in os.walk(os.path.join(RAIZ, pasta)):
        for f in fs:
            if not f.lower().endswith((".jpg", ".jpeg", ".png")): continue
            p = os.path.join(d, f) + ".import"
            if os.path.exists(p): continue
            nor = "_nor" in f.lower() or "normal" in f.lower()
            open(p, "w", encoding="utf-8", newline="\n").write(MODELO % ("false", 1 if nor else 2)); n += 1
print("preparados", n)
