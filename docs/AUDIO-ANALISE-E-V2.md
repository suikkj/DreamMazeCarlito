# Áudio — análise do v1 e pacote v2 (18/12/2026)

> O pacote novo está em `assets/audio_v2/`, com **92 arquivos OGG em 48 kHz estéreo**, todos sintetizados (sem samples de terceiros).
> Para ouvir: `docs/audio_v2_preview.html`. Para gerar de novo: `python3.12 tools/audio_v2/gen_sfx.py` e `python3.12 tools/audio_v2/gen_music.py`.
> Os 92 carregam no Godot 4.7.2 (`AUDIO_V2_OK 92 BAD []`). **ATIVADO em 19/12/2026**: os 92 OGG foram copiados para `assets/audio/` (mantendo os passos metal/tile/carpete e os gestos gesto_turn/gesto_door), `audio_manager` ganhou ambiência por sala + oclusão do Drifter e os eventos usam os sons novos (ver §3).

## 1. Análise do áudio atual (`assets/audio/`, 53 arquivos)

### Problemas técnicos (medidos)
| Problema | Evidência |
|---|---|
| Sem hierarquia de volume: quase todos os arquivos foram normalizados para pico ≈ -4 dBFS | `ui_hover`, `pickup`, `stinger` e `door` têm todos pico entre -3,5 e -5 dBFS. Clique de interface e susto têm o mesmo nível |
| Clipping | `baby_cry` tem pico de **+4,2 dBFS** |
| Loops com estalo na emenda | `vhs_hiss` (salto de 0,21), `heartbeat` (0,12), `room_tone` (0,10), `creature_breath` (0,09), `breath` (0,06), `ambience` (0,03) |
| Músicas com loudness desigual | `music_office` está em -23,9 dB RMS; as outras entre -15 e -16. Na troca para o escritório a música "some" |
| Loops de música curtos | de 52 a 92 s, então a repetição fica perceptível |
| Taxas de amostragem misturadas | 44,1 kHz (`baby_*`, `ele_chase_voice`) e 48 kHz no resto |
| `baby_music` ríspida | 23% da energia acima de 8 kHz |

### Problemas de uso no código
| Problema | Onde |
|---|---|
| **Som que falta**: `options_ui.gd` chama `ui_clunk` 3 vezes, mas o arquivo não existe (falha em silêncio) | `asfitas/options_ui.gd:187,195,234` |
| **Um som para tudo**: `switch` toca em 9 eventos diferentes (vela, terminal, cadeado aceito, usar item, painel de andar, desktop, lanterna do balcão…) | `asfitas_main.gd`, `lock_ui.gd`, `inventory_ui.gd`, `floor_panel.gd`, `desktop_ui.gd`, `room.gd` |
| `door_locked` usado como telefone, elevador morto, código errado e andar bloqueado | `use_phone`, `elevator_dead`, `_on_floor_selected`, `lock_ui._reject` |
| `stinger_low` usado para vela, válvula e elevador; `door_creak` para elevador e crisálida | `candle_step`, `valve_step`, `elevator_use`, `open_elevator`, `open_chrysalis*` |
| **Eventos importantes sem som**: abrir armário, caixa de música (as 5 teclas!), gaveta de cripto, elevador de carga, fita reversa, fita do arquivo, abrir a caixa 13, memória do Quarto, entrar na crisálida, ser pego, morte/rebobinar, item usado, pegar papel | `asfitas_main.gd` (funções `open_cabinet`, `nursery_music_box`, `open_crypto_drawer`, `freight_elevator`, `play_reverse_tape`, `play_archive_tape`, `open_archive_box`, `open_quarto_memory`, `enter_chrysalis`, `_on_caught`, `_on_death_choice`, `_on_inventory_item_used`, `_take_paper`) |
| **Arquivos que nada usa**: `pickup` (pegar item não faz som), `ui_click`, `ui_hover`, `battery_low`, `camera_on`, `heartbeat`, `room_tone`, `stinger`, `stinger_voice`, `vhs_hiss`, `step_3/4`, `step_concrete_5–8` | (`player.gd` carrega `step_wood_*` e `step_concrete_*` pelo índice) |
| Nenhuma ambiência por sala: só `ambience` (prólogo) e `room_tone` (sem uso) | — |

Os buses (Master, Music→MusicDuck, SFX, Creature, Ambience, UI, Voice) estão bons; o problema está nos arquivos e nos eventos.

## 2. Pacote v2 — o que foi feito

**Alvos de loudness por categoria** (LUFS aproximado, teto em -1,8 dBFS, sem clipping):

| Categoria | Alvo |
|---|---|
| ambiência | -30 |
| UI | -26 |
| passos | -24 |
| foley e voz | -21 |
| interação | -20 |
| música | -20, todas iguais |
| criatura | -19 |
| grandes | -17 |
| susto | -15 |

**Técnicas:**
- Síntese modal para impactos de metal, madeira e sino.
- Rangido por stick-slip para portas, válvula e madeira.
- Formantes para as vozes: sussurro, choro e o Ele.
- Reverb por convolução com respostas de impulso sintéticas.
- Cor de fita (wow/flutter e saturação) onde é diegético.
- Loops com emenda por crossfade circular; as músicas têm duração exata em compassos.

### Substitutos (mesmo nome do v1, troca direta)
`ambience, baby_cry, baby_music, battery_low, breath, camera_on, chase, creature_breath, door, door_creak, door_locked, ele_chase_voice, glitch, heartbeat, intro_whisper, map_paper, music_chase/explore/menu/office/safe/tension, nv_on, nv_off, paper, pickup, room_tone, safe_open, step_1–4 (passos arrastados do Ele), step_concrete_1–8, step_wood_1–6, stinger, stinger_low, stinger_voice, switch, ui_click, ui_hover, vhs_hiss` — **53 arquivos, todos com substituto**.

### Novos (para tirar os sons reaproveitados e cobrir eventos mudos)
| Evento | Arquivo |
|---|---|
| ui_clunk (faltava) | `ui_clunk` |
| abrir/fechar inventário | `inventory_open`, `inventory_close` |
| virar página | `page_turn` |
| armário, gaveta, caixa 13, parede secreta | `cabinet_open`, `drawer_open`, `box_open`, `secret_wall` |
| velas | `candle_light`, `candle_out` |
| sino da capela | `chapel_bell` |
| válvulas | `valve_turn` |
| fusível / energia | `fuse_insert`, `power_up` |
| 5 teclas da caixa de música (3-1-4-2-5) | `music_box_1` … `music_box_5` |
| cadeado | `keypad_beep`, `lock_accept`, `lock_reject` |
| telefone | `phone_dead` |
| elevador | `elevator_motor` (loop), `elevator_arrive`, `freight_elevator` |
| crisálida | `chrysalis_open` |
| VHS | `vhs_insert`, `vhs_rewind` (loop), `vhs_eject` |
| zoom da câmera | `zoom_servo` |
| ser pego / morte | `caught`, `signal_lost` |
| ambiência por sala (loops de ~60 s) | `amb_fluorescent`, `amb_machine_room`, `amb_chapel`, `amb_nursery`, `amb_maze`, `amb_chrysalis` |

Notas por arquivo: `assets/audio_v2/_sfx_manifest.txt`.

### Trilha v3 — terror moderno / found footage (atual)
Histórico: a trilha sintetizada em numpy foi descartada por soar ruim. A v2 orquestral em SoundCraft foi aprovada como melhor, mas soou "fantasia" demais (harpa, glock, progressões românticas). A v3 troca a linguagem.

**Referências (técnica, não material):**

| Referência | O que tirar dela |
|---|---|
| **The Caretaker**, *Everywhere at the End of Time* (2016–19) | Discos de salão dos anos 20/30 em loop, com tom alterado, reverb e chiado. Degradam por **estágios** até virar drone. O chiado faz parte do instrumento [Wikipedia; VHSCREAM] |
| **William Basinski**, *Disintegration Loops* | O loop que se desfaz a cada volta |
| **Mica Levi**, *Under the Skin* | Cordas que deslizam e desafinam: "uma fotocópia de uma fotocópia" [Next Best Picture; Crack] |
| **Disasterpeace**, *It Follows* / Carpenter | Sintetizador alto e pulsante; "um sintetizador e uma boa ideia vencem uma orquestra" [Aside House] |
| **Colin Stetson**, *Hereditary* | O corpo em sofrimento como som (respiração, sopro) |
| **Analog horror** (Local 58, Mandela Catalogue) | Muzak, smooth jazz e stock music de TV dos anos 80/90, chiado de fita e estática [Aesthetics Wiki; Wikipedia] |

**Ideia central:** existe **um único disco**, um foxtrot de salão original estilo anos 30 em Fá maior, tocado no SoundCraft com piano, violinos, cellos e contrabaixo pizz. É a "memória" do labirinto e cada sala toca uma fase diferente da decadência dele:

| Faixa | Estágio | O que é | Loop |
|---|---|---|---|
| menu | 1 — lembrança bonita | 4 compassos do disco em loop, 7% lento, ponto de loop variando, o disco pula uma vez; 78 rpm e salão vazio | 95 s |
| safe | 2 — está tudo bem? | a música inteira tocando atrás da parede; a 2ª volta vem 30 cents mais grave, sem aviso | 91 s |
| explore | 5/6 — não lembra mais | o mesmo disco granulado, a meia velocidade, pedaços ao contrário, sobre contrabaixo, violas pianíssimo e zumbido de 49 Hz | 150 s |
| tension | — | violinos e violas em segunda menor deslizando até 70 cents (Mica Levi), batimento subgrave irregular (bumbo esfregado), prato com arco | 95 s |
| chase | — | Subtractive Synth do SoundCraft: ostinato de baixo em ré frígio a 128 bpm com saturador, segundas menores no lead, bumbo e tambor de freio; saturação de fita | 60 s |
| office | — | música de espera corporativa da T.U.R. (Fmaj7–Em7–Dm7–Cmaj7, piano elétrico de synth) num alto-falante de teto, fita gasta com quedas de nível | 38 s |
| baby_music | — | a caixa de música tocando 3-1-4-2-5 sozinha, a mola perdendo força (cai ~30% de velocidade e de tom), 78 rpm | 50 s |
| music_box_1..5 | — | glock com dente gasto: 25 cents abaixo e tremido | one-shot |

**Pipeline:** `tools/audio_v2/sc_music_v3.py`. O SoundCraft renderiza as fontes (Sampler com VSCO-2 CE e Subtractive Synth, com room reverb, saturator e chorus nos inserts). O Python faz a degradação: disco 78 rpm (banda estreita, chiado pulsando na rotação, estalos), fita (wow/flutter, saturação), varispeed, granulação, deslize de afinação e salão.

**Medição:** -19 a -22 LUFS, pico ≤ -1,8 dBFS. As faixas com pulso (chase, office) têm duração exata em compassos, com a cauda dobrada no início. Os 92 arquivos carregam no Godot.

**Corrigido durante a revisão por espectrograma:**
- Buracos regulares nas cordas da tension: as notas agora se sobrepõem.
- Phasing de pente na chase (sinal seco somado ao sinal com wow): removido.
- Cauda de ruído nas teclas da caixa de música: corte antes do chiado.

A v2 orquestral ainda pode ser gerada com `tools/audio_v2/sc_music.py`, caso alguma faixa dela sirva.

## 3. Como foi ativado (19/12/2026 — concluído)
1. **Troca direta:** substituir `assets/audio/` pelo conteúdo de `audio_v2/` com os mesmos nomes, ou apontar `audio_manager.play_sfx` / `audio_director.TRACKS` / `player.gd` / `ele_presence.gd` para `audio_v2`. Assim o `ui_clunk` passa a tocar, sem mudar código de gameplay.
2. **Separar os sons reaproveitados**, nos locais da tabela da §1:
   - `use_phone` → `phone_dead`
   - `candle_step` → `candle_light` / `candle_out`
   - `valve_step` → `valve_turn`
   - `elevator_use` → `elevator_arrive`
   - `lock_ui` → `keypad_beep` / `lock_accept` / `lock_reject`
   - `inventory_ui.open` → `inventory_open`
   - `open_cabinet` → `cabinet_open`
   - `nursery_music_box` → `music_box_N`
   - `freight_elevator` → `freight_elevator`
   - `open_archive_box` → `box_open`
   - `_on_caught` → `caught`
   - morte → `signal_lost`
   - rebobinar → `vhs_rewind`
   - fita → `vhs_insert`
   - pegar item → `pickup`
3. **Ambiência por sala** no bus Ambience, com crossfade na troca de sala.
4. **Ouvir no jogo** e ajustar os volumes por bus. A síntese foi validada por medição e espectrograma, mas a decisão de gosto é sua.

**Ativação real (19/12/2026):** troca direta feita (92 arquivos em `assets/audio/`), sons por evento religados em `asfitas_main.gd`, `lock_ui.gd`, `inventory_ui.gd`, `floor_panel.gd`, `world_builder.gd`, `music_box_keys.gd`; ambiência por sala no bus Ambience em `audio_manager.set_room_ambience(loc)` (escolhida por `ROOM_AMBIENCE`, loop com `AudioStreamOggVorbis.loop = true`, crossfade de 1 s); o QA `audio_real` agora tem **19 checks** (inclui `ui_clunk`, `amb_chapel`/`amb_nursery`/`amb_machine_room`/`amb_fluorescent` e passa-baixa de oclusão). `assets/audio_v2/` e `tools/audio_v2/` foram movidos para `_legacy/` (fora do export).
