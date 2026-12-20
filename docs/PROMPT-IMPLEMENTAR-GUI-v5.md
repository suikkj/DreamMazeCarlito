# PROMPT — Implementar a GUI v5 ("a TV na sala escura") no DreamMaze

> Cole este arquivo inteiro para o agente. Ele é autossuficiente.

## Papel
Você é um desenvolvedor Godot sênior especializado em UI de jogos de terror. Sua tarefa é implementar no jogo a **GUI v5** do DreamMaze. Ela já está definida em mockups e precisa ficar visualmente igual ao **menu principal v7**, que já roda no jogo e é a referência viva.

## Projeto
- Caminho: `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito` (Windows, shell git-bash/MSYS; passe caminhos `C:/...` para os binários nativos).
- Engine: Godot **4.7.2**, `C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe`.
- Branch: `ui-v2`. A árvore tem muitas alterações não commitadas do autor: **não reverta, não faça `git add -A` e não faça commit** sem pedir. No fim, liste os arquivos alterados.
- Idioma do jogo e das respostas: português do Brasil.

## Fontes da verdade (nesta ordem)
1. `docs/DIRECAO-ARTE-UI-v5.md`: regras da v5.
2. `docs/img/gui-conceito/01..10-*.png` e `docs/gui-conceito-html/*.html` + `concept.css`: mockups. Medidas, cores e textos saem do CSS e do HTML.
3. Menu v7 implementado (estilo a copiar): `scripts/asfitas/title_ui.gd` (constantes `INK`, `DIM`, `BLOOD`, `_horror_button`, `_mark`, `_build_logo`) e `scripts/menu_backdrop.gd`.
4. Tema atual: `scripts/asfitas/found_footage_theme.gd` (`FoundFootageUI`) e `scripts/ui_fonts.gd`.

Versões arquivadas em `docs/_arquivo-gui/` (v1 a v4) **não** devem ser usadas.

## Linguagem visual (resumo obrigatório)
- **Sem molduras:** nenhuma caixa, painel ou moldura (use `StyleBoxEmpty`). A escuridão vem da vinheta radial e de um degradê preto na lateral onde houver texto.
- **Tipografia** (fontes em `res://assets/fonts/`):
  - `Cinzel.ttf`: títulos.
  - `CormorantGaramond.ttf`: texto e opções; `CormorantGaramond-Italic.ttf` para falas e anotações.
  - `IBMPlexMono-Regular.ttf`, 15–16 px: teclas e metadados.
  - `VCR_OSD_MONO_1.001.ttf`: só o `● REC` e o timecode.
- **Cores:**
  - tinta `#DBD6CB`;
  - opção não selecionada com alfa 0,36; indisponível com alfa 0,13; linhas com alfa 0,14;
  - vermelho-sangue `#B8140F` só em REC, traço de seleção, bateria e tentativas;
  - brilho frio `#9DB4E8` apenas atrás de itens 3D.
- **Seleção:** o item fica na cor da tinta e ganha o prefixo `—  ` (reaproveite o padrão `_mark` do `title_ui.gd`). O mouse também seleciona.
- **Frases de canto** curtas e secas, já definidas nos mockups (ex.: "a fita continuou gravando depois disso."). **Não pôr texto de canto na tela de pausa** (o autor pediu para tirar em 20/12/2026).
- **Escala:** tamanhos em 1920×1080. Teste também em 1280×720 e 2560×1080, respeitando a safe area e o `osd_scale` atuais.

## Mapa tela → script (implemente nesta ordem, uma por vez)
| # | Tela | Script atual | Mockup |
|---|---|---|---|
| 1 | Pausa | `scripts/asfitas/pause_ui.gd` (+ `options_ui.gd`) | `06-pausa` |
| 2 | HUD | `scripts/hud.gd` (+ `player.gd` só se o prompt de interação morar lá) | `02-hud-exploracao` |
| 3 | Inventário | `scripts/asfitas/inventory_ui.gd` | `03-inventario` |
| 4 | Leitura | `scripts/asfitas/note_reader.gd` | `04-leitura-documento` |
| 5 | Inspeção | `scripts/asfitas/zoom_view.gd` | `05-inspecao` |
| 6 | Mapa | `scripts/asfitas/map_ui.gd` | `07-mapa` |
| 7 | Cadeado | `scripts/asfitas/lock_ui.gd` | `08-cadeado` |
| 8 | Morte / sinal perdido | encontre com `grep -rn "SEM SINAL\|signal_lost\|_on_death_choice" scripts` | `09-sinal-perdido` |
| 9 | KALI-OS | `scripts/asfitas/desktop_ui.gd` (+ `tablet_ui.gd`, `choice_ui.gd`) | `10-desktop-kali-os` |
| 10 | Modais do menu (novo jogo/sair) | `scripts/asfitas/title_ui.gd` `_build_modal` | estilo da pausa |

Crie um helper compartilhado (por exemplo `static func` em `found_footage_theme.gd` ou um novo `scripts/asfitas/horror_ui.gd` com `class_name`) para fontes, cores, botão de texto, vinheta e degradê lateral. **Não copie e cole o estilo em cada tela.** Depois migre o `title_ui.gd` para usar o mesmo helper, sem mudar o visual dele.

## Regras de comportamento (não quebrar)
- **Preserve APIs, sinais, nomes de nós e IDs** que o resto do código ou os testes usam (`open()`, `close()`, sinais, `_buttons`, `NewGameAction` etc.). Antes de renomear qualquer coisa, procure as referências com `grep -rn` em `scripts/`.
- **Canon e textos:**
  - os textos de documentos vêm de `scripts/asfitas/documents.gd`; não os reescreva;
  - a senha do cadeado da gaveta é MINERVA e **nunca** aparece na UI;
  - nenhuma tela pode mostrar setas de objetivo nem a resposta de puzzle.
- **A camada VHS** (`AsFitasVHSOverlay`, `vhs_overlay.gd`) continua por cima de tudo; não a remova.
- **Itens 3D do inventário e da inspeção** continuam como modelos/viewport 3D; o brilho frio é de iluminação ou material, não um PNG.
- **Acessibilidade:** respeite as configurações `fotossensibilidade` e `osd_scale`. O menu tem um flash de 1 quadro do Drifter; não crie flashes novos em outras telas.

## Verificação (obrigatória por tela, com o jogo rodando)
1. Após cada script alterado, rode o import:
   `Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`
   Depois faça grep no log por `SCRIPT ERROR|Parse Error`. Um erro de parse faz os testes "passarem" com sistemas descarregados.
2. Rode a fase de QA da tela e capture um screenshot com o harness existente:
   `Godot... --path . -- --qa-playtest --qa-phase=<fase> --qa-out=<pasta>`
   - Fases úteis: `ui_menu`, `ui_hud`, `ui_pauseopts`, `ui_docosd`, `ui_desk_lock`, `ui_choice`, `ui_sizes`, `ui_found`; a lista está em `scripts/qa_playtest.gd` por volta da linha 150.
   - Se um check antigo verificar o visual v3/v4 (fonte VCR nos itens, bloco invertido, etiqueta de papel), **atualize o check para a v5** em vez de deletá-lo, e diga isso no relatório.
   - Crie uma fase nova se a tela não tiver nenhuma.
3. Compare cada captura com o PNG do mockup. Nada de texto cortado, sobreposto ou ilegível.
4. **Proteja o save:** antes dos testes, faça backup e hash de `%APPDATA%/Godot/app_userdata/DreamMaze/dreammaze_save.json`. No fim, confirme que o hash é igual.
5. No fim, rode todas as fases `ui_*` e a fase `story`, e reporte `PASS`/`FAIL` com o número de checks.

## Entrega
- Um relatório curto em PT-BR com: o que foi implementado por tela, as capturas reais (caminhos), as fases de teste com resultado, o que ficou pendente e a lista de arquivos alterados.
- Separe o que foi **verificado rodando** do que é **só código**. Não declare a tela pronta sem a captura.
- Pare e pergunte antes de:
  - mudar gameplay ou fluxo;
  - apagar algum sistema de UI;
  - mexer em `world_builder.gd`;
  - fazer commit.

## Fora do escopo
Áudio, salas e assets 3D, o modelo do Drifter (o chapéu visível no `ele.glb` é um problema conhecido e separado) e o site RAM.
