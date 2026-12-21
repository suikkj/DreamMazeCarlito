"""Falas da VOZ MISTERIOSA (intro do Capítulo 1) — Chatterbox Multilingual, voz de referência grave e lenta.

Roda no venv: %LOCALAPPDATA%/dreammaze-tts/Scripts/python.exe tools/audio_voice/gen_misteriosa.py
Saída: tools/audio_voice/_build/raw/mis_<i>.wav  (uma por fala, na ordem de chapter_intro.LINES)
Depois: python3.12 tools/audio_voice/sc_voice.py misteriosa  -> assets/audio/voice_misteriosa_<i>.ogg
"""
import re, sys, unicodedata
from pathlib import Path
import numpy as np, soundfile as sf, torch
from chatterbox.mtl_tts import ChatterboxMultilingualTTS
from faster_whisper import WhisperModel

ROOT = Path(__file__).resolve().parents[2]
RAW = ROOT / "tools/audio_voice/_build/raw"
LINES = [
    "Não olhe. Prossiga.",
    "Você trilhou um caminho cosmicamente perfeito.",
    "As pessoas que você sacrificou foram de grande ajuda.",
    "Mas creio que você guarda certo remorso, não é?",
    "Pensei que teria algo a dizer dessa vez.",
    "Não há nada atrás de você. Prossiga.",
    "Você serviu um bom trabalho.",
    "Seu fim servindo a um grande propósito será de grande ajuda.",
    "Obrigado pelo seu trabalho, Carlito.",
    "Nos vemos em sua crisálida.",
]
# referência de timbre: homem grave, fala lenta e baixa (o próprio modelo clona o tom)
REF = "Tudo está calmo agora. Fique quieto e escute. Não há mais nada para você fazer aqui."


def norm(s):
    s = unicodedata.normalize("NFKD", s.lower())
    return re.sub(r"[^a-z ]", "", "".join(c for c in s if not unicodedata.combining(c))).split()


def main():
    RAW.mkdir(parents=True, exist_ok=True)
    m = ChatterboxMultilingualTTS.from_pretrained(device="cpu")
    asr = WhisperModel("small", device="cpu", compute_type="int8")
    torch.manual_seed(11)
    ref = m.generate(REF, language_id="pt", exaggeration=0.15, cfg_weight=0.45).squeeze().numpy()
    sf.write(RAW / "ref_deep.wav", ref, m.sr)
    for i, text in enumerate(LINES):
        out = RAW / f"mis_{i}.wav"
        if out.exists():
            print("skip", i); continue
        for a in range(4):
            torch.manual_seed(500 + i * 13 + a * 7)
            w = m.generate(text, language_id="pt", audio_prompt_path=str(RAW / "ref_deep.wav"),
                           exaggeration=0.1, cfg_weight=0.55).squeeze().numpy()
            tmp = RAW / f"mis_{i}_tmp.wav"; sf.write(tmp, w, m.sr)
            segs, _ = asr.transcribe(str(tmp), language="pt", word_timestamps=True)
            words = [wd for s in segs for wd in (s.words or [])]
            heard = " ".join(wd.word for wd in words)
            if words and len(norm(heard)) >= max(1, len(norm(text)) - 1) and norm(heard)[:2] == norm(text)[:2]:
                end = min(len(w), int((words[-1].end + 0.3) * m.sr)); start = max(0, int((words[0].start - 0.08) * m.sr))
                sf.write(out, w[start:end], m.sr); tmp.unlink()
                print(f"ok mis_{i}: '{text[:40]}' ({(end-start)/m.sr:.2f}s, try {a+1})", flush=True)
                break
            print(f"  retry mis_{i}: ouviu '{heard.strip()[:60]}'", flush=True)
        else:
            print("FALHOU", i)


if __name__ == "__main__":
    main()
