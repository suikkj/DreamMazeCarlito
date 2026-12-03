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
| F | ligar/desligar a luz da câmera |
| Esc | pausa |

## Flags de desenvolvimento

```bash
# começa direto no labirinto (sem menu)
... --path <projeto> -- --auto

# abre uma sala específica (0..7)
... --path <projeto> -- --room 0

# teste de integração: labirinto -> porta -> terminal -> resposta -> volta -> caçada
... --path <projeto> -- --flow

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

Texturas vão para `assets/textures/` (com normal maps) e áudio para `assets/audio/` (WAV 22050 Hz mono).
Tudo é procedural e reproduzível por seed; nenhum asset de terceiros.

## Estrutura

```
scenes/main.tscn   cena raiz (o resto é construído em código)
scripts/           game (autoload), main, maze, room, player, entity, hud, menu
shaders/           vhs, menu_bg, vignette
data/questions.json  registros e respostas
assets/            texturas e áudio gerados
tools/             geradores de textura e áudio
docs/              relatórios de documentação, asset library, marketplace e design
```

## Estado

v0.1 — vertical slice jogável:

- menu com foco, música e aviso;
- labirinto braided 21×21 com 8 portas e props;
- jogador FPS com corrida, agachar, luz, bateria, passos e interação;
- 8 salas com tema, props, terminal e pergunta validada;
- criatura com patrulha, escuta, caçada, morte e checkpoint;
- HUD de camcorder + shader VHS + vinheta de ameaça;
- save/load em JSON.

Verificação: `--flow` passa por menu → maze → sala → resposta → volta → caçada; frames renderizados com
`--write-movie` e inspecionados.

## Exportar (Windows)

Ainda não há export templates instalados. No editor: **Editor → Manage Export Templates → Download and Install**,
depois **Project → Export → Windows Desktop**. O `.pck` + executável sai em `exports/`.

## Licença / créditos

Código e assets gerados neste repositório são do projeto. As referências de ambientação (Bad Parenting,
IMSCARED, ROAM) são apenas inspiração de ritmo e mecânica; nenhum asset original foi copiado.
