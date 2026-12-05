# Entre Monstros e Máquinas — As Fitas

> **v2 (Dez/2026):** o jogo agora abre em um **Title** com `NOVO JOGO`; o `NOVO JOGO` leva ao frame 3D, ao boot do laptop e ao login da Eris. O desktop do Kali é o menu **in-game**, não o menu principal. O contrato vigente é `docs/PROMPT-OPUS-v2.md`; `PROMPT-OPUS-CAP1.md` é obsoleto. O texto antigo abaixo (“O jogo não começa com um menu de jogo”) descreve a build anterior.

Survival horror found-footage em primeira pessoa, **Godot 4.7.2**.
Esta build é o **Capítulo 1, Fita 01: Carlito Pascoal**, reconstruído a partir de
`ROTEIRO-CAP1.md`, `TECNICO-CAP1.md` e `ENIGMAS-CRUZADOS.md`.

O jogo não começa com um menu de jogo. Começa no **laptop do Kali**, um SO antigo
com 13% de bateria, a pasta `FITAS`, o `LEIA-ME.txt` aberto e a `FITA_03` ainda
gravando. Só quando `FITA_01` é aberta a gravação entra no corredor de pedra.

## Rodar

```bash
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe" --path "C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"
```

## Controles

| Tecla | Ação |
|---|---|
| W A S D | andar |
| Mouse | olhar (a câmera tem sway de mão e amortecimento) |
| Shift | correr (faz barulho) |
| Ctrl | agachar |
| E | interagir / fechar nota |
| F | visão noturna (gasta bateria; não é lanterna) |
| M | planta de papel |
| Esc | pausa / fechar modal |
| Espaço | acelerar/pular a abertura (durante o intro) |

## Fluxo do capítulo

1. **Desktop do Kali** — LEIA-ME, FITAS, PLAYER, SISTEMA, LIXEIRA, DESLIGAR.
2. **Abertura** — tela preta, Voz Misteriosa em vermelho; somente as falas do
   roteiro. A câmera ainda está desligada.
3. **Corredor de pedra** — desperta no chão, levanta a filmadora, encontra a
   planta do arquivo na parede e chama o elevador. O mapa mostra o Escritório.
4. **Labirinto** — hub com portas para Escritório, Achados e Perdidos, Capela,
   Arquivo Morto, Enfermaria e Sala de Máquinas. O elevador de chegada some.
5. **Escritório do Dr. Linus** — bilhete da Glados, laptop com login, armário de
   metal, cortiça, calendário e foto do peixe. O cofre antigo virou **armário
   baixo de metal**, montado com geometria própria.
6. **Achados e Perdidos** — gaveta com cadeado `0712`, caderno de transferências,
   sino e o primeiro vulto.
7. **Capela de Agaleon** — missal, confessionário, cabo de válvula e velas na
   ordem `AGALEON → PIEDADE → PERDIÇÃO`.
8. **Arquivo Morto** — caixa 13 selada, fichas C-13/C-12, fitas e documentos.
9. **Enfermaria** — berçário de 13 berços, caixa de música `31425`, fusível 2 e
   a fita da Oribela.
10. **Sala de Máquinas** — três fusíveis, painel e válvulas `C → A → B`; elevador
    de carga para o “Quarto?”.
11. **Quarto?** — bancada de revelação, parede secreta e o corredor de metal.
12. **Crisálida** — a escolha final: fechar os olhos ou filmar o “Ele”; a Fita 02
    é desbloqueada no desktop.

## Flags de desenvolvimento

```bash
# abre uma sala diretamente (sem desktop/intro)
... -- --loc=corredor
... -- --loc=labirinto
... -- --loc=escritorio
... -- --loc=achados
... -- --loc=capela
... -- --loc=arquivo
... -- --loc=enfermaria
... -- --loc=maquinas
... -- --loc=quarto
... -- --loc=crisalida

# testa modais
... -- --ui=note --loc=escritorio
... -- --ui=keypad --loc=achados
... -- --ui=text --loc=achados
... -- --ui=login --loc=escritorio
... -- --ui=map --loc=labirinto
... -- --ui=pause --loc=escritorio
... -- --ui=choice --loc=crisalida

# QA visual
... -- --devlight --loc=escritorio
... -- --topdown --devlight --loc=escritorio
... -- --noprops --loc=escritorio
```

`--tape01` pula o desktop e roda a abertura. `--skip-intro` cai direto no
corredor. `--write-movie shots/x.png --fixed-fps 2 --quit-after 4` gera frames
para inspeção.

## O que foi corrigido nesta reconstrução

- **Portas**: todas usam o mesmo sistema de moldura recuada, com vão aberto na
  parede; o labirinto tem cinco vãos na parede sul e um na norte. Não há mais
  painel de porta flutuando na frente da parede.
- **Placas**: trocado o `SubViewport` (que aparecia como checkerboard) por
  `Label3D` com largura e tamanho de fonte calculados pelo comprimento do texto.
- **Mão/camcorder**: substituídos os blocos/cápsulas por braços em primeira
  pessoa com pele (pose estática exportada do FPS Arms, CC0) e filmadora
  apoiada entre as mãos; luz dedicada ao viewmodel, sem lanterna no cenário.
- **Papel no chão**: planos de papel com textura, sem `notepads` GLB e sem
  colisão; não são mais props bugados.
- **Cofre**: removido. O Escritório agora tem um armário de metal construído com
  caixa, portas, puxadores e fechadura próprios.
- **Placa de saída**: removida; não há “SAÍDA” genérica. As saídas são as portas
  rotuladas da estação e o elevador.
- **Assets do corredor**: corredor de pedra construído com blocos, poças, fios,
  lâmpadas práticas e caixas apoiadas no chão; a planta é um painel de parede.
- **GUI**: desktop KALI-OS com moldura/teclado, notas de papel, teclados CRT,
  planta de papel que preenche a página, pausa em barra de mídia e escolha final
  sem HUD.

## Estrutura

```
scenes/asfitas.tscn       cena raiz
scripts/asfitas_main.gd   fluxo, salas, puzzles, VHS, pausa, mapa
scripts/asfitas/          desktop_ui, note_reader, lock_ui, pause_ui,
                          map_ui, choice_ui, world_builder
scripts/player.gd         movimento, câmera, bateria, visão noturna, viewmodel
scripts/chapter_intro.gd  abertura preta com as falas da Voz
scripts/hud.gd            viewfinder/HUD
assets_sourced/           FPS Arms (CC0), fontes e materiais de apoio
assets/                   texturas, áudio, fontes, modelos
docs/                     AUDIO-DIRECTION, CHAPTER-01, GUI-REFERENCES, ASSET-MANIFEST
CREDITS.md                fontes e licenças
```

## Estado desta build

É uma **fatia completa e jogável** do Capítulo 1: desktop → abertura → corredor →
labirinto → seis salas → crisálida → final → Fita 02 desbloqueada. Os puzzles
principais e as senhas do roteiro estão implementados (`0712`, `PERDICAO`,
`AGALEON/PIEDADE/PERDIÇÃO`, `31425`, `C → A → B`).

Ainda não estão no nível do roteiro completo: a IA de perseguição da Enfermaria
e da Sala de Máquinas é uma **presença scriptada** (sem pathfinding avançado), os
diálogos da Voz são texto/subtítulo e não locução completa, e alguns documentos
opcionais foram condensados. O roteiro completo continua sendo a fonte de
verdade para a próxima passada.

## Créditos

Ver `CREDITS.md`. Assets CC0/CC BY mantêm suas licenças; os modelos de mão e
braços são CC0 (Innerscene / OpenGameArt). Música e foley são gerados pelos
scripts em `tools/`.
