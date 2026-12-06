# Decisões do usuário — B — 2026-12-05

## Labirinto (2026-12-06)

- **B aprovado:** adotar a planta radial de `data/labyrinth_layout.json`
  (grade 16×12, 32×24 m), com seis salas ao redor, entrada pelo elevador e
  “Quarto?”/Crisálida fora do mapa de papel.
- O 3D, os spawns de retorno (`maze_entry_pose`) e o mapa em papel usam a mesma
  grade; **A** (hub 32×25) fica arquivada.
- O elevador de 15 andares, o andar 7, os botões 8/11 e a caixa `034` **não**
  foram aprovados por esta decisão.

## Elevador e andares (proposta — aguardando decisão explícita)

- **15 andares:** `-3` a `11` é uma **proposta** (`PROMPT-SALAS-v2` e
  `PROMPT-ELEVADOR-v3`); não foi aprovada. A primeira fatia proposta é só o
  andar 7.
- **Ordem proposta, não decidida:** pegar o mapa no corredor → liberar o botão
  `7` → andar 7 → caixa `034` → tablet/vídeo. O áudio do site vem antes da
  entrada no jogo.
- **8 e 11:** a proposta é deixá-los apagados; o `11` existe como destino
  narrativo, não como andar jogável. O `8` é chamariz e precisa de explicação
  ou remoção.
- **EO-04/maquete** não foi aprovado; o elevador de carga continua sendo a
  entrada do “Quarto?”.
- Ainda **não implementado**: painel, viagem, andar 7, caixa, tablet no fluxo.
  O `Aprovado` dado em 2026-12-06 foi para o **plano B do labirinto**, não para
  os 15 andares.

## Câmera

- Manter **1,58 m** (`player.gd`: `CAM_HEIGHT`, `CAM_CROUCH_HEIGHT = 1.05`,
  wake em `asfitas_main.gd`).
- `TECNICO-CAP1.md` fala 1,62; é referência antiga. A fonte em
  `Documentos/Entre Monstros e Máquinas - As Fitas/` **não** foi editada.
- Não mudar sem uma nova decisão e uma medição em jogo.

## “Ele” (C-01)

- **Aparência oficial:** por decisão do usuário, o **cowboy v4** é a aparência
  do “Ele”: silhueta preta chapada, chapéu, casaco, garra, botas e apenas os
  olhos vermelhos.
- O `ROTEIRO-CAP1.md` §131 (“alto, fino demais, preto de musgo e vidro”)
  **não foi alterado**. A divergência fica registrada; não é reescrita do
  roteiro nem canon novo.
- A regra do Capítulo 1 (“a olho nu é silhueta; na câmera aparece”) não foi
  alterada por esta decisão.
- O cowboy não pode ser usado no Carlito. O Carlito continua humano, branco,
  1,74–1,78 m [PROPOSTA], com rig e materiais próprios.
- Materiais de cabeça, dentes, olhos e cabelo do VPK serão substituídos na
  integração; dentes/boca não podem aparecer.

## Nome do jogo

- Nome exibido e `config/name`: **DreamMaze**.
- “Entre Monstros e Máquinas — As Fitas” é o nome do universo/documento; não é título de tela, logo ou `project.godot`.
- O logo `title_logo_1100.png` ainda contém o nome longo e **não deve ser usado** até ser regenerado só com “DreamMaze”. O Title atual usa `Label` com “DreamMaze” e está correto.

## Fonte do VPK

- Fonte escolhida: `C:/Users/lucas/Downloads/Drifter Ele/Final Version/pak70_dir.vpk`
  (171 MB; Drifter completo, com cabeça e dentes).
- Não existe `cowboy_drifter_fixed_dir.vpk` (64,4 MB) nesta máquina; o nome do
  prompt antigo não corresponde ao arquivo encontrado. Registrado como
  divergência de fonte.
- O `pak70_dir.vpk` de 23 MB também contém `vnmskel`, `animgraph` e
  `embedded_sequence_data`; serve para inventariar clipes, não é a fonte
  principal.
- Em 05/12/2026 a fase C extraiu os 56 ficheiros para
  `assets_sourced/private/drifter_ele/` e validou a importação no Blender;
  nada foi commitado. O asset privado só pode existir nessa pasta, coberta
  pelo `.gitignore`/`.gdignore`. Ver `docs/DRIFTER-PIPELINE.md`.
