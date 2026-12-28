"""camadas.py   lê planos/<andar>_faces.json (planos.sh) e escreve data/fita02/camadas.json

Partes do mesmo modelo com faces no mesmo plano piscam. A de menor área sobe uma camada (0,15 mm, em Fita02Andar._vestir).
Rodar de novo só acrescenta: o que já está na tabela já não aparece empatado nas faces."""
import json, os
from collections import defaultdict

AQUI = os.path.dirname(os.path.abspath(__file__))
SAIDA = os.path.join(AQUI, "..", "..", "data", "fita02", "camadas.json")
tab = json.load(open(SAIDA, encoding="utf-8")) if os.path.exists(SAIDA) else {}
pares = defaultdict(float)
area = {}
for b in "abcdefghijkl":
    arq = "C:/dm-work/f02/planos/%s_faces.json" % b
    if not os.path.exists(arq):
        continue
    for f in json.load(open(arq, encoding="utf-8")):
        a, c = f["a"], f["b"]
        a["s"], c["s"] = int(a["s"]), int(c["s"])                      # o Godot regrava inteiro como decimal
        if a["no"] != c["no"] or "#" not in a["no"] or abs(f["gap"]) >= 0.02 or a["s"] == c["s"]:
            continue
        nome, parte, _ = a["no"].split("#")
        for o in (a, c):
            area[(nome, parte, o["s"])] = (o["am"], ".gdshader" in o["mat"])
        pares[(nome, parte, min(a["s"], c["s"]), max(a["s"], c["s"]))] += f["area"]
nivel = lambda n, p, s: tab.get(n, {}).get(p, {}).get(str(s), 0)
novos = 0
for (nome, parte, s, t), _ in sorted(pares.items(), key=lambda q: -q[1]):
    if nivel(nome, parte, s) != nivel(nome, parte, t):
        continue
    A, B = area[(nome, parte, s)], area[(nome, parte, t)]
    sobe = t if (B[0] <= A[0] and not B[1]) or A[1] else s        # a menor; shader próprio não sabe crescer
    tab.setdefault(nome, {}).setdefault(parte, {})[str(sobe)] = max(nivel(nome, parte, s), nivel(nome, parte, t)) + 1
    novos += 1
json.dump(tab, open(SAIDA, "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=1, sort_keys=True)
print("modelos na tabela:", len(tab), "| pares novos:", novos)
