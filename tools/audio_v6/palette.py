from lib import *
S = os.path.join(B, "palette"); os.makedirs(S, exist_ok=True)
notes = [(36, 0.2, 0.5, 120), (48, 2.5, 0.5, 120), (60, 4.8, 0.5, 120), (72, 7.1, 0.5, 120), (84, 9.4, 0.5, 120), (60, 11.7, 0.5, 40)]
for p in ("rippler", "kars", "nekobi", "odin"):
    x = synth(p, notes, dur=14)
    wavfile.write(os.path.join(S, p + ".wav"), SR, (norm(x, -3) * 32767).astype(np.int16))
    print(p, "pico", round(float(np.abs(x).max()), 3), "dur", len(x) / SR)
