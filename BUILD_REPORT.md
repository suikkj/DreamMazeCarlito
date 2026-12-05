# BUILD REPORT — DreamMaze / contrato v2

**Branch:** `ui-v2`
**HEAD de código:** `63aa86b` (`fix: atenuar grão da NV e preservar vermelho`)
**Data:** 2026-12-05
**Estado:** **NÃO COMPLETO.** O milestone de UI, áudio e mecânicas mínimas
existe e roda, mas o Capítulo 1 inteiro e o critério de layout sem posições
absolutas ainda não estão fechados. Este relatório lista o que foi verificado
de verdade e o que continua aberto.

## Commits desta rodada

- `036e1c7` — docs v2 importados.
- `849ca5d` — rename para DreamMaze + Title UI0/UI1.
- `056e113` — boot/login UI2.
- `9c377e3` — desktop UI3.
- `affa4fc` — pausa UI4 (barra de 220 px, confirmação de fechar).
- `1578520` — legado isolado em `_legacy/` e gate de strings limpo.
- `8c36115`, `b010e0f` — tipografia de notas/fechaduras/escolhas e UI4.
- `6af1e37` — M0-AI mínimo (`HideSpot`, `ElePresence`, `ThreatDirector`).
- `14198e7` — SFX/trilha convertidos para OGG 48 kHz stereo.
- `da1d24c` — mecânicas M mínimas (mic/foco/rewind) e `--flow`.
- `4204435` — safe area da HUD e redução do clarão do elevador.
- `efebef7` — viewmodel de bodycam oculto por padrão.
- `02774e7` — barra de pausa colada na base.
- `50d9901` — escolha por containers.
- `26b05aa` — fechaduras (keypad/texto/login) por containers.
- `c6808ce` — settings da pausa por containers.
- `63b9f81` — janelas LEIA-ME/FITAS/CONFIGURAÇÕES do desktop por containers.
- `9f82e9b` — relatório anterior atualizado.
- `14029cc` — luminárias menos estouradas e bordas do elevador.
- `5cf7d5c` — `--chain`: caminho canônico da Fita 01 até o final.
- `8f802ce` — topbar do desktop por containers.
- `46c4f9e` — ícones e barra inferior do desktop por containers.
- `e579da0` — leitor de nota por containers.
- `c0c81af` — prancha v3 isolada (`.gdignore`/`.gitignore`) e gerador versionado.
- `5f6b1d6` — boot por containers.
- `e3a2d3c` — cursor e dica do boot ancorados no rodapé.
- `8384797` — rewind e hint do mapa por containers.
- `f1ecd08` — assets de runtime da prancha v3 importados.
- `97d4ee3` — `.gitignore` cobre `assets_sourced/private/` e Source 2.
- `3e9a2ed` — seis prompts ativos registrados em `docs/`.
- `b9fb1a3` — Title com scrim v3; fundo e figura duplicados removidos.
- `489864c` — NV v3: shader escuro, `_nv_light` removido, flag `--nv`.
- `63aa86b` — NV: grão base reduzido em 70% durante NV e preservador de vermelho.

`master` não foi mesclada e nada foi enviado ao remoto.

## Verificado de verdade

- `godot --headless --editor --path . --quit` → exit 0 no retry. Uma execução
  inicial terminou com 139 (segfault) durante a reimportação do `.godot` de
  4,9 GB; a causa não foi confirmada (reimportação concorrente/interrompida
  é a hipótese mais provável) e não se repetiu no retry. O smoke e o `--flow`
  rodaram depois do retry.
- `--smoke --loc=corredor` → exit 0 com:
  `[SMOKE] locations ok`, `[SMOKE] AI ok`, `[SMOKE] rewind ok`,
  `[SMOKE] UI ok`. O teste de IA entra e sai do `HideSpot`; o teste de rewind
  usa `debug_fill()`, não uma captura real.
- `--flow` → exit 0 com:
  `[FLOW] title`, `[FLOW] boot`, `[FLOW] desktop`, `[FLOW] game`,
  `[FLOW] pause`, `[FLOW] ok`. O fluxo usa `boot_seen` em memória e um boot
  curto; não percorre o Capítulo 1.
- `--chain --loc=escritorio` → exit 0 com `[CHAIN] ok`. O teste usa os códigos
  reais (`0712`, `linus`/`PIEDADE2004`, `PERDICAO`, `31425`), a ordem das
  velas e `C→A→B`, os gates de armário/elevador e termina em
  crisálida → escolha → `tape01_done`. Ele **não** atravessa o `Area3D`/
  interação física nem a navegação do jogador; chama os handlers diretamente.
  Save/settings foram salvos e restaurados por fora (290 B cada).
- Áudio: 50 arquivos `.ogg`, todos Vorbis, 48.000 Hz, 2 canais. Não restaram
  `.wav` em `assets/audio/`.
- Gate de runtime:
  `DREAMMAZE|FITA[ _]04|MORTES|SEED %|— Kali` sem matches em
  `scripts/`, `scenes/`, `ui/` e `project.godot` (exit 1 = nenhum match).
- Pausa: barra de 220 px, `offset_bottom = 0`; nos screenshots de 1280×720 e
  1920×1080 a última linha clara termina a 15/23 px da base, portanto não há
  mais a faixa preta de 28 px do layout anterior. A altura é evidência de
  screenshot, não de um print `[PAUSE]` novo.
- HUD: margem segura de 96/54 px na viewport de referência; `MIC OFF` aparece
  no topo; o rodapé com `OBJETIVO` e atalhos foi lido em crop de 820 px sem
  corte.
- Containers: escolha, fechaduras (keypad/texto/login), settings da pausa e as
  três janelas do desktop foram convertidos para `VBox/HBox/Margin/Grid`.
  A janela de configurações foi medida em runtime:
  `win=(760,600)`, `body=(360,246)`, `quit=(220,38)` e `note=(700,41)`, todos
  dentro do painel; a captura de 1920 confirma `SAIR DO JOGO` e a nota.
- Boot: texto, cursor e dica agora usam `MarginContainer`; o cursor foi
  confirmado no rodapé da tela do laptop (frame 120) e a dica aparece inteira
  no `--ui=boot_seen`. O frame 190 já é o desktop, então a duração total do
  boot não foi medida por esse render.
- Mapa/rewind: o hint do mapa foi validado em 1280/1920 sem corte; o rótulo
  e o hint do rewind usam containers. O rewind só tem cobertura de
  `[SMOKE] rewind` (buffer), não uma captura do overlay em jogo.
- Nota: o leitor foi validado em 1280/1920; título, meta, corpo e
  `[E]/[ESC]` ficam dentro do papel.
- Prancha v3: os assets de runtime (`hud`, `laptop`, `paper`, `pause`,
  `title`) estão commitados; mockups, `nv/`, contact sheet e manifest ficam
  ignorados. O Title usa somente o scrim `title_panel_780.png`; HUD, laptop,
  paper e pause v3 ainda não são referenciados pelo runtime.
- `.gitignore`: `git check-ignore` confirma `/assets_sourced/private/`,
  `*.vpk`, `*.vmdl_c` e `*.vtex_c`; não há asset Source 2 rastreado.
- Docs: os seis prompts ativos estão idênticos byte a byte na fonte, em
  `docs/` e no Desktop; os obsoletos ELEVADOR-v1, VILAO-v2 e VILAO-v3
  continuam fora do git.
- Title: o scrim v3 deixou o menu legível em 1280/1920; a figura e o fundo
  v3 foram removidos porque tinham HUD antigo/olhos claros e conflitavam com
  o canon do “Ele”. O logo `title_logo_1100.png` continua dizendo o nome
  antigo e não é usado.
- NV: `_nv_light` foi removido; o shader v3 usa `lum*2.40`, teto 0.94 e
  grade escura. Corredor: média 36,9/36,5 em 1280/1920, p95 77, contra média
  30,3 e p95 63 no normal. Escritório: média 58,3, p95 167, max 209; a leitura
  visual apontou grão excessivo, silhuetas e verde saturado/halo. O “nenhum
  pixel central ≥250” vale só para o corredor. Um tuning de `mid/high` foi
  testado e descartado: com `0.220/0.680` o corredor caiu para média 9,8 e
  p95 22; foi revertido para `0.320/0.800`. O `63aa86b` reduz o grão base
  em 70% durante NV (`nv_atten`, 30% restante em nv=1) e adiciona preservação
  de vermelho; uma segunda tentativa (`0.85`) foi testada e revertida porque
  não melhorou o escritório. A preservação de vermelho **não foi testada**:
  não há objeto vermelho em cena. A métrica de `local_std` não é confiável
  para grão (conteúdo da cena domina). A NV é **aceitável como estilizada,
  não fechada**; não há modelo do “Ele” para testar olhos vermelhos.
- Elevador: brilho da luminária reduzido e fenda central escura com bordas de
  contato; a leitura visual após o ajuste mostra as duas folhas e a fenda
  legíveis, sem clarão estourado. A textura ainda é plana e o `_fixture`
  global ficou 5,6% mais escuro no escritório e 0,4% no arquivo.
- Strings legadas continuam fora do build em `_legacy/` (com `.gdignore`).

## Não implementado / não verificado

- **Boot:** a moldura e o login são desenhados em 2D; o laptop não é um
  `SubViewport` 3D. A duração real de 12–18 s não foi medida sem
  `--fixed-fps`; a sequência de texto e o `BEM-VINDA, ERIS` já foram vistos.
- **M0-AI:** o `HideSpot` é instanciado apenas no escritório e o smoke confirma
  entrar/sair; não há esconderijo no corredor nem confirmação de posicionamento
  no fluxo da fita. O `ElePresence` não usa `NavigationAgent3D` (movimento
  direto) e as transições `DORMANT→STALK→CHASE→RETREAT` não foram testadas de
  ponta a ponta. Não há consequência de captura/game over.
- **M:** foco altera FOV e consome bateria, sem DOF/lente real. O microfone
  alterna o estado e emite ruído ao diretor, mas não capta áudio. Rewind
  captura o viewport vivo em 480×270/10 fps, não um `SubViewport` dedicado;
  não houve teste em janela real, e o mundo não faz rollback.
- **Fita 01 / puzzles:** a lógica canônica foi percorrida por `--chain` com
  os códigos e gates reais, mas a interação física (`Area3D`, foco, E) e a
  navegação até cada objeto não foram exercitadas. A passagem completa ainda
  não é um teste de jogo.
- **Layout sem posições absolutas (critério 6):** escolha, fechaduras,
  settings da pausa, as três janelas do desktop, a topbar, os ícones, a barra
  inferior, o leitor de nota, o boot, os labels de rewind e o hint do mapa já
  usam containers/âncoras. Não há mais composição de tela por `position`;
  restam apenas o arrasto das janelas, os desenhos procedurais do laptop/mapa
  e posições de nós 3D (interação/desenho, não layout). O critério está
  **quase cumprido**, mas não será declarado 100% sem uma auditoria final.
- **Mãos/viewmodel:** as mãos OGA existem, mas o viewmodel fica desligado por
  padrão (`--showhands` é inspeção de QA). Isso elimina mãos flutuantes, mas
  não entrega mãos realistas segurando a filmadora. É uma decisão consciente
  de bodycam, não uma integração de grip.
- **Visual da rodada anterior:** papel no chão, cofre, placa de saída e
  integração das portas não foram re-inspecionados nesta rodada.
- **Áudio:** o formato está correto, mas a trilha P0 nova não foi composta e
  os buses/ducking (`MusicDuck`) não foram auditados em jogo.
- **Save/settings:** `dreammaze_save.json` tem 325 B e aponta para
  `escritorio`; `master = 0.2` em `dreammaze_settings.json` parece valor de
  QA, não foi alterado. `CONTINUAR` não foi testado com uma fita completa.
- **Screenshots:** Title final com scrim em 1280/1920; NV no corredor em
  1280/1920 e no escritório em 1280. As capturas de 2560×1080 do Title/HUD
  são anteriores ao scrim; 21:9 e a captura final do boot ainda faltam.

## Avisos benignos

`--verbose` atribui os 12 recursos ainda em uso a `OggPacketSequence`/
`AudioStreamOggVorbis` de `music_safe`, `music_tension`, `breath`, `glitch`,
`map_paper` e `paper`; são streams de áudio no shutdown, não falha de script.
Também aparecem 26 `ObjectDB instances leaked` e 2 `StringName` órfãos
(`SFX`, `MusicDuck`). Não houve crash.

## Tabela rápida do §9

| # | Critério | Estado |
|---:|---|---|
| 1 | Abre no Title; novo jogo vai ao boot | sim |
| 2 | Boot 12–18 s, POST/KALI/ERIS | parcial (2D; duração real não medida) |
| 3 | Desktop 64/14, janelas, LEIA-ME | parcial |
| 4 | HUD ≥18 px, contraste, REC/bateria/prompt | parcial (safe area ok; contraste não auditado) |
| 5 | Pausa 220 px, foco, confirmação | sim (medido por screenshot) |
| 6 | Sem posições absolutas | quase (containers/âncoras; restam arrasto de janela, desenhos 2D e nós 3D) |
| 7 | Sem strings legadas no runtime | sim (gate passou) |
| 8 | Quatro mecânicas opcionais | parcial (foco/mic/rewind mínimos; sem áudio real) |
| 9 | Rewind 8 s/10 fps/480×270 | parcial (viewport, sem teste em janela) |
| 10 | Áudio 48 kHz stereo P0 | parcial (formato sim; P0 não composta) |
| 11 | Fita 01 inteira e puzzles | lógica sim (`--chain`); física/navegação não |
| 12 | Save/continue e não reassistir | parcial |
| 13 | Screenshots 720/1080/21:9 | parcial |
| 14 | `--smoke`, `--flow` e `--chain` | sim (três exit 0) |
| 15 | BUILD_REPORT honesto | este arquivo |

## Comandos usados

```bash
GODOT="C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe"
PROJ="C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"

"$GODOT" --headless --editor --path "$PROJ" --quit
"$GODOT" --headless --path "$PROJ" --fixed-fps 30 --quit-after 600 -- --smoke --loc=corredor
"$GODOT" --headless --path "$PROJ" --fixed-fps 30 --quit-after 600 -- --flow
"$GODOT" --path "$PROJ" --write-movie shots/.../f.png --fixed-fps 12 --quit-after 20 -- --loc=corredor --ui=pause
```

## Contradições abertas

- **“Ele”:** `ROTEIRO-CAP1.md` linha 131 o descreve como alto, fino, preto de
  musgo e vidro; `PROMPT-VILAO-v4.md` define o cowboy em silhueta preta com
  olhos vermelhos. O cowboy é decisão/proposta, não canon automático. Nenhum
  dos dois foi modelado no runtime.
- **Câmera:** `TECNICO-CAP1.md` usa 1,62; `player.gd` usa
  `CAM_HEIGHT := 1.58` e o wake em `asfitas_main.gd` vai a 1,58. O código vence
  até uma medição/decisão do usuário.
- **Logo:** `title_logo_1100.png` ainda diz “ENTRE MONSTROS E MÁQUINAS / AS
  FITAS”; não é usado pelo Title, que mostra “DreamMaze” em label. O bitmap
  antigo não é coberto pelo gate de strings.

## Próximo passo correto

Não declarar vitória. A NV v3 está no código, mas o escritório falhou na
leitura visual (grão, halo, verde saturado) e os olhos vermelhos do “Ele” não
foram testados. O Title usa só o scrim v3; HUD, laptop, paper, pause e keypad
v3 continuam sem referência no runtime. O logo antigo segue commitado sem uso.

Ainda faltam: boot medido em tempo real, overlay de rewind capturado em jogo,
interação física da Fita 01, mãos/viewmodel, corredor/cofre/placa/portas e
21:9. VPK/“Ele”, Carlito, redesign das salas e elevador dependem de aprovação,
assets externos e/ou ferramentas (Blender/SourceIO); o elevador é somente
prompt. Nada disso deve ser iniciado sem nova autorização.
