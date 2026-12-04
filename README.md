# DreamMaze

Survival horror em primeira pessoa, found footage, feito em **Godot 4.7.2**.
Projeto RAM / Setor 04 — o jogo que responde às perguntas do site.

**Capítulo 1: Carlito Pascoal.** O jogo começa em uma tela preta com uma voz
misteriosa e os pensamentos de Carlito; ele acorda, levanta o camcorder e
procura o mapa do arquivo. O mapa inicial mostra apenas o Escritório.

## Rodar

Godot instalado em `C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe`.

```bash
# abrir no editor
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe" --path "C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"

# rodar direto
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe" --path "C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"
```

## Controles

| Tecla | Ação |
|---|---|
| W A S D | andar |
| Mouse | olhar |
| Shift | correr (faz barulho e denuncia a posição) |
| Ctrl | agachar |
| E | interagir (porta / terminal) |
| F | visão noturna (a câmera não tem lanterna; gasta bateria) |
| M | mapa de portas (pausa a gravação enquanto está aberto) |
| Esc | pausa (abaixa o áudio e abre volume/sensibilidade) |

## Flags de desenvolvimento

```bash
# começa direto no labirinto (sem menu)
... --path <projeto> -- --auto

# abre uma sala específica (0..9)
... --path <projeto> -- --room 0

# teste de progressão: chave do cofre -> Sala dos Arquivos -> chave da saída -> Saída
... --path <projeto> -- --flow-safe
... --path <projeto> -- --flow-keys

# testa o movimento do jogador (WASD via Input)
... --path <projeto> -- --auto --walktest

# abre o mapa de portas / testa o fluxo
... --path <projeto> -- --auto --map
... --path <projeto> -- --flow

# Capítulo 1: abertura, corredor, mapa e Escritório
... --path <projeto> -- --chapter
... --path <projeto> -- --chapter --skip-intro
... --path <projeto> -- --flow-chapter --skip-intro
... --path <projeto> -- --chapter --skip-intro --lookmap
... --path <projeto> -- --chapter --skip-intro --lookoffice
... --path <projeto> -- --chapter --skip-intro --prologue-map

# liga a visão noturna / mostra o modelo d'Ele isolado
... --path <projeto> -- --auto --nv
... --path <projeto> -- --auto --ele

# inspeciona uma porta, abre um terminal ou a pausa
... --path <projeto> -- --auto --door
... --path <projeto> -- --room 0 --terminal
... --path <projeto> -- --auto --pause

# desliga o VHS / adiciona luz de debug
... --path <projeto> -- --auto --novhs
... --path <projeto> -- --auto --devlight
```

`--flow` imprime no console o resultado de cada etapa e grava o save. Use `--headless` para rodar sem janela:

```bash
Godot_v4.7.2-stable_win64_console.exe --headless --path <projeto> --quit-after 700 -- --flow
```

## Regenerar texturas e áudio

Requer Python 3.12 com numpy e Pillow:

```bash
python3.12 tools/gen_textures.py
python3.12 tools/gen_detail_textures.py
python3.12 tools/gen_audio.py
python3.12 tools/gen_music.py
python3.12 tools/gen_chapter1_audio.py
python3.12 tools/gen_chapter1_music_v2.py
python3.12 tools/gen_map_board.py
```

Texturas vão para `assets/textures/` (com normal maps e decalques RGBA) e áudio para `assets/audio/` (WAV 22050 Hz mono).
A base do jogo continua procedural; os props, portas, cofre e GUI agora usam os assets gratuitos documentados em `CREDITS.md`.

O modelo d'Ele é construído no Blender e exportado como GLB:

```bash
"C:/Program Files/Blender Foundation/Blender 5.0/blender.exe" -b --python tools/build_ele.py
```

O script cria malha low-poly, armature e as animações `idle`, `walk`, `hunt`, `attack` e `listen`.
`tools/render_ele_preview.py` renderiza um preview em `docs/img/ele_preview.png`.

## Estrutura

```
scenes/main.tscn   cena raiz (o resto é construído em código)
scripts/           game (autoload), main, maze, room, player, entity, hud, menu, menu_backdrop
shaders/           vhs, menu_bg, vignette
data/questions.json  registros e respostas
assets/            texturas, áudio, ícones e models/ele.glb
assets/sourced_materials/  texturas PBR CC0 do ambientCG
assets_sourced/    modelos gratuitos integrados (tevy, Vinish, Poly Haven)
docs/              relatórios de documentação, asset library, marketplace e design
docs/ASSET-MANIFEST.md  lista de todos os props e fontes de GUI
docs/GUI-REFERENCES.md  referências e packs de interface
```

## Estado

v0.7 — “Capítulo 1: Carlito Pascoal”:

- **abertura jogável**: tela preta, voz misteriosa em vermelho, pensamentos de
  Carlito em itálico e skip por `ESPAÇO`;
- despertar em primeira pessoa: câmera sobe do chão, camcorder entra em quadro
  e o HUD/VHS só ligam quando a gravação começa;
- **corredor de abertura** com mapa físico na parede; o mapa mostra somente o
  **Escritório**, e o jogador precisa voltar até a porta lateral para entrar;
- câmera com sway de mão, respiração, inclinação, amortecimento de mouse e FOV
  que abre na corrida;
- **foley recomposto**: 8 passos de concreto, 6 de madeira, respiração, corredor,
  câmera, papel, portas e cofre;
- **trilha recomposta v2** em seis estados (menu, exploração, Escritório, sala
  segura, tensão e caçada), com crossfade real entre faixas, motivo D–F–E–C,
  loops sem estalo e mix próprio;
- **GUI de fita**: menu sem painel lateral, cassete desenhada, HUD com moldura
  de viewfinder, pausa em painel lateral VCR, planta com dobras/carimbo e
  opções de escala de interface, intensidade de VHS, legendas e
  fotossensibilidade;
- **33 controles de HUD** validados em três resoluções; 8 buses de áudio;
- **assets externos integrados**: mesas, estações com monitores/teclados,
  estantes, cadeiras, camas, cofres, caixas, papéis, livros, relógio, rádio,
  CRT, planta, bebedouro, extintor, câmera de segurança, portas de
  painel/emergência, camcorder de mão e texturas PBR;
- menu renomeado para **DreamMaze**, com “Capítulo 1 · Carlito Pascoal”;
- mapa completo do labirinto continua disponível depois do Escritório.

Verificação: `--flow-chapter` valida corredor → mapa → Escritório → labirinto;
`--flow` valida menu → maze → sala → resposta → volta → caçada; `--flow-keys`
valida a corrente cofre → Arquivos → Saída; `--walktest` mede deslocamento real.
Frames da abertura, do corredor, do mapa e da porta foram renderizados com
`--write-movie` e inspecionados.

## Exportar (Windows)

Ainda não há export templates instalados. No editor: **Editor → Manage Export Templates → Download and Install**,
depois **Project → Export → Windows Desktop**. O `.pck` + executável sai em `exports/`.

## Licença / créditos

Código e assets gerados neste repositório são do projeto. As referências de ambientação (Bad Parenting,
IMSCARED, ROAM) são apenas inspiração de ritmo e mecânica; nenhum asset original foi copiado.
