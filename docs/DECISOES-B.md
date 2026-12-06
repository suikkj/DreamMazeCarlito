# Decisões do usuário — B — 2026-12-06

## Labirinto (2026-12-06)

- **B aprovado:** adotar a planta radial de `data/labyrinth_layout.json`
  (grade 16×12, 32×24 m), com seis salas ao redor, entrada pelo elevador e
  “Quarto?”/Crisálida fora do mapa de papel.
- O 3D, os spawns de retorno (`maze_entry_pose`) e o mapa em papel usam a mesma
  grade; **A** (hub 32×25) fica arquivada.
- O elevador de 15 andares, o andar 7, os botões 8/11 e a caixa `034` não
  foram aprovados pela decisão do plano B; a aprovação separada deles está
  registrada na seção seguinte, em 2026-12-06.

## Elevador e andares (aprovado em 2026-12-06)

- **15 andares aprovados:** `-3` a `11`. O painel só responde depois que o mapa
  do corredor é retirado. O jogador escolhe o andar pelos botões; não é uma
  viagem automática.
- **Portas fechadas:** `8` e `11` não têm carga. O `11` existe como destino
  narrativo e recusa o botão; o `8` é chamariz e precisa de uma explicação
  diegética antes da versão final.
- **Andar 7:** depósito com a caixa metálica `034`; o cadeado tem três dígitos;
  dentro está o tablet com o vídeo. A caixa só abre com `034`.
- **Datas fixadas:** tíquete `A-0417` em `17/04/5863`; ficha `C-12` com
  `Entrada: 5874`. A conta `5874 − 5863 = 11` leva ao botão 11. Os outros
  tíquetes do caderno (`B-1123`, `C-0091`) permanecem `[PROPOSTA]`.
- **Vídeo:** `eo01_tablet.ogv` é de uso privado, restrito ao grupo de três
  pessoas; não vai para build público nem para o repositório.
- **“Ele”:** usa o modelo do Drifter apenas como silhueta preta chapada, com os
  olhos vermelhos. Sem dentes, boca, garra colorida ou rosto humano.
- **EO-04:** a maquete do “Quarto?” está em 1:50. A planta mede 9,2 × 5,6 m; a
  maquete mede 18,4 × 11,2 cm. A quarta janela está atrás da parede falsa; a
  fita reversa diz “Eu construí isso”. A resposta final é do site.
- **Salas:** o corredor fica em `-3`; o labirinto e as seis salas canônicas
  (Escritório, Achados, Capela, Arquivo, Enfermaria, Máquinas) ficam em `-2`,
  para não quebrar os puzzles cruzados. O andar 7 é o depósito. `-1`, `0` a `6`
  e `9`/`10` são andares de trânsito enquanto não recebem layout próprio;
  “Quarto?” e Crisálida continuam pelo elevador de carga. Isso é uma decisão
  de produção **do agente**, sujeita a revisão do usuário; não é a distribuição
  final de 15 labirintos.
- **Oribela:** a imagem enviada é a referência visual fornecida pelo usuário
  (pele clara, orelhas pontudas, olhos vermelhos e presas). Ela não foi
  commitada e não substitui automaticamente o texto do roteiro; a ficha C-12
  continua sendo a fonte de produção até o usuário decidir se a imagem entra
  no jogo. Não copiar para `assets/` sem uma decisão explícita.
- **Ainda não implementado:** os 15 labirintos distintos, a distribuição
  definitiva das salas, a cabine com portas animadas e o modelo do “Ele”.
  O painel, o andar 7, a caixa e o tablet têm **testes headless de estado**;
  isso não prova input real, colisão, visual ou áudio.

## Câmera

- Manter **1,58 m** (`player.gd`: `CAM_HEIGHT`, `CAM_CROUCH_HEIGHT = 1.05`,
  wake em `asfitas_main.gd`).
- `TECNICO-CAP1.md` fala 1,62; é referência antiga. A fonte em
  `Documentos/Entre Monstros e Máquinas - As Fitas/` **não** foi editada.
- Não mudar sem uma nova decisão e uma medição em jogo.

## “Ele” (C-01)

- **Aparência oficial:** o modelo do Drifter é usado **somente** como
  silhueta preta chapada, com os olhos vermelhos. Sem chapéu, casaco, garra,
  dentes ou boca como traços visíveis. A instrução mais recente do usuário
  vence o texto antigo do “cowboy v4”; o `ROTEIRO-CAP1.md` §131 continua
  preservado como canon literário.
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
