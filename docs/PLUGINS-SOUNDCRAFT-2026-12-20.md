# Plugins externos no SoundCraft — o que instalei e o que funciona (20/12/2026)

Testado com `tools/audio_plugins/test_plugins.py` (cada instrumento toca uma nota; cada efeito processa um ruído de teste). Tabela completa: `tools/audio_plugins/plugin_matrix.json`. Demonstração: `tools/audio_plugins/plugins_demo.py` → `docs/audio/plugin_demo.ogg` (+ stems `plugin_stem_*.ogg`).

Instalados em `%LOCALAPPDATA%\Programs\Common\{VST3,CLAP}` (sem administrador) e, para Odin 2 e OB-Xd, em `C:\Program Files\Common Files\VST3`. O SoundCraft enxerga todos (`engine.vst3_plugins {"rescan":true}`).

## Funcionam (41 de 51 entradas)
| Tipo | Plugin | Para que serve no DreamMaze |
|---|---|---|
| Instrumento | **RipplerX** (VST3) — modelagem física | pancadas metálicas, sinos, gongos, ressonâncias (Máquinas, Arquivo) |
| Instrumento | **Odin 2** (VST3) — wavetable | drones e camadas (precisa de filtro depois: o patch padrão é aberto) |
| Instrumento | **Kars** (VST3/CLAP) — Karplus-Strong | cordas beliscadas, caixa de música/harpa seca |
| Instrumento | **Nekobi** (VST3/CLAP) — baixo mono | ostinato da perseguição |
| Efeito | **CHOWTapeModel** (VST3/CLAP) | fita/VHS: histerese, wow/flutter |
| Efeito | **BYOD** (VST3/CLAP) | distorção modular |
| Efeito | **ChowMatrix** (VST3) | delays distorcidos / "espaço errado" |
| Efeito | **Dragonfly Hall / Plate / Room / Early** (VST3/CLAP) | reverbs reais (Capela = Hall, Máquinas = Plate) |
| Efeito | MVerb, MaGigaverb, MaFreeverb, MaBitcrush, MaPitchshift, Cycle Shifter, Soul Force, 3 Band Splitter, Ping Pong Pan | texturas / degradação |

## Não funcionam neste SoundCraft (0.21)
- **Surge XT, Dexed, Monique, OB-Xd Legacy (instrumentos)**: carregam, recebem MIDI e devolvem silêncio (−144 dB). Testado: VST3 e CLAP, canais MIDI 1/2/10, 44,1/48/96 kHz, e também pelo app com janela. Os outros instrumentos funcionam com o mesmo MIDI, então o problema é dessa combinação host+plugin. `pedalboard` (Python) também não consegue abrir esses plugins.
- **Odin 2 (CLAP)**: não gera o arquivo. Use o VST3.
- **Amplitude Imposer**: precisa de sidechain; sem ele sai mudo.
- **Surge XT Effects, 3 Band EQ, ProM, glBars**: passam o som sem mudar com o ajuste padrão (funcionam, mas precisam de parâmetros).

## Limitação importante: controle de parâmetros
Os plugins externos usam o **patch/ajuste padrão**. `mix.instrument` só aceita parâmetros dos instrumentos internos; os de plugin têm IDs numéricos sem nome. A forma de moldar o som é encadear os efeitos internos do SoundCraft (EQ, saturator, lofi...) e os plugins de efeito depois do instrumento.
