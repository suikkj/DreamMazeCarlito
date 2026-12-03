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
| Esc | pausa (abaixa o áudio e abre volume/sensibilidade) |

## Flags de desenvolvimento

```bash
# começa direto no labirinto (sem menu)
... --path <projeto> -- --auto

# abre uma sala específica (0..7)
... --path <projeto> -- --room 0

# teste de integração: labirinto -> porta -> terminal -> resposta -> volta -> caçada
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
python3.12 tools/gen_audio.py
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

v0.3 — fundação jogável com apresentação:

- menu com corredor 3D ao fundo, ficha da fita, opções de volume/sensibilidade/tela cheia, aviso e som de UI;
- labirinto braided **51×51** (célula 4,0 m) com paredes em caixa (cantos fechados), papel de parede triplanar, 8 portas, 30 decalques e poeira;
- jogador FPS com corrida, agachar, **visão noturna** (sem lanterna), bateria, passos baixos e interação;
- 8 salas com tema, props, terminal e pergunta validada;
- criatura com modelo GLB rigado (idle/walk/hunt/attack/listen), patrulha, escuta, caçada, morte e checkpoint;
- HUD de camcorder + shader VHS + vinheta de ameaça; áudio abaixa no Esc;
- save/load em JSON e configurações persistentes.

Verificação: `--flow` passa por menu → maze → sala → resposta → volta → caçada; frames renderizados com
`--write-movie` e inspecionados. O pause test mede o Master em -1,4 dB e -15,4 dB durante a pausa.

## Exportar (Windows)

Ainda não há export templates instalados. No editor: **Editor → Manage Export Templates → Download and Install**,
depois **Project → Export → Windows Desktop**. O `.pck` + executável sai em `exports/`.

## Licença / créditos

Código e assets gerados neste repositório são do projeto. As referências de ambientação (Bad Parenting,
IMSCARED, ROAM) são apenas inspiração de ritmo e mecânica; nenhum asset original foi copiado.
