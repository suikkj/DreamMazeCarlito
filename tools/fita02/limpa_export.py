#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""O que o exportador deve deixar de fora: material baixado que nada no jogo cita.

  C:/Python312/python.exe tools/fita02/limpa_export.py            mostra a conta e reescreve o exclude_filter
  C:/Python312/python.exe tools/fita02/limpa_export.py --mostra   só mostra

Um modelo ou textura conta como usado se o nome aparece em qualquer script, cena, shader ou dado lido pelo jogo, inclusive
montado por formato ("lixo_%d") ou por começo ("lixo_" + algo), ou se um GLB nosso usa a textura. Na dúvida, fica dentro.
"""
import glob
import json
import os
import re
import struct
import sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")).replace("\\", "/") + "/"
PH = "assets/fita02/ph/"
FIXO = "tests/*,docs/*,shots*,shots/*,LOTE*,installer/*,build/*,_legacy/*,tools/*,.hermes/*,*.md"


def ler(p):
    try:
        return open(p, encoding="utf-8", errors="ignore").read()
    except OSError:
        return ""


def fontes():
    f = []
    for m in ("scripts/**/*.gd", "scenes/**/*.tscn", "shaders/**/*.gdshader", "data/**/*.json", "assets/**/*.tres", "assets/**/*.tscn"):
        f += glob.glob(R + m, recursive=True)
    f = [x.replace("\\", "/") for x in f] + [R + "project.godot"]
    return [x for x in f if not x.endswith("data/fita02/modelos.json") and "/scripts/test/" not in x and "/scenes/test/" not in x]


def materiais_de_glb():
    nomes = set()
    for p in glob.glob(R + "assets/fita0[12]/mod/*.glb"):
        with open(p, "rb") as f:
            h = f.read(20)
            if h[:4] != b"glTF":
                continue
            j = json.loads(f.read(struct.unpack("<I", h[12:16])[0]).decode("utf-8", "ignore"))
        nomes |= {m.get("name", "") for m in j.get("materials", [])}
    return {parte for n in nomes for parte in n.split("|")}          # "ph|tijolo|...", "uv|capim|...", "uvn|casca|...": qualquer pedaço que seja nome de textura


def importado(pasta, cond=lambda f: True):
    t = 0
    for base, _ds, fs in os.walk(R + pasta, followlinks=True):
        for f in fs:
            if f.endswith(".import") and cond(f):
                q = re.search(r"dest_files=\[([^\]]*)\]", ler(os.path.join(base, f)))
                for p in re.findall(r'"res://([^"]+)"', q[1] if q else ""):
                    if os.path.exists(R + p):
                        t += os.path.getsize(R + p)
    return t


def main():
    tudo = "\n".join(ler(f) for f in fontes())
    lits = set(re.findall(r'"([^"\n]{2,160})"', tudo))

    def fim(x):
        return re.sub(r"\.(glb|gltf|jpg|png|ogg|wav|tscn|tres|json)$", "", x.split("/")[-1].split("|")[-1])

    formatos, comecos = [], set()
    for x in lits:
        s = fim(x)
        if " " in s:
            continue
        if "%" in x and len(re.sub(r"[^A-Za-z]", "", re.sub(r"%0?\d*[dsx]", "", s))) >= 3:
            formatos.append(re.compile("^" + re.sub(r"%0?\d*[dsx]", r"[\\w-]+", re.escape(s).replace(r"\%", "%")) + "$"))
        if s.endswith(("_", "-")) and len(s) >= 4:
            comecos.add(s)

    def usado(i):
        return re.search(r"(?<![A-Za-z0-9_])" + re.escape(i) + r"(?![A-Za-z0-9])", tudo) or any(f.match(i) for f in formatos) or any(i.startswith(c) for c in comecos)

    fora = []
    mods = sorted(d for d in os.listdir(R + PH + "mod") if os.path.isdir(R + PH + "mod/" + d))
    sobra_m = [m for m in mods if not usado(m)]
    fora += [PH + "mod/%s/*" % m for m in sobra_m]
    de_glb = materiais_de_glb()
    texs = sorted({re.sub(r"_(diff|nor|arm)\.jpg$", "", f) for f in os.listdir(R + PH + "tex") if f.endswith(".jpg")})
    sobra_t = [t for t in texs if t not in de_glb and not usado(t)]
    fora += [PH + "tex/%s_*" % t for t in sobra_t]
    catalogo = {v["path"].replace("res://", "") for k, v in json.load(open(R + "data/fita02/modelos.json", encoding="utf-8")).items() if usado(k)}
    citados = catalogo | set(re.findall(r'(assets_sourced/[^"\s%*]+)', tudo))
    pacotes = []
    for base, ds, _fs in os.walk(R + "assets_sourced", followlinks=True):
        rel = os.path.relpath(base, R).replace("\\", "/")
        if rel.count("/") == 2 or (rel.count("/") == 1 and not ds):
            if not any(c.startswith(rel + "/") or rel.startswith(c.rstrip("/")) for c in citados):
                pacotes.append(rel)
            ds[:] = []
    pacotes = [p for p in pacotes if importado(p) > 2e6]      # os pequenos podem ser textura de um modelo usado: não vale o risco
    fora += [p + "/*" for p in pacotes]
    mb = lambda n: "%.0f MB" % (n / 1e6)  # noqa: E731
    print("modelos ph fora: %d de %d (%s)" % (len(sobra_m), len(mods), mb(sum(importado(PH + "mod/" + m) for m in sobra_m))))
    print("texturas ph fora: %d de %d (%s)" % (len(sobra_t), len(texs), mb(importado(PH + "tex", lambda f: re.sub(r"_(diff|nor|arm)\.jpg\.import$", "", f) in sobra_t))))
    print("pacotes fora: %d (%s) %s" % (len(pacotes), mb(sum(importado(p) for p in pacotes)), ", ".join(pacotes)))
    if "--mostra" in sys.argv:
        return 0
    cam = R + "export_presets.cfg"
    t = open(cam, encoding="utf-8", newline="").read()
    t, n = re.subn(r'exclude_filter="[^"]*"', lambda _m: 'exclude_filter="%s"' % ",".join([FIXO] + fora), t)
    open(cam, "w", encoding="utf-8", newline="").write(t)
    print("export_presets.cfg: %d filtros reescritos" % n)
    return 0


if __name__ == "__main__":
    sys.exit(main())
