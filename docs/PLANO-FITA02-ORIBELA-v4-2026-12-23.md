# Fita 02: Oribela Narciso. Plano v4

Escrito em 23/12/2026 e revisto em 26/12/2026 contra o jogo. **Tudo o que está aqui foi construído e testado;** o que mudou na construção já aparece mudado no texto. As provas estão em `docs/fita02/FALTA.md`.

- Fluxograma clicável: `docs/FITA02-FLUXOGRAMA.html`. Tabela de salas e escadas: `docs/FITA02-FLUXOGRAMA.md`.
- Como construir: `docs/IMPLEMENTACAO-FITA02.md`.
- Fonte única: `tools/fita02/fluxo.py`. Mudou uma sala, rode o script.
- `[PROPOSTA]` = invenção minha, já no jogo com a sua delegação de 23/12 ("tome todas as decisões"). Se não gostar de alguma, é só dizer.
- **Contém soluções**; `docs/` fica fora do build.

## 1. Decidido por você

| Assunto | Decisão |
|---|---|
| Nome da fita | Oribela Narciso |
| Idade | 24 anos |
| Tempo de jogo | Sem meta. Constrói-se primeiro, mede-se depois |
| Refúgios | Carlito: Camaleão. Oribela: Cigarra |
| Relação | Conhecem-se por menções. Nunca se viram |
| Andares | 10 novos, sem repetir salas da Fita 01 |
| Ligação | Escadas em lugares variados, no papel que o elevador tinha |
| Escala | Salas enormes. Shopping completo, hotel com vários andares diferentes, escola com exterior e interior |
| Fliperama | Pelo menos 6 máquinas com 6 jogos diferentes, entre eles Pac-Man, ritmo e corrida |
| Começo | Andar 11, com a câmera, com tutorial |
| Final | A Crisálida, igual ao da Fita 01, mas num campo aberto de céu claro, cercado por paredes invisíveis |

## 2. A ideia

**O céu do prédio inteiro é pintado.** `[PROPOSTA]` Oribela escreveu sobre os vídeos do Carlito que ele "não percebia claramente o céu falso naquele lugar". Ela percebe. Cada andar tem um pedaço de céu falso: tinta, cenário de teatro, horizonte de praia, marca de rolo na varanda da mãe.

No começo, ela acorda num pátio coberto com um parquinho no meio e um alçapão trancado no céu pintado. É a primeira porta que o jogador vê e a última que ele abre. Atrás dela está a sua imagem: grama, azul e um morro. No lugar do parquinho está a Crisálida.

É o único céu claro do jogo, e é onde ela morre.

**A rota já estava no seu áudio.** O RAM-509 desenha `1 → 4 → 3 → 7 → 6 → 10 → 9 → 13 → 12 → 11`: exatamente 10 andares. O capítulo segue essa ordem.

**Por que ela não reconhece o 11 no RAM-510.** Ela acorda numa ala sem flor e sem placa. No fim, chega por outra ala, o Jardim, e só no último portão percebe que está no pátio do começo.

## 3. Os 10 andares

**140 salas, 14 escadas, cerca de 17 hectares de piso.** Toda sala tem largura, profundidade e altura no fluxograma.

| Visita | Andar | O lugar | Maior espaço (m) | Pacotes |
|---|---|---|---|---|
| 1ª | **11 · Pátio coberto** | Creche com parquinho e céu pintado | 60 × 50, 16 de altura | 501 |
| 2ª | **1 · Vila de tijolo preto** | Rua de casas dentro de um galpão | 76 × 72 | 502, 503 |
| 3ª | **4 · Piscinas** | Azulejo, toboáguas, tanque olímpico | 70 × 60 | 504 |
| 4ª | **3 · Fliperama da PGPM** | Salão, espelhos, boliche, carrossel (§3.1) | 56 × 42 | 505 |
| 5ª | **7 · Escola noturna** | Rua, pátio e 2 pisos (§3.2) | 140 m de rua, céu a 40 | |
| 6ª | **6 · Shopping fechado** | 4 pisos (§3.3) | 110 × 46; átrio com 28 de altura | 506 |
| 7ª | **10 · Praia sem mar** | Dunas, farol, píer de 100 m | 120 × 90 | 507, 508 |
| 8ª | **9 · Hotel** | 6 pisos, cada um diferente (§3.4) | 80 × 46 por piso | 509 |
| 9ª | **13 · Conjunto habitacional** | Seis prédios em volta de uma praça | 90 × 60, 24 de altura | |
| 10ª | **12 · Ginásio à noite** | Quadra com o acampamento | 90 × 60 | |
| 11ª | **11 · Jardim** | A outra ala do pátio, florida | 80 × 80 | 510, 511, 512 |
| 12ª | **Campo aberto** | A Crisálida | 150 × 150, céu real | |

**Enorme sem ser vazio.** Oribela anda a 2,15 m/s: 110 metros de galeria são 51 segundos. Por isso:
- todo espaço grande tem um ponto alto visível de longe (relógio, farol, átrio, torre);
- as paredes dos lugares grandes têm portas que abrem de verdade; as que não abrem parecem fechadas de longe.

### 3.1 Fliperama: seis máquinas que se jogam

| Máquina | Tipo | Como se joga | O que esconde | |
|---|---|---|---|---|
| **Comilão** | Pac-Man | 4 enfermeiros perseguem um paciente; a pastilha grande inverte a caça | O labirinto da tela é a Casa dos espelhos vista de cima | história |
| **Passo Certo** | Ritmo | Setas nos pés, 3 músicas | A terceira é a canção de ninar da caixa de música do Jardim | história |
| **Rota 13** | Corrida | Pista em falso 3D, volante, trânsito | Uma casa laranja cada volta mais perto | história |
| **Invasão** | Nave | Fileiras descendo, um tiro por vez | Grupos de cinco; um sempre foge | opcional |
| **Encaixe** | Blocos que caem | Girar e completar linha | As peças da última fase têm o formato das lascas da Praia | opcional |
| **Quebra-Céu** | Bola e raquete | Quebrar tijolos azuis | Atrás do céu aparece o campo do final | opcional |

- **Todas são jogos completos:** título, fases, recorde salvo, fim de jogo. Nomes e desenhos próprios, sem usar marca de ninguém. Jogam-se no teclado ou no controle.
- **História:** as três primeiras dão os bilhetes que valem os cartões do RAM-505. Depois de 3 derrotas a meta cai, para ninguém travar por reflexo.
- **O medo:** o jogo do mundo não pausa. O Mascote aparece no reflexo do vidro da máquina; é preciso largar o controle e olhar para trás.
- **Fora das máquinas:** o boliche tem 12 pistas e a 6 funciona, com bola e pinos de verdade.
- **O telefone do salão** oferece fichas de graça, desde que ela não saia da máquina. Num carrinho de bate-bate o Magrelo está sentado, olhando para a frente. `[PROPOSTA]`
- Os gabinetes 3D são do pacote de fliperama que já estava no projeto.

### 3.2 Escola: de fora para dentro

1. **Rua:** ponto de ônibus, 140 m de calçada, papelaria fechada, casas de fachada, fachada da escola com três andares e torre de relógio. Uma janela acesa muda de lugar.
2. **Portão:** acorrentado por dentro. A chave da quadra está na guarita.
3. **Pátio:** quadra coberta, recreio, viveiro. Daqui se solta a corrente e a rua vira atalho.
4. **Térreo:** saguão, corredores com salas de verdade, secretaria, refeitório.
5. **2º piso:** sala de ruído, 7B, laboratório, teatro de 300 lugares.
6. **Torre do relógio:** terminada a chamada, a alavanca faz amanhecer e o mostrador vira janela para a rua inteira. Na foto, a fila das 07h13 está lá, com o nono lugar vazio.

### 3.3 Shopping: completo

| Piso | O que tem |
|---|---|
| 3º | Cinema de 3 salas, praça de alimentação com 12 lanchonetes, loja de brinquedos, terraço |
| 2º | Galeria de vitrines, uniformes, loja de departamentos, RH, central de segurança |
| Térreo | Átrio de 4 pisos com chafariz, supermercado, farmácia, eletrônicos, loja de camping |
| Subsolo | Doca, corredores de serviço, estacionamento de 70 vagas, subestação |

Ela chega pelos fundos, no escuro, vê o átrio e só então liga a energia. O shopping acende piso por piso. É o momento em que o tamanho aparece.

### 3.4 Hotel: cada piso é outro lugar

| Piso | Como é | O que muda |
|---|---|---|
| Térreo | Saguão com lustre, recepção, piano-bar, restaurante | Elevador pintado na parede |
| 2º | **Tapete vermelho:** corredores e quartos que abrem | Telefones atrás das portas |
| 3º | **Em reforma:** sem paredes, só colunas e plástico | Ela vê longe, e o Atendente também |
| 4º | **Andar das crianças:** tudo na metade do tamanho | Só se anda agachada |
| 5º | **Telefonia:** o piso inteiro é uma central | Cem telefones; atender o errado o chama |
| Cobertura | Quarto sem número e terraço com o letreiro | Lado de fora, céu preto |

O 2º e o 4º pedem chave; os outros abrem conforme ela sobe. Há duas barracas no caminho.

## 4. As escadas

São 14. Fazem o que o painel do elevador fazia: ligam os andares, abrem aos poucos e deixam voltar.

1. **Cada escada fica num lugar que não é de escada:** dentro do ralo, atrás dos pinos do boliche, no meio do carrossel, embaixo do palco, no último degrau da arquibancada.
2. **Cada uma tem uma marca** que só aparece na foto. A marca é um desenho do lugar aonde ela leva, não o número.
3. **O mapa se completa sozinho.** A escada só entra nele depois de usada.
4. **Todas são de ida e volta.** Dez são da história. Quatro são atalhos que só destrancam por um lado.
5. **Nada ataca numa escada.** Ela também esconde o carregamento do próximo andar.
6. **A altura não faz sentido.** Doze degraus podem descer dez andares. Ela conta em voz alta e reclama. `[PROPOSTA]`

**Voltas com motivo** (a trava é vista antes da chave): Casa 13, Secretaria da Escola, orelhão das Piscinas e os vasos de flor. Detalhes no §4A.

## 4A. O que costura a fita

Na v3, dez das onze passagens entre andares não levavam nada adiante: o jogador podia esquecer o andar anterior. Agora há uma missão, três tipos de ligação e dez fios.

### A missão: terminar o álbum do Carlito

Junto da câmera ela acha o álbum dele, com dez molduras vazias e uma frase: *"as que eu não consegui tirar"*. As mesmas dez molduras estão em volta do alçapão no céu do Pátio.

1. **Em cada andar há uma foto a tirar.** Ela só fica possível depois que o andar é resolvido: a vila parada, a cadeira vazia, o carrossel com a fantasia largada, a mãe acenando.
2. **A foto abre a escada seguinte.** Por isso toda escada tem o mesmo ritual: resolver, fotografar, descer.
3. **As dez juntas abrem o alçapão.** O objetivo está à vista desde a segunda sala.
4. **Sobra uma pose para o Campo.** Fotografar a Crisálida e largar a câmera leva ao final Maculada; virar a câmera para si leva ao final Sozinha.

Ela termina o trabalho de um homem que nunca viu. É isso que dá peso ao "Obrigada, Carlito".

### A verdade: as criaturas são vagas

O lugar não cria monstros, **contrata gente**. Salva-vidas, Mascote, Professora, Rasurado, Faroleiro e Atendente são cargos ocupados por quem veio antes. A "voz" do telefone é o recrutador, e a Crisálida é a contratação.

| Quando | O que o jogador entende |
|---|---|
| Pátio | Há um cabide na altura dela, sem nome |
| Piscinas e Fliperama | O Salva-vidas e o Mascote batem ponto |
| Shopping | A loja vende o uniforme de todos, e há um cabide no tamanho dela |
| Praia | Quem escreveu no vidro do farol recusou a vaga e virou pedra |
| Hotel | Quem assina o próprio nome fica |
| Campo | Entrar na Crisálida é aceitar |

### Objetos que atravessam andares

| Leva de | Objeto | Usa em |
|---|---|---|
| 1 · Varal | Corda | 4 · Descer na piscina vazia |
| 1 · Varal | Fita de carbono | 11 · Revelar o relevo do livro |
| 1 · Casa 13 | Cartão que falta | 3 · Simulador |
| 4 · Raia 5 | Chave do armário | 3 · Fichas do Fliperama |
| 3 · Prêmios | Pulseira 009 | 7 · Sala de ruído |
| 7 · Secretaria | Aviso de demissão | 6 · Achar o nome |
| 6 · RH | Crachá | 7 · Secretaria |
| 6 · Farmácia | Solvente | 10 · Limpar o vidro do farol |
| 6 · Uniformes | Plaquinha com o nome do Rasurado | 9 · Assinar o livro sem usar o dela |
| 10 · Farol | Lente | 9 · Projetar os três canais |
| 9 · Central | Lista de ramais | 4 · Orelhão, que dá o cabo do Hotel |
| 9 · Quarto sem número | Chave de casa | 13 · Apartamento da mãe |
| 9 · Biblioteca | Livro vazio | 12 · Escrever a carta |
| 13 · Padaria | Pão | 12 · Dividir com os quatro |
| 12 · Barraca do Jericó | Estaca | 11 · Cavar o jardim |
| 4, 10, 9 e 13 | Quatro mudas | 11 · Os quatro desenhos |
| 11 · Caixa de música | A canção | 11 · Alçapão |

### Os dez fios

Cada um faz uma pergunta e tem desfecho. Todos os momentos estão no fluxograma.

| Fio | Pergunta | Desfecho |
|---|---|---|
| O álbum | O que ela veio fazer aqui? | A última pose decide o final |
| O telefone | Quem está ligando? | No Campo não há telefone |
| A vaga | O que são as criaturas? | A Crisálida é a contratação |
| O céu pintado | Existe lado de fora? | O azul continua, com vento |
| A canção | De onde ela conhece? | Mão esquerda no hotel, direita na voz da mãe, as duas no Jardim |
| A criança 009 | Quem assiste à fita? | A Eris aparece no reflexo da tela |
| O Magrelo | É o Carlito? | Só repete os vídeos; para quando ela desliga o tablet |
| Os cinco | O que houve com a expedição? | Os quatro sentam para comer; depois, um banco para cada |
| A mãe | Para onde ela quer voltar? | Do outro lado cheira a pão |
| A casa laranja | Como ela soube do Carlito? | A casa de compensado, com o tablet dentro |

### Pistas

Há também 18 coisas que se aprendem num lugar e se usam em outro. O diário anota o que ela viu, com a voz dela, e nunca a solução. O Comilão é o mapa da Casa dos espelhos, a janela acesa na rua diz em que sala a Professora está, e o quadro do Laboratório ensina a mistura da Farmácia.

## 5. Tutorial: Pátio coberto

Sem caixa de texto parando o jogo. Cada sala exige uma ação só.

| Sala | O que ensina | Como |
|---|---|---|
| Sala da soneca | Olhar, andar, pegar | A câmera ligada é a única luz |
| Corredor dos cabides | Agachar, abrir | Armário caído no caminho |
| Pátio do céu pintado | Orientar-se | O alçapão no céu: "o que é aquilo?" |
| Depósito de brinquedos | Flash | Escuro total; a mochila aparece num clarão |
| Túneis do brinquedão | Silêncio, foto e marca | O Magrelo passa do lado de fora |
| Telefone de brinquedo | Comunicador | AHOY HOY |
| Cantinho da barraca | Salvar | A barraca dela |
| Embaixo do escorregador | Ler a marca e descer | Primeira escada |

O Magrelo não pega o jogador no tutorial. A primeira ameaça de verdade é o Salva-vidas, no 4.

## 6. Ferramentas dela

- **Câmera do Carlito.** Flash com 24 poses; a barraca põe filme e bateria novos. A foto pode mostrar algo que o olho não viu.
- **Comunicador.** Digitaliza os papéis e faz a parte braçal dos enigmas: separar cor, espelhar, medir, empilhar, desenhar som.
- **Diário.** Os textos do Setor 05, sem reescrever.

**Como ela tem a câmera sem conhecer o Carlito:** na Fita 01 o aviso diz "Antes de entrar, deixe a câmera". Ele deixou. O lugar entregou a ela. `[PROPOSTA]`

## 7. Ameaças

| Andar | Quem | Regra | Se pegar |
|---|---|---|---|
| 11 e 9 | **O Magrelo** | Branco, com a voz do Carlito dos vídeos. Não ataca; guia para o lado errado | Gasta tempo e poses |
| 1 | nenhuma | A vila troca de planta a cada badalada | Volta à barraca |
| 4 | **O Salva-vidas** | Só percebe água em movimento. Andar devagar, esperar a onda parar | Puxa para o fundo: volta à barraca |
| 3 | **O Mascote** | Fantasia vazia que só aparece em reflexo: espelho ou vidro de máquina. A foto diz o lado certo | Volta à barraca |
| 7 | **A Professora** | De costas, pode andar. De frente, parar | Volta à barraca |
| 6 | **O Rasurado** | Fica entre manequins e persegue. Só para ao ouvir o próprio nome. Baixar as comportas na Central compra alguns segundos | Volta à barraca |
| 10 | **O Faroleiro** | O facho grava uma letra por vez: ORIBELANARCISO, 14 chances. Raspar a pedra apaga | Nome completo: volta à barraca |
| 9 | **O Atendente** | Está no telefone que toca mais perto. Quarto ou rouparia de porta fechada o segura: ele bate e vai embora. Ligar para outro ramal o afasta | Volta à barraca |
| 13 | **Aurora** | A mãe. Nunca corre nem ameaça | Aceitar comer recomeça o domingo |
| 12 | **Os Quatro** | Só existem na foto e andam quando ela anda; fotografar fixa cada um | Volta à barraca |
| 11 | **A Bailarina** | Só caça depois de ser vista: na primeira vez, dança para ela olhar. Faz a ronda girando e corre até acabar a corda. As caixinhas a atraem; a canção de dormir a adormece | Volta à barraca, e ela recomeça do outro lado do jardim |
| Campo | nenhuma | | |

O Drifter não aparece. "Ele" é só voz. Quando uma criatura pega, o rosto dela chega à lente por meio segundo; com a fotossensibilidade ligada, a imagem só apaga.

## 8. O final: Campo aberto

Referência: `docs/img/fita02/ref-campo-final.png`.

- **Entrada:** a escadinha da torre fura a tinta azul. Do outro lado o azul continua, agora com vento.
- **Imagem:** céu azul limpo, três ou quatro nuvens pequenas, grama verde, um morro baixo. A Crisálida preta no alto, no ponto em que a referência tem o parquinho.
- **Só andar.** Sem ameaça, enigma, corrida, flash, mapa ou objetivo na tela. O efeito de fita vai sumindo, até a imagem ficar limpa.
- **Medidas:** nasce no alçapão, a 66 m da Crisálida: uns 30 s em linha reta. O campo visível vai até o horizonte.
- **Parede invisível:** círculo de 75 m em volta da Crisálida, alto e liso. Encostar não faz barulho nem mostra aviso; ela só para de avançar. A ondulação do terreno esconde o limite.
- **Som:** vento e grama. A canção que fez a Bailarina dormir, quase inaudível, perto da Crisálida.

**A escolha é a da Fita 01, feita com a última pose (§4A):** três placas, `Carlito. Oribela. Kali.`, e a pergunta "O que você gostaria de se tornar agora, Oribela?".

| Final | O que ela faz | Última imagem |
|---|---|---|
| **Maculada** | Fotografa a Crisálida, deixa a câmera na grama e entra. Antes de entrar, cheira a pão | O campo vazio, filmado do chão |
| **Sozinha** | Vira a câmera para si, diz não e volta a andar | Ela caminhando em volta do morro até a fita acabar; no reflexo da tela, quem assiste |

Nos dois, a última frase é a do seu vídeo: "Obrigada, Carlito." Ela agradece a um homem que nunca viu. A câmera fica na grama e é assim que Kali a acha. `[PROPOSTA]`

**Cuidado com o tema.** O vídeo dela trata de culpa e de desistir. Há um aviso antes da fita, com o CVV 188, e nenhuma cena em que o jogador precise se ferir para avançar.

## 9. Os enigmas do Setor 05 no jogo

**Mesma imagem, outra pergunta.** O jogo não escreve a resposta do site.

| Pacote | Onde | O que o jogo pede |
|---|---|---|
| 501 | Telefone de brinquedo, 11 | Responder à voz |
| 502 | Casa das plantas, 1 | Qual das 13 plantas está valendo, pela data dos pontos amarelos |
| 503 | Casa das máquinas, 1 | Devolver as folhas à máquina com aquele defeito |
| 504 | Piscinas, 4 | Qual tubo gritou primeiro. O grito sai ininteligível |
| 505 | Cabine do simulador, 3 | Qual projeto abriu por último. Um dos 17 cartões está na Casa 13 |
| 506 | RH e loja de uniformes, 6 | O demitido de **14/02** (o site pergunta o de 15/02). A folha do RH tem oito nomes, três tarjados; o aviso que ficou na Escola desempata |
| 507 | Farol, 10 | Seguir o que o epitáfio conta até o lugar de cavar |
| 508 | Marco de pedra, 10 | Remontar as lascas pela fratura |
| 509 | Quarto sem número, 9 | Marcar no desenho onde ela está |
| 510 | Quatro desenhos, 11 | Plantar a muda certa em cada um |
| 511 | Canto do livro, 11 | Digitar os números, sem convertê-los |
| 512 | Caixa de música, 11 | Escolher de ouvido a canção que faz dormir |

**O que o jogo não consegue esconder:** a resposta do 509 é o andar 11, e o jogo começa e termina nele. A saudação do 501 também aparece, porque é a primeira frase do seu próprio texto público. Fora isso, a comparação com o gabarito não achou nenhuma resposta do Setor 05 na tela (`tools/static_checks.py` repete a parte automática).

## 10. Correções feitas na Fita 01

| Onde | Antes | Agora |
|---|---|---|
| Etiqueta da mochila (texto e arte) | folheto do Refúgio Camaleão | folheto do Refúgio Cigarra |
| Ficha C-12 e folha da mesa de leitura (textos e artes) | Idade: 29 | Idade: 24 |
| Fita sem etiqueta | cinco pessoas na porta, com o Carlito no quintal | ninguém na porta |
| Fita 02 no tocador | "Carlito, eu confiei em você." | "Carlito, eu confiei nos seus vídeos." |
| Armário do Escritório | "Uma Polaroid do Carlito com cinco pessoas" | "Uma Polaroid de cinco pessoas" |
| Fita 02 no tocador (imagem) | ela de costas, olhando para uma parede de metal | ela de costas, embaixo de um céu pintado: a mesma foto que aparece no cinema do Shopping |
| Dedução do caderno | "Oribela gravou a fita 02 dentro da Lavanderia" | "Alguém escondeu a fita da Oribela dentro da Lavanderia" |
| Área de trabalho | só a Fita 01 abria | a Fita 02 tem senha, aviso, álbum de fotos e volta ao ponto em que parou |

"Ela ainda chama por Carlito" fica: ela sabe o nome dele pelos vídeos.

**Carlito não assinou nada com o nome dela.** Nenhum papel, lista ou fala da Fita 02 liga a assinatura dele à vinda da Oribela.

## 11. Como foi feito

Em `docs/IMPLEMENTACAO-FITA02.md`: arquivos, regras de montagem, testes e números medidos.

## 12. Já no projeto

- 83 imagens do Setor 05 em `assets/fita02/setor05/`, conferidas pixel a pixel no Godot.
- As 13 plantas do RAM-502 como dados de labirinto.
- Mapa conferido por script: toda sala é alcançável, o jogador nunca fica preso, nada da história pode ser pulado, cada andar entrega algo ao seguinte, toda sala tem função, a ordem de visita é a do RAM-509.
- Áudios originais do 509 (os três canais no projetor do Hotel) e do 512 (a caixa de música do Jardim).
- As páginas 501 a 512 do diário, sem mudar uma palavra.

## 13. Decisões tomadas em 23/12

- Missão do álbum: aprovada.
- As criaturas são vagas de emprego: aprovado, combina com o cânone.
- A Eris aparece no reflexo da tela, no final Sozinha: aprovado.
- Correções da Fita 01: feitas (§10).
- Assinatura do Carlito: retirada.

**Fora do jogo:** o `ROTEIRO-CAP1.md` antigo ainda conta a Oribela entre as três pessoas que o Carlito entregou. A nova Fita 01 (Tomada 40) substitui esse roteiro.
