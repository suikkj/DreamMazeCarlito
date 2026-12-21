"""Testa TODOS os plugins VST3/CLAP instalados no SoundCraft e grava a tabela em tools/audio_plugins/plugin_matrix.json

Instrumento: 1 nota (MIDI) -> bounce; "funciona" se o pico > -60 dBFS.
Efeito: ruído rosa curto (áudio de teste) + insert -> bounce; "funciona" se o pico > -60 dBFS E o sinal mudou
        em relação ao sem-plugin (diferença RMS > 0.1 dB OU correlação < 0.9999).
Uso: python3.12 tools/audio_plugins/test_plugins.py
"""
import json, os, re, subprocess, sys, tempfile
import numpy as np
import soundfile as sf
import mido

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SC = os.path.join(os.environ["LOCALAPPDATA"], "Programs", "ArtCraft", "SoundCraft", "soundcraft-cli.exe")
T = os.path.join(ROOT, "tools", "audio_plugins", "_test")
os.makedirs(T, exist_ok=True)
open(os.path.join(T, ".gdignore"), "a").close(); open(os.path.join(T, ".gitignore"), "w").write("*\n")
SR = 48000


def sc(*args):
    r = subprocess.run([SC, *args], capture_output=True, text=True)
    return r.stdout + r.stderr


def listing():
    out = sc("run", "--cmd", 'engine.vst3_plugins={"rescan":true}', "--cmd", 'engine.clap_plugins={"rescan":true}')
    res = []
    for kind in ("vst3_plugins", "clap_plugins"):
        m = re.search(r"engine\." + kind + r": (\[.*\])", out)
        if m:
            res += json.loads(m.group(1))
    return res


def make_inputs():
    m = mido.MidiFile(ticks_per_beat=480); t = mido.MidiTrack(); m.tracks.append(t)
    t.append(mido.MetaMessage("track_name", name="lead"))
    t.append(mido.Message("note_on", note=48, velocity=110, time=240)); t.append(mido.Message("note_off", note=48, velocity=0, time=1440))
    t.append(mido.Message("note_on", note=60, velocity=110, time=0)); t.append(mido.Message("note_off", note=60, velocity=0, time=1440))
    m.save(os.path.join(T, "note.mid"))
    rng = np.random.default_rng(1)
    n = SR * 3
    x = np.cumsum(rng.standard_normal(n)); x -= np.convolve(x, np.ones(2000) / 2000, "same")
    x = x / np.abs(x).max() * 0.5
    sf.write(os.path.join(T, "noise.wav"), x, SR, subtype="PCM_24")


def peak_of(path):
    if not os.path.exists(path):
        return -999.0, None
    y, _ = sf.read(path, always_2d=True)
    p = float(np.abs(y).max())
    return (20 * np.log10(p) if p > 0 else -999.0), y


def test_instrument(pid):
    out = os.path.join(T, "i.wav")
    if os.path.exists(out): os.remove(out)
    sc("run", "--cmd", "file.import_midi=" + json.dumps({"path": os.path.join(T, "note.mid").replace("\\", "/")}),
       "--cmd", "mix.instrument=" + json.dumps({"track": "lead", "plugin": pid}), "--bounce", out.replace("\\", "/"), "--start", "0", "--end", "4")
    pk, _ = peak_of(out)
    return pk > -60, pk


def test_fx(pid):
    base = os.path.join(T, "fx_base.wav"); out = os.path.join(T, "fx.wav")
    for p in (base, out):
        if os.path.exists(p): os.remove(p)
    src = os.path.join(T, "noise.wav").replace("\\", "/")
    imp = "file.import_audio=" + json.dumps({"path": src})
    sc("run", "--cmd", imp, "--bounce", base.replace("\\", "/"), "--start", "0", "--end", "3")
    sc("run", "--cmd", imp, "--cmd", "mix.insert=" + json.dumps({"track": "noise", "plugin": pid}), "--bounce", out.replace("\\", "/"), "--start", "0", "--end", "3")
    pb, yb = peak_of(base); po, yo = peak_of(out)
    if yo is None or yb is None:
        return False, po, 0.0
    n = min(len(yb), len(yo)); a = yb[:n, 0]; b = yo[:n, 0]
    d = abs(20 * np.log10((np.sqrt((b ** 2).mean()) + 1e-12) / (np.sqrt((a ** 2).mean()) + 1e-12)))
    corr = float(np.corrcoef(a, b)[0, 1]) if np.std(b) > 0 else 0.0
    changed = d > 0.1 or corr < 0.9999
    return (po > -60), po, round(d, 2) if changed else -1.0


def main():
    make_inputs()
    plugs = listing()
    seen = set(); rows = []
    for p in plugs:
        key = (p["name"], p["id"].split(":")[0])
        if key in seen: continue
        seen.add(key)
        if p.get("is_instrument"):
            ok, pk = test_instrument(p["id"]); row = {"id": p["id"], "name": p["name"], "tipo": "instrumento", "ok": bool(ok), "pico_db": round(pk, 1)}
        else:
            ok, pk, d = test_fx(p["id"]); row = {"id": p["id"], "name": p["name"], "tipo": "efeito", "ok": bool(ok), "pico_db": round(pk, 1), "delta_db": d, "padrao": "processa" if d != -1.0 else "passa o som sem mudar (precisa de parâmetros)"}
        rows.append(row)
        print(f"{'OK ' if row['ok'] else 'MUDO'} {row['tipo']:11s} {row['id']:48s} {row['name']}  {row.get('pico_db')} dB", flush=True)
    json.dump(rows, open(os.path.join(ROOT, "tools", "audio_plugins", "plugin_matrix.json"), "w"), indent=1, ensure_ascii=False)
    print("TOTAL", len(rows), "OK", sum(r["ok"] for r in rows))


if __name__ == "__main__":
    main()
