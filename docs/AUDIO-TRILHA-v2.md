# AUDIO — TRILHA E SOUND DESIGN v2
## *Entre Monstros e Máquinas — As Fitas* · menu, boot, login, Capítulo 1

> **Status:** especificação canônica de áudio. Substitui `docs/AUDIO-DIRECTION.md` e a seção 10 do `TECNICO-CAP1.md` no que diz respeito à trilha nova. O alvo é a build em `DreamMazeCarlito`.
>
> **Política:** o jogo é privado, sem fins comerciais. O usuário autorizou, verbatim: *“O jogo não possui nenhum objetivo monetário de se ganhar dinheiro. É um jogo feito apenas para mim e meus amigos, portanto, não se prenda a não utilizar de certas coisas por segurança de direitos autorais.”* A trilha principal continua **original** por qualidade e coesão, não por medo de copyright. Foley e ambiência extraídos de Outlast, IMSCARED, Please Love My Computer Game e Stigmatized Property são permitidos no build privado, com origem registrada em `CREDITS.md`. Nada de redistribuir o build com assets de terceiros.

---

## 1. O que existe hoje

- `assets/audio/music_menu.wav` (78 s), `music_explore.wav` (92 s), `music_safe.wav` (68 s), `music_office.wav` (80 s), `music_tension.wav` (58 s), `music_chase.wav` (52 s).
- Todos são **22.050 Hz, mono, WAV**, gerados por script. São placeholders: loops curtos, sem stems, sem stereo, sem loudness consistente.
- O `Music` autoload (`scripts/audio_director.gd`) usa dois players e crossfade; a API é boa e deve ser mantida.
- O HUD, os passos, as portas e a respiração já existem em `assets/audio/`; o foley é aproveitável, mas precisa de mixagem e variação.

**Meta:** substituir os seis WAVs por **OGG 48 kHz stereo**, com loops sem clique, stems de tensão e uma trilha de menu/boot/login que não existia. O jogo não pode depender de um arquivo de 22 kHz mono.

---

## 2. Inventário real das referências

Verificado no disco, não presumido:

| Jogo | Estado | Tamanho / arquivos | Uso possível |
|---|---|---|---|
| **Outlast** | Instalação real | ~3,8 GB, 994 arquivos; 55 `.bnk` | UE3; áudio em `.bnk` (Wwise; maioria VO em `English(US)/`) + SFX/streams em `AkAudio.upk`/`*.upk`; use `wwiser` para nomes, `vgmstream` para os bancos e `umodel`/QuickBMS para os `.upk` |
| **IMSCARED** | Instalação real | ~104 MB, 289 arquivos | GameMaker; `data.win`; sem `audiogroup` separado; sons de PC, estática, passos, silêncio |
| **Stigmatized Property** | Instalação real (Unity) | 203 arquivos | AssetRipper; ambiência de apartamento, cliques, eletrodomésticos |
| **Please Love My Computer Game** | Instalação real | 3.514 arquivos; `www/audio` | RPG Maker/NW.js; desktop/meta-horror, erros, UI, sons |
| **Bad Parenting 1** | Instalação real | 194 arquivos | Referência de horror lo-fi/analógico; uso privado permitido, registrar origem |
| **TheBackroomsLostTape** | Stub | 0 arquivos | **Não usar** |
| **Phasmophobia** | Stub | ~1,8 MB | **Não usar** |
| **Control** | Stub | ~36 KB | **Não usar** |
| **The Outlast Trials** | Pasta vazia | — | **Não usar** |
| **RE7** | Stub confirmado | 2 arquivos | **Não usar** |
| **RE2 / Village / Requiem** | Não encontrados ou stubs | — | **[não verificado]**; tratar como stub |

**Conclusão:** há material real em **Outlast**, **IMSCARED**, **Stigmatized Property**, **Please Love My Computer Game** e **Bad Parenting 1**; RE7 é stub de 2 arquivos e RE2/Village/Requiem não foram confirmados. A trilha não deve ser feita de colagem de músicas: deve ser composta em cima das características que funcionam nesses jogos. `ffmpeg` existe em `/c/yt-dlp/ffmpeg`; `numpy` está disponível, mas `scipy`/`soundfile` não. Para gerar OGG 48 kHz sem dependência nova, use `wave`+`numpy` e converta com `ffmpeg`.

---

## 3. Análise das referências

### Outlast

- Drones graves, cordas dissonantes e aleatórias, metais distantes.
- Stingers curtas e secas quando o inimigo vê o jogador; não são “jumpscare” de volume, são de **proximidade**.
- Perseguição com percussão industrial, cordas em ostinato e respiração; o silêncio entre faixas é parte do desenho.
- A câmera tem som próprio: motor, fita, NV, bateria. O HUD é o instrumento.

### IMSCARED

- Quase silêncio; ruído digital harsh; tons lo-fi e “dentro do computador”.
- A interface é o horror: erros, texto corrompido, arquivos, estática.
- A trilha é esparsa; o som mais importante é o **silêncio que antecede** uma mensagem.

### O que vamos usar

- **Estrutura:** drone + camada rítmica + stinger; não melodia contínua.
- **Timbre:** cordas graves, metal, fita, ruído digital, piano detuned, coro sem palavras.
- **Regra:** 40–60% do tempo sem música; o som ambiente é a trilha.
- **Proibido:** copiar uma faixa inteira, usar o tema principal de Outlast/IMSCARED, colocar jumpscare mais alto que o resto.

---

## 4. Estados e cue sheet

| Estado | Duração | BPM / tom | Instrumentação | Loop | Mix / observação |
|---|---|---|---|---|---|
| `title` | 90 s | 52 BPM, Dm | drone de cordas, piano de feltro, fita, respiração distante | sim | −18 dB; o menu respira; silêncio no centro |
| `boot` | 12–16 s | sem BPM | ventoinha, HDD, bipes de BIOS, whine de CRT, teclado | não | diegético; sem música até o login |
| `login` | 8 s | 60 BPM, Dm | nota de piano detuned, sub, teclado | não | a nota entra quando `BEM-VINDA, ERIS` aparece |
| `desktop` | 60 s | — | room tone, fan, HDD, água, interferência | sim | quase sem música; fita 03 chiado |
| `leia_me` | 40 s | — | papel, respiração, sub leve | não | o texto é a voz; não competir |
| `explore` | 120 s | 48 BPM, Dm | drone, tubos, metal distante, passos | sim | silêncio antes de tudo; −20 dB |
| `safe` | 90 s | 44 BPM, F | piano escasso, cordas abafadas, relógio | sim | sala selada; calor falso |
| `tension` | 60 s | 70 BPM, Dm | pulso cardíaco, cluster, respiração | sim | entra quando o “Ele” está a <15 m |
| `chase` | 45 s | 146 BPM, Dm | bumbo seco, baixo distorcido, cordas em ostinato, metal | sim | −12 dB; não saturar; o foley do “Ele” à frente |
| `archive` | 75 s | 50 BPM, Gm | fita, microfilme, coro sem palavras, drone | sim | poeira e burocracia |
| `chapel` | 80 s | 46 BPM, Dm | órgão/serrote, coro, sino, reverbe longa | sim | sagrado errado; não hino real |
| `nursery` | 70 s | 54 BPM, Am | caixa de música detuned, coração, berço | sim | a melodia é original; não “Brahms” |
| `machine` | 80 s | 120 BPM, Dm | vapor, metal, pistão, drone | sim | ritmo industrial; o “Ele” no compasso |
| `quarto` | 60 s | 50 BPM, Fm | TV fora do ar, lâmpada, piano, fita | sim | casa errada; calor doméstico |
| `crisalida` | 90 s | 40 BPM, Dm | coro invertido, ouro, sub, silêncio | sim | o clímax não é barulhento; é grande |
| `ending_resist` | 50 s | 60 BPM, Dm | cordas, estática, respiração, corte | não | termina em silêncio, não em sting |
| `ending_piedade` | 50 s | 60 BPM, F | caixa de música, coro, piano | não | doce e errado; mesma melodia do `nursery` |
| `postcredits` | 30 s | — | desktop, fita, silhueta | sim | `FITA_02` disponível; sem música |

**Stems por estado:** `drone`, `pulse`, `stinger`, `voice/air`. Em `explore`, só `drone` e `air`; em `tension`, entra `pulse`; em `chase`, entram `pulse` e `stinger`. O `AudioStreamInteractive` pode ser usado, mas dois players com crossfade resolvem o Capítulo 1.

---

## 5. Implementação no Godot

- Formato final: **OGG Vorbis, 48 kHz, stereo**, loop com `loop_begin/loop_end`; WAV só para one-shots curtos.
- `Music` autoload: manter a API `play(state, fade)`, `stop(fade)`, `set_volume(db)`; trocar o dicionário `TRACKS` para os novos arquivos.
- Dois `AudioStreamPlayer` com crossfade de 1,5–3 s; não criar um player por faixa.
- `AudioStreamInteractive` só se os stems forem necessários; se usar, documentar os estados e testar o loop.
- Buses: `Master` → `Music` → `MusicDuck`; `Ambience`, `SFX`, `Voice`, `Creature`, `UI`, `Reverb` (send). Limiter no Master (−0,3 dB).
- Duck da música: −6 dB quando a Voz fala; −3 dB quando o “Ele” está a <8 m.
- `AudioStreamPlayer3D`: `unit_size=4`, `max_distance=30`, `attenuation_model=INVERSE_SQUARE`, `max_polyphony=4`; `area_mask` explícito se usar `Area3D`.
- O “Ele” tem passos e respiração em 3D; a voz sai do ponto do corpo, não do centro da câmera.
- O laptop do frame tem fan, HDD, teclado, mouse, bateria e chiado de alto-falante; o boot é a soma desses sons, não uma faixa.
- A voz da Voz Misteriosa continua com o perfil atual; o `Voice` bus tem compressor e legendas.

---

## 6. Extração (opcional)

Só fazer depois que a UI e o boot estiverem estáveis; o build não pode depender de ferramenta externa.

| Fonte | Ferramenta | O que extrair | Destino |
|---|---|---|---|
| Outlast `.bnk` (55 bancos, `English(US)/WwiseDefaultBank_*`) | `wwiser` (nomes) + `vgmstream-cli` | VO, respiração, sussurros dos pacientes; **não é trilha** | `assets_sourced/private/outlast/` |
| Outlast `AkAudio.upk` + `*.upk` | `umodel`/UE Viewer ou QuickBMS UE3 → `.wem` → `vgmstream-cli` | SFX, ambiência, streams | `assets_sourced/private/outlast/` |
| Outlast `.upk` | `umodel` | texturas/meshes, se necessário | `assets_sourced/private/outlast/` |
| IMSCARED `data.win` | `UndertaleModTool` | sons de PC, estática, passos, UI | `assets_sourced/private/imscared/` |
| Stigmatized Property | `AssetRipper` | ambiência de apartamento, cliques | `assets_sourced/private/stigmatized/` |
| PLMCG | inspecionar `www/` | desktop/erros | `assets_sourced/private/plmcg/` |

**Regras:** pasta `assets_sourced/private/` fora do build público; cada arquivo em `CREDITS.md`/ledger com jogo, arquivo original, ferramenta, data e uso; nada de música inteira; preferir foley/ambiência a temas. Se a extração falhar, usar os placeholders procedurais e seguir.

---

## 7. Loudness e mixagem

- Alvo integrado: **−16 a −20 LUFS**; pico **−1 dBTP**; limiter no Master.
- Música: −18 dB nominal; `chase` −12 dB; `title` −18 dB; `safe` −20 dB.
- Voz: sempre intelligível; duck −6 dB; sem reverb no bus (reverb por cena).
- Foley: passos −12 a −16 dB; portas −10; respiração −14; o “Ele” −8 quando perto.
- Testar em fones e caixas; mono compatibility; o jogo é escuro e depende de graves, mas não de sub inaudível.
- Não usar o jumpscare mais alto que o resto; usar **proximidade** e direção.
- Deixar 40–60% do tempo sem música; o silêncio é o susto.

---

## 8. Critérios de aceite

1. Nenhum `music_*.wav` de 22 kHz mono permanece no build final; todos os loops são 48 kHz stereo OGG.
2. `title`, `boot`, `login`, `desktop` e `leia_me` têm áudio próprio; o boot tem fan/HDD/BIOS/CRT.
3. O loop de cada faixa não tem clique; testar 3 voltas.
4. `explore` tem mais silêncio que música; `chase` não satura; `ending` termina em silêncio.
5. A voz da Voz e os blips continuam sincronizados; legendas funcionam.
6. O “Ele” é localizável por som em 3D; o `area_mask` está correto.
7. Mix: −16 a −20 LUFS, pico ≤ −1 dBTP; sem clipping.
8. Nenhum asset de terceiros sem registro; `CREDITS.md` atualizado.
9. O jogo roda a 60 fps com o novo áudio; sem stutter ao trocar de faixa.
10. A trilha é original; nenhuma faixa completa de Outlast/IMSCARED é usada.

---

## 9. O que não fazer

- Não colar o tema de Outlast/IMSCARED nem “recriar” a melodia principal.
- Não usar Phasmophobia/Control/Backrooms como fonte: são stubs.
- Não usar música contínua no labirinto; o room tone é a trilha.
- Não aumentar o volume no jumpscare; aumentar a proximidade.
- Não deixar o menu sem áudio ou com o loop de 22 kHz atual.
- Não usar `AudioStreamPlayer` 2D para o “Ele”; ele precisa de 3D.
- Não esconder o volume atrás de puzzle.
