# DreamMaze: Carlito

Survival horror em primeira pessoa, found footage, feito em **Godot 4.7.2**.
Projeto RAM / Setor 04 — o jogo que responde às perguntas do site.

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
```

Texturas vão para `assets/textures/` (com normal maps e decalques RGBA) e áudio para `assets/audio/` (WAV 22050 Hz mono).
Tudo é procedural e reproduzível por seed; nenhum asset de terceiros.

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
assets/            texturas, áudio e models/ele.glb
tools/             geradores de textura/áudio e build_ele.py (Blender)
docs/              relatórios de documentação, asset library, marketplace e design
```

## Estado

v0.4 — “Fita 04”:

- menu com corredor 3D ao fundo, ficha da fita, opções, aviso, UI com som e tipografia **Cinzel / Cormorant / IBM Plex Mono**;
- labirinto braided **51×51** (célula 4,0 m) com paredes triplanar, normal maps automáticos, **10 portas** e props com madeira/metal/papel detalhados;
- jogador FPS com corrida, agachar, **visão noturna** (sem lanterna), bateria, passos e interação;
- **mapa de portas** desenhado como planta física (M), com corredores, jogador, portas e legenda;
- salas: **Escritório** (cofre + chave do Arquivo), **Sala dos Arquivos** (trancada; terminal entrega a chave da Saída), **Saída** (placa verde e porta trancada) e as sete salas anteriores;
- **música recomposta** em cinco estados (menu, exploração, sala segura, tensão, caçada) e direção musical por distância/estado d’Ele;
- criatura com modelo GLB rigado, patrulha, escuta, caçada, morte e checkpoint;
- HUD de camcorder, shader VHS, vinheta de ameaça, terminal CRT e pausa com duck de áudio;
- save/load em JSON e configurações persistentes.

Verificação: `--flow` passa por menu → maze → sala → resposta → volta → caçada; `--flow-keys` valida a
corrente cofre → Arquivos → Saída; `--walktest` mede deslocamento real; frames renderizados com
`--write-movie` e inspecionados. O pause test mede o Master em -1,4 dB e -15,4 dB durante a pausa.

## Exportar (Windows)

Ainda não há export templates instalados. No editor: **Editor → Manage Export Templates → Download and Install**,
depois **Project → Export → Windows Desktop**. O `.pck` + executável sai em `exports/`.

## Licença / créditos

Código e assets gerados neste repositório são do projeto. As referências de ambientação (Bad Parenting,
IMSCARED, ROAM) são apenas inspiração de ritmo e mecânica; nenhum asset original foi copiado.
