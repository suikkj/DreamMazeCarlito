"""Demonstração dos plugins que FUNCIONAM no SoundCraft (ver plugin_matrix.json):
  instrumentos: Odin2 (wavetable), RipplerX (modelagem física), Kars (Karplus-Strong), Nekobi (baixo)
  efeitos: Dragonfly Hall/Plate (reverb), CHOWTapeModel (fita), MaBitcrush, MaPitchshift

Gera tools/audio_plugins/_demo/plugin_demo.wav + .ogg (cena de "Máquinas": drone + pancadas metálicas + pluck + baixo)
e imprime métricas por trilha, para provar que cada plugin contribui com som.

python3.12 tools/audio_plugins/plugins_demo.py
"""
import json, os, re, subprocess, sys
import numpy as np, soundfile as sf, mido

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SC = os.path.join(os.environ["LOCALAPPDATA"], "Programs", "ArtCraft", "SoundCraft", "soundcraft-cli.exe")
D = os.path.join(ROOT, "tools", "audio_plugins", "_demo")
os.makedirs(D, exist_ok=True)
FF = "C:/yt-dlp/ffmpeg.exe"
M = {m["name"] + "|" + m["id"].split(":")[0]: m["id"] for m in json.load(open(os.path.join(ROOT, "tools/audio_plugins/plugin_matrix.json"), encoding="utf-8"))}
P = lambda name, fmt="vst3": M[f"{name}|{fmt}"]


def midi(tracks, path, bpm=60):
    mf = mido.MidiFile(ticks_per_beat=480)
    meta = mido.MidiTrack(); meta.append(mido.MetaMessage("set_tempo", tempo=mido.bpm2tempo(bpm))); mf.tracks.append(meta)
    for name, notes in tracks.items():
        tr = mido.MidiTrack(); tr.append(mido.MetaMessage("track_name", name=name))
        ev = []
        for p, s, d, v in notes:
            ev += [(int(s * 480), 1, p, v), (int((s + d) * 480), 0, p, 0)]
        ev.sort(key=lambda e: (e[0], e[1])); now = 0
        for t, on, p, v in ev:
            tr.append(mido.Message("note_on" if on else "note_off", note=p, velocity=v, time=t - now)); now = t
        mf.tracks.append(tr)
    mf.save(path)


def run(cmds, out, end, save=None):
    args = [SC, "run"]
    for c in cmds:
        args += ["--cmd", c]
    args += ["--bounce", out, "--start", "0", "--end", str(end)]
    if save:
        args += ["--save", save]
    r = subprocess.run(args, capture_output=True, text=True)
    m = re.search(r'"lufs":(-?[\d.]+).*?"peak_db":(-?[\d.]+)', r.stdout)
    return (float(m.group(1)), float(m.group(2))) if m else (None, None)


def main():
    mid = os.path.join(D, "demo.mid").replace("\\", "/")
    tracks = {
        "drone": [(38, 0, 28, 80), (45, 0, 28, 60)],                       # Odin2: D2 + A2 (quinta)
        "metal": [(48, 3, 2, 110), (55, 10, 2, 100), (43, 17, 2, 105), (60, 24, 2, 90)],  # RipplerX: pancadas
        "pluck": [(74, 6, 3, 90), (72, 13, 3, 80), (69, 20, 3, 85), (67, 26, 3, 80)],      # Kars: cordas beliscadas
        "bass": [(26, 8, 1.5, 100), (26, 12, 1.5, 90), (29, 16, 1.5, 100), (26, 22, 3, 95)],  # Nekobi
    }
    midi(tracks, mid)
    imp = "file.import_midi=" + json.dumps({"path": mid})
    plug = {"drone": P("Odin2"), "metal": P("RipplerX"), "pluck": P("Kars"), "bass": P("Nekobi")}
    fx = {
        "drone": [(P("Dragonfly Hall Reverb"), "reverb"), (P("CHOWTapeModel", "clap"), "fita")],
        "metal": [(P("Dragonfly Plate Reverb"), "reverb")],
        "pluck": [(P("Dragonfly Hall Reverb"), "reverb"), (P("MaBitcrush"), "bitcrush")],
        "bass": [(P("CHOWTapeModel", "clap"), "fita")],
    }
    stems = {}
    for tr in tracks:
        # stem de cada instrumento sem efeito e com efeito (prova que o plugin contribui)
        for tag, use_fx in (("dry", False), ("fx", True)):
            out = os.path.join(D, f"{tr}_{tag}.wav").replace("\\", "/")
            if os.path.exists(out): os.remove(out)
            cmds = [imp] + [f"mix.instrument={json.dumps({'track': tr, 'plugin': plug[tr]})}"]
            for other in tracks:
                if other != tr:
                    cmds.append("mix.mute=" + json.dumps({"tracks": [other], "mute": True}))
            if use_fx:
                for k, (pid, _) in enumerate(fx[tr]):
                    cmds.append("mix.insert=" + json.dumps({"track": tr, "slot": k, "plugin": pid}))
            L, pk = run(cmds, out, 34)
            stems[(tr, tag)] = (L, pk)
            print(f"{tr:6s} {tag:3s} {plug[tr].split(':')[0]:5s} LUFS {L} pico {pk}", flush=True)
    # mix completa: todos os instrumentos + efeitos
    cmds = [imp]
    for tr in tracks:
        cmds.append("mix.instrument=" + json.dumps({"track": tr, "plugin": plug[tr]}))
        for k, (pid, _) in enumerate(fx[tr]):
            cmds.append("mix.insert=" + json.dumps({"track": tr, "slot": k, "plugin": pid}))
    cmds.append("mix.volume=" + json.dumps({"tracks": ["drone"], "db": -6}))
    out = os.path.join(D, "plugin_demo.wav").replace("\\", "/")
    L, pk = run(cmds, out, 36, save=os.path.join(D, "demo.scraft").replace("\\", "/"))
    print("MIX", L, pk)
    subprocess.run([FF, "-loglevel", "error", "-y", "-i", out, "-c:a", "libvorbis", "-q:a", "6", os.path.join(D, "plugin_demo.ogg")], check=True)
    return stems


if __name__ == "__main__":
    main()
