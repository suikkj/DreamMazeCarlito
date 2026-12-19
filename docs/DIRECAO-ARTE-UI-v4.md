# Direção de arte da GUI — v4 "Ritual + filmadora" (18/12/2026)

> Substitui v1 (teal genérica), v2 (found footage densa) e v3 (expediente/papel) — todas em `docs/_arquivo-gui/`.
> **Status:** conceitos HTML/CSS renderizados 1920×1080 em `docs/img/gui-conceito/`. Nada implementado em `scripts/`.

## Análise da pasta de referência (`Desktop/Game GUI`, 7 telas do *Ritual*, Asilbek Odilov)

| Tela | O que a referência faz |
|---|---|
| 2996 menu | Logo pequeno no canto sup. esq.; menu de 4 itens centralizado-direita em caixa alta pequena; item ativo em verde-menta; cena 3D quase sem UI; dicas de tecla no canto inf. dir. |
| 2998 HUD | Objetivo no topo esq. (título menta, sub-tarefa riscada, próxima em branco); notificação de item à direita com render 3D + título + 2 linhas + `[TAB] INVENTORY`; ícone de olho na interação; lanterna/pilhas no canto inf. dir. |
| 2999 leitura | Documento 3D inclinado à esquerda; texto à direita com barra de rolagem fina; dicas no rodapé centro |
| 3002 inspeção | Objeto 3D no centro, nome pequeno abaixo, nada mais |
| 3003 pausa | Título PAUSE + 4 itens, cena escurecida à esquerda |
| 3006 inventário | Título + régua; abas ITEMS / WRITING AND HINTS / MEMORIES; grade 4×4 de células escuras (~118 px, gap 12); célula selecionada com contorno claro; acesso rápido 1–4; item 3D grande à direita; nome em menta + descrição; ações Use/Combine/Examine com separador de 1 px |
| 3042 inspeção | Quadro na mão, centro |

**Linguagem comum:** muito vazio, cena 3D sempre visível (escurecida/desfocada), sans condensada pequena em caixa alta, um único acento verde dessaturado, itens como render 3D real (não ícones de linha), molduras quase inexistentes, dicas de tecla em caixinhas finas. A qualidade vem da contenção e dos renders.

## O que a v4 adiciona: a filmadora

A estrutura das telas segue a referência 1:1. O found footage entra **só nas bordas**, como visor da câmera que Carlito carrega:
- 4 cantos de enquadramento (viewfinder) em todas as telas jogáveis;
- topo direito em fonte **VCR OSD Mono**: `● REC SP 00:14:32:07` em jogo, `❚❚ PAUSE` em inventário/pausa/leitura/mapa, `▶ PLAY` no menu, `STOP` na morte;
- rodapé direito: data/hora da gravação + **bateria da filmadora** (4 barras, borda vermelha quando fraca) — substitui o ícone de lanterna da referência e é o recurso real do jogo;
- fundo: captura do jogo com chroma leve, scanlines discretas, grão e banda de head-switching na base — nunca sobre o texto;
- morte = `SEM SINAL` + `◀◀ Rebobinar até a Capela`; KALI-OS = tela do laptop filmada (CRT verde).

O OSD não carrega informação de gameplay além de bateria e estado; objetivo, itens e ações usam a tipografia limpa da referência. Isso evita a densidade que matou a v2.

## Tokens

| Token | Valor | Uso |
|---|---|---|
| texto | `#D7DCD6` | corpo |
| apagado | `#8A938C` | secundário, abas inativas |
| acento | `#9CC9B4` | título de item, aba ativa, item de menu ativo |
| REC | `#E2392D` | ponto REC, bateria fraca, "você" no mapa |
| OSD | `#F1F1EA` + sombra 2 px | dados da câmera |
| célula | `rgba(215,220,214,.055)` | slots |

Fontes: **Barlow Condensed** Regular/Medium (OFL — está em `docs/gui-conceito-html/fonts/`; copiar para `assets/fonts/` na implementação) e **VCR OSD Mono** (já em `assets/fonts/`).

## Telas
01 menu · 02 HUD · 03 inventário · 04 leitura · 05 inspeção · 06 pausa · 07 mapa · 08 cadeado (gaveta 03) · 09 sem sinal · 10 KALI-OS.
Itens 3D renderizados no Godot 4.7.2 a partir dos assets do projeto (Poly Haven: filmadora, lanterna, toca-fitas, laptop; Oxygen: VHS; Isberg: fusível, kit, rádio) + chave em SVG.

## Implementação (quando aprovado)
1. `Theme` v4 + fontes; `ViewfinderOverlay` (CanvasLayer acima de tudo, estados REC/PAUSE/PLAY/STOP, timecode = tempo de jogo, bateria ligada ao recurso existente).
2. HUD: objetivo, notificação de item (SubViewport render do item), prompt.
3. Inventário 4×4 + acesso rápido + painel de item com SubViewport 3D.
4. Leitura/inspeção, pausa, menu, mapa, cadeado, sem sinal.
Cada passo testado com o jogo rodando (capturas + `diag`).

## Arquivos
`docs/gui-conceito-html/build_v4.py` (gera tudo), `concept.css`, `bg/`, `items/`, `fonts/`, `art/`.
