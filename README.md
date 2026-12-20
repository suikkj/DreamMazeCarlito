# DreamMaze

Survival horror found-footage em primeira pessoa, **Godot 4.7.2** — **versão 2.4**
(Capítulo 1, Fita 01: Carlito Pascoal). Jogo privado, feito para Lucas (suikkj) e dois amigos.

O jogo abre em um **Title** com `NOVO JOGO`. O `NOVO JOGO` leva ao frame 3D (fundo “a TV na
sala escura”, com a figura que se aproxima no idle e flashes subliminares do Drifter), ao boot
do laptop KALI-OS e ao login da Eris. O desktop do laptop é o menu **in-game**, não o menu
principal.

## Rodar

```bash
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe" --path "C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"
```

Builds de entrega (assinados `CN=DreamMaze`): `build/installer/DreamMaze_Setup.exe` (Windows,
instalador único por usuário, sem UAC) e `build/installer/DreamMaze_Setup_Linux.sh` (Linux x86_64).

## Controles

| Tecla | Ação |
|---|---|
| W A S D / setas | andar |
| Mouse | olhar (câmera com sway de mão e amortecimento) |
| Shift | correr (faz barulho) |
| Ctrl | agachar |
| E | interagir / arrastar (E + mouse em portas, rodas, discos, válvulas, tampa do laptop) |
| F | visão noturna do camcorder (gasta bateria) |
| C | prender a respiração |
| Q | microfone |
| R | rebobinar (voltar ao último ponto) |
| Z | foco/zoom |
| I | inventário |
| J | diário de missões |
| Tab | mapa |
| Esc | pausa / fechar modal |
| Backspace | `ui_cancel_alt` (voltar alternativo) |

Senhas e logins do capítulo: gaveta `0712`; armário do Dr. Linus com a chave do Arquivo;
caixa de música `31425`; válvulas `C → A → B`; arquivo `PERDICAO` (cadeado de letras
`MINERVA` na gaveta 03); login `linus`/`lynnus`/`l lynnus` + `PIEDADE2004`; velas
`AGALEON → PIEDADE → PERDIÇÃO`; FITA_02 `Aurora Narciso`.

## Fluxo do capítulo

1. **Title** (`NOVO JOGO`) → boot do laptop KALI-OS → login da Eris → desktop in-game.
2. **Abertura** e **Corredor de pedra** → mapa e elevador.
3. **Labirinto** — hub com portas para as salas; o Drifter só aparece aqui (spawn longe,
   sempre virado para o jogador, oclusão de áudio por paredes).
4. **Escritório do Dr. Linus** — bilhete da Glados, laptop com tampa e login, armário com
   fechadura de chave (4 itens), telefone de disco, vindos de interações físicas (R4).
5. **Achados e Perdidos** — gaveta com cadeado físico de 4 rodas `0712`.
6. **Capela de Agaleon** — velas com chama/luz reais na ordem `AGALEON → PIEDADE → PERDIÇÃO`,
   confessionário, estátuas de Agaleon e da Piedade (modelos Blender), sino de bronze.
7. **Arquivo Morto** — caixa 13, fichas C-13/C-12, VCR com socket de fita, gaveta 03 com
   cadeado de 7 discos de letras `MINERVA`.
8. **Enfermaria** — 13 berços, caixa de música com 5 teclas físicas (`31425`), móbile girando.
9. **Sala de Máquinas** — 3 sockets de fusível, alavanca, 3 válvulas giráveis (`C → A → B`;
   ordem errada solta vapor e reseta), elevador de carga com porta pantográfica.
10. **Quarto?** — 3 sockets na bancada de revelação (foto/recibo/grampo), parede secreta que
    desliza para a Corredor da Crisálida.
11. **Crisálida** — cápsula orgânica com tampa que abre na cutscene; escolha final (se tornar
    uma mácula ou negar o destino).

Detalhes de arquitetura, QA e decisões: `BUILD_REPORT.md`, `docs/DECISOES-DO-AUTOR.md`,
`docs/PLANO-REALISMO-INTERACOES-2026-12-18.md`.

## Flags de desenvolvimento e QA

```bash
# abre uma sala diretamente (sem desktop/intro)
... -- --loc=corredor   # também: labirinto, escritorio, achados, capela, arquivo,
                        # enfermaria, maquinas, quarto, crisalida, floor_7

# QA headless/offscreen (sempre com APPDATA isolado; nunca pega mouse/tela do usuário)
... --resolution 1280x720 --position=9000,5000 -- --qa-offscreen --qa-playtest --qa-phase=story
... --resolution 1280x720 --position=9000,5000 -- --qa-offscreen --qa-playtest --qa-phase=perf
# 61 fases em scripts/qa_playtest.gd (diag, props, planes, views, story, floors, ending,
# machine_real, doors_real, office_real, archive_real, chapel_real, nursery_real, quarto_real,
# audio_real, visual_real, interact_lab, tape_save, facing, ...)

# QA visual
... -- --devlight --loc=escritorio
... -- --topdown --devlight --loc=escritorio
```

## Estrutura

```
scenes/asfitas.tscn            cena raiz
scripts/asfitas_main.gd        fluxo, salas, puzzles, VHS, pausa, mapa, áudio/eventos
scripts/asfitas/               world_builder, desktop_ui, note_reader, lock_ui, pause_ui,
                               map_ui, choice_ui, floor_panel, ele_presence, ...
scripts/interact/              Interactable3D, grab_hinge/slider/rotary, grab_lid, socket,
                               push_button, music_box_keys, dial_word_lock, wheel_lock, door_hinge
scripts/items/item_def.gd      ItemDef (19 itens ativos em data/items/*.tres) + item_models.gd
scripts/player.gd              movimento, câmera, bateria, NV, passos por superfície, viewmodel
scripts/audio_manager.gd       buses, UI pool, reverb/ambiência por sala, oclusão do Drifter
scripts/audio_director.gd      música por estado com crossfade (autoload Music)
assets/audio/                  pacote de áudio v2 (92 OGG) + passos metal/tile/carpete + gestos
assets/models/blender/         6 GLBs gerados por tools/gen_blender_models.py (Blender 5.0)
assets_sourced/                packs locais usados no PCK (não versionados)
docs/                          decisões, planos, pesquisas, contratos, BUILD_REPORT
installer/dreammaze.iss        Inno Setup 6 (instalador por usuário, certificado embutido)
CREDITS.md                     fontes e licenças
```

## Estado desta build

Versão **2.4**, capítulo completo e jogável com toda a camada de realismo/interação (R0–R9):
itens 3D, portas com dobradiça, interações físicas por sala, 6 modelos Blender integrados,
áudio v2 com reverb/ambiência/oclusão/gestos, ReflectionProbe + decals e FPS medido acima de
124 fps em 1080p. QA com 61 fases; `story`, `autoplay`, `perf` e as fases de sala passam.

O próximo escopo em design (ainda **não implementado**) é o novo Capítulo 1 “A Noite de
Carlito”: `docs/ESCOPO-CAP1-NOITE-DE-CARLITO-2026-12-19.md` e
`docs/PLANO-CAP1-FLUXO-2026-12-19.md` (sistema de missões, elevador-hub, andar 8 Lavanderia,
travas cruzadas, trechos de fita em vídeo).

## Créditos

Ver `CREDITS.md`: “Lucas (suikkj)” + autores/licenças de cada pack (CC0/CC BY). Áudio v2:
síntese própria + VSCO-2 Community Edition (CC0); Drifter é asset privado, fora do repositório
e só no build local/entrega aos dois amigos.
