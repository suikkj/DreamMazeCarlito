# -*- coding: utf-8 -*-
"""juntas_mascote.py  Esqueleto do Mascote, usado pelo pintor (Python comum) e pelo montador (Blender)."""
import numpy as np
QUADRIL, JOELHO, TORNO = (0.120, 0.0, 0.66), (0.138, -0.015, 0.39), (0.145, 0.012, 0.135)
OMBRO, COTOV, PULSO = (0.200, 0.0, 1.135), (0.352, 0.0, 0.930), (0.478, -0.030, 0.735)
CAB = np.array([0.0, -0.015, 1.488]); ALT = 1.95
J = dict(quadril=(0, 0.02, 0.70), coluna1=(0, 0.02, 0.80), coluna2=(0, 0.02, 0.93), peito=(0, 0.01, 1.05), pescoco=(0, 0.0, 1.20), cabeca=(0, -0.01, 1.30), topo=(0, -0.015, 1.80))
_d = np.array(PULSO) - np.array(COTOV); DM = _d / np.linalg.norm(_d)
for _l, _s in (("E", 1), ("D", -1)):
    _e = lambda p: tuple(np.array(p, float) * [_s, 1, 1])
    J.update({"clavicula_" + _l: _e((0.05, 0, 1.13)), "braco_" + _l: _e(OMBRO), "antebraco_" + _l: _e(COTOV), "antebraco2_" + _l: _e((np.array(COTOV) + PULSO) / 2), "mao_" + _l: _e(PULSO), "medio1_" + _l: _e(np.array(PULSO) + DM * 0.09), "indicador1_" + _l: _e(np.array(PULSO) + DM * 0.09 + [0, -0.035, 0]), "minimo1_" + _l: _e(np.array(PULSO) + DM * 0.09 + [0, 0.035, 0]), "coxa_" + _l: _e(QUADRIL), "canela_" + _l: _e(JOELHO), "pe_" + _l: _e(TORNO), "artelhos_" + _l: _e((0.175, -0.26, 0.055)), "artelhos4_" + _l: _e((0.19, -0.42, 0.055))})
