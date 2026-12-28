#!/usr/bin/env python3
"""As três músicas do Passo Certo e a da Rota 13, com as setas saindo da mesma partitura.
  python3.12 tools/fita02/jogos_a/musicas.py [1 2 3 rota]
Saída: assets/fita02/jogos/passo_1..3.ogg, rota_musica.ogg e data/fita02/passo_certo.json.
Sincronia: a nota entra na amostra round(t*44100) e a seta recebe o mesmo t. Nada é medido depois."""
import json, os, sys
import numpy as np
import soundfile as sf
from sintese import *

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
SAI = os.path.join(RAIZ, "assets/fita02/jogos"); os.makedirs(SAI, exist_ok=True)

AC = {  # acordes em posição fechada, na região do meio
    "Am7": "A3 C4 E4 G4", "Fmaj7": "A3 C4 E4 F4", "F": "A3 C4 F4", "C": "G3 C4 E4", "G": "G3 B3 D4", "Dm7": "A3 C4 D4 F4", "Em7": "G3 B3 D4 E4",
    "A7": "G3 A3 C#4 E4", "D": "A3 D4 F#4", "A": "A3 C#4 E4", "D7": "A3 C4 D4 F#4", "E7": "G#3 B3 D4 E4", "Em": "G3 B3 E4", "B7": "A3 B3 D#4 F#4", "Am": "A3 C4 E4",
    "F#7": "A#3 C#4 E4 F#4", "Cmaj7": "G3 B3 C4 E4", "C#o": "G3 A#3 C#4 E4", "Bm7": "F#3 A3 B3 D4", "Gmaj7": "F#3 G3 B3 D4", "Eb7": "G3 Bb3 Db4 Eb4", "D9": "F#3 A3 C4 E4"}
RAIZ_AC = {"C#o": "C#2", "F#7": "F#2", "Eb7": "Eb2", "Bm7": "B1", "B7": "B1"}


def raiz(ac):
    if ac in RAIZ_AC: return midi(RAIZ_AC[ac])
    n = midi(ac[0] + ("#" if ac[1:2] == "#" else "b" if ac[1:2] == "b" else "") + "2")
    return n if n <= midi("G2") else n - 12


def notas(ac, tr=0): return [midi(n) + tr for n in AC[ac].split()]


def ler(frase, inicio, tr=0, comp=4.0):
    """'A4 C5=.75 r ~=.5 | ...' -> [(batida, duração, midi)]. Colcheia quando não diz; cada compasso tem de fechar."""
    out, b0 = [], inicio
    for bar in frase.split("|"):
        b = 0.0
        for tk in bar.split():
            n, _, d = tk.partition("="); d = float(d) if d else 0.5
            if n not in ("r", "~"): out.append((b0 + b, d, midi(n) + tr))
            b += d
        assert abs(b - comp) < 1e-6 or b > comp and bar is not None and abs(b - comp) <= 1, (bar, b)
        b0 += comp
    return out


# ------------------------------------------------------------------ setas
def carta(ev, bpm, inicio, por_s, salto, grade, comp=4):
    """Escolhe as notas que viram seta: as mais fortes primeiro, com distância mínima `salto` (batidas), até
    a densidade `por_s` em cada dupla de compassos. A direção segue o desenho da melodia: grave à
    esquerda, agudo à direita (esquerda, baixo, cima, direita)."""
    seg = 60 / bpm; ev = sorted({round(b, 4): (b, d, n) for b, d, n in ev}.values()); jan = comp * 2; esc = []
    for w in range(int(ev[-1][0] // jan) + 1):
        aqui = [e for e in ev if w * jan <= e[0] < (w + 1) * jan and abs(e[0] / grade - round(e[0] / grade)) < 1e-3]
        peso = lambda e: (3.0 if e[0] % comp == 0 else 2.2 if e[0] % 2 == 0 and comp == 4 else 1.6 if e[0] % 1 == 0 else 0.7) + min(e[1], 2) * 0.55
        cota = round(jan * seg * por_s); quem = []
        for e in sorted(aqui, key=lambda e: (-peso(e), e[0])):
            if len(quem) >= cota: break
            if all(abs(e[0] - o[0]) >= salto - 1e-6 for o in quem + esc[-3:]): quem.append(e)
        esc += sorted(quem)
    out, ult, rep = [], -1, 0
    for i, (b, d, n) in enumerate(esc):
        viz = sorted({m for q, _, m in esc if abs(q - b) <= jan * 0.75}); k = viz.index(n) / max(1, len(viz) - 1)
        l = min(3, int(k * 4)) if len(viz) > 1 else (ult + 1) % 4
        if out and n == esc[i - 1][2]: l = ult if rep < 1 else (ult + 2) % 4
        elif l == ult: l = min(3, l + 1) if n > esc[i - 1][2] and l < 3 else max(0, l - 1) if l > 0 else l + 1
        rep = rep + 1 if l == ult else 0; ult = l
        out.append([round(inicio + b * seg, 4), l])
    return out


def escreve_ogg(caminho, x):
    """libsndfile-instalado aqui estoura ao receber 3 milhões de quadros de uma vez; grava em blocos."""
    n = len(x); bloco = 65536
    with sf.SoundFile(caminho, "w", samplerate=SR, channels=2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, n, bloco):
            f.write(x[i:i + bloco])


def grava(nome, x):
    x = pontas(x); escreve_ogg(os.path.join(SAI, nome + ".ogg"), x.astype(np.float32))
    y, _ = sf.read(os.path.join(SAI, nome + ".ogg")); m = min(len(x), len(y)); a, b = x[:m].mean(1), y[:m].mean(1)
    i = SR * 20; at = [(float(np.dot(a[i:i + SR * 4], b[i + k:i + k + SR * 4])), k) for k in range(-40, 41)]
    print("  %s: %.1f s, pico %.2f, rms %.1f dB, atraso do ogg %d amostras" % (nome, len(x) / SR, np.abs(x).max(), 20 * np.log10(np.sqrt((x ** 2).mean())), max(at)[1]))


# ------------------------------------------------------------------ 1. Pulso Sessenta
def bipe(f, dur=0.09, forca=1.0):
    k = int((dur + 0.02) * SR); t = np.arange(k) / SR
    return (np.sin(TAU * f * t) + 0.18 * np.sin(TAU * 2 * f * t)) * np.minimum(t / 0.003, 1) * np.clip((dur + 0.015 - t) / 0.015, 0, 1) * forca * 0.32


def coracao(forca=1.0):
    a = bumbo(1.0, 44, 92, 0.13); k = int(0.55 * SR); y = np.zeros(k); y[:len(a)] += a; d = int(0.21 * SR); n = min(len(a), k - d); y[d:d + n] += a[:n] * 0.62
    return filtro(y, "low", 900) * forca


def pulso_sessenta():
    BPM, INI = 120, 0.5; s = 60 / BPM; M = Mesa(0.5 + 34 * 4 * s + 2.2); T = lambda b: INI + b * s
    A = "A4 C5 E5=.75 D5=.75 C5 D5 E5 | E5=1 C5 A4 C5=1 D5 C5 | G4 C5 E5=.75 F5=.75 E5 D5 E5 | D5=1 B4 D5 G5=1.5 r |" \
        "A4 C5 E5=.75 D5=.75 C5 D5 E5 | E5=1 F5 G5 A5=1 G5 F5 | E5=.75 F5=.75 E5 D5=.75 C5=.75 D5 | D5=1 G5 F5 E5 D5 B4=1"
    B = "A5=.75 G5=.75 F5 G5 A5=1 C6 | B5=.75 A5=.75 G5=1.5 D5 G5 | G5=.75 E5=.75 D5 E5 G5=1 B5 | A5=1.5 E5 A5 B5 C6=1 |" \
        "C6=.75 B5=.75 A5 G5 A5=1 C6 | D6=.75 C6=.75 B5=1 G5 A5 B5 | C6=1.5 G5 E5 G5 C6 B5 | C6=2 r %s"
    mel = ler("r=2 B4 D5 G5 B5", 12) + ler(A, 16) + ler(B % "G5 E5 D5", 48) + ler("r=2 A4 C5 F5=1 | E5=.75 D5=.75 A4 D5 F5 A5=1 | C#6=1 A5 E5 G5 A5 B5 C#6", 84) \
        + ler(B % "G5 A5 B5", 96, 2) + ler("B5=.75 A5=.75 G5 A5 B5 C#6 A5 | D6=1 r=3", 128)
    pA, pB = "Am7 Fmaj7 C G Am7 Fmaj7 Dm7 G".split(), "F G Em7 Am7 F G C C".split()
    ac = [("Am7", 0), ("Am7", 0), ("Fmaj7", 0), ("G", 0)] + [(a, 0) for a in pA] + [(a, 0) for a in pB] + [("Am7", 0), ("F", 0), ("Dm7", 0), ("A7", 0)] + [(a, 2) for a in pB] + [("G", 0), ("D", 0)]
    for n, g, l, e, r in (("solo", 0.95, 0, 0.34, 0.16), ("dobra", 0.42, -0.35, 0.2, 0.2), ("arp", 0.36, 0, 0.35, 0.12), ("piano", 0.62, 0.22, 0.0, 0.16), ("baixo", 0.80, 0, 0, 0), ("colchao", 0.95, 0, 0, 0.3),
                          ("bumbo", 0.92, 0, 0, 0), ("caixa", 0.62, 0, 0, 0.18), ("chimbal", 0.40, 0.28, 0, 0.03), ("prato", 0.55, -0.2, 0, 0.2), ("bipe", 0.50, 0.42, 0.22, 0.25)):
        M.canal(n, g, l, e, r)
    M.c["piano"]["corte"] = (("high", 240)); M.c["arp"]["corte"] = ("high", 420)
    for b, d, n in mel:
        fim = b >= 96
        M.por("solo", T(b), solo_fm, n, d * s * 0.90, 1.0)
        if b >= 48 and b < 80 or fim: M.por("dobra", T(b), solo_pulso, terca(n, 2 if fim else 0), d * s * 0.86, 0.9)
        elif b >= 32: M.por("dobra", T(b), solo_pulso, n - 12, d * s * 0.6, 0.55, largura=0.5)
    for bar in range(34):
        nome, tr = ac[bar]; ch = notas(nome, tr); r = raiz(nome) + tr; b0 = bar * 4
        ref = 48 <= b0 < 80 or 96 <= b0 < 132; parada = 80 <= b0 < 96; intro = bar < 4; fim = bar == 33
        # monitor cardíaco: 60 por minuto, a piada do nome
        for k in (0, 2):
            if bar != 20 and not fim: M.por("bipe", T(b0 + k), bipe, hz("F#6" if 96 <= b0 else "E6"), 0.09, 1.0 if intro or parada else 0.6)
        if bar == 20: M.por("bipe", T(b0), bipe, hz("E6"), 4 * s * 0.97, 0.75)          # linha reta
        if intro and bar < 2 or parada and bar != 20:
            for k in (0, 2): M.por("bumbo", T(b0 + k), coracao, 1.05)
        if not (intro and bar < 2) and not parada and not fim:
            for k in range(4): M.por("bumbo", T(b0 + k), bumbo, 1.0)
            for k in (1, 3): M.por("caixa", T(b0 + k), palma, 0.9)
            if ref:
                for k in (1, 3): M.por("caixa", T(b0 + k), caixa, 0.8)
            for k in range(16): M.por("chimbal", T(b0 + k / 4), chimbal, (0.45, 0.25, 0.8, 0.3)[k % 4], aberto=(k % 4 == 2 and not intro))
        # baixo
        if not (intro and bar < 1) and bar != 20 and not fim:
            if parada: pat = [(0, 1.8, 0), (2, 1.8, 0)]
            elif ref: pat = [(k + o, 0.22 if o else 0.42, 12 if o else 0) for k in range(4) for o in (0, 0.5, 0.75)]
            else: pat = [(k + o, 0.3 if o == 0.5 else 0.2, 0 if o == 0.5 else 12) for k in range(4) for o in (0.5, 0.75)]
            for o, d, oi in pat: M.por("baixo", T(b0 + o), baixo_fm, r + oi, d * s, 1.0 if not oi else 0.8)
        # piano de pista
        if bar >= 4 and not parada and not fim:
            for o, d in ((0, 0.5), (0.75, 0.5), (1.5, 0.6), (2.5, 0.5), (3.25, 0.5)):
                for n in ch: M.por("piano", T(b0 + o), piano, n + 12, d * s, 0.95 if ref else 0.7)
        if ref or parada or bar in (2, 3): M.por("colchao", T(b0), colchao, tuple(n + (12 if n < 57 else 0) for n in ch), 4 * s, 1.0 if not intro else 0.6)
        # arpejo em semicolcheias, vai e volta
        if (bar >= 2 and not parada and not fim) or bar == 23:
            esc = [n + 12 for n in ch] + [n + 24 for n in ch[:3]]; ida = esc + esc[-2:0:-1]
            for k in range(16): M.por("arp", T(b0 + k / 4), arpejo, ida[(k + bar * 16) % len(ida)], 0.2 * s, 0.95 if k % 4 == 0 else 0.65, lado=0.6 * (-1) ** k)
        if bar in (4, 12, 24, 28, 33) or bar == 16: M.por("prato", T(b0), prato, 1.0 if bar != 16 else 0.6)
        if bar in (3, 11, 19, 31):            # viradas
            for k in range(8):
                M.por("caixa", T(b0 + 2 + k / 4), caixa, 0.35 + 0.08 * k) if k < 4 or bar != 19 else M.por("caixa", T(b0 + 2 + k / 4), tom, ("D3", "B2", "G2", "E2")[k - 4], 0.9)
        if bar == 23:
            for k in range(16): M.por("caixa", T(b0 + k / 4), caixa, 0.15 + 0.05 * k)
        if fim:
            for n in ch + [n + 12 for n in ch]: M.por("piano", T(b0), piano, n + 12, 1.2 * s, 1.0)
            M.por("bumbo", T(b0), bumbo, 1.1); M.por("caixa", T(b0), caixa, 1.0); M.por("baixo", T(b0), baixo_fm, r, 1.4 * s, 1.0); M.por("colchao", T(b0), colchao, tuple(n + 12 for n in ch), 2 * s, 1.0)
            for k in (2, 4): M.por("bipe", T(b0 + k), bipe, hz("F#6"), 0.09, 0.8)
    grava("passo_1", mestre(M.misturar(0.75 * s, 0.36, 1.0), -14.5))
    # nas partes sem melodia a seta segue o coração
    ev = mel + [(b, 0.5, n) for b, n in ((4, 57), (6, 60), (8, 64), (9, 60), (10, 64), (11, 67), (12, 69), (13, 64), (80, 57), (82, 57), (84, 60), (84.5, 60), (92, 73))]
    return dict(nome="PULSO SESSENTA", arquivo="passo_1", bpm=BPM, compasso=4, inicio=INI, dur=round(T(136) + 0.6, 3),
                secoes=[[T(0), "entrada", 0.3], [T(16), "a", 0.6], [T(48), "refrao", 1.0], [T(80), "parada", 0.15], [T(96), "refrao", 1.0], [T(132), "fim", 0.7]],
                notas=[carta(ev, BPM, INI, 0.95, 1.0, 1.0), carta(ev, BPM, INI, 1.6, 0.5, 0.5), carta(ev, BPM, INI, 2.35, 0.5, 0.25)])


def terca(n, tr=0):
    """Terça diatônica abaixo em dó maior (mais a transposição)."""
    esc = [0, 2, 4, 5, 7, 9, 11]; g = n - tr
    while g % 12 not in esc: g -= 1
    i = esc.index(g % 12); return g - g % 12 + (esc[i - 2] if i >= 2 else esc[i - 2] - 12) + tr


# ------------------------------------------------------------------ 2. Fila de Espera
def carimbo(forca=1.0):
    k = int(0.2 * SR); t = np.arange(k) / SR
    y = np.sin(TAU * (78 * t + 0.9 * (1 - np.exp(-t / 0.012)))) * np.exp(-t / 0.045) + 0.7 * filtro(ruido(k), "band", (500, 2600)) * np.exp(-t / 0.014)
    y[int(0.085 * SR):] += 0.28 * filtro(ruido(k), "band", (1500, 5000))[:k - int(0.085 * SR)] * np.exp(-t[:k - int(0.085 * SR)] / 0.012)     # a almofada solta
    return pcm8(np.tanh(1.9 * y)) * forca * 0.8


def tecla(forca=1.0, seed=0):
    k = int(0.06 * SR); t = np.arange(k) / SR; f = (2350, 2720, 3100, 2050)[seed % 4]
    y = (np.sin(TAU * f * t) + 0.6 * np.sin(TAU * f * 1.73 * t)) * np.exp(-t / 0.005) + 0.8 * ruido(k) * np.exp(-t / 0.003); d = int(0.028 * SR)
    y[d:] += 0.4 * y[:k - d]
    return filtro(y, "high", 900) * forca * 0.3


def carro_maquina(forca=1.0):
    k = int(0.26 * SR); t = np.arange(k) / SR
    return filtro(ruido(k), "band", (1400, 5200)) * (0.5 + 0.5 * np.sign(np.sin(TAU * 62 * t))) * np.minimum(t / 0.05, 1) * np.clip((0.26 - t) / 0.03, 0, 1) * forca * 0.4


def relogio(forca=1.0, alto=True):
    k = int(0.05 * SR); t = np.arange(k) / SR; f = 2100 if alto else 1500
    return (np.sin(TAU * f * t) + 0.5 * np.sin(TAU * f * 2.4 * t)) * np.exp(-t / 0.006) * forca * 0.45


def campainha(n, forca=1.0):
    k = int(1.5 * SR); t = np.arange(k) / SR; f = hz(n)
    return (np.sin(TAU * f * t) + 0.45 * np.sin(TAU * 2.0 * f * t) * np.exp(-t / 0.15) + 0.25 * np.sin(TAU * 3.01 * f * t) * np.exp(-t / 0.08)) * np.exp(-t / 0.42) * np.minimum(t / 0.002, 1) * forca * 0.40


def fila_de_espera():
    BPM, INI = 150, 0.5; s = 60 / BPM; M = Mesa(0.5 + 46 * 4 * s + 2.2); T = lambda b: INI + b * s
    A = "D5 D5 D5 B5=1 A5 G5 D5 | E5 E5 E5 C6=1 B5 A5 E5 | F#5 F#5 F#5 D6 C6 B5 A5 F#5 | G5 B5 D6=1 r=2 |" \
        "D5 D5 D5 B5=1 A5 G5 D5 | E5 E5 E5 D6=1 B5 G#5 E5 | C#6 B5 A5 G5 F#5 A5 C6 F#5 | G5=1 r G5 G5=1 r=1"
    A2 = "G5 F#5 G5 B5=1 A5 G5 D5 | G5 F#5 G5 C6=1 B5 A5 G5 | F#5 E5 F#5 D6 C6 B5 A5 F#5 | G5 B5 D6=1 r=2 |" \
         "G5 F#5 G5 B5=1 A5 G5 D5 | G#5 G5 G#5 D6=1 B5 G#5 E5 | C#6 A5 E5 G5 C6 A5 F#5 D5 | G5=1 r B5 G5=1 r=1"
    B = "E5=.75 F#5=.75 G5 B5=1 A5 G5 | F#5=.75 G5=.75 A5 B5=1 D#5 F#5 | G5=.75 A5=.75 B5 E6=1 D6 B5 | D6=1 B5 G#5 B5=1.5 B5 |" \
        "C6=.75 B5=.75 A5 E6=1 C6 A5 | B5=.75 A5=.75 G5 E5=1 G5 B5 | A#5 C#6 E6 C#6 A#5 F#5 A#5 C#6 | D#6=1 B5 F#5 B5=1 r=1"
    ESPERA = "E5=1.5 G5 B5=2 | A#5=1.5 G5 E5=2 | D5=1.5 F#5 A5=2 | G#5=1.5 F5 D5=1 E5=1 | C5=1.5 E5 G5=2 | F#5=1.5 E5 C5=1 D5=1 | B4=1 D5=1 F#5=2 | G5 G5 G5 Bb5 Db6=1 r=1"
    a1, a2, b1, ep, a3 = ler(A, 16), ler(A2, 48), ler(B, 80), ler(ESPERA, 112), ler(A, 144, 1)
    fim = ler("Ab5 r Eb5 r Ab5 C6 Eb6 r | Ab6=1 r=3", 176)
    mel = a1 + a2 + b1 + ep + a3 + fim
    hA = "G C D7 G G E7 A7/D7 G".split()
    har = ["G"] * 3 + ["D7"] + hA + hA + "Em B7 Em E7 Am Em F#7 B7".split() + "Cmaj7 C#o Bm7 E7 Am7 D9 Gmaj7 Eb7".split() + hA + ["G", "G"]
    for n, g, l, e, r in (("solo", 0.80, -0.08, 0.16, 0.12), ("palheta", 0.42, 0.3, 0, 0.12), ("resposta", 0.5, 0.35, 0.25, 0.2), ("piano", 0.62, 0.25, 0, 0.1), ("baixo", 0.95, 0, 0, 0), ("bumbo", 0.85, 0, 0, 0), ("caixa", 0.50, 0, 0, 0.12),
                          ("chimbal", 0.34, -0.3, 0, 0), ("carimbo", 0.72, 0.05, 0, 0.12), ("tecla", 0.50, -0.45, 0, 0.05), ("sineta", 0.62, 0.3, 0.12, 0.35), ("prato", 0.45, 0.2, 0, 0.2), ("relogio", 0.55, 0.15, 0, 0.1), ("eletrico", 0.8, 0, 0, 0.25)):
        M.canal(n, g, l, e, r)
    M.c["piano"]["corte"] = ("high", 260)
    for b, d, n in mel:
        if 112 <= b < 144: M.por("eletrico", T(b), eletrico, n, d * s * 0.95, 1.1); continue
        curto = min(d * s * 0.62, 0.30) if not 80 <= b < 112 else d * s * 0.85
        M.por("solo", T(b), solo_pulso, n, curto, 1.0)
        M.por("palheta", T(b), solo_pulso, n - 12, curto, 0.9, largura=0.5)
        if 80 <= b < 112 or 144 <= b: M.por("resposta", T(b), solo_fm, n, curto, 0.55)
    for bar in range(46):
        b0 = bar * 4; tr = 1 if bar >= 36 else 0; espera = 28 <= bar < 36; tenso = 20 <= bar < 28; intro = bar < 4; fecho = bar == 45
        partes = [(0, har[bar])] if "/" not in har[bar] else [(0, har[bar].split("/")[0]), (2, har[bar].split("/")[1])]
        ac = lambda o: [p for p in partes if p[0] <= o][-1][1]
        if intro and bar < 3:
            for k in range(4): M.por("relogio", T(b0 + k), relogio, 1.0, alto=k % 2 == 0)
        if bar == 0: M.por("sineta", T(b0), campainha, "B5", 1.0); M.por("sineta", T(b0 + 1), campainha, "G5", 1.0)
        if bar in (7, 15, 39): M.por("sineta", T(b0 + 2), campainha, midi("B5") + tr, 0.8); M.por("sineta", T(b0 + 3), campainha, midi("G5") + tr, 0.8)
        if fecho:
            M.por("carimbo", T(b0), carimbo, 1.3); M.por("bumbo", T(b0), bumbo, 1.0); M.por("prato", T(b0), prato, 0.9)
            for n in notas("G", 1): M.por("piano", T(b0), piano, n + 12, 0.5 * s, 1.0)
            M.por("baixo", T(b0), baixo_fm, raiz("G") + 1, 0.6 * s, 1.0); M.por("sineta", T(b0 + 2), campainha, "C6", 0.9); M.por("sineta", T(b0 + 3), campainha, "G#5", 0.9)
            continue
        if espera:          # "sua ligação é muito importante": bossa de elevador pelo telefone
            ch = notas(ac(0)); r = raiz(ac(0)); r = r + 12 if r < midi("E2") else r
            for o, d in ((0, 0.9), (1.5, 0.45), (2, 0.9), (3.5, 0.45)): M.por("baixo", T(b0 + o), baixo_tri, r if o != 2 else r + 7 if ac(0) != "C#o" else r + 6, d * s, 0.9)
            for o in (0, 1, 2.5, 3.5) if bar % 2 == 0 else (0.5, 1.5, 3):
                for n in ch: M.por("eletrico", T(b0 + o), eletrico, n, 0.55 * s, 0.42)
            for k in range(8): M.por("chimbal", T(b0 + k / 2), ganza, 1.3 if k % 2 == 0 else 0.8)
            for o in (0, 1.5, 3) if bar % 2 == 0 else (1, 2): M.por("caixa", T(b0 + o), aro, 1.1)
            if bar == 35:
                for k in range(8): M.por("caixa", T(b0 + 2 + k / 4), caixa, 0.3 + 0.09 * k)
            continue
        # polca de repartição: tum no 1 e no 3, tchá no 2 e no 4
        if bar >= 1:
            for o, q in ((0, 0), (2, 7)):
                c = ac(o); r = raiz(c) + tr; M.por("baixo", T(b0 + o), baixo_fm, r + (q if "/" not in har[bar] else 0) - (12 if r + q > midi("B2") else 0) * (q > 0), 0.62 * s, 1.0)
                if tenso: M.por("baixo", T(b0 + o + 1), baixo_fm, r, 0.4 * s, 0.8); M.por("baixo", T(b0 + o + 1.5), baixo_fm, r + 12, 0.3 * s, 0.7)
        if bar >= 2:
            for o in (1, 3) if not tenso else (0.5, 1.5, 2.5, 3.5):
                for n in notas(ac(o), tr): M.por("piano", T(b0 + o), piano, n + 12, 0.22 * s, 0.95)
            for o in (0, 2): M.por("bumbo", T(b0 + o), bumbo, 0.95)
            for o in (1, 3): M.por("carimbo", T(b0 + o), carimbo, 1.0)
            if tenso or bar >= 36:
                for o in (1, 3): M.por("caixa", T(b0 + o), caixa, 0.7)
            for k in range(8): M.por("chimbal", T(b0 + k / 2), chimbal, 0.8 if k % 2 else 0.45, aberto=(k == 7 and bar % 2 == 1))
        if 3 <= bar and not tenso:
            for k in range(16):
                if "x.xxx.x.xx.xx.xx"[(k + 5 * (bar % 3)) % 16] == "x": M.por("tecla", T(b0 + k / 4), tecla, 0.8 if k % 4 else 1.1, seed=(k * 7 + bar) % 4)
        if bar in (3, 11, 19, 43): M.por("tecla", T(b0 + 3), carro_maquina, 1.1); M.por("sineta", T(b0 + 3.5), campainha, "G6", 0.45)
        if bar in (4, 12, 20, 36, 40): M.por("prato", T(b0), prato, 0.9)
        if bar in (11, 19, 27):
            for k in range(4): M.por("caixa", T(b0 + 3 + k / 4), caixa, 0.5 + 0.12 * k)
    grava("passo_2", mestre(M.misturar(1.5 * s, 0.32, 0.8, telefone=[(T(112), T(142))]), -14.5))
    ev = mel + [(b, 0.6, n) for b, n in ((0, 71), (1, 67), (4, 62), (6, 67), (8, 62), (9, 67), (10, 62), (11, 67), (12, 62), (13, 64), (14, 66), (15, 69), (182, 72), (183, 68))]
    return dict(nome="FILA DE ESPERA", arquivo="passo_2", bpm=BPM, compasso=4, inicio=INI, dur=round(T(184) + 0.6, 3),
                secoes=[[T(0), "entrada", 0.3], [T(16), "a", 0.7], [T(48), "a", 0.8], [T(80), "tensa", 1.0], [T(112), "espera", 0.2], [T(144), "refrao", 1.0], [T(180), "fim", 0.6]],
                notas=[carta(ev, BPM, INI, 1.0, 1.0, 1.0), carta(ev, BPM, INI, 1.75, 0.5, 0.5), carta(ev, BPM, INI, 2.6, 0.5, 0.5)])


# ------------------------------------------------------------------ 3. Dorme (a canção de ninar, nota por nota)
def corda(forca=1.0):
    """Dar corda na caixinha: três estalos de catraca."""
    k = int(0.30 * SR); y = np.zeros(k)
    for i in range(5):
        a = int(i * 0.048 * SR); q = tecla(0.7, seed=i); y[a:a + len(q)] += q[:k - a]
    return y * forca


def dorme():
    c = json.load(open(os.path.join(RAIZ, "data/fita02/cancao.json"), encoding="utf-8"))["dorme"]
    BPM, INI = c["bpm"], 0.5 + 3 * 60 / c["bpm"]; s = 60 / BPM; N = c["compassos"] * c["compasso"]; M = Mesa(INI + 2 * N * s + 3.4); T = lambda b: INI + b * s
    for n, g, l, e, r in (("sino", 0.85, 0.06, 0.20, 0.34), ("pulso", 0.42, -0.1, 0.30, 0.25), ("tri", 0.62, -0.05, 0, 0.12), ("agudo", 0.20, 0.4, 0.35, 0.5), ("cama", 0.9, 0, 0, 0.4), ("ar", 0.5, 0, 0, 0.2)): M.canal(n, g, l, e, r)
    M.por("ar", 0.45, corda, 1.0); M.por("ar", 0.45 + 1.0 * s, corda, 0.8)
    M.por("ar", T(-1), relogio, 0.55, alto=False)
    for v in (0, 1):
        for b, d, n in c["direita"]:
            t = T(b + v * N); M.por("sino", t, sino, n, d * s, 1.0 if b % 3 == 0 else 0.86)
            M.por("pulso", t, solo_pulso, n, d * s * 0.92, 0.55 if v == 0 else 0.95, largura=0.125 if v == 0 else 0.25)
            if v: M.por("agudo", t, sino, midi(n) + 12, 0.2, 0.9)           # a mesma nota, uma oitava acima
        for b, d, n in c["esquerda"]:
            t = T(b + v * N); M.por("tri", t, baixo_tri, n, d * s * 0.9, 0.95 if b % 3 == 0 else 0.62)
            if v:                                                            # e segurada, como com pedal
                M.por("cama", t, colchao, (n,), (3 - b % 3) * s, 1.5, corte=1100)
        if v:
            for bar in range(c["compassos"]): M.por("ar", T(N + bar * 3), ganza, 0.55); M.por("ar", T(N + bar * 3 + 2), ganza, 0.3)
    grava("passo_3", mestre(M.misturar(1.0 * s, 0.34, 1.7), -17.5, 0.85))
    mel = [(b + v * N, d, midi(n)) for v in (0, 1) for b, d, n in c["direita"]]
    baixo = [(b + v * N, 0.4, midi(n) + 24) for v in (0, 1) for b, d, n in c["esquerda"]]; tem = {b for b, _, _ in mel}
    return dict(nome="DORME", arquivo="passo_3", bpm=BPM, compasso=3, inicio=round(INI, 4), dur=round(T(2 * N) + 1.4, 3), secoes=[[0.0, "entrada", 0.2], [T(0), "a", 0.4], [T(N), "refrao", 0.7], [T(2 * N - 3), "fim", 0.3]],
                notas=[carta(mel, BPM, INI, 0.72, 1.0, 1.0, 3), carta(mel, BPM, INI, 1.15, 1.0, 1.0, 3), carta(mel + [e for e in baixo if e[0] not in tem and e[0] % 1 == 0], BPM, INI, 1.4, 0.5, 0.5, 3)])


# ------------------------------------------------------------------ Rota 13: laço para dirigir de noite
def rota():
    BPM = 104; s = 60 / BPM; BARS = 32; dur = BARS * 4 * s; M = Mesa(dur + 4.0); T = lambda b: b * s
    P = "Am7 Fmaj7 C G".split(); Q = "F G Am7 Am7 F G C E7".split(); har = (P * 2 + P * 2 + Q + ["Dm7", "Am7", "Fmaj7", "E7", "Dm7", "Am7", "Fmaj7", "E7"])
    A = "E5=1.5 D5 C5 D5=1 E5 | A4=2.5 C5 D5 C5 | E5=1.5 G5 E5 D5=1 C5 | D5=3 r=1 | E5=1.5 D5 C5 D5=1 A5 | G5=1.5 E5 C5=1 D5 E5 | G5=1 E5 G5 C6=1 B5 G5 | D5=3 r=1"
    B = "A5=1 C6=.75 A5=.75 G5 F5 G5 | D5=1.5 G5 B5=1 A5 G5 | A5=2.5 E5 G5 A5 | C6=1 B5 A5 E5=1.5 r | A5=1 C6=.75 A5=.75 G5 F5 A5 | B5=1.5 G5 D6=1 C6 B5 | C6=2 G5=1 E5=1 | E5=1 G#5=1 B5=1 D6=1"
    mel = ler(A, 32) + ler(B, 64)
    for n, g, l, e, r in (("solo", 0.72, 0, 0.42, 0.25), ("arp", 0.42, 0, 0.35, 0.15), ("baixo", 0.95, 0, 0, 0), ("colchao", 1.1, 0, 0, 0.35), ("bumbo", 0.9, 0, 0, 0), ("caixa", 0.72, 0, 0, 0.32), ("chimbal", 0.34, 0.3, 0, 0), ("prato", 0.45, 0, 0, 0.3), ("eletrico", 0.5, -0.25, 0.2, 0.3)): M.canal(n, g, l, e, r)
    M.c["arp"]["corte"] = ("high", 380)
    for b, d, n in mel: M.por("solo", T(b), solo_fm, n, d * s * 0.94, 0.95)
    for bar in range(BARS):
        b0 = bar * 4; ch = notas(har[bar]); r = raiz(har[bar]); calmo = bar >= 24
        for k in range(16):
            if k % 4 != 0 or k == 0: M.por("baixo", T(b0 + k / 4), baixo_fm, r + (12 if k % 8 in (3, 6) else 0), 0.19 * s, 1.0 if k % 4 == 2 else 0.72)
        esc = [n + 12 for n in ch] + [ch[0] + 24]
        for k in range(16): M.por("arp", T(b0 + k / 4), arpejo, esc[(0, 2, 1, 3, 2, 4, 3, 1)[k % 8] % len(esc)], 0.22 * s, 0.9 if k % 4 == 0 else 0.6, lado=0.5 * (-1) ** (k // 2), largura=0.25)
        if bar >= 8: M.por("colchao", T(b0), colchao, tuple(n + (12 if n < 57 else 0) for n in ch), 4 * s, 1.0)
        for k in (0, 2) if not calmo else (0,): M.por("bumbo", T(b0 + k), bumbo, 1.0)
        if bar % 2 == 1 and not calmo: M.por("bumbo", T(b0 + 2.75), bumbo, 0.7)
        for k in (1, 3): M.por("caixa", T(b0 + k), caixa, 0.95 if not calmo else 0.5, corpo=0.12)
        for k in range(8): M.por("chimbal", T(b0 + k / 2), chimbal, 0.8 if k % 2 == 0 else 0.5, aberto=(k == 7))
        if calmo:
            for i, n in enumerate(ch): M.por("eletrico", T(b0 + i * 0.5), eletrico, n + 12, 2.2 * s, 0.7)
        if bar in (0, 8, 16, 24): M.por("prato", T(b0), prato, 0.9)
        if bar in (7, 15, 23, 31):
            for k in range(6): M.por("caixa", T(b0 + 2.5 + k / 4), tom, ("A3", "F3", "D3", "C3", "A2", "F2")[k], 0.9)
    x = M.misturar(0.75 * s, 0.4, 1.4); n = int(round(dur * SR)); cauda = x[n:]; x = x[:n].copy(); x[:len(cauda)] += cauda      # a cauda do fim soa por cima do começo: laço sem emenda
    x = mestre(np.concatenate([x, x]), -16.0)[n // 2:n // 2 + n]; x = np.roll(x, n // 2, axis=0)
    escreve_ogg(os.path.join(SAI, "rota_musica.ogg"), x.astype(np.float32)); print("  rota_musica: %.2f s, emenda %.4f" % (len(x) / SR, np.abs(x[0] - x[-1]).max()))


if __name__ == "__main__":
    quais = sys.argv[1:] or ["1", "2", "3", "rota"]; arq = os.path.join(RAIZ, "data/fita02/passo_certo.json")
    d = json.load(open(arq, encoding="utf-8")) if os.path.exists(arq) else {"_": "Gerado por tools/fita02/jogos_a/musicas.py. notas: [segundo, seta] por dificuldade; setas 0 esquerda, 1 baixo, 2 cima, 3 direita.", "musicas": [None, None, None]}
    for i, f in enumerate((pulso_sessenta, fila_de_espera, dorme)):
        if str(i + 1) in quais:
            d["musicas"][i] = m = f(); g = [min(b[0] - a[0] for a, b in zip(n, n[1:])) for n in m["notas"]]
            print("  setas", [len(n) for n in m["notas"]], "por segundo", [round(len(n) / m["dur"], 2) for n in m["notas"]], "menor distância", [round(x, 2) for x in g], "uso", [[sum(l == k for _, l in n) for k in range(4)] for n in m["notas"]])
    if "rota" in quais: rota()
    with open(arq, "w", encoding="utf-8", newline="\n") as f:
        f.write('{"_": %s,\n "musicas": [\n' % json.dumps(d["_"], ensure_ascii=False) + ",\n".join("  " + json.dumps(m, ensure_ascii=False, separators=(",", ":")) for m in d["musicas"]) + "\n ]}\n")
