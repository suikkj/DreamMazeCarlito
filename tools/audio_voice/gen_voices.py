"""Gera as vozes cruas do DreamMaze com Chatterbox Multilingual (MIT, local, CPU).

Roda no venv próprio (fora do repo):
    %LOCALAPPDATA%/dreammaze-tts/Scripts/python.exe tools/audio_voice/gen_voices.py
(uv venv --python 3.11 + chatterbox-tts + torch CPU + setuptools<81 + faster-whisper)

Cada fala é gerada, CORTADA no fim da última palavra (o Chatterbox deixa um
zumbido/ruído depois da fala) e CONFERIDA por reconhecimento de fala
(faster-whisper): se o texto reconhecido não bate, gera de novo com outra seed.
Saída: tools/audio_voice/_build/raw/<nome>.wav  -> depois rode sc_voice.py.
"""
import re, sys, unicodedata
from pathlib import Path
import numpy as np, soundfile as sf, torch
from scipy.signal import stft, istft
from chatterbox.mtl_tts import ChatterboxMultilingualTTS
from faster_whisper import WhisperModel

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "tools/audio_voice/_build/raw"

# nome, texto, estilo ("whisper" usa referência sussurrada), exaggeration, cfg
LINES = [
    ("e0", "Eu estou aqui.", "clean", 0.6, 0.4),
    ("e1", "Você não devia ter voltado.", "clean", 0.6, 0.4),
    ("e2", "Carlito, olha pra mim.", "clean", 0.6, 0.4),
    ("e3", "Ninguém sai.", "clean", 0.6, 0.4),
    ("e4", "Eu vi você.", "clean", 0.6, 0.4),
    ("s0", "Não...", "clean", 0.7, 0.3),
]
REF_TEXT = "Eu não sei onde estou. As paredes são todas iguais, e alguém está me seguindo pelo corredor."


def norm(s):
    s = unicodedata.normalize("NFKD", s.lower())
    return re.sub(r"[^a-z ]", "", "".join(c for c in s if not unicodedata.combining(c))).split()


def whisperize(x, sr, split=2500):
    """Referência sussurrada: fase aleatória abaixo de 2,5 kHz (tira a voz),
    consoantes acima preservadas. Só serve de REFERÊNCIA de estilo p/ o clone."""
    rng = np.random.default_rng(3)
    f, _, Z = stft(x, sr, nperseg=1024, noverlap=768)
    mag = np.abs(Z); lo = f < split; mag[f < 200] *= 0.05
    ph = np.where(lo[:, None], np.exp(1j * rng.uniform(0, 2 * np.pi, Z.shape)), np.exp(1j * np.angle(Z)))
    Z2 = mag * ph; Z2[~lo] *= 1.6
    _, y = istft(Z2, sr, nperseg=1024, noverlap=768)
    y = y[: len(x)]
    return y / (np.abs(y).max() * 1.1)


def main():
    RAW.mkdir(parents=True, exist_ok=True)
    m = ChatterboxMultilingualTTS.from_pretrained(device="cpu")
    asr = WhisperModel("small", device="cpu", compute_type="int8")
    torch.manual_seed(7)
    ref = m.generate(REF_TEXT, language_id="pt", exaggeration=0.3, cfg_weight=0.4).squeeze().numpy()
    sf.write(RAW / "ref_clean.wav", ref, m.sr)
    sf.write(RAW / "ref_whisper.wav", whisperize(ref, m.sr), m.sr)
    refs = {"clean": RAW / "ref_clean.wav", "whisper": RAW / "ref_whisper.wav"}
    bad = []
    for name, text, style, ex, cfg in LINES:
        for attempt in range(4):
            torch.manual_seed(100 + attempt * 17 + len(name))
            w = m.generate(text, language_id="pt", audio_prompt_path=str(refs[style]),
                           exaggeration=ex, cfg_weight=cfg).squeeze().numpy()
            tmp = RAW / f"{name}_tmp.wav"; sf.write(tmp, w, m.sr)
            segs, _ = asr.transcribe(str(tmp), language="pt", word_timestamps=True)
            words = [wd for s in segs for wd in (s.words or [])]
            heard = " ".join(wd.word for wd in words)
            if words and norm(text)[:2] == norm(heard)[:2]:
                end = min(len(w), int((words[-1].end + 0.35) * m.sr))
                start = max(0, int((words[0].start - 0.08) * m.sr))
                sf.write(RAW / f"{name}.wav", w[start:end], m.sr)
                tmp.unlink()
                print(f"ok {name}: '{heard.strip()}' ({(end-start)/m.sr:.2f}s, tentativa {attempt+1})", flush=True)
                break
            print(f"  retry {name}: ouviu '{heard.strip()}'", flush=True)
        else:
            bad.append(name)
    if bad:
        sys.exit(f"FALHOU: {bad}")


if __name__ == "__main__":
    main()
