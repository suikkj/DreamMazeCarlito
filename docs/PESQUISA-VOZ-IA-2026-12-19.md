# Pesquisa — síntese de voz e sussurro inteligível em PT-BR para o DreamMaze (19/12/2026)

> **Problema:** as vozes atuais (edge-tts + efeitos) já são voz humana, mas a de sussurro perde clareza e soam "robóticas". O objetivo é uma **voz e um sussurro que se entendam e se ouçam bem**, em PT-BR, com licença que permita uso comercial no jogo.
>
> **Máquina do Lucas:** GPU **AMD Radeon RX 9070 XT** (sem CUDA). Muitos modelos de IA locais pedem NVIDIA. Em AMD no Windows, eles rodam por ROCm/DirectML ou só na CPU, mais devagar.

## 1. Opções comparadas

| Ferramenta | Tipo | PT-BR | Sussurro nativo | Licença p/ jogo comercial | Roda local na AMD? | Observação |
|---|---|---|---|---|---|---|
| **ElevenLabs v3 / v4** | nuvem (IA) | sim (70+ línguas) | **sim**, tags `[whispers]`, `[sighs]`, `[breathes]` no texto | sim nos planos pagos (licença comercial a partir do Starter) | não precisa | é a mais expressiva e entende `[whispers]` em PT. Custa uma assinatura |
| **Chatterbox Multilingual** (Resemble AI) | IA aberta | **sim, modelo dedicado `Chatterbox-Multilingual-pt-br`** | não por tag; controla "exageração/emoção" e **clona o estilo de um áudio de referência** (dá para usar um sussurro gravado como referência) | MIT (código e pesos); grava marca d'água inaudível (Perth) | CPU funciona; GPU AMD exige ROCm | é a melhor opção gratuita e comercial de qualidade |
| **F5-TTS pt-br** (firstpixel) | IA aberta, clonagem | sim (~200 h de PT-BR) | por referência (clona o tom de um áudio) | **CC-BY-NC 4.0: proibido em jogo vendido** | CPU lento | serve só para teste |
| **XTTS-v2** (Coqui) | IA aberta, clonagem | sim | por referência | **CPML: não comercial** | CPU | fora para um jogo vendido |
| **Fish Audio S1 / OpenAudio** | IA (nuvem ou local) | sim | **sim**, marcadores de emoção como `(whispering)` | pesos abertos CC-BY-NC-SA; a API paga permite uso comercial | local precisa de GPU | boa expressividade, só pela API |
| **Kokoro-82M** | IA aberta leve | sim (3 vozes PT-BR: `pf_dora`, `pm_alex`, `pm_santa`) | não | Apache-2.0 | **sim, roda bem em CPU** | limpa e rápida, mas sem emoção |
| **Piper** (rhasspy) | TTS neural leve | sim (faber, jeff, edresson, helena, miro, dii…) | não | MIT no motor; cada voz tem licença própria (conferir) | sim, CPU | é rápida, mas robótica para terror |
| **OpenAI gpt-4o-mini-tts** | nuvem | sim | sim, por instrução ("speak in a whisper") | sim | — | **descontinuado, desliga em 06/01/2027**: não vale a pena começar agora |
| **edge-tts** (atual) | nuvem grátis | sim (Antonio, Francisca) | não | **zona cinza**: serviço não oficial da Microsoft, sem licença clara para jogo comercial | — | é o que usei; **não recomendo para a versão final** |
| **Synthesizer V Studio 2 Pro** | plugin/DAW de canto | voicebanks em PT são raros | tem modo "whisper" e respiração | licença comercial do voicebank | sim | é para **canto**, como uma canção de ninar sussurrada, não para fala |
| **RVC** (Retrieval-based Voice Conversion) | conversão de voz | qualquer língua | transforma **sua própria gravação** em outra voz | depende do modelo (só usar modelo próprio ou de licença aberta) | AMD via DirectML | dá ótimo resultado para o Drifter usando a voz do próprio Lucas |

## 2. O que um sussurro precisa para ser entendido (técnica)
- **Sussurro real tem consoantes fortes** (s, t, k, x) e quase nada de grave. O que se entende são as consoantes de 2–8 kHz: **não cortar agudos** com lo-fi ou passa-baixa pesado.
- Fazer sussurro **a partir de voz falada** (trocar a fase por ruído, como fiz) perde as consoantes. Um sussurro **gerado ou gravado como sussurro** é bem melhor.
- **Proximidade:** gravar ou gerar seco, depois aplicar compressão leve, um realce em 3–5 kHz e **pouco reverb** (≤20%). Reverb longo é o que torna o sussurro ininteligível.
- **Volume:** o sussurro deve ficar perto de −18 LUFS no jogo, com um bus próprio que abaixa a música (ducking) enquanto ele toca.
- **Legenda sempre**, porque é terror e a dúvida faz parte, mas acessibilidade não pode depender só do áudio.

## 3. Recomendação

| Uso | 1ª escolha | Alternativa gratuita e local |
|---|---|---|
| **Sussurro "Carlito…"** e falas sussurradas | **ElevenLabs v3** com `[whispers] Carlito…` (comercial, pronto em minutos) | **Gravar o sussurro** (o próprio Lucas, no celular, em lugar silencioso) e usar como está ou como referência no **Chatterbox pt-br** |
| **Falas de Carlito** (cutscenes do plano) | Chatterbox pt-br (MIT) com voz de referência fixa, para manter o mesmo "ator" em todas as cenas | Kokoro `pm_alex` (limpa, menos expressiva) |
| **Voz do Drifter** | **RVC sobre gravação do Lucas** + pitch grave e saturação no SoundCraft | Chatterbox + fala reversa (o que existe hoje, só com uma fonte melhor) |
| **Canção de ninar sussurrada** (Enfermaria) | Synthesizer V (modo whisper) | — |

**Caminho sugerido:**
1. **Teste rápido e gratuito:** instalar o Chatterbox pt-br em CPU e gerar o "Carlito…" com um sussurro de referência. Comparar com o atual.
2. Se a qualidade não bastar, **ElevenLabs** (um mês do plano Starter basta para gerar todas as falas do Cap. 1).
3. **Trocar o edge-tts** de qualquer áudio final antes de lançar, pelo risco de licença.

## 4. Fontes
- Chatterbox (Resemble AI): https://huggingface.co/ResembleAI/chatterbox · PT-BR: https://huggingface.co/ResembleAI/Chatterbox-Multilingual-pt-br · v3 multilíngue: https://www.resemble.ai/resources/chatterbox-multilingual-v3-tts-with-embedded-watermarking-for-25-languages
- ElevenLabs v3 / tags de áudio: https://elevenlabs.io/blog/eleven-v3 · https://elevenlabs.io/docs/help-center/product/core-capabilities/text-to-speech/how-do-audio-tags-work-with-eleven-v3-and-v4 · https://elevenlabs.io/blog/elevenlabs-audio-tags-list
- F5-TTS pt-br (CC-BY-NC-4.0): https://huggingface.co/firstpixel/F5-TTS-pt-br · https://github.com/Cataldir/f5-tts-pt-br
- XTTS-v2 (CPML, não comercial): https://huggingface.co/coqui/XTTS-v2 · https://www.openspeech.dev/models/xtts-v2
- Fish Audio S1 (CC-BY-NC-SA) e emoções: https://huggingface.co/fishaudio/s1-mini · https://docs.fish.audio/developer-guide/core-features/emotions
- Kokoro (Apache-2.0, vozes PT-BR): https://kokoroweb.app/voices · https://huggingface.co/spaces/lachieandmitch/Kokoro-TTS-Local/raw/main/README.md
- Piper, vozes PT: https://piperhub.org/voices/language/pt/ · https://huggingface.co/rhasspy/piper-voices
- OpenAI TTS (descontinuado em 06/01/2027): https://developers.openai.com/api/docs/guides/text-to-speech
- Synthesizer V, sussurro: https://www.reddit.com/r/SynthesizerV/comments/1l21l6k/whisper_talk_in_synthesizer_v_2_pro/ (só o título e o resumo da busca; o Reddit bloqueou a leitura)

**Não verificado:** os preços exatos e os termos atuais do plano Starter da ElevenLabs (conferir no site antes de assinar). Também não testei a qualidade do Chatterbox PT-BR em sussurro nem o desempenho na RX 9070 XT.
