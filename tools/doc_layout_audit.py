#!/usr/bin/env python3
"""Auditoria de layout dos designs de documentos do DreamMaze.

Roda `tools/gen_doc_designs.py` (importado como módulo, com OUT redirecionado para uma
pasta temporária) e registra a caixa de cada texto desenhado (bbox real do Pillow) e de
cada carimbo colado (retângulo girado). Grava `data/doc_layout.json`, que a fase de QA
`docs_layout` e o `static_checks.py` usam para garantir que nenhum design tem texto
sobreposto nem texto vazando da folha.

Uso:
    py -3.12 tools/doc_layout_audit.py            # regrava data/doc_layout.json
    py -3.12 tools/doc_layout_audit.py --check    # não grava; sai com 1 se achar problema

Regras (as mesmas da fase de QA):
  - margem de segurança: 20 px em toda a borda da folha;
  - sobreposição: interseção com >= 3 px de largura E >= 3 px de altura entre duas caixas.
"""
import importlib.util
import json
import os
import shutil
import sys
import tempfile

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GEN = os.path.join(ROOT, "tools", "gen_doc_designs.py")
OUT_JSON = os.path.join(ROOT, "data", "doc_layout.json")
MARGIN = 20.0
TOL = 3.0


def build(gen_path):
    tmp_out = tempfile.mkdtemp(prefix="dm_doc_layout_")
    os.environ["DOC_ONLY"] = ""
    spec = importlib.util.spec_from_file_location("gdd_audit", gen_path)
    gdd = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gdd)
    gdd.OUT = tmp_out

    records = []
    saved = {}
    orig_text = ImageDraw.ImageDraw.text
    orig_stamp = gdd.stamp
    orig_save = gdd.save

    def rec_text(self, xy, text, *args, **kwargs):
        fill = kwargs.get("fill", args[0] if len(args) > 0 else None)
        font = kwargs.get("font", args[1] if len(args) > 1 else None)
        stroke = kwargs.get("stroke_width", 0) or 0
        im = self._image
        try:
            bb = [float(v) for v in self.textbbox((float(xy[0]), float(xy[1])), str(text), font=font, stroke_width=stroke)]
        except Exception:
            bb = None
        records.append({"t": str(text), "bb": bb, "size": [int(im.size[0]), int(im.size[1])],
                        "fs": int(getattr(font, "size", 0) or 0)})
        return orig_text(self, xy, text, *args, **kwargs)

    def rec_stamp(img, text, xy, angle=-9.0, size=58, color=None, fnt=None, pad=26):
        f = fnt or gdd.DISP(size)
        dummy = ImageDraw.Draw(Image.new("RGBA", (10, 10)))
        tw = int(dummy.textlength(text, font=f))
        bw, bh = tw + pad * 2, size + pad * 2
        rot = Image.new("RGBA", (bw, bh), (0, 0, 0, 0)).rotate(angle, expand=True, resample=Image.BICUBIC)
        records.append({"t": "[CARIMBO] " + text, "bb": [float(xy[0]), float(xy[1]), float(xy[0] + rot.size[0]), float(xy[1] + rot.size[1])],
                        "size": [int(img.size[0]), int(img.size[1])], "fs": int(size)})
        return orig_stamp(img, text, xy, angle=angle, size=size, color=color, fnt=fnt, pad=pad)

    def rec_save(img, name):
        orig_save(img, name)
        w, h = img.size
        saved[name] = {"size": [w, h], "boxes": [r for r in records if r["size"] == [w, h] and r["bb"]]}
        records.clear()

    ImageDraw.ImageDraw.text = rec_text
    gdd.stamp = rec_stamp
    gdd.save = rec_save
    try:
        gdd.main()
    finally:
        ImageDraw.ImageDraw.text = orig_text
        shutil.rmtree(tmp_out, ignore_errors=True)
    return saved


def overlap_px(a, b):
    iw = max(0.0, min(a[2], b[2]) - max(a[0], b[0]))
    ih = max(0.0, min(a[3], b[3]) - max(a[1], b[1]))
    return iw, ih


def problems(entry, margin=MARGIN, tol=TOL):
    """Devolve (sobreposicoes, vazamentos) de uma entrada {size, boxes:[[x0,y0,x1,y1,fs,texto],...]}."""
    w, h = entry["size"]
    boxes = entry["boxes"]
    ov, oob = [], []
    for i, a in enumerate(boxes):
        bb = a[:4]
        if bb[0] < margin or bb[1] < margin or bb[2] > w - margin or bb[3] > h - margin:
            oob.append({"t": a[5] if len(a) > 5 else "", "bb": bb})
        for b in boxes[i + 1:]:
            iw, ih = overlap_px(bb, b[:4])
            if iw >= tol and ih >= tol:
                ov.append({"a": a[5] if len(a) > 5 else "", "b": b[5] if len(b) > 5 else "",
                           "iw": round(iw, 1), "ih": round(ih, 1)})
    return ov, oob


def main():
    check = "--check" in sys.argv
    saved = build(GEN)
    designs = {}
    bad = 0
    for name in sorted(saved):
        info = saved[name]
        boxes = []
        for b in info["boxes"]:
            bb = [round(v, 1) for v in b["bb"]]
            boxes.append([bb[0], bb[1], bb[2], bb[3], b["fs"], b["t"]])
        entry = {"size": info["size"], "boxes": boxes}
        ov, oob = problems(entry)
        if ov or oob:
            bad += 1
            print("PROBLEMA %-28s sobrepostos=%d vazando=%d" % (name, len(ov), len(oob)))
            for o in ov[:6]:
                print("    colide: %r x %r (%s x %s px)" % (o["a"][:40], o["b"][:40], o["iw"], o["ih"]))
            for o in oob[:6]:
                print("    vaza:   %r %s" % (o["t"][:50], o["bb"]))
        designs["res://assets/docs/" + name] = entry
    print("designs auditados: %d | com problema: %d" % (len(designs), bad))
    if check:
        return 1 if bad else 0
    data = {
        "gerado_por": "tools/doc_layout_audit.py",
        "margem_px": MARGIN,
        "tolerancia_px": TOL,
        "designs": designs,
    }
    os.makedirs(os.path.dirname(OUT_JSON), exist_ok=True)
    with open(OUT_JSON, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    print("gravado", os.path.relpath(OUT_JSON, ROOT).replace("\\", "/"))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
