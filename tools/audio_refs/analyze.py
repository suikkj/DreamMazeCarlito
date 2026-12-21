"""Análise das 5 referências de found footage (audio_refs/ref5/full_*.wav) -> relatório em JSON/MD.

Métricas por trecho: LUFS (I) e LRA via ebur128; centroide espectral e roll-off 85%; % de energia em
<120 Hz, 120-500, 500-2k, 2-6k, >6k; crest factor; densidade de eventos (onsets/s); tonalidade (pico
de cromagrama e sua concentração); presença de voz/ruído de fita (energia relativa 1-4 kHz modulada);
taxa de variação (fluxo espectral médio) e "drone-ness" (estabilidade do espectro: 1 - desvio do fluxo);
taxa de batida (BPM estimado por autocorrelação do envelope de onsets).
Uso: python3.12 tools/audio_refs/analyze.py  (precisa de numpy/scipy; ffmpeg para decodificar)
"""
import json, os, re, subprocess, sys
import numpy as np
from scipy.signal import resample_poly

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
REF = os.path.join(ROOT, "audio_refs", "ref5")
FF = "C:/yt-dlp/ffmpeg.exe"
SR = 22050
SEG = {
    "zf_foggy_suburbia": ("h2RcW1tO-zQ", 19, 79), "zf_pools_november": ("h2RcW1tO-zQ", 46*60+7, 120),
    "zf_liminal_limit": ("h2RcW1tO-zQ", 92*60+14, 120), "zf_petrified": ("h2RcW1tO-zQ", 142*60+3, 120),
    "ff_slowed_reverb": ("Or5lRAbw0Ig", 0, 180), "old_home_not_yet_built": ("Uo0xZ6eVazs", 0, 180),
    "bk_handprint": ("oGec-NtOg9Y", 0, 180), "bk_local_network": ("oGec-NtOg9Y", 9*60+1, 180),
    "bk_furnished_dead_end": ("oGec-NtOg9Y", 20*60+46, 120), "bk_humble_mri": ("oGec-NtOg9Y", 22*60+52, 180),
    "bk_old_home": ("oGec-NtOg9Y", 29*60+34, 180), "bk_cold_floor": ("oGec-NtOg9Y", 42*60+21, 120),
    "bk_complex": ("oGec-NtOg9Y", 44*60+46, 180), "bk_quiet_wall": ("oGec-NtOg9Y", 57*60+45, 180),
    "bk_basement_land": ("oGec-NtOg9Y", 61*60+14, 180), "bk_next_room_over": ("oGec-NtOg9Y", 78*60+16, 104),
    "nb_lobby": ("RFgZaeGrMV0", 0, 210), "nb_gated_corridors": ("RFgZaeGrMV0", 3*60+32, 208),
    "nb_cave_system": ("RFgZaeGrMV0", 7*60+4, 206), "nb_endless_city": ("RFgZaeGrMV0", 14*60+8, 202),
    "nb_infinite_mall": ("RFgZaeGrMV0", 17*60+41, 199), "nb_water_world": ("RFgZaeGrMV0", 21*60+13, 197),
    "nb_tranquility": ("RFgZaeGrMV0", 24*60+45, 205), "nb_noir": ("RFgZaeGrMV0", 28*60+18, 202),
    "nb_lost_forgotten": ("RFgZaeGrMV0", 31*60+50, 210), "nb_true_final": ("RFgZaeGrMV0", 35*60+22, 208),
}


def decode(vid, start, dur, name=""):
    p = os.path.join(REF, name + ".wav") if os.path.exists(os.path.join(REF, name + ".wav")) else os.path.join(REF, f"full_{vid}.wav")
    if not os.path.exists(p):
        return None
    r = subprocess.run([FF, "-loglevel", "error", "-t", str(dur), "-i", p, "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True)
    return np.frombuffer(r.stdout, dtype=np.float32).astype(np.float64)


def lufs(vid, start, dur, name=""):
    p = os.path.join(REF, name + ".wav") if os.path.exists(os.path.join(REF, name + ".wav")) else os.path.join(REF, f"full_{vid}.wav")
    if not os.path.exists(p): return (np.nan, np.nan, np.nan)
    r = subprocess.run([FF, "-t", str(dur), "-i", p, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True).stderr
    I = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); L = re.findall(r"LRA:\s+([\d.]+) LU", r); P = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", r)
    return (float(I[-1]) if I else np.nan, float(L[-1]) if L else np.nan, float(P[-1]) if P else np.nan)


def bands(x):
    from scipy.ndimage import median_filter
    x = x[: int(90 * SR)]
    n = 2048; hop = 512
    fr = np.lib.stride_tricks.sliding_window_view(x, n)[::hop] * np.hanning(n)
    X = np.abs(np.fft.rfft(fr, axis=1)); f = np.fft.rfftfreq(n, 1 / SR)
    P = (X ** 2).mean(0); tot = P.sum() + 1e-12
    cen = float((P * f).sum() / tot); c = np.cumsum(P) / tot; ro = float(f[np.searchsorted(c, .85)])
    edges = [0, 60, 120, 250, 500, 1000, 2000, 4000, 6000, 11025]
    pb = [float(P[(f >= edges[i]) & (f < edges[i + 1])].sum() / tot * 100) for i in range(len(edges) - 1)]
    Xn = X / (np.linalg.norm(X, axis=1, keepdims=True) + 1e-9)
    flux = np.linalg.norm(np.diff(Xn, axis=0), axis=1)
    fps = SR / hop
    # eventos: picos do envelope de fluxo (ataques/transientes), separados por >= 0.25 s
    thr = np.median(flux) + 2.0 * np.median(np.abs(flux - np.median(flux))) + 1e-6
    pk = np.zeros(len(flux)); pk[1:-1] = ((flux[1:-1] > thr) & (flux[1:-1] >= flux[:-2]) & (flux[1:-1] > flux[2:]))
    idx = np.where(pk > 0)[0]; ev = 0; last = -99
    for i in idx:
        if i - last > 0.25 * fps: ev += 1; last = i
    events_per_min = ev / (len(x) / SR) * 60
    # BPM: autocorrelação do envelope de onsets (picos) em 55-180 bpm
    on = np.maximum(flux - thr, 0); on = on - on.mean()
    nfft = 1 << int(np.ceil(np.log2(2 * len(on)))); F = np.fft.rfft(on, nfft); ac = np.fft.irfft(F * np.conj(F))[: len(on)]
    lags = np.arange(len(ac)) / fps; m = (lags > 60 / 180) & (lags < 60 / 55)
    bpm = float(60 / lags[m][np.argmax(ac[m])]) if m.any() else 0.0
    peak_ratio = float(ac[m].max() / (ac[0] + 1e-9)) if m.any() else 0.0
    chroma = np.zeros(12)
    for k in range(28, 88):
        lo, hi = 440 * 2 ** ((k - 69) / 12) * 2 ** (-1 / 24), 440 * 2 ** ((k - 69) / 12) * 2 ** (1 / 24)
        chroma[k % 12] += P[(f >= lo) & (f < hi)].sum()
    chroma = chroma / (chroma.sum() + 1e-12); top = np.argsort(chroma)[::-1][:3]; cons = float(chroma[top].sum())
    hi = P[(f > 2000) & (f < 6000)].sum(); lo = P[(f > 0) & (f < 250)].sum()
    rms = float(np.sqrt((x ** 2).mean())); crest = float(20 * np.log10((np.abs(x).max() + 1e-9) / (rms + 1e-9)))
    # dinâmica em janelas de 3 s (desvio do RMS relativo à média) — quão "respirando" é a faixa
    w = 3 * SR; cs = np.cumsum(np.concatenate([[0.0], x ** 2])); rr = np.sqrt((cs[w::w] - cs[:-w:w][: len(cs[w::w])]) / w); rr = rr[rr > 0]; dyn = float(rr.std() / (rr.mean() + 1e-9))
    # grau de "estabilidade" = 1 - flux médio normalizado (drone puro ~ baixo flux)
    return dict(cen=cen, ro=ro, bands=pb, flux=float(flux.mean()), events_per_min=events_per_min,
                bpm=bpm, bpm_conf=peak_ratio, top_notes=[int(t) for t in top], chroma_top=round(cons, 2),
                hiss_ratio=float(hi / (lo + 1e-12)), crest=crest, dyn3s=dyn)


def main():
    out = {}
    for name, (vid, st, du) in SEG.items():
        x = decode(vid, st, du, name)
        if x is not None: x = x[: int(90 * SR)]
        if x is None or len(x) < SR * 10:
            print("faltando", name, vid); continue
        m = bands(x)
        m["lufs"], m["lra"], m["peak"] = lufs(vid, st, du, name)
        m["video"] = vid; m["start"] = st; m["dur"] = round(len(x) / SR, 1)
        out[name] = m
        print(f"{name:24s} LUFS {m['lufs']:6.1f} LRA {m['lra']:5.1f} cen {m['cen']:6.0f} ro85 {m['ro']:6.0f} "
              f"<120 {m['bands'][1]:4.1f}% 2-6k {m['bands'][6]+m['bands'][7]:4.1f}% flux {m['flux']:.3f} ev/min {m['events_per_min']:4.1f} "
              f"bpm {m['bpm']:5.1f}({m['bpm_conf']:.2f}) chroma {m['chroma_top']:.2f} hiss {m['hiss_ratio']:.2f} crest {m['crest']:4.1f} dyn {m['dyn3s']:.2f}")
    json.dump(out, open(os.path.join(REF, "analysis.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
