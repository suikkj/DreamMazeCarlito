"""Fita 02 (Oribela): traz as imagens base do Setor 05 do site RAM para o jogo.

- copia os PNG/JPG byte a byte para assets/fita02/setor05/<pacote>/;
- renderiza os 2 PDFs do RAM-506 em PNG (o Godot nao abre PDF);
- extrai as paredes das 13 plantas do RAM-502 para data/fita02/plantas_502.json
  (mesmo formato de bits do MazeGen: N=1 E=2 S=4 W=8);
- escreve o catalogo data/fita02/imagens.json (SEM resposta de enigma).
uso: python3.12 tools/fita02/importar_setor05.py
"""
import glob, hashlib, json, os, shutil
import fitz
from PIL import Image

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SITE = os.path.abspath(os.path.join(RAIZ, "..", "Sites", "RegressaoAMedia", "public", "arquivos", "s5"))
DEST = os.path.join(RAIZ, "assets", "fita02", "setor05")
DADOS = os.path.join(RAIZ, "data", "fita02")
# pacote -> altura do papel/objeto no mundo, em metros
ALTURA = {"502": 0.42, "503": 0.30, "504": 1.10, "505": 0.09, "506": 0.32, "507": 1.60, "508": 0.55, "510": 0.16, "511": 0.22, "512": 0.14}
ALTURA_ARQ = {"RAM-510_andar11_chao": 2.40, "RAM-503_fita_maquina": 0.10}


def sha(p):
    return hashlib.sha256(open(p, "rb").read()).hexdigest()


def plantas():
    """Le as paredes nos pixels do PNG (celula de 50 px, origem 170,210)."""
    n, cel, x0, y0 = 18, 50, 170, 210
    out = {}
    for p in sorted(glob.glob(os.path.join(DEST, "502", "*folha_*.png"))):
        im = Image.open(p).convert("L")

        def risco(x, y):
            return min(im.getpixel((x + a, y + b)) for a in (-1, 0, 1) for b in (-1, 0, 1)) < 140

        # linhas desenhadas: a parede oeste (x0) para onde o desenho para
        rows = 0
        while rows < n and risco(x0, y0 + rows * cel + cel // 2):
            rows += 1
        w = []
        for r in range(rows):
            linha = []
            for c in range(n):
                cx, cy = x0 + c * cel + cel // 2, y0 + r * cel + cel // 2
                b = 0
                if risco(cx, cy - cel // 2): b |= 1
                if risco(cx + cel // 2, cy): b |= 2
                if risco(cx, cy + cel // 2): b |= 4
                if risco(cx - cel // 2, cy): b |= 8
                linha.append(b)
            w.append(linha)
        # coerencia: a parede de uma celula tem de existir na vizinha
        for r in range(rows):
            for c in range(n):
                if c + 1 < n: assert bool(w[r][c] & 2) == bool(w[r][c + 1] & 8), (p, r, c)
                if r + 1 < rows: assert bool(w[r][c] & 4) == bool(w[r + 1][c] & 1), (p, r, c)
        abertas = sum(1 for c in range(n) if not w[rows - 1][c] & 4)
        # a faixa abaixo do desenho e chao aberto ("o que ainda nao foi desenhado")
        vis, pil = {"faixa"}, ["faixa"]
        while pil:
            a = pil.pop()
            viz = [(rows - 1, c) for c in range(n) if not w[rows - 1][c] & 4] if a == "faixa" else []
            if a != "faixa":
                r, c = a
                if not w[r][c] & 1: viz.append((r - 1, c))
                if not w[r][c] & 2: viz.append((r, c + 1))
                if not w[r][c] & 4: viz.append((r + 1, c) if r + 1 < rows else "faixa")
                if not w[r][c] & 8: viz.append((r, c - 1))
            for v in viz:
                if v not in vis: vis.add(v); pil.append(v)
        nome = os.path.basename(p)[8:-4]
        out[nome] = {"cols": n, "rows": rows, "saidas_para_faixa": abertas, "celulas_alcancaveis": len(vis) - 1, "walls": w}
    return out


def main():
    os.makedirs(DADOS, exist_ok=True)
    itens = []
    fontes = sorted(f for f in os.listdir(SITE) if f.lower().endswith((".png", ".jpg", ".pdf")))
    for f in fontes:
        pac = f[4:7]
        os.makedirs(os.path.join(DEST, pac), exist_ok=True)
        src = os.path.join(SITE, f)
        nome, ext = os.path.splitext(f)
        if ext == ".pdf":
            dst = os.path.join(DEST, pac, nome + ".png")
            d = fitz.open(src); assert len(d) == 1
            d[0].get_pixmap(dpi=200, alpha=False).save(dst); origem = "render 200 dpi do PDF"
        else:
            dst = os.path.join(DEST, pac, f)
            shutil.copyfile(src, dst); origem = "copia identica"
            assert sha(src) == sha(dst)
        w, h = Image.open(dst).size
        alt = next((v for k, v in ALTURA_ARQ.items() if nome.startswith(k)), ALTURA[pac])
        itens.append({"id": nome, "pacote": pac, "path": "res://" + os.path.relpath(dst, RAIZ).replace(os.sep, "/"),
                      "px": [w, h], "altura_m": alt, "origem": origem, "sha256": sha(dst)})
    json.dump({"fonte": "Sites/RegressaoAMedia/public/arquivos/s5", "itens": itens},
              open(os.path.join(DADOS, "imagens.json"), "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1)
    pl = plantas()
    json.dump(pl, open(os.path.join(DADOS, "plantas_502.json"), "w", encoding="utf-8", newline="\n"), separators=(",", ":"))
    cont = {}
    for i in itens: cont[i["pacote"]] = cont.get(i["pacote"], 0) + 1
    print("imagens:", len(itens), cont)
    for k, v in pl.items():
        print(k, "18x%d" % v["rows"], "alcanca %d/%d" % (v["celulas_alcancaveis"], 18 * v["rows"]), "saidas p/ faixa", v["saidas_para_faixa"])


if __name__ == "__main__":
    main()
