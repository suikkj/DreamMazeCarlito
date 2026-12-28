#!/usr/bin/env python3
"""Esboços dos andares ainda não construídos: uma caixa com luz e o ponto "inicio".
Substituir o arquivo do andar de verdade quando ele chegar; este gerador só escreve onde não há o arquivo.
Uso: python3.12 tools/fita02/esbocos.py"""
import json, os, sys
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
D = os.path.join(RAIZ, "scripts/fita02/andares")
NOMES = {"b": ("b_vila", "Andar 1 · Vila de tijolo preto"), "c": ("c_piscinas", "Andar 4 · Piscinas"),
         "d": ("d_fliperama", "Andar 3 · Fliperama da PGPM"), "e": ("e_escola", "Andar 7 · Escola noturna"),
         "f": ("f_shopping", "Andar 6 · Shopping"), "g": ("g_praia", "Andar 10 · Praia sem mar"),
         "h": ("h_hotel", "Andar 9 · Hotel"), "i": ("i_conjunto", "Andar 13 · Conjunto habitacional"),
         "j": ("j_ginasio", "Andar 12 · Ginásio"), "k": ("k_jardim", "Jardim"), "l": ("l_campo", "Campo aberto")}
MODELO = """extends Fita02Andar
## ESBOÇO de {nome} ({titulo}). Uma caixa com o ponto de partida: existe só para o jogo não travar
## ao chegar por uma escada. Substitua pelo andar de verdade.

func construir() -> void:
	var m := pbr("concrete_wall_006", 3.0, Color("c8beac"))
	var f := pbr("concrete_floor_02", 2.4, Color("b2a896"))
	piso(-6.3, -6.3, 6.3, 6.3, 0.0, f, 0.4)
	teto(-6.3, -6.3, 6.3, 6.3, 4.0, m, 0.3)
	parede(Vector3(-6, 0, -6), Vector3(6, 0, -6), 4.0, 0.3, m)
	parede(Vector3(6, 0, -6), Vector3(6, 0, 6), 4.0, 0.3, m)
	parede(Vector3(6, 0, 6), Vector3(-6, 0, 6), 4.0, 0.3, m)
	parede(Vector3(-6, 0, 6), Vector3(-6, 0, -6), 4.0, 0.3, m)
	luz(Vector3(0, 3.5, 0), Color("ffe2b0"), 1.4, 12.0)
	ponto("inicio", Vector3(0, 0.05, 0), 0.0)
	assar_nav()


func roteiro() -> Array:
	return [["conferir", "esboço carregou", func() -> bool: return true]]
"""
if __name__ == "__main__":
    feito = []
    for b, (arq, titulo) in NOMES.items():
        p = os.path.join(D, arq + ".gd")
        if os.path.exists(p) and "--forcar" not in sys.argv:
            continue
        open(p, "w", encoding="utf-8", newline="\n").write(MODELO.format(nome=arq, titulo=titulo))
        feito.append(arq)
    print("esboços escritos:", ", ".join(feito) or "nenhum")
