#!/usr/bin/env python
"""render_sfx.py — renderiza os sons de UI do DreamMaze no SoundCraft (soundcraft-cli, headless).

Lê um spec JSON (o mesmo formato do sc_sfx.py do time: tempo em SEGUNDOS) e:
  1. monta a sessão no SoundCraft (faixas, instrumentos/geradores, inserts, notas, fades, automação);
  2. sangra WAV 48 kHz 24-bit (--bounce);
  3. passa a mono, aplica o `post` (passa-alta/baixa, fade-out) e normaliza o pico (≤ −3,5 dBFS no WAV
     para o Vorbis fechar em ≤ −3,0 dBFS; `post.peak_db` opcional troca o alvo, ex. −5,0 na música);
  4. grava OGG Vorbis mono 48 kHz q5;
  5. imprime os números (pico, RMS, freq. dominante, centroide, energia <300 Hz e >2 kHz) e gera o
     espectrograma PNG para conferir com visão.

Diferença em relação ao sc_sfx.py: o soundcraft-cli v0.21.0 anda 1920 ticks por segundo no bounce
(medido: nota em start_ticks 240 cai em 125 ms, com ou sem `event.tempo 120`). O sc_sfx.py usa 960 e
por isso toca tudo com metade da duração. Aqui TICKS_PER_SECOND = 1920.

Uso:  py -3.12 tools/sfx_specs/render_sfx.py tools/sfx_specs/ui_hover.json [--out DIR] [--compare arq.ogg]
      --all  renderiza todos os specs de tools/sfx_specs/ em sequência.
"""
import argparse
import json
import math
import os
import subprocess
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

SC = os.environ.get("SOUNDCRAFT_CLI", r"C:/Users/lucas/AppData/Local/Programs/ArtCraft/SoundCraft/soundcraft-cli.exe")
FFMPEG = os.environ.get("FFMPEG", r"C:/yt-dlp/ffmpeg.exe")
TICKS_PER_SECOND = 1920
PEAK_TARGET_DB = -3.5
SPEC_DIR = Path(__file__).resolve().parent


def js(o):
    return json.dumps(o, ensure_ascii=False, separators=(",", ":"))


def build_base(spec, ids):
    lines = ["session.new " + js({"name": spec["name"], "sample_rate": int(spec.get("sample_rate", 48000)), "bit_depth": 24, "template": "blank"})]
    next_id = 0
    for t in spec["tracks"]:
        kind = t.get("kind", "instrument")
        row = {"kind": kind, "format": t.get("format", "mono"), "name": t["name"]}
        if kind == "instrument":
            row["instrument"] = t.get("instrument", "subtractive_synth")
        lines.append("track.new " + js(row))
        next_id += 1
        ids[t["name"]] = next_id
    for t in spec["tracks"]:
        tid = ids[t["name"]]
        if t.get("kind", "instrument") == "instrument":
            lines.append("mix.instrument " + js({"track": tid, "plugin": t.get("instrument", "subtractive_synth"), "params": t.get("params", {})}))
        for slot, ins in enumerate(t.get("inserts", [])):
            lines.append("mix.insert " + js({"track": tid, "slot": slot, "plugin": ins["plugin"], "params": ins.get("params", {})}))
        if "volume_db" in t:
            lines.append("mix.volume " + js({"tracks": [tid], "db": t["volume_db"]}))
        if "pan" in t and t["pan"] != 0:
            lines.append("mix.pan " + js({"tracks": [tid], "pan": t["pan"]}))
    return lines


def synth(spec, out_dir):
    out_dir = Path(out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    sr = int(spec.get("sample_rate", 48000))
    length_s = float(spec.get("length_s", 0.6))
    name = spec["name"]
    wav = out_dir / f"{name}.wav"
    script = out_dir / f"{name}.scraft.txt"
    ids = {}
    base = build_base(spec, ids)
    clip_cmds = []
    for t in spec["tracks"]:
        tid = ids[t["name"]]
        if t.get("kind", "instrument") == "instrument":
            clip_cmds.append(("midi", t, "midi.new_clip " + js({"track": tid, "start": 0, "length": int(length_s * sr)})))
        elif t.get("generator"):
            g = t["generator"]
            clip_cmds.append(("gen", t, "audiosuite.process " + js({
                "process": "signal_generator", "params": g.get("params", {}), "tracks": [tid],
                "start": int(float(g.get("start_s", 0.0)) * sr), "end": int(float(g.get("end_s", length_s)) * sr)})))
    p1 = base + [c[2] for c in clip_cmds]
    script.write_text("\n".join(p1) + "\n", encoding="utf-8")
    r = subprocess.run([SC, "script", str(script)], capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0:
        raise SystemExit("SoundCraft falhou na passada 1:\n" + r.stdout + r.stderr)
    outs = [l for l in r.stdout.splitlines() if ": " in l]
    res = outs[-len(clip_cmds):] if clip_cmds else []
    clip_ids = {}
    for (kind, t, _), line in zip(clip_cmds, res):
        data = json.loads(line.split(": ", 1)[1])
        if kind == "midi":
            clip_ids[t["name"]] = data["clip"]
        else:
            cl = data.get("clips") or data.get("clip") or data.get("created") or []
            clip_ids[t["name"]] = cl[0] if isinstance(cl, list) and cl else cl
    extra = []
    for t in spec["tracks"]:
        if t.get("kind", "instrument") == "instrument":
            cid = clip_ids[t["name"]]
            for n in t.get("notes", []):
                extra.append("midi.note_add " + js({
                    "clip": cid, "pitch": int(n["pitch"]),
                    "start_ticks": int(round(float(n.get("start_s", 0.0)) * TICKS_PER_SECOND)),
                    "length_ticks": max(1, int(round(float(n.get("length_s", 0.1)) * TICKS_PER_SECOND))),
                    "velocity": int(n.get("velocity", 100))}))
        else:
            cid = clip_ids.get(t["name"])
            if cid:
                if t.get("fade_in_ms"):
                    extra.append("edit.fades_create " + js({"clip": cid, "side": "in", "length": int(t["fade_in_ms"] / 1000.0 * sr), "shape": "equal power"}))
                if t.get("fade_out_ms"):
                    extra.append("edit.fades_create " + js({"clip": cid, "side": "out", "length": int(t["fade_out_ms"] / 1000.0 * sr), "shape": "equal power"}))
    for a in spec.get("automation", []):
        tid = ids[a["track"]]
        for (ts, val) in a["points"]:
            extra.append("automation.set_point " + js({"track": tid, "param": a["param"], "at": int(float(ts) * sr), "value": val}))
    full = p1 + extra
    script.write_text("\n".join(full) + "\n", encoding="utf-8")
    cmd = [SC, "script", str(script), "--bounce", str(wav), "--start", "0", "--end", str(length_s)]
    r2 = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r2.returncode != 0 or not wav.exists():
        raise SystemExit("SoundCraft falhou no sangramento:\n" + r2.stdout + r2.stderr)
    return wav


def finalize(wav, post, out_dir):
    """mono → filtros do post → normaliza pico → OGG Vorbis mono 48 kHz q5."""
    out_dir = Path(out_dir)
    name = Path(wav).stem
    x, sr = sf.read(str(wav), always_2d=True)
    x = x.mean(axis=1).astype("float32")
    mono = out_dir / f"{name}_mono.wav"
    sf.write(str(mono), x, sr, subtype="PCM_24")
    filt = []
    if post.get("highpass_hz"):
        filt.append(f"highpass=f={post['highpass_hz']},highpass=f={post['highpass_hz']}")
    if post.get("lowpass_hz"):
        filt.append(f"lowpass=f={post['lowpass_hz']},lowpass=f={post['lowpass_hz']}")
    if post.get("fade_out_ms"):
        dur = len(x) / sr
        fo = post["fade_out_ms"] / 1000.0
        filt.append(f"afade=t=out:st={max(0.0, dur - fo):.3f}:d={fo:.3f}")
    tmp = out_dir / f"{name}_filt.wav"
    args = [FFMPEG, "-y", "-loglevel", "error", "-i", str(mono)]
    if filt:
        args += ["-af", ",".join(filt)]
    args += [str(tmp)]
    subprocess.run(args, check=True)
    y, sr2 = sf.read(str(tmp), always_2d=True)
    y = y.mean(axis=1)
    # post.loop_fold_s (opcional): dobra a cauda renderizada (ultimos N s) sobre o inicio e devolve o audio
    # com duracao de loop; a emenda fica continua como no sinal original (musica de elevador, b04).
    fold_s = float(post.get("loop_fold_s", 0.0))
    if fold_s > 0.0:
        k = int(round(fold_s * sr2))
        if 0 < k < len(y):
            tail = y[-k:].copy()
            y = y[:-k].copy()
            y[:k] += tail
    pk = float(np.max(np.abs(y))) or 1.0
    target_db = float(post.get("peak_db", PEAK_TARGET_DB))   # post.peak_db (opcional): musica pode pedir pico mais baixo
    g = (10 ** (target_db / 20.0)) / pk
    y = y * g
    final = out_dir / f"{name}_final.wav"
    sf.write(str(final), y, sr2, subtype="PCM_24")
    ogg = out_dir / f"{name}.ogg"
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", str(final), "-ac", "1", "-ar", "48000",
                    "-c:a", "libvorbis", "-q:a", "5", str(ogg)], check=True)
    return final, ogg


def analyze(path):
    p = str(path)
    tmp = None
    if p.lower().endswith((".ogg", ".mp3", ".m4a", ".opus")):
        tmp = Path(os.environ.get("TMPDIR", ".")) / "_sc_an.wav"
        subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", p, str(tmp)], check=True)
        p = str(tmp)
    x, sr = sf.read(p, always_2d=True)
    x = x.mean(axis=1)
    n = len(x)
    peak = float(np.max(np.abs(x))) if n else 0.0
    rms = float(np.sqrt(np.mean(x ** 2))) if n else 0.0
    env = np.abs(x)
    idx = np.where(env > peak * 0.01)[0]
    active = (idx[-1] - idx[0]) / sr if len(idx) else 0.0
    seg = x[idx[0]: idx[-1] + 1] if len(idx) else x
    w = np.hanning(len(seg))
    nfft = max(8192, 1 << (len(seg) - 1).bit_length())
    spec = np.abs(np.fft.rfft(seg * w, n=nfft))
    freqs = np.fft.rfftfreq(nfft, 1.0 / sr)
    spec[freqs < 20] = 0
    dom = float(freqs[int(np.argmax(spec))]) if spec.size else 0.0
    centroid = float((freqs * spec).sum() / (spec.sum() + 1e-12))
    power = spec ** 2
    low = float(power[freqs < 300].sum() / (power.sum() + 1e-12))
    high = float(power[freqs > 2000].sum() / (power.sum() + 1e-12))
    out = {"arquivo": os.path.basename(str(path)), "seg": round(n / sr, 3), "ativo_s": round(active, 3),
           "pico_db": round(20 * math.log10(peak + 1e-12), 1), "rms_db": round(20 * math.log10(rms + 1e-12), 1),
           "freq_dominante_hz": round(dom, 1), "centroide_hz": round(centroid, 1),
           "energia_<300Hz": round(low, 3), "energia_>2kHz": round(high, 3)}
    if tmp is not None and tmp.exists():
        tmp.unlink()
    return out


def spectrogram(path, png):
    subprocess.run([FFMPEG, "-y", "-loglevel", "error", "-i", str(path), "-lavfi",
                    "showspectrumpic=s=900x400:legend=1:scale=log:fscale=log:start=20:stop=12000", str(png)], check=True)


def render_one(spec_path, out_dir, compare=()):
    spec = json.loads(Path(spec_path).read_text(encoding="utf-8"))
    name = spec["name"]
    out_dir = Path(out_dir)
    wav = synth(spec, out_dir)
    final, ogg = finalize(wav, spec.get("post", {}), out_dir)
    png = out_dir / f"{name}_espectro.png"
    spectrogram(ogg, png)
    res = {"spec": str(spec_path), "wav": str(final), "ogg": str(ogg), "espectrograma": str(png),
           "analise": analyze(ogg)}
    if compare:
        res["referencias"] = [analyze(r) for r in compare]
    print(json.dumps(res, ensure_ascii=False, indent=2))
    return res


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("spec", nargs="?")
    ap.add_argument("--all", action="store_true", help="renderiza todos os *.json de tools/sfx_specs/")
    ap.add_argument("--out", default="sfx_out")
    ap.add_argument("--compare", action="append", default=[])
    a = ap.parse_args()
    if a.all:
        specs = sorted(SPEC_DIR.glob("*.json"))
        rows = []
        for s in specs:
            res = render_one(s, a.out)
            rows.append(res)
        # tabela final dos OGGs
        print("\n=== resumo (OGG mono 48 kHz q5)")
        print(f"{'arquivo':24s} {'dur':>6s} {'ativo':>6s} {'pico':>6s} {'rms':>6s} {'domHz':>7s} {'centr':>7s} {'<300':>6s} {'>2k':>6s}")
        for r in rows:
            m = r["analise"]
            print(f"{m['arquivo']:24s} {m['seg']:6.3f} {m['ativo_s']:6.3f} {m['pico_db']:6.1f} {m['rms_db']:6.1f} {m['freq_dominante_hz']:7.1f} {m['centroide_hz']:7.1f} {m['energia_<300Hz']:6.3f} {m['energia_>2kHz']:6.3f}")
        return
    if not a.spec:
        ap.error("informe um spec ou --all")
    render_one(a.spec, a.out, a.compare)


if __name__ == "__main__":
    main()
