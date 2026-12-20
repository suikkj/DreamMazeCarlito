# Capítulo 1 — "A Noite de Carlito": plano detalhado e fluxograma (19/12/2026)

> **Andamento (19/12/2026):** **Fluxo C4→C5 integrado** (elevador de carga → Poço de Carga 3 etapas → plataforma → Lavanderia → calha 04 → Quarto?; `story` 88/88, `autoplay` 70/70, `c45_flow` 7/7); **C5 em andamento** (**C6 CS15 completo** (slide + luz/poeira + overlay `AsFitasWallCutscene` 4,2 s com OSD/3 legendas; `c6_cs15_overlay` 6/6); **C6 CS15 parcial** (parede desliza com luz quente + poeira; `c6_cs15` 6/6); **C6 CS14** (overlay de 8 s da polaroid revelada: foto surgindo, OSD REC, legenda; `c6_cs14` 4/4); **C6 P1** (régua 3D sobre a maquete com medidas 1:50 e parede sul; `c6_measure` 5/5); **C7 em andamento** (vídeos OGV reais `fita01_t1..t7.ogv` com zoom/grão/scanlines tocando no player VCR; `c7_vcr` 10/10); (player com stills animados — zoom lento 8 s, relógio REC correndo e flicker; `c7_vcr` 9/9); (player VCR com stills found-footage `fita01_t1..t7` + estática nos bloqueados; `c7_vcr` 8/8); (painel do elevador como mapa de perguntas 0–10 — `c7_painel` 4/4, `floors` 29/29); (FITA 01 em 7 trechos no Diário [J] + **player VCR found-footage** `AsFitasTapePlayer` aberto pelo VCR do Arquivo; `c7_vcr` 7/7); (FITA 01 picotada em 7 trechos no Diário [J] — progresso pelos marcos da noite; `c7_fita` 6/6); **C6 em andamento** (erro na bancada: objetos caem + Drifter bate na porta 1ª/2ª vez e tenta abrir na 3ª — `c6_knock` 5/5); (**P3 Vitrola + bancada P1+P2+P3**: agulha dentro do cassete de Oribela, disco ao contrário revela “o meu… o deles… o que não é meu”; `c6_vitrola` 6/6, `autoplay` 76/76); (Câmara Escura nova do Quarto? com puzzle revelador→interruptor→fixador, luz vermelha/branca e polaroid “A ÚLTIMA — ANTES”; **P2 agora obrigatório para a bancada** — story/autoplay passam pela câmara antes da bancada; `c6_camara` 11/11, `autoplay` 75/75); **CS10 parcial** (perseguição roteirizada no poço: figura Perseguidor com olhos, música de caça e caminhada de 60 s até a plataforma; `c4_chase` 6/6); **CS11 parcial** (mão do Drifter na grade da plataforma + avisos “despenca 1 m”/“No andar 6…” + `cs11_seen`; `c5_cs11` 4/4); **CS13 implementado** (sala nova `corredor_calha` de madeira, papel de parede com estrelas, porta “QUARTO?” a giz e maçaneta girando por dentro que para ao chegar perto; calha → corredor → porta → Quarto?; `c5_cs13` 6/6); **CS12 parcial**: Drifter de costas dobrando roupa na Lavanderia, com regra de não encarar >2,4 s — `c5_drifter` 4/4); (**FITA 02 só no tambor 02 da Lavanderia** — gaveta não entrega mais a fita; **elevador principal cortado no painel após `elevator_fallen`** com QUEDA; `autoplay` 71/71); (Lavanderia — andar 8 — sala nova com varal 01–05/falta 04, máquinas, macacões JERICÓ e FITA 02 no tambor 02; painel 8 acende com energia; QA `c5_lavanderia` 8/8); **C4 em andamento** (queda do elevador principal `elevator_fallen` + pista `queda`, QA `c4_crash` 4/4; sala nova **Poço de Carga** com 3 luzes/etapas disjuntor-grade-manivela e plataforma descendo 1 m, QA `c4_poco` 8/8 — perseguição roteirizada e descida até a Lavanderia ainda não). **C1 concluída** — missões por descoberta (`Game.clues`/`objective_log`) + Diário de Missões em [J] (`journal_ui.gd`), QA `journal` 13/13. **C3 concluída** (estados do painel 3–5 SOBRECARGA / 9 CARGA, `elevator_restored` pela caixa 13, Diário de Lynnus no armário, Capela como abrigo real, corrente da Enfermaria pelo cabo e escada de emergência dos Achados → labirinto do 3 com o elevador recusando o 3 até `archive_open`; QA `c3_elevator` 9/9, `c3_safe` 5/5, `c3_shaft` 4/4, `c3_stairs` 4/4). **C2 implementada por completo (parede PERDICAO no labirinto 3; 3 fusíveis no labirinto 6 com obstáculos; andar 6 sem luz até `fuses_inserted`; planta do andar 6 com as 3 marcas na Sala de Máquinas; QA `c2_wall` 4/4 e `fuses_maze` 15/15); C3–C7 ainda não implementadas** (este documento segue como especificação).

> Substitui o rascunho de ordem em `ESCOPO-CAP1-NOITE-DE-CARLITO-2026-12-19.md` §4.
>
> **Base:**
> - `PESQUISA-LEVEL-DESIGN-NARRATIVA-2026-12-18.md` (pista antes do cadeado, perguntas como gancho, ciclos, diretor de ritmo);
> - `ANALISE-PROGRESSAO-E-INCONGRUENCIAS-2026-12-18.md`.
>
> **Decisões do autor que continuam valendo:**
> - fusíveis no labirinto do andar 6, com 3 obstáculos diferentes;
> - PERDICAO escrito na parede do labirinto do andar 3;
> - por enquanto, só a Sala de Máquinas tem peças escondidas no labirinto do andar.
>
> **Nomes canônicos:** o protagonista é **Carlito** (Carlito Pascoal); o dono do escritório é **Lynnus** (Dr. L. Lynnus).
> **Status:** design. Nada implementado.

---

## 0. As três regras deste plano

1. **Missão só nasce de uma descoberta.**
   - O diário de missões (HUD + "anotado") só escreve o que o **personagem leu, viu ou ouviu**, com a fonte entre parênteses.
   - Exemplo: "Caixa 13 do Arquivo Morto — *caderno de transferências*".
   - Nenhuma missão cita um lugar ou objeto que o jogador ainda não conhece.
   - Quando não há pista, a missão é genérica e honesta: "Procurar uma saída".
2. **Toda porta trancada é vista antes da chave**, e toda chave aponta para uma porta que o jogador já viu. Primeiro vem o "quero entrar ali", depois o "achei como".
3. **O fim do capítulo não acelera; ele aperta.** Depois das Máquinas, o ritmo passa de exploração para perseguição, depois puzzle sob pressão e só então a revelação. Cada etapa tem uma falha possível.

---

## 1. Sistema de missões (como o jogador "pensa")

O diário tem três camadas:

| Camada | Como aparece | Exemplo |
|---|---|---|
| **Pergunta** (topo, permanente por ato) | itálico | *Onde eu estou?* → *Quem é Lynnus?* → *O que aconteceu com Carlito?* → *O que tem no andar 9?* |
| **Pista ativa** (o que fazer agora) | texto normal + fonte | "Abrir o armário de Lynnus (*trancado — Escritório*)" |
| **Suspeitas** (ganchos opcionais) | apagado | "A porta acorrentada da Enfermaria" |

- **Atualização:** a missão muda **no momento da descoberta**, com o som de anotação (`page_turn`) e um `anotado` discreto, sem popup.
- **Missão vaga:** quando há várias pistas, ficam todas listadas e o jogador escolhe a ordem. A rede de travas (§3) garante que qualquer ordem funciona.
- **Sem seta:** o mapa só marca o que foi visto.

Implementação: a missão deixa de vir de `STORY_OBJECTIVES` (fixo) e passa a vir de `Game.clues` (eventos de descoberta → texto).

---

## 2. Mapa do prédio (salas novas marcadas ★)

| Andar | Local | Papel |
|---|---|---|
| −2 | Labirinto B2 (início) | despertar, aprender a andar e esconder |
| 0 | Corredor de serviço | primeiro contato com o elevador |
| 1 | Escritório de Lynnus | "quem é Lynnus", laptop, telefone |
| 2 | Achados e Perdidos | gaveta 0712, caderno de transferências |
| 3 | Arquivo Morto | PERDICAO, caixa 13, VCR |
| 4 | Enfermaria | caixa de música, porta acorrentada |
| 5 | Capela | sala segura, velas, confessionário |
| 6 | Sala de Máquinas + labirinto do 6 | fusíveis, válvulas, energia |
| 6 | ★ **Poço de carga** (antessala da Máquinas) | elevador de carga + perseguição |
| 8 | ★ **Lavanderia** | onde o elevador de carga para, a caminho do Quarto |
| 8 → 9 | ★ **Calha de roupa / escada de serviço** | o caminho, não o destino |
| 9 | Quarto? (expandido em 3 cômodos) | puzzles que abrem a parede |
| 9 | ★ **Câmara escura** (dentro do Quarto) | revela as fotos |
| 10 | Crisálida | final |

---

## 3. Fluxograma completo

> GitHub e Obsidian renderizam Mermaid. Losangos = condições; ⟲ = volta a um lugar conhecido.

```mermaid
flowchart TD
    %% ===== ATO I — DESPERTAR =====
    A0([Acorda no Labirinto B2<br/>Pergunta: Onde eu estou?]) --> A1[Anda pelo labirinto<br/>aprende a correr/esconder<br/>1º vislumbre do Drifter]
    A1 --> A2[Acha a porta do Corredor de serviço<br/>Missão: Procurar uma saída]
    A2 --> A3[Corredor: mapa preso na parede<br/>Missão: Chamar o elevador]
    A3 --> A4{Elevador chega}
    A4 --> A5[Painel: todos os botões visíveis<br/>só 1 e 2 acendem · 9 'CARGA' estala<br/>3+ 'SOBRECARGA']
    A5 --> B0

    %% ===== ATO II — QUEM É LINUS =====
    B0[Andar 1 Escritório<br/>Pergunta: Quem é Lynnus?] --> B1[Bilhete de Glados: senha do laptop]
    B1 --> B2[Laptop: e-mail 'a caldeira do 6 vai matar alguém'<br/>+ diagrama das válvulas]
    B0 --> B3[Armário de Lynnus TRANCADO<br/>Suspeita: onde está a chave?]
    B0 --> B4[Calendário: julho rasgado, 12/07 circulado]
    B2 --> C0
    B4 --> C0
    C0[Andar 2 Achados] --> C1{Gaveta Voltorn 0712?}
    C1 -->|pista do calendário| C2[Caderno de transferências:<br/>'chave do armário → Arquivo Morto, caixa 13'<br/>+ chave de fenda + grampo de Oribela]
    C2 --> C3[Missão: Caixa 13 do Arquivo Morto - caderno<br/>Missão: Achar como chegar ao 3 - SOBRECARGA]
    C3 --> D0

    %% ===== ATO II-b — O LABIRINTO OBRIGATÓRIO =====
    D0[Achados: placa 'ESCADA DE EMERGÊNCIA → LABIRINTO'<br/>elevador não passa do 2] --> D1[Labirinto do andar 3<br/>parede riscada: AGALEON · PIEDADE · PERDICAO circulada]
    D1 --> D2[Porta do Arquivo: 8 discos de letras]
    D2 --> D3{PERDICAO?}
    D3 -->|erro| D3x[barulho → Drifter ouve<br/>tentativa perdida] --> D2
    D3 -->|certo| E0

    E0[Andar 3 Arquivo Morto] --> E1[Caixa 13 com selo parafusado<br/>chave de fenda ✔]
    E1 --> E2[Chave do armário + recibo de Jericó<br/>+ ficha C-13: PASCOAL, CARLITO]
    E0 --> E3[VCR sem fita · Suspeita]
    E2 --> E4[Painel do Arquivo religa o elevador até o 5<br/>Missão: Voltar ao armário de Lynnus - andar 1]
    E4 --> F0

    %% ===== ATO II-c — O DIÁRIO =====
    F0[⟲ Andar 1 Escritório: abre o armário] --> F1[Diário de Lynnus: 'tirei os 3 fusíveis da caldeira do 6<br/>e escondi pelo andar. Marquei na planta.'<br/>+ fita VHS + Polaroid]
    F1 --> F2[Pergunta: O que aconteceu com Carlito?]
    F2 --> F3[⟲ Arquivo: fita no VCR → trecho 📼<br/>Carlito com um bebê, entrando na Enfermaria]
    F3 --> G0

    G0[Andar 4 Enfermaria] --> G1[Partitura - Escritório + móbile → caixa de música 3-1-4-2-5]
    G1 --> G2[Cassete de Oribela + cabo de válvula no pano de berço]
    G0 --> G3[Porta para o poço de serviço ACORRENTADA<br/>Suspeita]
    G2 --> G4[Cabo como alavanca → corrente cede<br/>escada desce para o andar 6]
    G0 --> H0
    H0[Andar 5 Capela - SALA SEGURA] --> H1[Velas: ordem do missal]
    H1 --> H2[Confessionário: nota de Lynnus<br/>'o único lugar onde ele não entra'<br/>+ salvar a fita]
    H2 --> G4
    G4 --> I0

    %% ===== ATO III — A MÁQUINA =====
    I0[Andar 6 Sala de Máquinas<br/>painel com 3 soquetes vazios + planta do andar] --> I1[Andar 6 sem luz · Missão: 3 fusíveis - planta de Lynnus]
    I1 --> I2[F1 caixa de passagem parafusada<br/>chave de fenda]
    I1 --> I3[F2 cano escuro<br/>só visível com visão noturna - bateria]
    I1 --> I4[F3 nicho na rota do Drifter<br/>esperar escondido]
    I2 & I3 & I4 --> I5[Soquetes → alavanca geral → painel acende]
    I5 --> I6{Válvulas por símbolo<br/>diagrama do laptop}
    I6 -->|ordem errada| I6x[vapor + barulho<br/>Drifter vem ao 6] --> I6
    I6 -->|C-A-B| I7[Gerador liga · a energia muda o prédio]

    %% ===== ATO IV — O ELEVADOR DE CARGA =====
    I7 --> J0[O elevador principal desce sozinho e PARA:<br/>sobrecarga queimou o cabo · porta presa entre o 6 e o 7<br/>Missão: Achar outro jeito de descer]
    J0 --> J1[Poço de carga: plataforma desligada<br/>3 etapas para ligar]
    J1 --> J2[Drifter ATIVADO pela energia<br/>começa a perseguição]
    J2 --> J3[Etapa 1: religar disjuntor do poço - alavanca pesada]
    J3 --> J4[Etapa 2: fechar a grade pantográfica - arrastar]
    J4 --> J5[Etapa 3: manivela de partida - 3 voltas]
    J5 --> J6{Antes do Drifter chegar?}
    J6 -->|não| J6x[SINAL PERDIDO → rebobina<br/>até o início do poço] --> J1
    J6 -->|sim| J7[Elevador de carga desce<br/>animação: cabos, faíscas, mão do Drifter na grade]
    J7 --> K0

    %% ===== ATO V — O CAMINHO ATÉ O QUARTO =====
    K0[Andar 8 Lavanderia - o elevador emperra aqui] --> K1[Lençóis numerados, um faltando<br/>Drifter parado de costas dobrando roupa - não ataca se não for visto]
    K1 --> K2[Máquina de lavar: Fita 02 de Oribela]
    K1 --> K3[Calha de roupa: grade com cadeado<br/>número do lençol que falta]
    K3 --> K4[Desce pela calha → corredor estreito<br/>porta de madeira 'QUARTO?' - andar 9]
    K4 --> L0

    %% ===== ATO VI — O QUARTO =====
    L0[Andar 9 Quarto? - 3 cômodos] --> L1[Quarto: cama, vitrola sem agulha<br/>parede do fundo lisa demais - suspeita]
    L0 --> L2[Estúdio: maquete da casa + planta]
    L0 --> L3[Câmara escura: luz vermelha apagada]
    L2 --> P1[Puzzle 1 · Maquete: medir a casa com a planta<br/>a maquete tem 1 cômodo A MAIS → atrás da parede]
    L3 --> P2[Puzzle 2 · Revelação: Polaroid + bandejas<br/>revelar com o tempo certo do timer<br/>a foto mostra a parede ABERTA e um número 3-1-4]
    L1 --> P3[Puzzle 3 · Vitrola: agulha está no cassete de Oribela<br/>tocar a fita reversa → a voz diz a ordem MEU/DELES/O QUE NÃO É MEU]
    P1 & P2 & P3 --> P4[Bancada de memória: colocar câmera, Polaroid,<br/>recibo e grampo na ordem ouvida]
    P4 --> P5{Ordem certa?}
    P5 -->|não| P5x[objetos caem · a luz pisca · Drifter bate na porta] --> P4
    P5 -->|sim| P6[A parede desliza: corredor de metal e ouro]
    P6 --> M0([Andar 10 Crisálida · final])
```

---

## 4. Detalhe por ato (o que o jogador sabe → o que quer → o que faz)

### Ato I — Despertar (−2, 0)
- **Sabe:** nada. **Quer:** sair.
- O labirinto do B2 ensina, sem texto: correr, esconder e a primeira silhueta do Drifter ao longe, que some.
- **Missões:** "Procurar uma saída" → (vê a porta) "Atravessar a porta de serviço" → (vê o elevador) "Chamar o elevador".
- **Painel do elevador:** mostra o prédio inteiro, mas só 1 e 2 funcionam. "9 CARGA" estala e o 3+ mostra "SOBRECARGA". O jogador ganha duas perguntas grátis ("o que é o 9?", "por que o 3 não vai?") sem nenhuma missão escrita.

### Ato II — Quem é Lynnus (1, 2, labirinto 3, 3)
- O Escritório entrega **três pontas soltas**: o laptop (resolvido no local), o armário trancado (suspeita) e o calendário rasgado (vai para o 2).
- **Achados:**
  - o caderno é a **primeira vez** que "Caixa 13 / Arquivo Morto" aparece; a missão nasce aqui;
  - o elevador não chega ao 3, e a placa da escada de emergência leva ao labirinto.
- **Labirinto do andar 3 (obrigatório):**
  - primeira exposição longa ao Drifter;
  - a oração está riscada numa parede (o PERDICAO da decisão do autor);
  - o jogador chega à porta de 8 discos **já tendo visto** a palavra.
- **Arquivo:**
  - a caixa 13 dá a chave → **⟲ volta ao 1** com motivo claro;
  - o painel do Arquivo religa o elevador até o 5. É a recompensa de atalho: o labirinto fica opcional dali em diante.

### Ato II-c — O diário (⟲1, ⟲3, 4, 5)
- **O armário de Lynnus é o ponto de virada narrativo.** O diário:
  - explica os fusíveis **antes** do jogador vê-los;
  - entrega a fita VHS cujo destino (VCR do Arquivo) **ele já viu**.
- O trecho da fita mostra Carlito entrando na Enfermaria com um bebê, o que puxa o jogador para o 4.
- **Enfermaria:**
  - caixa de música (partitura já lida no Escritório + móbile);
  - o **cabo da válvula** sai daqui;
  - a porta acorrentada do poço de serviço é aberta **com o próprio cabo como alavanca**. É o primeiro uso físico de um item "de outra função".
- **Capela:** sala segura real com save. As velas e o confessionário rendem a nota de Lynnus, que explica a regra do lugar. É opcional para o caminho, mas obrigatória para entender o Drifter.

### Ato III — A Máquina (6)
É o que foi aprovado: planta, 3 fusíveis com obstáculos diferentes, andar sem luz, válvulas por símbolo com o diagrama, e erro = vapor que chama o Drifter.

### Ato IV — Elevador de carga (novo, o pedido do autor)
1. **Por que o elevador normal não funciona:** quando o gerador liga, o elevador principal tenta subir com a carga de volta. O jogador **ouve e vê** pelo vão: o cabo arrebenta e a cabine fica presa entre o 6 e o 7, com faíscas. A missão nasce disso: "Achar outro jeito de descer — *o elevador principal caiu*".
2. **Poço de carga** (antessala nova da Máquinas): a plataforma está morta e o painel do poço mostra **3 luzes apagadas**, uma por etapa. O jogador vê o que precisa antes de começar.
3. **A perseguição começa ao tocar na primeira etapa:**
   - a energia "acorda" o Drifter, que aparece **no fim do corredor do andar 6** e vem andando;
   - rota fixa e cronometrada (~55–70 s, ajustável), com aceleração a cada etapa concluída;
   - a música de caça (`music_chase`) entra **com o Drifter na tela**, não antes.
   - As três etapas:
     - **Etapa 1 — disjuntor:** alavanca pesada (`button_lever` com resistência). Apertar e segurar 2 s, com o fluorescente do poço estalando.
     - **Etapa 2 — grade pantográfica:** arrastar para fechar (`grab_slider`). Se o jogador soltar no meio, ela volta 30%.
     - **Etapa 3 — manivela de partida:** 3 voltas (`grab_rotary`), uma luz por volta.
   - **Falhar** (Drifter alcança): SINAL PERDIDO → rebobina até a entrada do poço. As etapas resetam e a sala segura da Capela fica como último save.
   - **Conseguir:** a plataforma despenca 1 m, segura e desce.
4. **Animação da descida (curta, sem tirar o controle):**
   - a câmera fica no jogador; a grade passa pelos andares (luz de cada andar cruzando o rosto);
   - a **mão do Drifter** agarra a grade no andar 6 e solta;
   - os cabos rangem e a plataforma **emperra no andar 8**. Tranco + poeira.
5. **O elevador de carga não leva ao Quarto:** emperra na Lavanderia (8), e o caminho até o 9 é a pé.

### Ato V — O caminho (8 → 9)
- **Lavanderia:** uma cena "o que aconteceu aqui", com lençóis pendurados numerados e um faltando.
  - O Drifter está **parado, de costas, dobrando roupa**: momento de silêncio e regra nova (*não olhe por muito tempo*).
  - A Fita 02 está dentro da máquina de lavar e é opcional, a promessa do próximo capítulo.
  - A **calha de roupa** tem uma grade com cadeado de 2 dígitos, o número do lençol que falta, que o jogador deduz contando.
- **Calha / corredor estreito:** deslize curto até um corredor baixo de madeira (sensação de casa, não de instituição) que termina na porta "QUARTO?".

### Ato VI — Quarto? (9, expandido)
Três cômodos, **três puzzles independentes** que convergem na bancada. Nenhum depende de pista de fora do andar, exceto os itens já carregados (Polaroid, recibo, grampo, cassete).

| Puzzle | Onde | Pista | Solução | Revela |
|---|---|---|---|---|
| **P1 Maquete** | Estúdio | planta da casa na parede | medir cada cômodo da maquete com a régua (inspeção 3D) e comparar com a planta; um cômodo **não existe na planta** | *existe uma sala atrás da parede do Quarto* (a parede deixa de ser "suspeita" e vira "objetivo") |
| **P2 Revelação** | ★ Câmara escura | Polaroid "A ÚLTIMA — ANTES" + timer de revelação | bandejas na ordem revelador → interruptor → fixador, com o tempo marcado no verso da foto | a foto revelada mostra **a parede aberta** e uma criança apontando a bancada |
| **P3 Vitrola** | Quarto | vitrola sem agulha | a agulha está **dentro do cassete de Oribela** (desmontar na inspeção); tocar o disco ao contrário | a voz de Carlito: "o meu… o deles… o que não é meu" (a ordem da bancada) |
| **Bancada** | Estúdio | P1 + P2 + P3 | colocar câmera / Polaroid / recibo + grampo nos encaixes MEU / DELES / O QUE NÃO É MEU | **a parede desliza** e revela a Crisálida |

- **Erro na bancada:** os objetos caem e o Drifter **bate na porta do Quarto** (som, sem entrar). Na terceira vez ele tenta abrir: tensão sem morte injusta.

---

## 4b. Cutscenes renderizadas no jogo (in-engine)

### Regras de linguagem (found footage)
- **Não existe "câmera de cinema".** Toda cutscene é o **ponto de vista da filmadora de Carlito** ou uma **câmera do prédio** (CCTV, a TV do Arquivo, o VCR). Assim não há quebra do contrato found footage.
  - **A exceção é uma só:** o trecho de fita gravado pelo próprio Carlito no passado, com outro tratamento visual (data diferente no OSD e cor mais quente).
- **Curtas:** de 4 a 25 s. Só a intro e o final passam de 30 s.
- **Puláveis:** segurar E por 1 s, com um indicador circular discreto, depois da primeira vez que o jogador viu a cena.
- **Sem roubar o controle quando não precisa.** Há três tipos:
  - **A — controle travado:** câmera roteirizada; despertar, queda do elevador, final.
  - **B — controle parcial:** o jogador olha em volta mas não anda; descida do elevador de carga, Lavanderia.
  - **C — evento no mundo:** o jogador mantém o controle; mão do Drifter na grade, Drifter batendo na porta.
- **Nada de texto explicativo.** Falas curtas de Carlito, em voz e legenda. A história é contada pelo que a câmera vê.
- **Toda cutscene termina mostrando a próxima pergunta** (a porta, o objeto, o vão). A missão nasce na tela, coerente com a regra §0.1.

### Lista de cutscenes do Capítulo 1

| # | Momento (ato) | Tipo | Duração | O que acontece | Por que precisa existir |
|---|---|---|---|---|---|
| **CS01** | **Despertar** (I, labirinto B2) | A | 20–25 s | Tela preta com chiado. A filmadora liga sozinha no chão e filma de lado (horizonte torto, REC piscando). A mão de Carlito entra no quadro, pega a câmera e ele **se levanta**: a imagem sobe do chão até a altura dos olhos, desfoca e foca. Ele olha em volta (paredes iguais), respira e fala baixo: "…onde eu tô?". O controle é liberado **no meio do movimento de olhar**, sem corte | apresenta a premissa (filmadora = olhos), o espaço, o tom e a pergunta do Ato I |
| **CS02** | 1º vislumbre do Drifter (I) | C | 3–4 s | Ao virar uma esquina, o foco automático "pesca" uma silhueta ao fundo do corredor; um frame de interferência e ela some. Sem perseguição | ensina que ele existe e que a câmera o vê antes do jogador |
| **CS03** | Elevador chega (I, Corredor) | B | 8 s | O ponteiro de andar desce, as portas abrem rangendo e a luz da cabine pisca. Na cabine, o painel com o "9 CARGA" aceso | apresenta o hub e planta a pergunta do andar 9 |
| **CS04** | Laptop de Lynnus (II, Escritório) | C | — | A tela liga dentro da cena (webcam do laptop) e mostra por 1 s a imagem de **Carlito sentado ali**, gravada antes. Depois volta ao login | diz que Carlito já esteve aqui, sem uma palavra |
| **CS05** | Primeira descida ao labirinto do 3 (II) | B | 6 s | A porta corta-fogo da escada de emergência abre para o escuro. A lanterna e o NV piscam; ao fundo, a oração riscada na parede pega um reflexo | marca a entrada no trecho perigoso obrigatório |
| **CS06** | Fita no VCR do Arquivo (II-c) | A | 20–30 s | **Trecho de fita (passado):** a TV mostra Carlito, com a data de 13/12, filmando-se no espelho do elevador com um bebê embrulhado; ele sorri e diz "ninguém pode saber". A imagem treme e corta. A câmera do jogador volta a filmar a TV desligada, onde o reflexo mostra o Drifter **atrás do jogador**, que vira e não vê nada | é o centro emocional do capítulo, aponta a Enfermaria e muda a pergunta |
| **CS07** | Capela, primeira entrada (II-c) | B | 6 s | O som do prédio some. As velas apagadas, o confessionário. Uma frase de Carlito: "…aqui é quieto" | ensina "lugar seguro" por contraste, sem tutorial |
| **CS08** | Gerador liga (III) | B | 10 s | O painel acende em sequência e as luzes do andar 6 voltam uma a uma pelo corredor, até o fundo. No último poste está o Drifter, iluminado, **parado, olhando** | recompensa e ameaça: a energia acordou ele |
| **CS09** | Queda do elevador principal (IV) | A | 12–15 s | Carlito ouve o elevador subir. Pelo vão da porta entreaberta: os cabos tensionam, faíscas, o cabo arrebenta, a cabine despenca e trava entre os andares com um estrondo. Poeira na lente. Carlito: "não, não, não…" | justifica o elevador de carga (o pedido do autor) e cria urgência |
| **CS10** | Início da perseguição no poço (IV) | C | 3 s | Ao tocar no disjuntor, a câmera dá um zoom automático no fim do corredor; o Drifter começa a andar e a música de caça entra | deixa claro que o relógio começou |
| **CS11** | Descida no elevador de carga (IV) | B | 15–18 s | A plataforma despenca 1 m, segura e desce. As luzes de cada andar passam pelo rosto; no 6, **a mão do Drifter agarra a grade**, arrasta e solta. Os cabos guincham e a plataforma emperra no 8 com tranco e poeira | é a animação pedida, o clímax da fuga e leva ao "caminho", não ao Quarto |
| **CS12** | Lavanderia (V) | B | 10 s | Luz de varal, lençóis balançando. Atrás deles, de costas, o Drifter dobra um lençol devagar. O foco da câmera insiste nele; o jogador só pode olhar | introduz a regra nova (não encarar) e o silêncio antes do Ato VI |
| **CS13** | Porta "QUARTO?" (V→VI) | B | 6 s | Fim do corredor de madeira. Um papel de parede infantil e a porta com "QUARTO?" a giz. A maçaneta já está girando por dentro e para quando a câmera aproxima | instala dúvida e medo antes dos puzzles |
| **CS14** | Foto revelada (VI, Câmara escura) | B | 8 s | Na bandeja, sob a luz vermelha, a imagem aparece aos poucos: a parede do Quarto **aberta** e uma criança apontando a bancada | é o "aha" do Puzzle 2, sem texto |
| **CS15** | Parede desliza (VI) | A | 15 s | Os objetos se acomodam na bancada. Silêncio, um estalo, poeira cai do teto e a parede desliza revelando o corredor de metal e ouro. A luz quente entra no quarto escuro e Carlito dá um passo involuntário | é a recompensa do capítulo e a passagem para a Crisálida |
| **CS16** | Crisálida / final (`ending_cutscene.gd`) | A | 60–90 s | Reaproveita o sistema de falas que já existe. O enquadramento é refeito para manter o POV da filmadora, com o fim em "SINAL PERDIDO" ou no "STOP" do OSD | fecha a Fita 01 |

Cenas opcionais e ambientais (tipo C) podem ser adicionadas sem custo de ritmo, por exemplo o telefone do Escritório tocando depois da energia. Ficam fora do caminho crítico.

### Como fazer no Godot (sistema `CutsceneDirector`)
- **Base existente:** `scripts/asfitas/ending_cutscene.gd` (`AsFitasEndingCutscene`: barras, `say()`, `narrator()`, `title_card()`, `fast_forward()`). Ele é generalizado em `scripts/asfitas/cutscene_director.gd`.
- **Cada cutscene é uma cena** `scenes/cutscenes/csNN_*.tscn` com:
  - `AnimationPlayer` com trilhas da câmera (posição, rotação e FOV no `Camera3D` do player ou numa câmera "handheld" filha), de props (portas, cabos, plataforma), de luzes, de áudio (`AudioStreamPlayer` por trilha) e de **Call Method** para falas (`say`) e flags (`Game.set_flag`);
  - **camada de "câmera na mão"** procedural por cima da animação: ruído Perlin de pequena amplitude, respiração e tremor no impacto. Assim não é preciso animar o tremor à mão e a cena continua parecendo filmada;
  - **foco e zoom automáticos** da filmadora (DOF do `CameraAttributesPractical` e FOV) como trilhas. É o recurso narrativo principal ("o foco pesca algo").
- **Corpo de Carlito:** para CS01 (levantar) e CS11, um **rig de corpo em primeira pessoa** (mãos e braços) com animações `get_up`, `grab_camera`, `hold_rail`.
  - Fontes de animação: Mixamo (verificar licença de uso em jogo) ou animação própria no Blender.
  - Alternativa barata: só as mãos entram no quadro e o resto é movimento de câmera.
- **Drifter:** usa o `ele.glb` com animações `idle`, `walk` e `grab` (a da grade) e o contrato de silhueta.
- **Trechos de fita (CS06):** gravados **no próprio motor**, numa cena "passado" com outro `Environment` e OSD com data 13/12. São renderizados num `SubViewport` exibido na TV do Arquivo, sem vídeo pré-gravado, para manter o estilo e o tamanho do build.
- **Pulo e persistência:** `Game.flags["cs_seen"]` guarda o que já foi visto. Pular aplica o estado final (porta aberta, flag setada) **sem pular lógica**. O save só acontece depois da cutscene.
- **Acessibilidade:** respeitar `fotossensibilidade` (sem flashes nas faíscas e interferências; trocar por fade) e legendas sempre ligadas para as falas.
- **QA:** fase `--qa-phase=cutscenes` toca cada `csNN` em modo acelerado. Ela confere que a câmera devolve o controle, que as flags de saída foram aplicadas e que pular dá o mesmo estado, e captura 3 frames de cada.

### Fase nova no cronograma
| Fase | Escopo |
|---|---|
| **C0.5** | `CutsceneDirector` + camada câmera-na-mão + CS01 (despertar) como piloto. **O autor aprova a linguagem antes das outras** |
| junto com cada fase | as CS de cada ato entram na fase do ato: C3 → CS05/CS06/CS07; C2 → CS08; C4 → CS09/CS10/CS11; C5 → CS12/CS13; C6 → CS14/CS15 |

## 5. Curva de dificuldade e ritmo

```
tensão
  ▲                                            ┌──┐ perseguição do poço
  │                             ┌─┐ válvulas   │  │
  │            ┌─┐ lab. 3       │ │  ┌───┐     │  │    ┌─┐ bancada
  │   ┌┐      │ │              │ │  │fus│     │  │ ┌┐ │ │
  │ ┌─┘└─┐ ┌──┘ └─┐ capela  ┌──┘ └──┘   └─────┘  └─┘└─┘ └──┐ crisálida
  └─┴────┴─┴──────┴──(alívio)┴──────────────────────────────┴────────► tempo
   I        II           II-c          III           IV  V   VI
```

- **Alívio garantido** depois de cada pico: Capela, Arquivo (quando religa o elevador), Lavanderia em silêncio e o Quarto antes da bancada.
- A dificuldade sobe por **camadas de mecânica**:
  - esconder (I);
  - código com pista em outro andar (II);
  - travas cruzadas e volta (II-c);
  - recurso (bateria) + rota do Drifter (III);
  - ação contra o tempo (IV);
  - síntese de três pistas (VI).

## 6. O que muda no código (resumo para a implementação)

| Sistema | Mudança |
|---|---|
| Missões | `STORY_OBJECTIVES` fixo → `Game.clues` + `objective_log` com fonte e camadas (pergunta / pista / suspeita) |
| Progressão | `STORY_FALLBACK` linear → grafo de travas por item/flag; `room_gate_reason` passa a dizer **por que** está fechado em termos do mundo ("SOBRECARGA", "acorrentada") |
| Elevador | estados por andar: SOBRECARGA (3+ até o Arquivo), religado até o 5, queda após o gerador, botão 9 = CARGA |
| Salas novas | Poço de carga (6), Lavanderia (8), calha/corredor (8→9), Quarto em 3 cômodos + Câmara escura (9) em `world_builder.gd` |
| Perseguição | `ele_presence`: modo roteirizado com rota fixa, velocidade por etapa e gatilho de música; rewind até o início do poço |
| Puzzles novos | cadeado de 8 discos, alavanca/grade/manivela do poço, cadeado de 2 dígitos da calha, maquete com medição, câmara escura com timer, vitrola reversa, bancada com 4 encaixes |
| Texto | `documents.gd`: diário de Lynnus, e-mail do laptop, placa da escada, caderno (revisar com o autor) |

## 7. Fases

| Fase | Escopo |
|---|---|
| **C1** | sistema de missões por descoberta + reescrita dos textos de missão de todo o capítulo (sem mudar mapa) — **resolve já a "Caixa 13 antes de existir"** |
| **C2** | Sala de Máquinas aprovada (fusíveis no labirinto do 6, PERDICAO na parede do labirinto do 3) |
| **C3** | elevador com estados + labirinto do andar 3 obrigatório + volta ao armário com o diário |
| **C4** | queda do elevador principal + poço de carga + perseguição + descida animada |
| **C5** | Lavanderia + calha + corredor |
| **C6** | Quarto em 3 cômodos + Câmara escura + 3 puzzles + bancada |
| **C7** | ajuste de ritmo (tempo da perseguição, densidade do Drifter) com playtest do autor |

Cada fase segue a regra de QA de sempre: import sem `SCRIPT ERROR`, fase de teste com input real, capturas e hash do save do autor intacto.

## 8. Para o autor decidir
1. Tempo-alvo da perseguição no poço: 55 s (difícil) ou 70 s (justo)?
2. A Lavanderia com o Drifter "dobrando roupa": manter essa cena de silêncio?
3. Câmara escura: aceita uma sala nova dentro do Quarto?
4. Começo pela **C1 (missões)**, que corrige o problema mais visível sem mexer no mapa?
