# DreamMaze — Falas, missões e textos de tela

> **CANON DO BUILD (correção de auditoria):** a ordem linear é `Corredor → Escritório → Achados e Perdidos → Arquivo Morto → Enfermaria → Capela → Sala de Máquinas → Quarto? → Crisálida`. A chave de fenda e a palavra `PERDICAO` estão na gaveta dos Achados; o missal da Capela é pista redundante. Depois da caixa 13 o jogador volta ao Escritório para abrir o armário (fusível 1) antes de ir à Enfermaria; na Capela precisa pegar o cabo da válvula antes de ir às Máquinas.A senha da gaveta é `MINERVA`; `PERDICAO` abre o Arquivo. O Andar 7 (Depósito) é extra, fora da história. A ficha C-12 usa `Função: Estudante` e `Classificação: vaso`.

> Documento gerado a partir do código e do roteiro do projeto. As strings são transcrições verbatim, com os acentos originais; não foram corrigidas nem resumidas. Onde a fonte é uma proposta, o texto original é mantido e marcado quando o próprio código o marca.

> Fontes principais: `scripts/asfitas_main.gd`, `scripts/room.gd`, `scripts/asfitas/world_builder.gd`, UI (`desktop_ui.gd`, `boot_sequence.gd`, `hud.gd`, `map_ui.gd`, `tablet_ui.gd`, `floor_panel.gd`, `title_ui.gd`, `pause_ui.gd`, `inventory_ui.gd`, `chapter_intro.gd`) e `docs/ROTEIRO-CAP1.md`.

## Índice

1. [Falas e narração](#1-falas-e-narração)
2. [Missões e objetivos](#2-missões-e-objetivos)
3. [Prompts de interação e portas](#3-prompts-de-interação-e-portas)
4. [Placas e letreiros](#4-placas-e-letreiros)
5. [Desktop, boot, HUD e menus](#5-desktop-boot-hud-e-menus)
6. [Roteiro Cap. 1 — texto integral](#6-roteiro-cap-1--texto-integral)
7. [Inventário bruto por arquivo](#7-inventário-bruto-por-arquivo)

> **Aviso:** este MD é uma extração automática do código-fonte e do roteiro. Não é uma reescrita literária. A seção 6 é a fonte canônica integral; a seção 7 é um inventário bruto para conferência. Itens marcados `[PROPOSTA]` no roteiro continuam propostas.

## 1. Falas e narração

### 1.1 Notificações, pensamentos e respostas do jogo

- **asfitas_main.gd:120** — A fechadura travou. Algo se aproxima do corredor.
- **asfitas_main.gd:443** — A fita ainda não tem imagem suficiente para rebobinar.
- **asfitas_main.gd:469** — REBOBINADO...
- **asfitas_main.gd:1360** — A bateria da câmera morreu.
- **asfitas_main.gd:1369** — ESCONDIDO. C PRENDE A RESPIRAÇÃO. E SAI.
- **asfitas_main.gd:1371** — FORA DO ESCONDERIJO.
- **asfitas_main.gd:1375** — MICROFONE LIGADO.
- **asfitas_main.gd:1375** — MICROFONE DESLIGADO.
- **asfitas_main.gd:1381** — FOCO.
- **asfitas_main.gd:1381** — FOCO LIBERADO.
- **asfitas_main.gd:1822** — Você ainda não tem um mapa.
- **asfitas_main.gd:1848** — O tablet foi guardado. A tela ainda está quente.
- **asfitas_main.gd:1864** — A lanterna de mesa está apagada. Acenda antes de tentar ler o verso.
- **asfitas_main.gd:1891** — A lanterna de mesa acende.
- **asfitas_main.gd:1924** — A gaveta está aberta. 
- **asfitas_main.gd:1927** — A gaveta tem uma fechadura de palavra. 
- **asfitas_main.gd:1946** — A maquete tem uma parede a menos que a planta.
- **asfitas_main.gd:1960** — A fita está presa atrás da parede falsa.
- **asfitas_main.gd:2008** — O tocador está vazio. 
- **asfitas_main.gd:2028** — Mapa de arquivo. Escala de merda, mas dá pra ler. 
- **asfitas_main.gd:2043** — As portas abriram. 
- **asfitas_main.gd:2180** — A caixa já foi aberta. O tablet não está mais aqui.
- **asfitas_main.gd:2209** — O elevador já está neste andar. Entre e use o painel interno.
- **asfitas_main.gd:2218** — O elevador está vindo. Aguarde as portas.
- **asfitas_main.gd:2232** — As portas abriram. E
- **asfitas_main.gd:2240** — O painel interno está sem energia. O mapa na parede é a única coisa que resta.
- **asfitas_main.gd:2286** — O painel está morto. O mapa na parede é a única coisa que resta.
- **asfitas_main.gd:2298** — O 11 está sem carga. O elevador recusa o destino.
- **asfitas_main.gd:2306** — Este andar não tem parada.
- **asfitas_main.gd:2373** — Não responde.
- **asfitas_main.gd:2375** — O painel está morto. O mapa na parede é a única coisa que resta.
- **asfitas_main.gd:2424** — Não há linha externa. A voz do outro lado é a sua.
- **asfitas_main.gd:2447** — Trancado. Merda. A chave não tá aqui.
- **asfitas_main.gd:2462** — A gaveta tá vazia. Só o cheiro de metal.
- **asfitas_main.gd:2475** — Oito discos. A palavra não está aqui.
- **asfitas_main.gd:2498** — O confessionário está vazio.
- **asfitas_main.gd:2501** — O confessionário está trancado. 
- **asfitas_main.gd:2514** — As velas já estão acesas.
- **asfitas_main.gd:2525** — As velas apagam. 
- **asfitas_main.gd:2541** — A vela de
- **asfitas_main.gd:2546** — A caixa 13 está vazia.
- **asfitas_main.gd:2549** — O selo de Agaleon está intacto. 
- **asfitas_main.gd:2568** — A caixa de música está aberta. O fusível já foi levado.
- **asfitas_main.gd:2582** — Faltam fusíveis. O painel tem três slots; você tem %d.
- **asfitas_main.gd:2585** — Os três fusíveis entram. O painel ainda está apagado. 
- **asfitas_main.gd:2593** — A válvula não gira. Falta o cabo do confessionário.
- **asfitas_main.gd:2596** — O painel está morto. Três fusíveis primeiro.
- **asfitas_main.gd:2603** — Vapor. A ordem está errada.
- **asfitas_main.gd:2610** — O vapor para. O gerador liga. O elevador de carga abre.
- **asfitas_main.gd:2624** — A parede se abre. O corredor de metal e ouro espera.
- **asfitas_main.gd:2629** — O elevador de carga está morto. A válvula principal ainda não foi fechada.
- **asfitas_main.gd:2636** — A parede ainda está fechada. A bancada espera uma resposta.
- **asfitas_main.gd:2754** — O que? O meu video? Por que ele ta aqui?
- **asfitas_main.gd:2793** — A fechadura recusa. Tentativa %d. O corredor parece mais perto.
- **world_builder.gd:463** — A porta está emperrada. A caixa de música ainda não foi aberta.
- **world_builder.gd:466** — O elevador de carga não responde. Feche a válvula principal primeiro.
- **world_builder.gd:469** — A parede está fechada. 
- **world_builder.gd:473** — A fechadura cede.
- **world_builder.gd:476** — Trancada.
- **world_builder.gd:476** — A chave não está aqui.
- **world_builder.gd:476** — Não cede.
- **world_builder.gd:1207** — A porta parece soldada por dentro. 
- **world_builder.gd:1359** — O rádio chia. Uma voz muito baixa: “...não olhe...”
- **world_builder.gd:1367** — A silhueta não se move enquanto você filma.
- **world_builder.gd:1453** — O sino toca sozinho. A luz pisca. Alguma coisa parou na porta.
- **world_builder.gd:1479** — Um urso de pelúcia com etiqueta C-09. 
- **world_builder.gd:1493** — Ele não atravessa o selo da capela.
- **world_builder.gd:1542** — Um olho fechado dentro de um triângulo.
- **world_builder.gd:1574** — O sino ecoa por toda a estação.
- **world_builder.gd:1970** — O vulto está entre as estantes. 
- **world_builder.gd:2007** — C-13 está riscado. C-12 tem uma flor desenhada ao lado. Os outros nomes foram apagados.
- **world_builder.gd:2010** — Urso de pelúcia com etiqueta C-09. O pelo está úmido.
- **world_builder.gd:2023** — O vulto está atrás do vidro. 

_Total de notificações extraídas: 73._

### 1.2 Notas e documentos narrativos (título + corpo)

#### BILHETE — TESTE

**asfitas_main.gd:1109**

````text
Uma nota de teste.

O papel não é um painel de website. Ele ocupa a tela, tem dobra e a letra é de máquina.
````

#### TÍQUETE A-0417 — VERSO

**asfitas_main.gd:1867**

````text
Você vira o tíquete e encosta o papel no vidro da lanterna de mesa. A luz atravessa a fibra.

A grafite aparece no avesso, ainda invertida:

SAMOHT

A dobra esconde o começo do nome. O resto do balcão está vazio. A lanterna continua quente.
````

#### CADERNO DE REGISTRO

**asfitas_main.gd:1877**

````text
Tíquetes de Achados e Perdidos. As datas estão borradas, mas as séries não.

A-0417 — 17/04/5863. Nome coberto pela dobra.
B-1123 — data ilegível; o nome foi apagado.
C-0091 — etiqueta rasgada; não dá para ler o nome.

O verso do A-0417 está escrito ao contrário. Há uma lanterna de mesa no balcão, ao lado do caderno. A luz pode revelar a grafite.

A gaveta ao lado tem um cadeado de quatro dígitos. O adesivo diz MMDD.
````

#### CARTÃO DE HINO — FRENTE E VERSO

**asfitas_main.gd:1896**

````text
FRENTE:
AGALEON → PIEDADE → PERDIÇÃO.
Acender nesta ordem. A terceira palavra abre a boca do Arquivo.

VERSO:
O selo de Agaleon tem quatro símbolos.
Triângulo = Agaleon.
Olho fechado = Piedade.
Boca aberta = Perdição.
Mão virada = o que fica.

A carta do confessionário usa a mesma legenda. Compare os símbolos antes de concluir.
````

#### MANUAL DE CRIPTOGRAFIA

**asfitas_main.gd:1912**

````text
Tabela de Vigenère — exemplo de campo.

Chave: AGALEON.
Texto: POEOERR.

A nota amarela do Escritório está cifrada assim: as sete letras POEOERR, letra por letra, contra a chave AGALEON.

A tabela não resolve a nota por você: a primeira palavra da oração é a chave e a foto do peixe dá o ano.
````

#### PLANTA DA CASA

**asfitas_main.gd:1937**

````text
A casa de madeira mede 9,2 m por 5,6 m. Quatro janelas: duas na sala, uma na cozinha, uma no quarto.

A cozinha e a sala não têm porta entre si; o quarto tem. Na parede sul, há uma porta que a maquete não mostra.

A maquete sobre a mesa está na escala 1:50. O papel está úmido e cheira a serragem.
````

#### MAQUETE — ESCALA 1:50

**asfitas_main.gd:1949**

````text
Você mede a maquete com a régua de papel.

18,4 cm × 11,2 cm. Em 1:50, isso dá 9,2 m × 5,6 m — a mesma casa da planta.

A maquete tem três janelas visíveis; a planta tem quatro. A quarta está atrás da parede sul, que tem uma junta fina e não combina com as outras. A parede é falsa.

Atrás dela, uma fita cassete gira ao contrário. O áudio, invertido, diz: “Eu construí isso.”
````

#### FITA REVERSA

**asfitas_main.gd:1963**

````text
A fita gira ao contrário. A voz do Carlito, gravada de dentro da casa, se desenrola:

“Eu construí isso. Eu construí isso. Eu construí isso.”

A última repetição é mais nova. A fita continua girando depois que você solta o botão.
````

#### ARQUIVO MORTO — DOCUMENTOS

**asfitas_main.gd:1972**

````text
FICHA C-13: “Nome: Carlito Pascoal. Idade: 34. Função: guia. Estado: cooperativo. Memória recente: 87% intacta. Observação: ele não se lembra de Oribela nem de Jericó. Manter assim.”

FICHA C-12: “Nome: Oribela Narciso. Idade: 29. Entrada: 5874. Função: Estudante. Estado: estável. Observação: ela ainda chama por Carlito. Não deixar os dois no mesmo corredor.”

LOG DO LINUS: “[CRIPTOGRAFADO]”

MEMORANDO T.U.R.: “EXPEDIÇÃO DE RECUPERAÇÃO. Objetivo: reconhecimento do Nível -3. Pagamento: 45 dias.”
````

#### FICHA C-13

**asfitas_main.gd:1983**

````text
PASCOAL, CARLITO.
Idade: 34. Função: guia. Estado: cooperativo.
Memória recente: 87% intacta.
Remorso: sim.
Observação: Clama por Desi às vezes.
````

#### FICHA C-12

**asfitas_main.gd:1989**

````text
NARCISO, ORIBELA.
Idade: 29. Entrada: 5874. Função: Estudante. Estado: estável.
Observação: ela ainda chama por Carlito. Não deixar os dois no mesmo corredor.
````

#### TOCADOR DE FITAS

**asfitas_main.gd:1996**

````text
A fita da Oribela gira.

“POR FAVOR, VOLTA. POR FAVOR. NÃO ME DEIXA SOZINHA.”
````

#### TOCADOR DE FITAS

**asfitas_main.gd:2002**

````text
A fita FITA 02 — O. NARCISO não deve ser reproduzida.

Você insere mesmo assim. A tela mostra a Oribela de costas, olhando para uma parede de metal.

“Carlito, eu confiei em você.”
````

#### BILHETE — G. VOLTORN

**asfitas_main.gd:2383**

````text
Sr. Linus,

Encontrei a chave do seu armário nos corredores. Creio que tenha caído de seu jaleco. Irei levá-la a sala de achados e perdidos, pois não é seguro deixar ela apenas em sua sala.

Encarecidamente,
Glados Voltorn
````

#### QUADRO DE CORTIÇA

**asfitas_main.gd:2392**

````text
Fotos da equipe. Um mapa da estação com o nível -3 riscado. Um recorte de jornal: “DESAPARECIMENTOS NO SUBTERRÂNEO”.

No canto, a foto de Linus com um peixe dourado. No verso, a caneta: “Piedade — 1998–2004”.
````

#### NOTA AMARELA

**asfitas_main.gd:2398**

````text
POEOERR

Sete letras que não são palavra nenhuma. A letra é miúda e apressada: a única coisa na mesa que não parece burocracia.

No canto, a lápis, alguém anotou: “chave — a primeira palavra da oração”.
````

#### CALENDÁRIO

**asfitas_main.gd:2407**

````text
Um calendário de 5913, preso com fita.

Dia 12 de julho circulado a caneta. Ao lado, a anotação: “ENTREGA”.

O resto dos dias está borrado. A única data legível é 12/07.
````

#### FOTO DO PEIXE

**asfitas_main.gd:2416**

````text
Linus e um peixe dourado, num aquário pequeno demais.

No verso, em tinta azul: “Piedade — 1998–2004”.

O peixe é a única coisa na foto que parece feliz.
````

#### DESKTOP DO LINUS

**asfitas_main.gd:2430**

````text
CHRYSALIS_PROTOCOL.txt
SUBJECTS.csv
FITA_01.log
CARTA_GLADOS.txt
FE-009.txt

O diagrama das válvulas está aberto no canto da tela.
````

#### ARMÁRIO DO DR. LINUS

**asfitas_main.gd:2454**

````text
Um fusível de porcelana.
Uma Polaroid do Carlito com cinco pessoas. Oribela está no canto, sorrindo. Atrás: “A ÚLTIMA — ANTES”.
Uma fita VHS sem etiqueta.
Um cartão de oração: AGALEON → PIEDADE → PERDIÇÃO.
````

#### MISSAL DE AGALEON

**asfitas_main.gd:2487**

````text
Agaleon, que sela o ninho;
Piedade, que fecha os olhos;
Perdição, que abre a boca.

Que o que está dentro não saia; que o que está fora não entre; que a crisálida se lembre de nós.

A terceira palavra está sublinhada a lápis: PERDICAO.
````

#### CONFESSIONÁRIO

**asfitas_main.gd:2505**

````text
Um cabo de válvula, ainda com graxa.

Uma nota do Linus, presa na madeira: “Eu não sou religioso, mas essa capela é o único lugar onde ele não entra. Se você chegou até aqui, pegue o cabo. A máquina precisa dele.”

Sob a nota, uma carta antiga: “A salvação era um acordo, não uma promessa.” Os quatro símbolos do selo estão no rodapé.
````

#### ALTAR DE AGALEON

**asfitas_main.gd:2535**

````text
As três velas acendem na ordem.

O compartimento sob o altar abre com um clique seco. Dentro, uma chave de fenda, ainda fria.

Atrás de você, a porta da capela range. Ninguém entra.
````

#### CAIXA 13

**asfitas_main.gd:2556**

````text
O selo racha e a caixa abre.

Dentro:
— a chave do armário do Dr. Linus;
— um fusível de porcelana;
— um recibo de Jericó, com a data da última entrega.

No fundo, uma etiqueta: C-13 — PASCOAL, CARLITO.
````

#### BANCADA DE REVELAÇÃO

**asfitas_main.gd:2615**

````text
Três slots gravados na madeira: MEU, DELES, O QUE NÃO É MEU.

A câmera pertence a Carlito.
A foto pertence a Jericó e Oribela.
O recibo e o grampo não pertencem a ele.

Quando a combinação se encaixa, a parede atrás da bancada se abre.
````

#### DESKTOP DO LINUS

**asfitas_main.gd:2741**

````text
CHRYSALIS_PROTOCOL.txt
SUBJECTS.csv
FITA_01.log
CARTA_GLADOS.txt
FE-009.txt

O diagrama das válvulas está aberto no canto da tela.

C-13 — PASCOAL, CARLITO.
C-12 — NARCISO, ORIBELA. Entrada: 5874.
````

#### GAVETA DO ARQUIVISTA

**asfitas_main.gd:2759**

````text
A palavra MINERVA entra nos discos. A gaveta abre.

Dentro, uma ficha sem número e uma fotografia de Oribela com a ficha C-12. No verso: “A última”.

O Doutor não assina. O nome está carimbado na madeira, como se alguém o tivesse arrancado.
````

#### GAVETA — VOLTORN, G.

**asfitas_main.gd:2770**

````text
Dentro não está a chave. Está um caderno de transferências:

“Chave do armário do Dr. Linus — recebida em 12/07; transferida para o Arquivo Morto, caixa 13. A porta do Arquivo abre com a terceira palavra da oração de Agaleon.”

Também: um grampo de cabelo da Oribela e uma fita VHS: FITA 02 — O. NARCISO — NÃO REPRODUZIR.
````

#### PORTA DO ARQUIVO

**asfitas_main.gd:2777**

````text
Os oito discos giram. A palavra PERDICAO abre a boca.

A porta cede com um clique hidráulico. O corredor de estantes se abre no escuro.
````

#### CAIXA DE MÚSICA

**asfitas_main.gd:2785**

````text
A melodia 3-1-4-2-5 toca uma última vez.

A caixa abre: um fusível de porcelana e uma fita cassete.

A voz da Oribela, baixa: “Eles não são crianças. Eles são o que sobra depois que a crisálida termina.”
````

_Total de notas/documentos: 30._

## 2. Missões e objetivos

- **world_builder.gd:322** — ANDAR %d
- **world_builder.gd:323** — ENTRE NO ELEVADOR
- **world_builder.gd:340** — ANDAR 7 — DEPÓSITO
- **world_builder.gd:341** — ABRIR A CAIXA 034
- **world_builder.gd:1082** — CORREDOR DE PEDRA
- **world_builder.gd:1083** — PROCURAR UMA SAÍDA
- **world_builder.gd:1278** — LABIRINTO
- **world_builder.gd:1279** — VÁ PARA O ESCRITÓRIO
- **world_builder.gd:1426** — ACHADOS E PERDIDOS
- **world_builder.gd:1427** — ENCONTRAR A CHAVE DO ARMÁRIO
- **world_builder.gd:1498** — CAPELA DE AGALEON
- **world_builder.gd:1499** — LEIA O MISSAL
- **world_builder.gd:1727** — ESCRITÓRIO DO DR. LINUS
- **world_builder.gd:1728** — PROCURAR A CHAVE DO ARMÁRIO
- **world_builder.gd:1889** — ARQUIVO MORTO
- **world_builder.gd:1890** — ENCONTRE A CAIXA 13
- **world_builder.gd:1975** — ENFERMARIA
- **world_builder.gd:1976** — RESTAURE A ENERGIA
- **world_builder.gd:2028** — SALA DE MÁQUINAS
- **world_builder.gd:2029** — RESTAURE A ENERGIA
- **world_builder.gd:2391** — QUARTO?
- **world_builder.gd:2392** — SEPARE O QUE É SEU
- **world_builder.gd:2523** — CRISÁLIDA
- **world_builder.gd:2524** — OLHE OU FECHE OS OLHOS

_Total de títulos/objetivos: 24._

## 3. Prompts de interação e portas

- **world_builder.gd:1470** — LABIRINTO
- **world_builder.gd:1470** — VOLTAR AO LABIRINTO
- **world_builder.gd:1513** — CAPELA
- **world_builder.gd:1513** — VOLTAR AO LABIRINTO
- **world_builder.gd:1743** — ESCRITÓRIO
- **world_builder.gd:1743** — VOLTAR AO LABIRINTO
- **world_builder.gd:1956** — ARQUIVO MORTO
- **world_builder.gd:1956** — VOLTAR AO LABIRINTO
- **world_builder.gd:2012** — SALA DE MÁQUINAS
- **world_builder.gd:2012** — ENTRAR NA SALA DE MÁQUINAS
- **world_builder.gd:2122** — LABIRINTO
- **world_builder.gd:2122** — VOLTAR AO LABIRINTO
- **world_builder.gd:2406** — QUARTO?
- **world_builder.gd:2406** — VOLTAR ÀS MÁQUINAS

_Total de strings de interação/porta: 14._

## 4. Placas e letreiros

- **world_builder.gd:329** — ANDAR %d
- **world_builder.gd:336** — SAÍDA PELO ELEVADOR
- **world_builder.gd:347** — ANDAR 7  ·  DEPÓSITO
- **world_builder.gd:388** — SAÍDA PELO ELEVADOR
- **world_builder.gd:921** — ELEVADOR
- **world_builder.gd:1180** — MAPA DO LABIRINTO
- **world_builder.gd:1210** — MANUTENÇÃO
- **world_builder.gd:1247** — EXTINTOR
- **world_builder.gd:1908** — GAVETA 03
- **world_builder.gd:2078** — CARGA
- **world_builder.gd:2387** — FUSÍVEIS

_Total de strings de placa: 11._

## 5. Desktop, boot, HUD e menus

- **desktop_ui.gd:5** — menu de jogo
- **desktop_ui.gd:14** — Eris, ⏎  ⏎ Só você teria o acesso pra ler isso então... Você estar aqui e ler isso é porque deu muita merda, não é? Não vou me precipitar e pensar que você veio parar aqui. Então vou ser rápido. ⏎  ⏎ Basicamente, eu achei duas fitas aqui. Uma do Carlito e uma da Oribela. Não sei se você já sabe sobre mas Carlito era uma pessoa que eu achei uns vídeos a um tempo atrás. Tava tudo no server da base. Os da Oribela também. Provavelmente se você já saiu você já leu mas ok ta bom. Enfim, tem fitas. ⏎  ⏎ Eu vou sair do 4 andar e tentar concluir uma teoria minha. Vou deixar uma câmera no peito gravando minha visão e deixar aqui a gravação. Se der bosta então você vai ver o porquê.
- **desktop_ui.gd:129** — KALI-OS  //  ARQUIVO PESSOAL
- **desktop_ui.gd:141** — ⊘ SEM REDE
- **desktop_ui.gd:148** — BAT 89%
- **desktop_ui.gd:172** — ▣
- **desktop_ui.gd:172** — FITAS
- **desktop_ui.gd:173** — ▤
- **desktop_ui.gd:173** — LEIA-ME.txt
- **desktop_ui.gd:174** — ▶
- **desktop_ui.gd:174** — PLAYER
- **desktop_ui.gd:175** — ⚙
- **desktop_ui.gd:175** — SISTEMA
- **desktop_ui.gd:176** — ▧
- **desktop_ui.gd:176** — LIXEIRA
- **desktop_ui.gd:176** — Lixeira Vazia
- **desktop_ui.gd:177** — ⏻
- **desktop_ui.gd:177** — DESLIGAR
- **desktop_ui.gd:235** — FITAS   ·   LEIA-ME.txt   ·   PLAYER
- **desktop_ui.gd:243** — 4º ANDAR  //  LABIRINTO
- **desktop_ui.gd:273** — FITAS
- **desktop_ui.gd:273** — LEIA-ME.txt
- **desktop_ui.gd:273** — SISTEMA
- **desktop_ui.gd:273** — DESLIGAR
- **desktop_ui.gd:279** — ◈  INICIAR
- **desktop_ui.gd:293** — FITAS
- **desktop_ui.gd:293** — LEIA-ME
- **desktop_ui.gd:293** — PLAYER
- **desktop_ui.gd:293** — SISTEMA
- **desktop_ui.gd:312** — ⊘ SEM REDE   ·   03:13
- **desktop_ui.gd:333** — LEIA-ME.txt
- **desktop_ui.gd:336** — LEIA-ME FECHADO  ·  FITAS DISPONÍVEIS
- **desktop_ui.gd:353** — ARQUIVO ABERTO NA INICIALIZAÇÃO  ·  [ESC] FECHA
- **desktop_ui.gd:362** — FITAS
- **desktop_ui.gd:371** — 3 ARQUIVOS  ·  1 BLOQUEADO  ·  1 EM GRAVAÇÃO
- **desktop_ui.gd:394** — SISTEMA > CONFIGURAÇÕES
- **desktop_ui.gd:402** — VOLUME GERAL
- **desktop_ui.gd:406** — MÚSICA
- **desktop_ui.gd:410** — INTENSIDADE VHS
- **desktop_ui.gd:413** — LEGENDAS
- **desktop_ui.gd:416** — FOTOSSENSIBILIDADE
- **desktop_ui.gd:421** — SAIR DO JOGO
- **desktop_ui.gd:434** — A gravação da FITA_03 continua em segundo plano.\nA bateria cai enquanto a tela está ligada.
- **desktop_ui.gd:454** — LEIA-ME ABERTO  ·  [ESC] FECHA
- **desktop_ui.gd:477** — A TELA APAGOU.\n\nALGO SE MOVE FORA DO CÍRCULO DE LUZ.\n\nCLIQUE PARA ACENDER.
- **desktop_ui.gd:498** — Root
- **desktop_ui.gd:523** — ×
- **desktop_ui.gd:533** — Content
- **desktop_ui.gd:542** — Body
- **desktop_ui.gd:572** — Body
- **desktop_ui.gd:598** — LEIA-ME.txt  ·  [ESC] FECHA
- **desktop_ui.gd:605** — FITAS  ·  SELECIONE UM ARQUIVO
- **desktop_ui.gd:609** — PLAYER DE MÍDIA  ·  NENHUM ARQUIVO ABERTO
- **desktop_ui.gd:617** — FITA_01 — VISTO  ·  FITA_02 — DISPONÍVEL  ·  A BATERIA CAIU
- **desktop_ui.gd:618** — O arquivo terminou. A FITA_02 está disponível.
- **desktop_ui.gd:624** — SISTEMA  ·  CONFIGURAÇÕES
- **desktop_ui.gd:630** — FITA_01 — CARLITO PASCOAL  ·  VISTO
- **desktop_ui.gd:635** — O arquivo está bloqueado até a FITA_01 terminar.
- **desktop_ui.gd:637** — FITA_02 — ORIBELA NARCISO  ·  CAPÍTULO 2 AINDA NÃO GRAVADO.
- **desktop_ui.gd:639** — O arquivo está em uso. Não é possível reproduzir\nenquanto a gravação não terminar.
- **desktop_ui.gd:645** — ▶  FITA_01 — CARLITO PASCOAL
- **desktop_ui.gd:645** — [VISTO]
- **desktop_ui.gd:645** — [ABRIR]
- **desktop_ui.gd:648** — ▶  FITA_02 — ORIBELA NARCISO            [DISPONÍVEL]
- **desktop_ui.gd:651** — ▣  FITA_02 — ORIBELA NARCISO            [BLOQUEADA]
- **desktop_ui.gd:653** — ●  FITA_03 — DR. MINERVA             [GRAVANDO]
- **desktop_ui.gd:653** — %.1f MB
- **desktop_ui.gd:674** — SISTEMA REINICIADO  ·  A BATERIA CAIU
- **desktop_ui.gd:710** — [X]
- **desktop_ui.gd:710** — [ ]
- **desktop_ui.gd:719** — [X]
- **desktop_ui.gd:719** — [ ]
- **desktop_ui.gd:744** — BAT %d%%
- **desktop_ui.gd:746** — FITA_03  GRAVANDO  ·  %.1f MB
- **desktop_ui.gd:751** — FITAS  ·  SELECIONE UM ARQUIVO
- **desktop_ui.gd:751** — LEIA-ME ABERTO  ·  [ESC] FECHA
- **desktop_ui.gd:800** — KALI + ERIS  ·  4º ANDAR
- **desktop_ui.gd:801** — ARQUIVO PESSOAL  //  NÃO REDIMENSIONAR
- **boot_sequence.gd:10** — KALI-OS 0.13  //  T.U.R. SECURE BOOT
- **boot_sequence.gd:12** — MEM CHECK .......... 640K OK
- **boot_sequence.gd:13** — CPU ............... MINERVA 1.3
- **boot_sequence.gd:14** — MOUNT /LABIRINTO ... OK
- **boot_sequence.gd:15** — CHECKSUM .......... 0x0A13
- **boot_sequence.gd:17** — USER: KALI
- **boot_sequence.gd:18** — PASSWORD: ********
- **boot_sequence.gd:19** — [ ENTER ]
- **boot_sequence.gd:20** — SENHA INCORRETA
- **boot_sequence.gd:22** — USER: ERIS
- **boot_sequence.gd:23** — PASSWORD: ********
- **boot_sequence.gd:24** — [ ENTER ]
- **boot_sequence.gd:25** — BEM-VINDA, ERIS
- **boot_sequence.gd:113** — ▌
- **boot_sequence.gd:131** — KALI-OS  //  ESPAÇO PULA APÓS 3 s
- **boot_sequence.gd:186** — POST .......... OK\nUSER: ERIS ...... LOGADO\n
- **boot_sequence.gd:244** — T.U.R.
- **boot_sequence.gd:268** — T.U.R.
- **boot_sequence.gd:269** — PATRIMÔNIO
- **boot_sequence.gd:270** — NÃO REMOVER
- **title_ui.gd:77** — T.U.R.  //  ARQUIVO 01
- **title_ui.gd:82** — ▮  13%
- **title_ui.gd:90** — DreamMaze
- **title_ui.gd:91** — TitleLabel
- **title_ui.gd:98** — ──  CAPÍTULO 1  ·  FITA 01  ─────────────────
- **title_ui.gd:121** — NOVO JOGO
- **title_ui.gd:122** — NewGameAction
- **title_ui.gd:123** — CONTINUAR
- **title_ui.gd:124** — ContinueAction
- **title_ui.gd:131** — OPÇÕES
- **title_ui.gd:132** — CRÉDITOS
- **title_ui.gd:133** — SAIR
- **title_ui.gd:146** — AVISO: distorção, som alto e perseguição. Use fones.
- **title_ui.gd:150** — ARQUIVO 01  //  4º ANDAR
- **title_ui.gd:163** — MenuAction
- **title_ui.gd:213** — TitleLabel
- **title_ui.gd:227** — INICIAR GRAVAÇÃO
- **title_ui.gd:235** — VOLTAR
- **title_ui.gd:257** — SEM GRAVAÇÃO
- **title_ui.gd:262** — FITA 01
- **title_ui.gd:274** — FITA 01  ·  %s  ·  %02d:%02d
- **title_ui.gd:274** — ARQUIVO
- **title_ui.gd:280** — SOBRESCREVER GRAVAÇÃO?
- **title_ui.gd:280** — ANTES DE GRAVAR
- **title_ui.gd:281** — Distorção de imagem, som alto e perseguição.\nNão há combate. Correr faz barulho.\nA bateria da câmera é finita.
- **title_ui.gd:281** — Já existe uma gravação. Começar uma nova apaga o checkpoint atual.
- **title_ui.gd:282** — SOBRESCREVER
- **title_ui.gd:282** — INICIAR GRAVAÇÃO
- **title_ui.gd:299** — OPÇÕES
- **title_ui.gd:300** — VÍDEO  ·  ÁUDIO  ·  CONTROLES  ·  ACESSIBILIDADE\n\nOs controles de acessibilidade e áudio ficam no desktop do KALI-OS durante a fita.
- **title_ui.gd:301** — VOLTAR
- **title_ui.gd:307** — CRÉDITOS
- **title_ui.gd:308** — DreamMaze\nCapítulo 1 — Fita 01: Carlito Pascoal\n\nAssets CC0/CC BY listados em CREDITS.md.\nFontes: Cinzel, IBM Plex Mono, Cormorant Garamond, Special Elite e Oswald.\n\nObrigado por jogar.
- **title_ui.gd:309** — VOLTAR
- **title_ui.gd:315** — ENCERRAR A GRAVAÇÃO?
- **title_ui.gd:316** — A gravação será encerrada e o jogo fechará.
- **title_ui.gd:317** — SAIR
- **tablet_ui.gd:71** — OBELISK // ARQUIVO DE VÍDEO
- **tablet_ui.gd:79** — FECHAR  [ESC]
- **tablet_ui.gd:99** — VÍDEO INDISPONÍVEL NESTA BUILD.\n\nO arquivo privado não foi incluído.\nO tablet continua no inventário; não há substituto.
- **tablet_ui.gd:109** — “O que? O meu video? Por que ele ta aqui?”
- **tablet_ui.gd:122** — ASSISTIR
- **tablet_ui.gd:129** — GUARDAR NO INVENTÁRIO
- **floor_panel.gd:70** — T.U.R. // ELEVADOR DE SERVIÇO
- **floor_panel.gd:77** — SELETOR DE ANDAR
- **floor_panel.gd:90** — 15 PARADAS  ·  -3 A 11  ·  O MAPA LIBERA O ACESSO
- **floor_panel.gd:141** — [ESC] FECHAR
- **floor_panel.gd:149** — -3/-1/8: SEM ACESSO  ·  11: RECUSA
- **floor_panel.gd:181** — ANDAR ATUAL: %d  ·  %s
- **floor_panel.gd:183** — MAPA NA MÃO: 7 LIBERADO
- **floor_panel.gd:183** — ANDAR 7 PRECISA DO MAPA
- **floor_panel.gd:194** — INTERDITADO — SEM CARGA
- **floor_panel.gd:194** — SEM CARGA — O ELEVADOR RECUSA
- **floor_panel.gd:194** — PRECISA DO MAPA
- **floor_panel.gd:194** — ANDAR ATUAL
- **floor_panel.gd:194** — ANDAR %d
- **floor_panel.gd:199** — B%d
- **floor_panel.gd:200** — %02d
- **map_ui.gd:10** — CORREDOR
- **map_ui.gd:11** — ESCRITÓRIO
- **map_ui.gd:11** — ACHADOS E PERDIDOS
- **map_ui.gd:11** — CAPELA
- **map_ui.gd:11** — ARQUIVO MORTO
- **map_ui.gd:11** — ENFERMARIA
- **map_ui.gd:11** — SALA DE MÁQUINAS
- **map_ui.gd:73** — [M] FECHAR   ·   ← → ANDAR
- **map_ui.gd:118** — SEM SALAS MAPEADAS
- **map_ui.gd:118** — ,
- **map_ui.gd:119** — ANDAR %d  ·  %s
- **map_ui.gd:191** — PLANTA INDISPONÍVEL
- **map_ui.gd:196** — ANDAR %d  ·  %s
- **map_ui.gd:196** — PLANTA ESQUEMÁTICA · SEM ESCALA
- **map_ui.gd:196** — PORTA
- **map_ui.gd:196** — ENTRADA
- **map_ui.gd:199** — SEM PLANTA MAPEADA NESTE ANDAR
- **map_ui.gd:203** — ·
- **map_ui.gd:206** — VOCÊ ESTÁ NESTE ANDAR
- **map_ui.gd:214** — NÍVEL -3
- **map_ui.gd:219** — PLANTA DO LABIRINTO  ·  NÍVEL %d
- **map_ui.gd:231** — VOCÊ
- **pause_ui.gd:73** — ||  PAUSA
- **pause_ui.gd:80** — FITA_01  //  C. PASCOAL  //  ARQUIVO 03/12/2026
- **pause_ui.gd:88** — SP 00:00
- **pause_ui.gd:105** — RETOMAR
- **pause_ui.gd:108** — CONFIGURAÇÕES
- **pause_ui.gd:109** — FECHAR A FITA
- **pause_ui.gd:122** — ESC RETOMA  ·  O MUNDO ESTÁ CONGELADO  ·  A CÂMERA CONTINUA GRAVANDO
- **pause_ui.gd:165** — CONFIGURAÇÕES DA FITA
- **pause_ui.gd:171** — VOLUME
- **pause_ui.gd:171** — MÚSICA
- **pause_ui.gd:171** — SFX
- **pause_ui.gd:195** — A gravação não para.\nA bateria não volta.
- **pause_ui.gd:244** — FECHAR A FITA
- **pause_ui.gd:258** — CONFIRMAR?
- **pause_ui.gd:262** — FECHAR A FITA
- **pause_ui.gd:273** — FECHAR A FITA
- **pause_ui.gd:279** — SP
- **inventory_ui.gd:9** — PLANTA DO LABIRINTO
- **inventory_ui.gd:10** — CHAVE DO ARMÁRIO
- **inventory_ui.gd:11** — FUSÍVEL DE PORCELANA I
- **inventory_ui.gd:12** — FUSÍVEL DE PORCELANA II
- **inventory_ui.gd:13** — FUSÍVEL DE PORCELANA III
- **inventory_ui.gd:14** — POLAROID — A ÚLTIMA
- **inventory_ui.gd:15** — CARTÃO DE HINO
- **inventory_ui.gd:16** — FITA VHS SEM ETIQUETA
- **inventory_ui.gd:17** — CABO DE VÁLVULA
- **inventory_ui.gd:18** — CHAVE DE FENDA
- **inventory_ui.gd:19** — RECIBO — JERICÓ
- **inventory_ui.gd:20** — CADERNO DE TRANSFERÊNCIAS
- **inventory_ui.gd:21** — GRAMPO DE CABELO
- **inventory_ui.gd:22** — FITA 02 — O. NARCISO
- **inventory_ui.gd:23** — CASSETE — ORIBELA
- **inventory_ui.gd:24** — DIAGRAMA DAS VÁLVULAS
- **inventory_ui.gd:25** — CIFRA — MINERVA
- **inventory_ui.gd:26** — TABLET
- **inventory_ui.gd:30** — A planta que estava na parede do corredor. Sem rota.
- **inventory_ui.gd:31** — Chave pequena, fria, com a etiqueta do Dr. Linus.
- **inventory_ui.gd:32** — Porcelana, contatos escuros. Um dos três.
- **inventory_ui.gd:33** — Porcelana, contatos escuros. Um dos três.
- **inventory_ui.gd:34** — Porcelana, contatos escuros. Um dos três.
- **inventory_ui.gd:35** — Cinco pessoas. Oribela no canto, sorrindo.
- **inventory_ui.gd:36** — AGALEON → PIEDADE → PERDIÇÃO.
- **inventory_ui.gd:37** — A etiqueta foi arrancada. A fita ainda gira.
- **inventory_ui.gd:38** — Cabo de ferro com rosca. Serve no painel.
- **inventory_ui.gd:39** — Ferramenta curta, gasta nas pontas.
- **inventory_ui.gd:40** — Uma entrega antiga, com o nome de Jericó.
- **inventory_ui.gd:41** — Transferências de chaves e objetos.
- **inventory_ui.gd:42** — Um grampo de cabelo. Ainda tem fio escuro.
- **inventory_ui.gd:43** — ORIBELA NARCISO — NÃO REPRODUZIR.
- **inventory_ui.gd:44** — Uma cassete de áudio. A fita está tensa.
- **inventory_ui.gd:45** — Um desenho técnico do painel das máquinas.
- **inventory_ui.gd:46** — O nome decifrado na gaveta do arquivo. A palavra que abre o que estava escondido.
- **inventory_ui.gd:47** — A tela ainda tem carga. O vídeo está guardado.
- **inventory_ui.gd:103** — PERTENCES
- **inventory_ui.gd:110** — O QUE VOCÊ CARREGA  ·  TAB / ESC FECHA
- **inventory_ui.gd:158** — VOCÊ NÃO CARREGA NADA.
- **inventory_ui.gd:159** — 0 ITENS
- **inventory_ui.gd:164** — %d %s
- **inventory_ui.gd:164** — ITEM
- **inventory_ui.gd:164** — ITENS
- **inventory_ui.gd:201** — Sem descrição registrada.
- **hud.gd:111** — ●
- **hud.gd:111** — HudAlert
- **hud.gd:114** — REC
- **hud.gd:114** — HudLabel
- **hud.gd:116** — FITA 01
- **hud.gd:116** — HudDim
- **hud.gd:123** — BAT
- **hud.gd:123** — HudDim
- **hud.gd:128** — NV
- **hud.gd:128** — HudLabel
- **hud.gd:132** — MIC
- **hud.gd:132** — HudAlert
- **hud.gd:135** — FOCO
- **hud.gd:135** — HudLabel
- **hud.gd:139** — PRENDE
- **hud.gd:139** — HudLabel
- **hud.gd:143** — SP 00:00
- **hud.gd:143** — HudValue
- **hud.gd:184** — E
- **hud.gd:186** — HudLabel
- **hud.gd:194** — SubtitleLabel
- **hud.gd:205** — 03/12/2026  02:14
- **hud.gd:205** — HudDim
- **hud.gd:211** — FITA 01  ·  ARQUIVO  ·  M MAPA
- **hud.gd:211** — HudDim
- **hud.gd:225** — ▣ HD
- **hud.gd:225** — AUTO
- **hud.gd:225** — F2.4
- **hud.gd:226** — HudLabel
- **hud.gd:226** — ▣
- **hud.gd:248** — RoomTitle
- **hud.gd:266** — SINAL PERDIDO
- **hud.gd:266** — HudAlert
- **hud.gd:271** — FITA CORROMPIDA  //  REBOBINANDO
- **hud.gd:271** — HudDim
- **hud.gd:308** — SP
- **hud.gd:331** — BAT!
- **hud.gd:331** — BAT
- **hud.gd:340** — [E] para interagir —
- **hud.gd:347** — SAÍDA
- **hud.gd:347** — VOLTAR
- **hud.gd:349** — ENTRAR
- **hud.gd:349** — ABRIR
- **hud.gd:351** — MAPA
- **hud.gd:353** — REGISTRO
- **hud.gd:353** — CONSULTAR
- **hud.gd:369** — MIC
- **hud.gd:369** — MIC OFF

_Total de strings de UI: 284._

## 6. Roteiro Cap. 1 — texto integral

> Fonte canônica de diálogos e beats. O arquivo é reproduzido integralmente para que nenhuma fala dependa de memória ou paráfrase. Itens marcados como `[PROPOSTA]` no original continuam propostas.

````markdown
# ENTRE MONSTROS E MÁQUINAS — AS FITAS
## Roteiro do Capítulo 1 — Fita 01: Carlito Pascoal

> **Documento de narrativa.** Este é o documento que define *o que é contado e mostrado* no primeiro capítulo. O documento técnico (`TECNICO-CAP1.md`) define *como* isso é construído em Godot.
>
> **Estado:** proposta de produção, versão 1.0.
> **Cânone do autor:** tudo o que veio do arquivo `Roteiro Cap 1.md` está preservado. **Tudo o que não está na tabela da seção 0 é proposta** — nomes de salas, falas novas, números, fichas e o arco do Carlito. Os marcadores **[PROPOSTA]** destacam as decisões estruturais; os detalhes de cena são propostas do mesmo nível. Aceite, corte ou troque sem medo.
> **Idioma do jogo:** português brasileiro. Vozes, notas e interface em PT-BR.

---

## 0. O que veio do seu texto (e não muda)

| Elemento | Estado |
|---|---|
| 3 capítulos / 3 fitas | **canônico** |
| As três fitas foram achadas no **computador do Kali Minerva** pela **Eris Fortuna**, dentro do **Labirinto** | **canônico** |
| O menu é o **desktop do computador do Kali**; a Eris é quem abre os arquivos; o jogador é a **Eris** | **canônico + [PROPOSTA]** |
| Fita 01 — Carlito Pascoal; Fita 02 — Oribela Narciso; Fita 03 — Kali Minerva | **canônico** |
| Abertura da Fita 01 em tela preta com a Voz Misteriosa, texto vermelho e som de fala tipo Undertale | **canônico** |
| O jogo abre com a Eris no Labirinto, encontrando o laptop do Kali; ela abre a Fita 01 | **canônico + [PROPOSTA]** |
| As falas exatas da Voz (transcritas na seção 6.1) | **canônico** |
| Carlito acorda, animação realista, coloca a câmera no rosto e ativa o modo câmera | **canônico** |
| Corredor de pedra escuro; luz no fim; porta de elevador; mapa na parede | **canônico** |
| Elevador não interage; ao pegar o mapa, a câmera é levada ao elevador abrindo; ele entra e desce | **canônico** |
| Fade out/in; elevador chega; jogador sai para o labirinto | **canônico** |
| A porta do elevador some quando a câmera não está virada para ela; autosave | **canônico** |
| Mapa marca o escritório; missão “Vá para o escritório” | **canônico** |
| Eventos de terror leves no labirinto (passos atrás, respiração etc.) | **canônico** |
| Escritório do Linus: sofá, decorações, mesa, laptop, telefone de discar | **canônico** |
| Laptop com tela de login do Windows (Login e Senha), campos digitáveis | **canônico** |
| Armário pequeno perto da mesa que pede chave | **canônico** |
| Bilhete da Glados Voltorn (texto exato na seção 9.1) | **canônico** |
| Depois de ler o bilhete, a missão muda para “Vá até os achados e perdidos” | **canônico** |
| “Ele”, a criatura que persegue, dono da Voz | **canônico** |
| 4–6 horas de jogo; 9 locais, incluindo Escritório, Achados e Perdidos, Sala de Máquinas e “Quarto?” | **canônico** |

**O que este documento acrescenta [PROPOSTA]:** a moldura da Eris e do laptop do Kali (a cena 6.0), os outros cinco locais (Arquivo, Capela, Enfermaria/Berçário, Observação e Crisálida), os enigmas, os documentos, o arco do Carlito, a ligação com a Oribela e o motivo pelo qual o “Ele” faz o que faz. Nada disso contradiz o seu texto; tudo foi feito para caber nele.

---

## 1. Logline

> Um guia de expedição acorda num corredor de pedra com uma câmera no rosto e uma voz que o chama pelo nome. Para sair, ele precisa atravessar o arquivo de uma instalação que transforma pessoas em crisálidas — e descobrir que ele mesmo entregou a próxima.
>
> **A moldura:** a Eris encontrou o laptop do Kali no Labirinto. As três fitas estão nele. 

**Pitch de uma frase:** *Outlast* encontra *IMSCARED* num laptop achado no Labirinto, onde a memória é a moeda e a câmera é a única testemunha.

**Gênero:** terror psicológico em primeira pessoa, found footage, sem combate, com perseguição e enigmas ambientais.

**Duração alvo:** Fita 01 em 2–2,5 h (exploração completa: 3–3,5 h). Campanha completa: 4–6 h. O número de 4–6 h do seu documento é tratado como alvo da campanha; se você quiser 4–6 h só na Fita 01, o capítulo tem conteúdo opcional suficiente (notas, fitas, salas secundárias) para chegar lá.

**Referências de tom:**
- *Outlast* — câmera, bateria, perseguição, ausência de combate, arquitetura institucional.
- *IMSCARED* — terror mínimo, quebra de quarta parede, “não olhe”, UI quase inexistente, sustos de silêncio.
- *The Backrooms* — espaços liminares, corredores que repetem, luz fluorescente, umidade.
- *The Room / Resident Evil* — enigmas táteis, chaves, documentos, salas seguras.
- *Control* — arquitetura brutalista, escritórios, tipografia, luz volumétrica.

---

## 2. O lugar desta história no seu universo

O jogo é uma **antologia de três fitas** encontradas num único lugar: o **computador do Kali Minerva**, achado pela **Eris Fortuna** dentro do **Labirinto**. O menu é o desktop desse computador; o jogador é a **Eris** [PROPOSTA] — ela abre os arquivos e assiste aos registros. As três fitas são três pessoas que passaram pela mesma instalação:

1. **Carlito Pascoal** — o guia que entregava pessoas.
2. **Oribela Narciso** — a última entrega do Carlito.
3. **Kali Minerva** — o homem que tenta quebrar o ciclo.

O **“Ele”** é a voz que guia as três. Ele não é um monstro genérico: é o **Curador** do arquivo, o primeiro guia, aquele que aprendeu a sobreviver virando a coisa que consome. Cada fita é um ciclo; cada ciclo produz o próximo Curador. A Fita 03 é a primeira que tenta terminar o ciclo.

**A moldura é o presente:** a Eris, no escuro do Labirinto, com o laptop como única luz. As fitas são o passado: Carlito, Oribela e o próprio Kali. O “Ele” está fora do círculo de luz; o laptop é a única coisa que a Eris não pode parar de olhar. O jogador vê o que ela vê.

**Por que o laptop do Kali tem uma fita do Kali?** Essa é a pergunta da moldura. As fitas 01 e 02 são registros de guias que vieram antes dele; a 03 é o registro dele mesmo. O laptop é a única coisa que voltou da descida. Quem o deixou ali — o Kali, o “Ele” ou o próprio Labirinto — é o que a Eris precisa descobrir. [PROPOSTA]

**Regra de ouro:** o Capítulo 1 **não explica** o universo. Ele mostra o que o Carlito vê. O jogador sai sabendo que existe uma instituição, uma capela, um deus chamado Agaleon, um programa chamado Crisálida e uma coisa chamada Vazio — mas não recebe aula sobre nada disso. O que ele recebe é a biografia de um homem que fez escolhas horríveis e uma câmera que registra tudo.

### 2.1 Ligações com o material que você já tem

| Elemento do jogo | Origem no seu universo | Como aparece no Cap. 1 |
|---|---|---|
| **T.U.R.** | organização | coletes, rádio, memorando, porta-vozes |
| **Agaleon** | o deus que sela o ninho | capela, oração, selo nas portas seguras |
| **Vazio / Profanidade** | a entidade | nunca nomeada; “o que está embaixo”, “a crisálida”, o ouro doente |
| **PGPM** | o programa | arquivo redigido, uma ficha FE-009 sem nome, uma linha de pesquisa |
| **Intervalo / Arquivo** | RAM | o laptop do Kali, a Eris, a fita que se recusa a acabar |
| **Kali / Eris** | RAM | nomes em arquivos, a Fita 03 ainda gravando, uma sombra no corredor |
| **Oribela / Jericó** | M&M | a Fita 02, as fichas C-12/C-11, o grampo e o recibo |

Nenhum desses elementos é explicado no Capítulo 1. Eles são **textura**. Quem conhece o universo reconhece; quem não conhece sente que existe algo maior.

---

## 3. Pilares narrativos

1. **A memória é a moeda.** O lugar não come energia: come lembrança. Cada vez que o Carlito lembra de algo, ele paga. O jogador vê isso na tela, nos objetos, nas fitas.
2. **O guia é o algoz.** O protagonista não é inocente. O jogo faz o jogador gostar dele antes de contar o que ele fez. O horror não é “sobreviva ao monstro”; é “você ajudou a criar o monstro”.
3. **O terror está no que não se olha.** O “Ele” aprende pelo olhar. A câmera é a única testemunha que o mantém à distância. Olhar com os próprios olhos é entregar-se; filmar é resistir. O jogador escolhe entre bateria e segurança.
4. **O arquivo é o monstro.** A instalação não é um cenário: é um organismo burocrático. As salas são setores, os corpos são fichas, as mortes são protocolos. O papel é mais assustador que o sangue.
5. **Nada é explicado; tudo é encontrado.** Sem cutscene expositiva, sem NPC que conta a lore. O jogador monta o quebra-cabeça com notas, fitas, erros de sistema e o que o “Ele” deixa escapar.

---

## 4. Personagens

### 4.1 Carlito Pascoal — o homem que amava câmeras

**Idade:** 34 anos. **Função:** guia de expedição da T.U.R., especializado em “recrutamento” de voluntários para o Nível -3. **Apelido no arquivo:** C-13.

Carlito é o oposto do herói que a T.U.R. vende. Ele é um homem **jovem, de 34 anos**, mas com **alma velha**: olheiras, mãos de quem conserta câmeras, voz rouca de cigarro. Gosta de câmeras mais do que de gente. Foi fotógrafo, documentarista, consertador de câmeras; passou a vida atrás de uma lente, não na frente de um perigo. **Não gosta de aventura.** Não gosta de mato, de altura, de escuro, de expedição. Gosta de filme, de luz, de enquadramento, de uma sala silenciosa para revelar. A T.U.R. lhe deu uma câmera e um salário; ele aceitou porque precisava dos dias.

Ele é **animado** quando fala de câmeras: acende, gesticula, explica a diferença entre uma lente e outra, reclama do grão, elogia a luz, batiza os equipamentos. É engraçado, falador, irreverente; reclama da comida, dos suprimentos, da empresa. O arquivo tem uma anotação dele que resume o tom: “Já que o pessoal do Refúgio vai ler essas anotações, queria enfatizar A MISÉRIA DE SUPRIMENTO. VTNC T.U.R. EMPRESA DE MERDA.” Esse é o Carlito de antes: um jovem rabugento e vivo, que fazia piada do próprio medo.

A jornada o esfriou. As expedições, as mortes, as escolhas — ele foi ficando **frio e apático**. O riso virou uma pausa; a piada, um reflexo que não chega aos olhos. Ele continua falando com as câmeras, mas agora é uma conversa de velório. A parte alegre dele não morreu: ela **tenta voltar** no labirinto. De vez em quando, o Carlito de antes surge — uma piada, um sorriso, uma observação sobre a luz — e logo é engolido pelo outro, o que sobreviveu. A forma alegre tenta tomar conta; não consegue. O labirinto não deixa.

O que ele quer: sair, voltar para casa, revelar os rolos que ficaram, cuidar das câmeras. O que ele esconde: ele entregou **três pessoas** — **Jericó**, o homem que consertou sua câmera; **Oribela**, a mulher que amava Jericó; e **Sunny Dantas** **[PROPOSTA]** — por 45 dias por cabeça (135 no total). Os outros dois da expedição, Dottir e Kevin, morreram no Exterior; o arquivo não diz que ele os entregou. Ele sabia. O que ele teme: lembrar; e, pior, **voltar a ser feliz** do jeito que o “Ele” oferece.

**Arco:** a forma alegre (o Carlito de antes) → o homem frio (o sobrevivente) → a escolha: aceitar a alegria falsa da crisálida ou olhar para a verdade fria e continuar sendo ele mesmo.

**Voz:** rouca, de quem fuma desde os vinte, rápida quando fala de câmeras, lenta quando fala de si. Usa termos de fotografia (“lente”, “grão”, “exposição”, “foco”, “revelar”). Ri de si mesmo; xinga a T.U.R.; chama a câmera de “velha”, “menina”, “companheira”. Quando a forma fria toma conta, a voz cai, as frases encurtam, o blip fica mais grave e mais lento. A forma alegre, quando tenta voltar, fala mais alto, mais leve, com o mesmo timbre de antigamente — e é aí que o jogador percebe o quanto ele perdeu.

**Última vontade (do arquivo):** “Queria que alguém cuidasse bem das minhas câmeras.”

**Nota de canon:** o seu arquivo coloca Carlito nos grupos 3 e 9; a ligação Jericó ↔ câmera é uma **[PROPOSTA]** baseada na linha “Ele consertou minha câmera. Por que eu escolhi ele?”. O arquivo não nomeia o consertador; se você preferir, ele fica sem nome. A idade de **34 anos** é canon do seu feedback; “alma velha” é caracterização, não idade. A divisão das três entregas (Jericó, Oribela e Sunny) é uma **[PROPOSTA]**; o seu arquivo lista cinco expedicionários.

### 4.2 O “Ele” — o Curador

**O que é:** a voz que guia, o dono do lugar, o primeiro guia. Ele já foi humano. Ele aprendeu que a única forma de não ser consumido é consumir. Ele não mente: ele omite. Ele não corre: ele espera. Ele não mata por fome: ele mata por **atenção**.

**Aparência:** alto, fino demais, preto de musgo e vidro. O rosto nunca fica nítido — quando o jogador tenta focar, a imagem escorrega. Na câmera, ele aparece; a olho nu, é uma silhueta. Quanto mais o jogador olha com os próprios olhos, mais nítido ele fica. Quanto mais o jogador filma, mais ele recua.

**Regras:**
- Não entra em salas seladas com o **Selo de Agaleon** (escritório, capela). Essas salas são os save points.
- Não pode ser ferido. Não há combate.
- Aprende com o olhar, com o barulho e com o que o jogador pega. Quanto mais o jogador examina, mais ele sabe.
- **A voz é emprestada.** A fala polida da abertura é uma atuação: o “Ele” aprendeu a falar copiando os guias, as fitas, os relatórios. A voz dele mesmo é curta, rouca, ritualística, com poucas palavras — como Jericó anotou: “Ele é agressivo, impulsivo e pelo jeito um pouco ritualístico... dizia poucas palavras, como se não tivesse muito vocabulário.” Quando a atuação falha, a sintaxe quebra: “Você serviu um bom trabalho.”
- **Ele usa a forma alegre do Carlito.** Nos corredores, o “Ele” imita o Carlito animado de antes — a voz que ri, que fala de câmeras, que chama o jogador de “pessoal”. É a isca: ele quer que o Carlito aceite a forma alegre de volta. O Carlito frio reconhece a imitação e não responde.
- Usa a voz das pessoas que já consumiu. Em uma cena, ele fala com a voz do Carlito. Em outra, com a voz da Oribela.

**O que ele quer:** que o Carlito entre na crisálida por vontade própria, **aceitando a forma alegre**. Um guia que se entrega vale mais que um guia que morre; um guia que se entrega **feliz** vale mais ainda, porque a crisálida não precisa quebrá-lo. A “Piedade” que ele oferece é essa: parar de sentir, voltar a rir, ser um vaso contente. O “Ele” precisa que o ciclo continue; o Carlito é o próximo Curador.

**Nota:** a ideia de que o “Ele” é o primeiro guia (C-01) e o Curador é uma **[PROPOSTA]**; o brief só diz que ele é o dono da Voz e o senhor do lugar. O nome “Curador” e o ciclo de promoção são a nossa explicação para o que o arquivo chama de “Ele”.

### 4.3 Dr. Linus — o cientista

**Função:** chefe do Protocolo Crisálida; dono do escritório. **Estado:** desaparecido/arquivado; o jogador encontra os logs, não o homem.

Linus é o único personagem que tenta parar o programa. Ele criou a crisálida para “preservar” pessoas com habilidades raras; descobriu tarde que o processo não preserva: **substitui**. O corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou. Os logs dele são a espinha dorsal da lore do capítulo.

**Voz:** cansada, técnica, culpada. Ele não pede perdão; ele pede que alguém não olhe.

**Nota de grafia:** o seu arquivo grafa “Dr. Lynnus”; o brief grafa “Linus”. Mantive “Linus” no roteiro; a variante fica registrada.

### 4.4 Glados Voltorn — a administradora

**Função:** administradora da Estação Véspera; assina o bilhete da chave. **Estado:** viva, em algum lugar; nunca aparece.

Glados é burocrática, fria e educada. O nome é uma piada de mau gosto que ela mesma escolheu. Ela sabe mais do que diz e não tem medo do “Ele” — ela tem um acordo. O bilhete dela é a primeira voz institucional do jogo: “Encarecidamente, Glados Voltorn.”

**No jogo:** a nota, uma mensagem no telefone, um e-mail no laptop. Ela nunca aparece em pessoa. No Cap. 3, ela pode ser a ponte para a T.U.R.

### 4.5 Oribela Narciso — a última entrega

**Função:** Fita 02; ficha C-12. **Estado:** dentro da instalação, consciente, à espera.

Oribela é o oposto do Carlito: jovem, barulhenta, apaixonada por fotos, cheia de “ALÔ!” e “TÃO LEGAL!”. Ela entrou na expedição como quem entra numa viagem: mochilinhas arrumadas, diário, câmera, esperança de ver coisas novas. Fez amizade com Jericó — “ele é bem legal. E BONITO TAMBÉM!” — e confiou no Carlito. Ela é a mulher que ele entregou por 45 dias; ela ainda está lá, consciente, chamando por Jericó.

**No Cap. 1:** ela é uma ausência com voz. O jogador encontra o grampo, a fita, a ficha, a câmera dela nos Achados e Perdidos, e a foto dela com Jericó no “Quarto?”. A revelação final é que o Carlito a entregou — e entregou Jericó antes dela. A Fita 02 é a história dela: a alegria que o Carlito perdeu, ainda intacta em alguém que ele destruiu.

**Voz (do seu arquivo):** “ALÔ! Eu tô saindo hoje em expedição! Parece emocionante!!!! Viajar, ver coisas novas, tirar foto de novas coisas... TÃO LEGAL!” — o contraste com o Carlito frio é o motor da Fita 02.

### 4.6 Jericó — o homem que consertou a câmera

**Função:** membro da expedição de Oribela; ficha C-11; o homem que consertou a câmera do Carlito. **Estado:** morto/arquivado; o jogador encontra o recibo, a foto e o diário.

Jericó é o homem gentil que o Carlito escolheu para morrer. Ele consertava câmeras; consertou a do Carlito; era amigo de Oribela — talvez mais do que amigo. Escreveu a “Análise do Exterior”: o “Ele” é agressivo, impulsivo, ritualístico, de poucas palavras; não se deve dialogar com ele. Foi ele quem disse: “Tenham coragem cósmica.” Carlito o entregou porque era gentil; a linha do diário do Carlito é “Ele consertou minha câmera. Por que eu escolhi ele?”.

**No Cap. 1:** o recibo de conserto assinado por Jericó, a foto dele com Oribela e o diário dele no Arquivo. O “Quarto?” tem a bancada de conserto dele; a câmera do Carlito foi consertada ali. O “Ele” usa a morte de Jericó para quebrar o Carlito: “Ele consertou sua câmera. Você escolheu ele.”

**A expedição (do seu arquivo):** Sunny Dantas, Oribela Narciso, Jericó, Dottir Canvas e Kevin Carballo — os cinco do Refúgio Camaleão. **Carlito entregou três:** Jericó, Oribela e **Sunny** **[PROPOSTA]**; Dottir e Kevin morreram no Exterior, e o arquivo não diz que ele os entregou. No relatório de Jericó: no dia 12, Sunny e Oribela estavam fora havia dois dias; no dia 23, só restavam Jericó e Carballo; os corpos foram para as estacas.

**Voz:** cansada, formal, protetora. Ele não é um guerreiro; é um homem que tenta manter o grupo vivo e escrever o que vê. A última linha do diário dele é: “Tenham coragem cósmica. Não sejam o Pietro da história.”

**Nota:** a conexão Jericó ↔ câmera é uma **[PROPOSTA]** baseada no seu arquivo (grupo 9, Carlito: “Ele consertou minha câmera. Por que eu escolhi ele?”); o arquivo não nomeia o consertador. Se você preferir, ele fica sem nome.

### 4.7 Kali Minerva — a sombra da Fita 03

**Função:** Fita 03; o homem que tenta quebrar o ciclo. **Estado:** ele saiu do 4º andar e deixou a câmera no peito gravando; a gravação ainda está sendo escrita. No `LEIA-ME`, ele fala com a Eris; a Fita 03 é a visão dele.

Kali aparece em uma ficha, em uma nota de Roselynne (“Você é incrível, apesar de bêbado”) e em uma linha de Desi (“O Kali é bem inteligente”). Ele é a promessa de que o ciclo pode terminar. No Cap. 1, ele é o autor implícito do `LEIA-ME` (sem assinatura) e o nome que o “Ele” pronuncia com nojo.

---

## 5. Estrutura do capítulo

| Bloco | Locais | Objetivo | Revelação | Duração |
|---|---|---|---|---|
| **Prólogo** | Corredor de Pedra | acordar, ativar a câmera, pegar o mapa, descer | o elevador não é uma saída | 10–15 min |
| **Ato I — O Labirinto** | Labirinto → Escritório | achar o escritório, entender onde está | o Linus sabia; a chave está nos achados e perdidos | 40–60 min |
| **Ato II — O Arquivo** | Achados e Perdidos → Arquivo Morto → Enfermaria → Capela | recuperar a chave, a chave de fenda, o cabo e os fusíveis; decifrar o laptop | Carlito é C-13; ele entregou três pessoas; Oribela é C-12 | 70–100 min |
| **Ato III — A Máquina** | Sala de Máquinas → “Quarto?” → Crisálida | religar o elevador, enfrentar a memória, chegar à crisálida | o “Ele” é o primeiro guia; o Carlito é o próximo | 40–60 min |
| **Epílogo** | Laptop / Fita 02 | o vídeo termina; o desktop volta; a segunda fita aparece | o ciclo continua | 3–5 min |

**Regra de ritmo:** cada sala tem um ciclo **quieto → estranho → errado → corrida → silêncio**. O jogador precisa de silêncio depois de cada susto para o próximo funcionar. O jogo não é um corredor de jumpscares; é uma descida.

---

## 6. Roteiro, cena por cena

### 6.0 CENA 00 — O LABIRINTO / O COMPUTADOR (A MOLDURA)

**Contexto:** esta cena acontece **antes** da tela preta. É a moldura do jogo: a Eris está no Labirinto, encontra o laptop do Kali e abre a Fita 01. A tela preta da seção 6.1 é o conteúdo do arquivo, não o primeiro frame do jogo.

**Sequência v2 (canon do feedback):** o jogo abre no **menu principal** (tela `Title`, fora da ficção), com `NOVO JOGO`, `CONTINUAR`, `OPÇÕES`, `CRÉDITOS` e `SAIR`. `NOVO JOGO` mostra o aviso de conteúdo e leva ao frame 3D; o laptop liga (POST/BIOS/KALI-OS), o login pré-preenchido é `USER: KALI` e falha; a Eris troca para `USER: ERIS`, digita a senha e entra com `BEM-VINDA, ERIS`; só então o `LEIA-ME` abre. O desktop é o menu **in-game**, não o menu principal. A senha `0313` é `[PROPOSTA]`; o nome `KALI-OS` e a falha do `USER: KALI` também são `[PROPOSTA]`; o tempo e o Post-it no bezel são a pista, e a Eris digita sozinha.

**A primeira tela — o menu principal (canon do feedback):** antes da moldura, uma cena 3D do Labirinto com o laptop fechado; título `DREAMMAZE`; lista vertical; sem `FITA 04`, `MORTES` ou `SEED`. “Entre Monstros e Máquinas — As Fitas” é o nome do universo/documento, não do título exibido.

**Duração:** 2–3 min na primeira vez; 20–40 s nas voltas entre as fitas.

**Câmera:** primeira pessoa, sem HUD, sem VHS. A Eris não tem câmera; ela tem uma lanterna fraca e o laptop. A tela é a única luz forte. O jogador controla a Eris: anda, olha, interage, usa o mouse no desktop.

**O cenário:** um canto do Labirinto que não está no mapa. Pedra úmida, canos, uma pilha de caixas, um banco de metal, um laptop aberto em cima de uma caixa, um power bank ligado por um cabo, uma mochila, uma garrafa vazia, um casaco da T.U.R. dobrado no chão. O chão tem uma poça; a luz da tela treme no reflexo. Não há saída visível; há uma porta atrás da Eris, mas ela está fora do círculo de luz.

**O computador (um laptop antigo):** um modelo antigo, com adesivos (T.U.R., uma banda, uma estrela), a tela com um risco no canto, o teclado gasto. A bateria está em **13%**. O wallpaper é uma foto do Kali e da Eris, os dois mais jovens, num corredor de laboratório; ele está rindo; ela está olhando para a câmera. O desktop tem:

- uma pasta `FITAS`, com três arquivos: `FITA_01 — C. PASCOAL`, `FITA_02 — O. NARCISO`, `FITA_03 — K. MINERVA` (este com um ponto vermelho `REC` e o estado `GRAVANDO`);
- um `LEIA-ME.txt`;
- um player de mídia;
- uma pasta `SISTEMA`;
- uma lixeira;
- um botão `DESLIGAR`.

**Depois do login — o `LEIA-ME`:** depois de `BEM-VINDA, ERIS`, o `LEIA-ME.txt` abre em tela cheia (papel dentro do `SubViewport`, não uma janela de 650×570) antes do desktop. O jogador lê; ao fechar, vê os ícones. A nota é a primeira voz do Kali no jogo; não é cutscene, é um arquivo. O texto abaixo é verbatim e termina em “Se der bosta então você vai ver o porquê.” — **sem “— Kali”**.

> Eris,
>
> Só você teria o acesso pra ler isso então... Você estar aqui e ler isso é porque deu muita merda, não é? Não vou me precipitar e pensar que você veio parar aqui. Então vou ser rápido.
>
> Basicamente, eu achei duas fitas aqui. Uma do Carlito e uma da Oribela. Não sei se você já sabe sobre mas Carlito era uma pessoa que eu achei uns vídeos a um tempo atrás. Tava tudo no server da base. Os da Oribela também. Provavelmente se você já saiu você já leu mas ok ta bom. Enfim, tem fitas.
>
> Eu vou sair do 4 andar e tentar concluir uma teoria minha. Vou deixar uma câmera no peito gravando minha visão e deixar aqui a gravação. Se der bosta então você vai ver o porquê.

**A revelação da moldura:** o `LEIA-ME` chama a Eris pelo nome e explica o que o Kali deixou: duas fitas achadas (Carlito e Oribela) e a gravação da própria visão. O arquivo `FITA_03` está `GRAVANDO` — o Kali saiu do 4º andar para testar uma teoria e deixou a câmera no peito; a gravação ainda está sendo escrita. A Eris não pode abrir a Fita 03 enquanto o arquivo não fecha; é a fita que ela vai ver no Cap. 3. O laptop está no **4º andar** do Labirinto. O “Ele” está fora do círculo de luz.

**O detalhe do arquivo:** a cada 3–5 s, o tamanho de `FITA_03` aumenta alguns KB; o ponto `REC` pisca; a bateria cai. Se o jogador clicar, o player responde: “O arquivo está em uso. Não é possível reproduzir enquanto a gravação não terminar.” O jogo não explica se o Kali ainda está vivo; a Eris também não.

**[PROPOSTA] A regra da moldura — “não olhe para trás”:** o laptop é a única luz. Se o jogador vira a câmera para trás (para a porta, para o escuro), a silhueta do “Ele” avança um passo; se ele volta a olhar para a tela, ela recua. O jogador não pode ficar olhando para o escuro; ele precisa olhar para o laptop. É o inverso da regra das fitas: lá, não se olha para o “Ele”; aqui, não se deixa de olhar para a tela. A bateria cai enquanto a tela está ligada; fechar a tampa durante a moldura pausa o jogo, mas a silhueta se aproxima; fechar o laptop no desktop, depois da Fita 01, volta ao Title. O jogador escolhe entre ver e ser visto. **Regra [PROPOSTA], não canon fechado; se cortada, o Frame continua com a silhueta ambiental.**

**A abertura da Fita 01:** o jogador clica no arquivo. O player de mídia abre; a tela do laptop ocupa o quadro; o som do laptop (fan, HDD) some; entra o chiado da fita. A tela fica preta. A Voz começa. **Aqui começa a seção 6.1.** O jogador não está mais controlando a Eris; está dentro da gravação.

**O retorno:** quando a Fita 01 termina (seção 6.11), o player fecha; a tela volta ao desktop. A Eris está no mesmo lugar; a bateria caiu; a silhueta está mais perto; o arquivo `FITA_02` está disponível; o `FITA_03` continua `GRAVANDO`. O jogador pode abrir a Fita 02 (se o capítulo 2 existir) ou fechar o laptop. Se fechar, a tela apaga; o Labirinto fica escuro; o som de passos; o jogo volta ao desktop (menu in-game) ou, ao fechar o laptop, ao Title.

**O que a moldura NÃO explica:** por que o laptop está no 4º andar; qual é a teoria do Kali; se a gravação da Fita 03 ainda está acontecendo; o que é o “Ele” fora das fitas. Essas perguntas são o motor do jogo inteiro. O Capítulo 1 só planta a primeira: a Eris encontrou o computador do homem que procura, e o computador tem uma fita com o nome dele.

---

### 6.1 PRÓLOGO — A TELA PRETA (DENTRO DA FITA 01)

**Contexto:** este é o conteúdo de `FITA_01`, aberto no player do laptop. A Eris está assistindo; o jogador está dentro da gravação. A tela preta é o primeiro frame do arquivo, não o primeiro frame do jogo.

**Tela:** preta. Nenhum HUD. Nenhum VHS. Nenhuma câmera. Apenas texto no centro, com uma fonte de máquina de escrever (Special Elite) e o som de fala tipo Undertale: blips curtos, graves, um por sílaba, levemente dessincronizados.

**Regra de cor:** a fala da Voz Misteriosa é **vermelha** (`#B3261E`). O texto do Carlito, quando existir, é **branco-osso** (`#D8D1BC`). A Voz nunca usa itálico; ela não é humana o suficiente para isso.

**Ritmo:** cada linha aparece com typewriter (`visible_ratio`), fica 1,5–2,5 s, e só então a próxima entra. O jogador pode apertar `ESPAÇO` para acelerar; segurar `ESPAÇO` pula a cena inteira. A cena tem 45–70 s.

> **VOZ MISTERIOSA:** Não olhe. Prossiga.
>
> *(silêncio; a tela continua preta)*
>
> **VOZ MISTERIOSA:** Você trilhou um caminho cosmicamente perfeito.
>
> **VOZ MISTERIOSA:** As pessoas que você sacrificou foram de grande ajuda.
>
> **VOZ MISTERIOSA:** Mas creio que você guarda certo remorso, não é?
>
> *(silêncio)*
>
> **VOZ MISTERIOSA:** Pensei que teria algo a dizer dessa vez.
>
> *(silêncio)*
>
> **VOZ MISTERIOSA:** Não há nada atrás de você. Prossiga.
>
> *(silêncio)*
>
> **VOZ MISTERIOSA:** Você serviu um bom trabalho.
>
> **VOZ MISTERIOSA:** Seu fim servindo a um grande propósito será de grande ajuda.
>
> **VOZ MISTERIOSA:** Obrigado pelo seu trabalho, Carlito.
>
> **VOZ MISTERIOSA:** Nos vemos em sua crisálida.

**Nota de escrita:** “Você serviu um bom trabalho” está no original e fica. A sintaxe errada é caracterização: o “Ele” aprendeu português lendo relatórios e nunca ouviu alguém falar com ele. Não corrigir.

**Transição:** a última linha fica na tela por 3 s. O preto começa a dissolver, não com fade limpo, mas com um **blur de olho abrindo**: a imagem entra fora de foco, com aberração cromática, e vai nítida. O som é um zumbido de ouvido (tinnitus) que vai sumindo.

### 6.2 CENA 01 — O CORREDOR DE PEDRA

**Objetivo:** ensinar a andar, olhar, interagir, usar a câmera e o mapa.

**Câmera:** o jogador está deitado no chão, olhando para o teto. A cabeça sobe devagar (3–4 s), o corpo se levanta com uma animação de primeira pessoa: mãos no chão, joelhos, impulso, respiração. O movimento é realista, mas não é uma cutscene de terceira pessoa — o jogador **é** o Carlito. A câmera ainda não tem VHS, HUD nem overlay.

**A câmera:** no canto inferior direito, o corpo de uma filmadora antiga entra em quadro. Carlito a ergue até o rosto; o som é um clique mecânico, um whirr e um estalo de fita. A tela pisca; o VHS liga; o HUD aparece: `● REC`, `SP 0:00:00:00`, `BAT ██████░░░░`, a data. A partir daqui, o jogo é visto pela lente.

**O gesto do Carlito:** antes de andar, Carlito limpa a lente com a manga, confere o encaixe da fita e murmura: “Ainda funciona, velha.” É a primeira vez que o jogador ouve a voz dele — rouca, calorosa, de quem fuma desde os vinte. A forma alegre está ali. Quando ele olha para o corredor, a voz cai: “...Ótimo.” O lugar já começou a apagar o resto.

**O corredor:** pedra úmida, blocos irregulares, poças finas, poeira no ar. A iluminação é escassa: uma lâmpada industrial no fim, balançando, com um zumbido elétrico. A câmera tem night vision (`F`), mas a bateria é limitada. O corredor tem uma curva; atrás do jogador, escuridão total. Não há nada atrás — mas o som de passos existe.

**O elevador:** no fim, uma porta de elevador de aço, com um painel sem botão. A luz da lâmpada aponta para ela. Ao interagir: “Não responde.” O jogador pode tentar duas ou três vezes; o painel está morto. O elevador não é uma saída; é uma promessa.

**O mapa:** na parede ao lado, um mapa impresso, protegido por um acrílico sujo. Ao interagir: `[E] RETIRAR MAPA`. Quando o jogador pega o mapa, a câmera é **levada** (não é o jogador que anda): um movimento suave de steadicam até o elevador, que abre com um chiar de metal. O Carlito entra. As portas fecham. O elevador desce. A luz do painel acende: `-3`. Fade out.

**O comentário do Carlito (scripted, ao pegar o mapa):** “Mapa de arquivo. Escala de merda, mas dá pra ler. Iluminação péssima. O grão vai ficar ótimo.” — ele ri; o riso não chega aos olhos. É o Carlito de antes tentando.

**Tutorial diegético:**
- `WASD` — andar.
- `Mouse` — olhar.
- `E` — interagir.
- `F` — câmera / night vision.
- `M` — mapa (depois de pegar).
- `Shift` — correr (o som atrai).
- `Ctrl` — agachar (mais silencioso).
- `Tab` — inventário.
- `Esc` — pausa.

**Nota:** o jogador não pode correr no corredor inicial? Pode, mas o corredor é curto e o som dos passos é alto; é a primeira lição de que barulho importa.

### 6.3 CENA 02 — O LABIRINTO

**Transição:** fade in. O elevador chegou. As portas abrem. O jogador sai para um corredor de concreto, mais largo, com canos no teto e luzes fluorescentes intermitentes. Atrás dele, o elevador.

**A porta que some:** o jogador anda alguns passos. Se a câmera **não** estiver virada para a porta do elevador, a porta desaparece — sem som, sem efeito, como se nunca tivesse existido. Se o jogador estiver olhando, a porta continua lá até ele virar. Quando ele virar de novo, é parede. **Autosave** dispara nesse momento: `SALVANDO...` no canto, um ícone de fita, 1 s. O jogo não diz “você não pode voltar”; o jogador descobre.

**O labirinto:** plantas baixas de concreto, salas de arquivo, corredores que dobram, portas emperradas, escadas curtas, poças, papéis no chão, uma cadeira caída, um carrinho de arquivo. O mapa marca o **Escritório** com um retângulo e uma seta. A missão aparece no canto: `VÁ PARA O ESCRITÓRIO`.

**Eventos de terror leves (roteiro de 8–10 min):**

1. **Passos atrás.** O jogador anda 10 passos; um som de passo duplo atrás. Se ele parar, o som para. Se ele virar, não há nada. Se ele continuar, o som volta, mais perto.
2. **Respiração.** Num corredor estreito, a respiração fica audível, ofegante, como se alguém estivesse com o rosto colado na nuca. A câmera embaça de leve. Quando o jogador vira, o corredor está vazio; a respiração some.
3. **A cadeira.** Uma cadeira de escritório gira sozinha no fim de um corredor, devagar. Quando a câmera se aproxima, ela para. Quando ele se afasta, ela gira de novo.
4. **O rádio.** Um rádio de mesa liga sozinho, chiando. Uma voz muito baixa diz “...não olhe...”. O rádio desliga. O jogador pode levar o rádio? Não; é um objeto de cenário.
5. **O vulto.** No fim de um corredor, uma silhueta alta, fina, imóvel. Se o jogador levantar a câmera e filmar, a silhueta recua e some. Se ele olhar a olho nu por mais de 2 s, a silhueta avança um passo. **Primeira lição do “não olhe”.**
6. **O mapa muda.** Se o jogador abrir o mapa depois do vulto, há um cômodo que não estava lá: um retângulo pequeno, escrito a giz de cera: `QUARTO?`. O mapa não explica; ele só mostra.

**A primeira cisão (scripted):** no meio do labirinto, a voz do Carlito muda de repente. Fica mais alta, mais leve, animada: “Pessoal, olha essa luz. Isso aqui vai ficar incrível no vídeo. Vamos filmar?” A câmera sobe sozinha; o jogador perde o controle por 2 s. Então a voz cai, grave, fria: “...Não. Continua andando.” O jogador ouve as duas vozes na mesma garganta. A primeira é a forma alegre; a segunda é o que sobrou. O “Ele” assiste. [PROPOSTA]

**A primeira aparição do “Ele”:** não é um jumpscare. É uma voz. Quando o jogador chega perto do escritório, a Voz fala, próxima, no ouvido:

> **VOZ MISTERIOSA:** Não olhe. Prossiga.

Mas antes, por um segundo, a voz é outra:

> **VOZ (alegre, leve, a voz do Carlito de antes):** Carlito! Vem cá. Trouxe a câmera?

O Carlito frio não responde. A Voz volta ao normal: “Não olhe. Prossiga.”

Se o jogador olhar para trás com os próprios olhos, o “Ele” está lá, a 8 m, imóvel. Se ele levantar a câmera, o “Ele” recua. Se ele continuar andando sem olhar, o “Ele” não o segue. A porta do escritório está a 10 m. A escolha é do jogador.

**A porta do escritório:** uma porta de madeira com um vidro fosco, luz acesa atrás. Ao interagir: fade rápido (0,15 s) para preto e fade in na sala. O jogo carrega a sala; o som do corredor corta; entra o zumbido de uma lâmpada e o som de um relógio.

### 6.4 CENA 03 — O ESCRITÓRIO DO DR. LINUS

**A sala:** um escritório de cientista dos anos 80/90 que nunca saiu do lugar. Sofá de couro rachado no canto, uma estante com pastas, um quadro de cortiça com fotos, uma mesa de madeira no centro, um laptop antigo, um telefone de discar, uma luminária de braço, um armário de metal baixo perto da mesa, uma janela falsa com uma persiana fechada (atrás dela, concreto). Cheiro de papel molhado e café velho. O selo de Agaleon está na porta, gravado em latão: um olho fechado dentro de um triângulo.

**O bilhete:** em cima da mesa, uma folha amassada. Ao interagir, o jogo abre a leitura em papel (não um painel de website): a folha ocupa a tela, com textura de papel, dobras, uma mancha de café, e o texto em Special Elite. O texto é **exatamente** o do seu documento:

> **Sr. Linus**
>
> Encontrei a chave do seu armário nos corredores. Creio que tenha caído de seu jaleco. Irei levá-la a sala de achados e perdidos, pois não é seguro deixar ela apenas em sua sala.
>
> Encarecidamente, Glados Voltorn

**Quando o jogador fecha o bilhete**, a missão muda: `VÁ ATÉ OS ACHADOS E PERDIDOS`. Um som de rádio confirma. O jogador pode ficar na sala o quanto quiser; é uma sala segura. O “Ele” não entra.

**O laptop:** sobre a mesa, um laptop ligado, com a tela de login do Windows (aparência de Windows 7/XP, mas com o logotipo da T.U.R. no canto). Ao interagir, o jogador senta; a câmera vai para a tela; o HUD da câmera some; o mundo pausa. A tela tem dois campos: `Usuário` e `Senha`, e um botão `Entrar`. O jogador pode digitar de verdade.

- **Usuário:** `linus` (placa na mesa: `L. LYNNUS`; adesivo no monitor; cartão de identificação ao lado do teclado).
- **Senha:** `PIEDADE2004` — **não está escrita em lugar nenhum**. O jogador precisa decifrar a nota amarela.
- **A nota amarela:** sobre a mesa, uma nota com `POEOERR` e, a lápis, “chave — a primeira palavra da oração”. É a cifra.
- **A chave:** `AGALEON` — a primeira palavra da oração, no missal da Capela.
- **O método:** a tabela de Vigenère no livro de criptografia do Arquivo.
- **O ano:** `2004` na foto do peixe (“Piedade — 1998–2004”).
- **A conta:** `POEOERR` com a chave `AGALEON` → `PIEDADE`; `PIEDADE` + `2004` = `PIEDADE2004`.
- **Anti-brute-force:** campo de texto, 11 caracteres, sem feedback parcial; 3 erros = 30 s de bloqueio e o “Ele” se aproxima; não há dica.
- **Recompensa:** `CHRYSALIS_PROTOCOL.txt`, `SUBJECTS.csv`, `FITA_01.log`, `CARTA_GLADOS.txt`, `FE-009.txt`, o **diagrama das válvulas** (necessário para a Sala de Máquinas) e o documento “Piedade”.
- **Se o jogador não quiser decifrar:** pode seguir; o diagrama das válvulas também está gravado no painel da Sala de Máquinas, mas apagado. Sem o diagrama, o jogador pode tentar as válvulas no escuro; o erro causa perseguição.

**O desktop (lore opcional, 5–8 min):**
- `CHRYSALIS_PROTOCOL.txt` — o programa; a palavra “crisálida”; a frase “o corpo que entra não sai”.
- `SUBJECTS.csv` — C-01 a C-13; C-13 = `PASCOAL, CARLITO`; C-12 = `NARCISO, ORIBELA`.
- `FITA_01.log` — o registro de entrada do Carlito; a data; “memória recente: 87%”; “remorso: sim”.
- `CARTA_GLADOS.txt` — uma versão mais longa do bilhete, com a frase “não confie no que ele lembra”.
- `FE-009.txt` — uma ficha redigida; só o código e a palavra “sobrevivente”; **não** explicar.
- `LIXEIRA` — um arquivo chamado `nao_abra.txt`; se abrir, a tela pisca e o jogo volta ao desktop. Um susto pequeno, sem consequência. (IMSCARED vibe.)

**O armário:** um armário de metal baixo, com uma fechadura simples. Ao interagir: “Trancado. A chave não está aqui.” O bilhete da Glados diz que a chave foi para os Achados; o caderno dos Achados corrige: foi transferida para o **Arquivo, caixa 13**. O jogador precisa do Arquivo e da **chave de fenda da gaveta dos Achados** para abrir a caixa. Quando ele voltar com a chave, o armário abre e revela:
- um **fusível de porcelana** (item de puzzle da Sala de Máquinas);
- uma **foto Polaroid** do Carlito com cinco pessoas — Sunny, Oribela, Jericó, Dottir e Kevin —; a Oribela está no canto, sorrindo; atrás, escrito “A ÚLTIMA — ANTES”;
- uma **fita VHS** sem etiqueta; se o jogador levar ao Arquivo, ela toca a voz da Oribela: “Carlito, eu confiei em você.” (a fita é a semente da Fita 02).

**A partitura:** na estante, uma folha de música com as **três primeiras notas** da lullaby (`3-1-4`) e a anotação “para a caixa”. As **duas últimas** (`2-5`) estão no móbile da Enfermaria. Sem a folha, o jogador pode tentar a melodia no escuro; a caixa não dá dica.

**O cartão de hino:** na estante, um cartão de oração com a ordem das velas: `AGALEON → PIEDADE → PERDIÇÃO`; é a pista do puzzle da Capela.

**O telefone:** um telefone de discar, preto. Se o jogador interagir, ele pode discar. Os números úteis:
- `1313` — uma gravação da Glados: “Sr. Pascoal. A senhora Voltorn não está. Ela deixou um recado: a chave está onde as coisas perdidas vão. E não confie no que você lembra.”
- `0` — a operadora: “Não há linha externa. Não há externo.” (a voz é a do “Ele”, mas o jogador pode não reconhecer).
- Qualquer outro número — chiado; uma respiração; o telefone desliga.
- Em um momento scriptado (depois de o jogador pegar a chave), o telefone toca. Se ele atender, o “Ele” fala: “Não olhe. Prossiga.” Se ele não atender, o telefone toca até parar; a luz da sala pisca.

**O quadro de cortiça:** fotos da equipe, um mapa da estação, um recorte de jornal sobre “desaparecimentos no subsolo”, uma foto do Linus com um peixe dourado em um aquário. No verso da foto do peixe: “Piedade — 1998–2004”. É a pista do ano da senha. Ao lado, um calendário de 5913 com **12/07** circulado a caneta e a anotação “entrega”; é a pista do `0712`. O jogador pode examinar; a câmera dá zoom; a foto e o calendário são legíveis.

**Saída:** a porta do escritório. Ao sair, o corredor está mais escuro; uma luz que estava acesa apagou. O mapa atualiza: `ACHADOS E PERDIDOS` marcado. A missão: `VÁ ATÉ OS ACHADOS E PERDIDOS`.

### 6.5 CENA 04 — ACHADOS E PERDIDOS

**A sala:** um depósito comprido, com prateleiras de metal até o teto, caixas de papelão, malas, roupas penduradas em araras, uma mesa de atendimento com um caderno, um biombo, um balcão com um sino. No fundo, uma porta para o Arquivo. A luz é uma única lâmpada industrial, com metade dos reatores queimados. O chão é de ladrilho velho; cada passo ecoa.

**O que o jogador vê:** centenas de objetos de pessoas que entraram e não saíram. Óculos, relógios, carteiras, sapatos, um urso de pelúcia, uma aliança, um aparelho de barbear, um vidro de remédio, uma prótese dentária. Cada objeto tem uma etiqueta com um nome e um número. O jogo não comenta; a câmera mostra.

**O puzzle da gaveta:**
- O balcão tem um **caderno de registro** com as etiquetas dos sujeitos; as datas estão borradas. A única data legível está no **calendário do Escritório**: **12/07** circulado.
- A gaveta de metal tem a etiqueta `VOLTORN, G.` (sem número), um adesivo `MMDD` e um **cadeado de 4 dígitos**.
- O código é `0712` — 12 de julho. O calendário do Escritório está em `DD/MM`; a gaveta pede `MMDD`. O jogador precisa **inverter**: 12/07 → 0712. Se não viu o calendário, pode voltar (a porta do Escritório continua aberta).
- 3 erros = 60 s de bloqueio e o “Ele” se aproxima; sem dica.
- Dentro: **não** está a chave. Está um **caderno de transferências**: “Chave do armário do Dr. Linus — recebida em 12/07; transferida para o Arquivo Morto, caixa 13. A porta do Arquivo abre com a terceira palavra da oração de Agaleon.” Também: o **grampo de cabelo** da Oribela e a **fita VHS** `FITA 02 — O. NARCISO — NÃO REPRODUZIR`.
- O jogador entende: a chave está no Arquivo; a palavra está no caderno dos Achados. O caminho é Achados → Arquivo → Enfermaria → Capela.

**A primeira perseguição:**
- Quando o jogador pega o **caderno de transferências**, o sino do balcão toca sozinho. A luz pisca. O “Ele” está na porta de entrada, a 12 m, imóvel.
- A Voz: “Não olhe. Prossiga.”
- O jogador precisa atravessar a sala até a **porta da Capela** (a única com o selo de Agaleon) ou até o corredor. O “Ele” avança quando o jogador olha a olho nu; recua quando o jogador filma. A sala tem corredores de prateleiras para se esconder; o jogador pode agachar, andar devagar, derrubar uma caixa para distrair.
- A porta do Arquivo está trancada; o jogador ainda não tem a palavra. A Voz: “Ainda não. A palavra está na capela.”
- O “Ele” para a 3 m da porta da Capela e não atravessa o selo. A Voz: “Ele não gosta de capelas. Ele gosta de pessoas.”

**A porta do Arquivo:** uma fechadura de **letras**, oito discos. O jogador digita `PERDICAO` — a terceira palavra da oração. A pista está no **missal da Capela**: “Agaleon, que sela o ninho; Piedade, que fecha os olhos; Perdição, que abre a boca.” O jogador precisa ir à Capela, ler o missal e voltar. 3 erros = o “Ele” se aproxima; a porta abre com um clique hidráulico.

**Saída:** a porta da Capela, no corredor; a missão: `VÁ ATÉ A CAPELA`.

### 6.6 CENA 05 — O ARQUIVO MORTO

**Nota de ordem:** o jogador pode visitar a **Capela** antes do Arquivo; a porta do Arquivo só abre com `PERDICAO`, que ele aprende no missal. A cena 6.7 (Capela) pode acontecer antes desta.

**A sala:** um arquivo morto vertical, com corredores de estantes compactas, gavetas de fichas, caixas de documentos, uma mesa de leitura, um projetor de microfilme, um **tocador de fitas VHS** e uma TV de tubo. A luz é fluorescente, mas uma fileira está queimada; o resto pisca. O ar é seco; o som é de zumbido e de papel.

**O que o jogador aprende (sem exposição):**
- O **Protocolo Crisálida** não é uma cura. É uma substituição: o corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou. O objetivo era preservar pessoas com habilidades raras; o resultado foi uma fábrica de “herdeiros”.
- Os **13 sujeitos**: C-02 a C-12 são “vasos”; C-13 é o “guia”. C-01 é o primeiro guia — o “Ele” — e não está mais no arquivo. O guia traz as pessoas; os vasos são o material. A crisálida precisa de um guia que se entregue por vontade própria — um guia que morra à força não serve.
- **Carlito é C-13.** Ele não é um prisioneiro; ele é um funcionário. Ele recebeu 45 dias por cabeça — **135 no total** (três pessoas).
- **Oribela é C-12.** Ela foi a última entrega. Ela está viva o suficiente para ser a Fita 02.
- **O “Ele” é C-01.** **[PROPOSTA]** O primeiro guia. O primeiro que se entregou. O primeiro Curador. O arquivo tem uma foto dele: um homem alto, de costas, com um casaco da T.U.R.; o rosto foi riscado com caneta.
- **O ciclo:** cada crisálida produz um novo Curador; o Curador precisa de um novo guia; o guia precisa de novas pessoas. A T.U.R. chama isso de “expedição”. A Glados chama de “protocolo”. O “Ele” chama de “trabalho”.

**Os documentos:**
- **Ficha C-13:** “Nome: Carlito Pascoal. Idade: 34. Função: guia. Estado: cooperativo. Memória recente: 87% intacta. Observação: ele não se lembra de Oribela nem de Jericó. Manter assim. A forma alegre ainda tenta; sedar se necessário.”
- **Ficha C-12:** “Nome: Oribela Narciso. Idade: 29. Função: Estudante. Classificação: vaso. Estado: estável. Observação: ela ainda chama por Jericó. Não deixar os dois no mesmo corredor.”
- **Log do Linus 1:** “A crisálida não preserva. Ela substitui. O corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou. Eu escrevi isso no relatório e ninguém leu.”
- **Log do Linus 2:** “C-13 não é um paciente. É um guia. Ele traz os outros. O problema é que ele ainda acredita que está salvando alguém.”
- **Log do Linus 3:** “Se você está lendo isso, não olhe para ele. Ele aprende pelo olhar. A câmera é uma testemunha; enquanto ela grava, ele não pode tomar tudo. Não sei por quê. Talvez ele goste de ser visto.”
- **Memorando da T.U.R.:** “EXPEDIÇÃO DE RECUPERAÇÃO. Objetivo: reconhecimento do Nível -3. Não há sobreviventes previstos. O guia C. Pascoal está autorizado a recrutar até cinco voluntários. Pagamento: 45 dias.”
- **Oração de Agaleon:** “Agaleon, que sela o ninho; Piedade, que fecha os olhos; Perdição, que abre a boca. Que o que está dentro não saia; que o que está fora não entre; que a crisálida se lembre de nós.”
- **Livro de criptografia:** um manual de campo com a **tabela de Vigenère** e um exemplo; na capa, “para o Dr. Linus”. É a ferramenta para decifrar a nota `POEOERR` do Escritório. O jogador pode copiar a tabela ou usar a cabeça.

**O tocador de fitas:**
- O jogador pode inserir a fita `FITA 01 — C. PASCOAL` (que está na mesa) e ouvir a própria voz do Carlito, gravada antes da entrada: “Se alguém achar isso, eu não sou o herói. Eu só estou tentando sair. A Oribela não sabia. Eu sabia.”
- A fita `FITA 02 — O. NARCISO` (se o jogador a pegou nos Achados e Perdidos) toca uma gravação da Oribela: “Carlito, eu confiei em você. Se você está ouvindo isso, não venha atrás de mim. Termine o que você começou.”
- A fita `FITA 03` está vazia; a etiqueta diz `K. MINERVA — NÃO GRAVAR`. Se o jogador inserir, a TV mostra estática e uma voz diz: “Ainda não. Ele ainda não chegou.” (a gravação do Kali é o próximo jogo).

**A caixa 13:** uma caixa de metal no fundo, etiqueta `13`, selada com um selo de cera de Agaleon. O jogador não pode abrir com as mãos; precisa da **chave de fenda** da Capela. Dentro: a **chave do armário do Dr. Linus**, o **fusível 3** e o **recibo de Jericó**. Se o jogador não fez a Capela, a caixa fica selada; ele precisa voltar. Se tentar forçar, o selo racha, mas a caixa não abre; a Voz: “A chave não é sua.”

**Saída:** uma porta lateral para a **Capela**. O mapa atualiza. A missão: `VOLTE AO ESCRITÓRIO`. O jogador precisa abrir o armário e decifrar o laptop; depois, a Enfermaria.

### 6.7 CENA 06 — A CAPELA DE AGALEON

**Nota de ordem:** esta cena pode acontecer **antes** do Arquivo; o jogador precisa dela para a chave de fenda e para `PERDICAO`.

**A sala:** uma capela pequena, escavada na rocha, com paredes de azulejo branco e veios de ouro doente. Bancos de madeira, um altar de pedra, uma estátua de Agaleon — um homem de olhos fechados, mãos sobre o peito, segurando um triângulo. O teto é alto; a luz entra por uma claraboia falsa, pintada. O som é de eco e de água pingando. O selo de Agaleon está na porta: o “Ele” não entra.

**O que o jogador vê:**
- Um mural na parede lateral: Agaleon selando um ninho com “As Paredes”; abaixo, a Piedade fechando os olhos de uma criança; abaixo, a Perdição abrindo a boca. A pintura é antiga, mas o ouro ainda brilha.
- Um **missal** aberto no altar, com a oração completa: “Agaleon, que sela o ninho; Piedade, que fecha os olhos; Perdição, que abre a boca.” A terceira palavra, `PERDICAO`, é a senha da porta do Arquivo. O missal traz a oração e a palavra; a **ordem das velas** está no cartão de hino do Escritório. O jogador pode ler; a câmera dá zoom.
- Um confessionário de madeira, com uma cortina rasgada. Dentro, um **cabo de válvula** (item de puzzle) e uma **nota do Linus**: “Eu não sou religioso. Mas essa capela é o único lugar onde ele não entra. Se você chegou até aqui, pegue o cabo. A máquina precisa dele. E não confie na Piedade.”
- Velas votivas em um suporte de metal, com etiquetas: `AGALEON`, `PIEDADE`, `PERDIÇÃO`. O puzzle: acender as velas na ordem da oração (Agaleon → Piedade → Perdição). Se o jogador acender na ordem errada, as velas apagam e um som de coro invertido toca; nada mata, mas o “Ele” aparece na porta (ele não entra; ele espera).
- O sino: se o jogador tocar, o som ecoa por toda a estação; o “Ele” recua por 30 s. É um item de “distração” reutilizável? Não; o sino só toca uma vez (a corda quebra). O jogador pode usar para atravessar a próxima sala.
- A **Piedade**: uma estátua menor, de uma mulher com os olhos fechados, segurando uma criança. A criança não tem rosto. Se o jogador examinar, a câmera mostra que a criança está **respirando**. Um susto pequeno; a estátua é oca; há um bilhete dentro: “A Piedade não salva. Ela adia.”

**O puzzle das velas:**
- O jogador tem um isqueiro (item inicial, ou encontra no altar).
- As velas têm etiquetas; a ordem está no **cartão de hino do Escritório** e no mural. O missal dá a palavra `PERDICAO`, não a ordem. Se o jogador não leu o cartão, pode voltar.
- Acender na ordem certa abre o compartimento do altar: a **chave de fenda** (para o selo da caixa 13 e para o painel da Sala de Máquinas).
- Acender na ordem errada: as velas apagam; o “Ele” aparece na porta; o jogador precisa sair da capela e voltar. Sem morte; o terror é a espera.

**Saída:** a porta da capela dá para o corredor; o jogador volta aos Achados e Perdidos e usa `PERDICAO` na porta do Arquivo. A missão: `ABRA O ARQUIVO`.

### 6.8 CENA 07 — A ENFERMARIA / BERÇÁRIO

**A sala:** um corredor de hospital com azulejo verde-claro, camas de ferro, biombos, um posto de enfermagem, um berçário com berços de metal e um móbile de papel. As luzes são fluorescentes; uma delas pisca em um ritmo quase musical. O chão é pegajoso. Há brinquedos no chão, um cavalo de balanço, uma caixa de música.

**O que o jogador vê:**
- As camas têm nomes; algumas têm marcas de unhas nas grades; uma tem um urso de pelúcia com uma etiqueta `C-09`.
- O berçário tem **13 berços**. Doze estão vazios; o décimo terceiro tem um **feto de musgo** (não gráfico; uma forma escura, enrolada, do tamanho de uma criança). O jogador não pode interagir; a câmera só mostra. O “Ele” está ali, do outro lado do vidro, imóvel.
- A **caixa de música** tem **cinco teclas** de metal, numeradas de 1 a 5. O móbile do berçário toca as **duas últimas notas** da lullaby (`2-5`); as **três primeiras** (`3-1-4`) estão na partitura do Escritório. O jogador precisa tocar `3-1-4-2-5`. Errar trava a caixa por 10 s e faz a luz piscar; não há dica na caixa. Quando a melodia está certa, a caixa abre: um **fusível** e uma **fita cassete** com a voz da Oribela: “Eles não são crianças. Eles são o que sobra depois que a crisálida termina.”
- O **posto de enfermagem** tem um quadro de medicação com os nomes dos 13; C-13 está riscado; C-12 tem uma flor desenhada ao lado.
- Uma **porta de observação** com vidro escuro; atrás, uma sala cirúrgica; uma mesa; uma luz; manchas. O jogador pode entrar? Não; a porta está selada. O “Ele” aparece atrás do vidro quando o jogador olha; se ele filmar, o “Ele” some.
- **Os três fusíveis:** o fusível 1 está no armário do Escritório; o 2, na caixa de música; o 3, na caixa 13 do Arquivo. A Sala de Máquinas precisa dos três. Se o jogador chegou sem um, o painel mostra o slot vazio; ele precisa voltar.

**O set piece “não olhe”:**
- Quando o jogador pega o fusível, as luzes apagam. A única luz é a câmera (night vision). O “Ele” está no fim do corredor, a 10 m.
- A Voz: “Não olhe. Prossiga.”
- O jogador precisa atravessar o corredor até a porta da Sala de Máquinas. O “Ele” avança se o jogador olhar a olho nu; recua se filmar. A bateria está baixa (a sala drena); o jogador precisa escolher quando filmar.
- Se o jogador chegar à porta, o “Ele” para. A Voz: “Bom. Você aprendeu.”
- Se o jogador olhar demais, o “Ele” pega; a tela vai a estática; reload.

**Saída:** a porta da **Sala de Máquinas**. A missão: `RESTAURE A ENERGIA`.

### 6.9 CENA 08 — A SALA DE MÁQUINAS

**A sala:** o coração da estação. Caldeiras, pistões, canos, vapor, válvulas, um gerador, um painel elétrico, uma passarela de metal, um fosso. O som é ensurdecedor: vapor, metal, água. A luz é vermelha de emergência, com lâmpadas de sódio. O chão vibra.

**O puzzle:**
- O painel tem **três slots de fusível** e um **diagrama apagado**. O jogador precisa dos três fusíveis (Escritório, Arquivo, Enfermaria); se faltar um, o slot fica vazio e o painel não liga.
- O diagrama legível está no **laptop** (Escritório); sem ele, o jogador pode ler os **manômetros** da sala: `A=2`, `B=3`, `C=1`. A ordem é do menor para o maior: `C → A → B`.
- O cabo de válvula (Capela) é necessário para a válvula principal. Sem ele, a válvula não gira.
- O jogador precisa **fechar a válvula de vapor** antes de inserir o terceiro fusível; se não fechar, o vapor queima a mão e o “Ele” entra; não há perda de item, mas há perseguição.
- O jogador gira `C` (vermelho) → `A` (azul) → `B` (amarelo); o vapor para; o gerador liga; as luzes voltam; o elevador de carga abre. Errar a ordem = vapor e perseguição; ele pode tentar de novo.
- O **elevador de carga** é a saída para o “Quarto?”. Ele é pequeno, de grade, e desce por um poço escuro. O jogador entra; o elevador desce; fade.

**A perseguição:**
- Quando o gerador liga, o “Ele” entra na sala. O barulho da máquina mascara os passos; o jogador precisa se esconder atrás das caldeiras, agachar, andar nas passarelas. O “Ele” não corre; ele **aparece** nos lugares onde o jogador não está olhando. Se o jogador filmar, ele recua; se olhar, avança.
- O objetivo é chegar ao elevador de carga. A sala tem três esconderijos (atrás da caldeira, embaixo da passarela, no armário de ferramentas). O jogador pode usar o vapor para bloquear a visão.
- Se o “Ele” pegar: estática; reload no início da sala. O jogo não pune com perda de itens.

**A Voz:** durante a perseguição, o “Ele” fala com a voz do Carlito: “Você não precisa correr. Você só precisa parar de olhar.” (o jogador percebe que é a própria voz; é o primeiro sinal de que o “Ele” está usando a voz dele).

### 6.10 CENA 09 — O “QUARTO?”

**A transição:** o elevador de carga desce; as portas abrem; o jogador sai em um corredor **doméstico** que não é uma casa de criança: papel de parede florido, carpete bege, uma porta de madeira com pomo de latão. O ar cheira a **químico de revelação e filme velho**, não a bolo. O corredor é limpo demais. Não tem poeira. Não tem móveis. A madeira é oca.

**A casa sem escadas:** o corredor termina em uma escada que sobe para lugar nenhum — degraus que terminam no teto, sem segundo andar. É a casa do diário do Carlito: “A casa é limpa. Não tem poeira. Não tem móveis. A madeira é oca mas não há nada abaixo. Nem aos lados. Nem acima. Quanto mais eu subo as escadas na casa sem escadas, mais eu me perco na imensidão de nada que há por aqui.” O jogador pode subir; a escada não leva a nada. O “Ele” está em algum lugar acima.

**O estúdio:** o cômodo é o antigo estúdio do Carlito: uma bancada de conserto, uma parede de câmeras antigas, rolos de filme pendurados, uma mesa de revelação com cubas, uma luz vermelha de darkroom, um colchão no canto, uma cozinha pequena, uma parede de fotos. As fotos são de Jericó e Oribela; uma delas é o casal rindo; outra é o Carlito de antes, com a câmera no rosto, sorrindo — o animado. A janela é cega: atrás, concreto.

**A Voz:** “Você lembra desta casa, Carlito?”
**Carlito (pensamento, texto branco):** “Eu não sei. Eu acho que sim.”
**A Voz:** “Bom. Então separe o que é meu, o que é deles, e o que não é seu.”

**O puzzle da memória:**
- A bancada tem **três slots** gravados: `MEU`, `DELES`, `O QUE NÃO É MEU`. O jogador precisa colocar um objeto em cada slot. Os objetos não estão na bancada: estão no **inventário** — a câmera (Carlito), a foto (armário do Escritório), o recibo (caixa 13 do Arquivo) e o grampo (gaveta dos Achados). Se ele não pegou algum, o slot fica vazio e ele precisa voltar.
- **Solução:** `MEU` = câmera (ou chave de fenda); `DELES` = foto de Jericó e Oribela; `O QUE NÃO É MEU` = recibo de Jericó **ou** grampo da Oribela. O outro objeto fica no inventário e o “Ele” o usa na fala final.
- **Erros:** se colocar a câmera em `DELES`, o “Ele” diz “Esse é seu.”; se colocar a foto em `O QUE NÃO É MEU`, “Essa é deles.”; se colocar a fita, “A fita é dela. Mas não é o que eu pedi.” O “Ele” se aproxima a cada erro; não há morte.
- **Se o slot `O QUE NÃO É MEU` receber o recibo:** a Voz fica em silêncio por 3 s; então: “Ele consertou sua câmera. Você escolheu ele.”
- **Se receber o grampo:** a Voz: “Ela ainda está aqui. Você a trouxe.”
- Quando os três slots estão corretos, a parede atrás da bancada se abre, revelando um corredor de metal e ouro doente. O “Ele” está lá, sem o casaco, sem a máscara; o rosto é o do Carlito, mais velho, com os olhos fechados. O jogador entende: o “Ele” é o que o Carlito vai se tornar.

**A forma alegre:**
- Na cuba de revelação, o reflexo não é o Carlito de agora: é o Carlito de antes, o mesmo rosto sem as olheiras, animado, com a câmera no rosto, sorrindo. É a forma alegre.
- **Forma alegre:** “Vamos revelar isso, Carlito. Vai ficar lindo. Você lembra como fazer?”
- **Carlito frio:** “Eu lembro.”
- **Forma alegre:** “Deixa eu falar com ele. Eu sei falar. Eu sei fazer ele gostar de nós. A gente era bom nisso.”
- **Carlito frio:** “Não.”
- O “Ele” observa. Ele quer que a forma alegre vença; é mais fácil engolir um homem que está sorrindo.
- **O “Ele”:** “Você não é mais ele.”
- **Carlito frio:** “Eu sei.”

**A revelação:**
- O Carlito entregou **três pessoas**: **Jericó**, **Oribela** e **Sunny Dantas** **[PROPOSTA]** — a expedição do Refúgio Camaleão, listada na “Análise do Exterior”. Jericó era uma delas; Oribela era a última; Sunny, a terceira. Dottir e Kevin morreram no Exterior; o arquivo não diz que ele os entregou. Jericó consertou a câmera do Carlito; Oribela amava Jericó; o Carlito escolheu Jericó porque era gentil. Ele sabia. Ele recebeu 45 dias por cabeça — **135 no total**. Ele não se lembra porque o arquivo apagou; o corpo lembra.
- O “Ele” não é o vilão original; é o primeiro guia, C-01, que também entregou pessoas e também foi promovido. O ciclo é o protocolo. A T.U.R. não sabe (ou não quer saber); a Glados sabe; o Linus tentou parar.
- O “Quarto?” é uma jaula de memória: o “Ele” usa o estúdio e a casa sem escadas para testar se o guia ainda tem algo humano dentro. Se o guia não tem, ele é descartado; se tem, ele é promovido. O Carlito tem — e é justamente a forma alegre que o condena.

**A escolha:** o jogador pode pegar a fita da Oribela (leva para a Fita 02) ou deixar. Se pegar, a Voz: “Você vai precisar dela.” Se deixar, a fita aparece no laptop de qualquer forma (a Fita 02 é um dos arquivos que a Eris encontra). A escolha não muda o final; muda uma linha de diálogo.

**A Voz, ao abrir a parede:** “Não é um castigo. É uma promoção.”

### 6.11 CENA 10 — A CRISÁLIDA

**A sala:** uma catedral de metal e ouro doente. O chão é uma grade sobre um fosso; no centro, uma **crisálida** de musgo preto e ouro, do tamanho de um homem, pendurada por cabos. Ao redor, doze crisálidas menores, vazias, abertas. O ar é quente; o som é de fluido e de respiração. A luz é dourada, mas doente.

**O “Ele”:** está diante da crisálida, de costas. O rosto é o do Carlito. Ele não ataca. Ele fala:

> **ELE:** Você chegou. Eu sabia.
>
> **ELE:** Você quer sair. Eu também queria.
>
> **ELE:** A porta não abre para quem entra. A porta abre para quem fica.
>
> **ELE:** Não é uma morte. É uma troca. Você fica; eu saio. O próximo guia entra. O ciclo continua.
>
> **ELE:** Você pode ficar com a forma alegre. Ela é boa. Ela faz as pessoas confiarem. Eu posso te dar ela de volta.
>
> **ELE:** Você não precisa ser frio. Você pode ser feliz de novo. Eu sei como.
>
> **ELE:** Você pode olhar. Ou pode fechar os olhos. Os dois funcionam. Um dói menos.

**A forma alegre:** o reflexo do Carlito de antes aparece na superfície da crisálida, sorrindo, com a câmera no rosto.

> **FORMA ALEGRE:** Vamos, Carlito. Vai ser como antes. Você vai filmar, eu vou falar. A gente vai ser bom de novo.
>
> **CARLITO FRIO:** Não.

**A escolha final (sem combate):**
- **Fechar os olhos / aceitar a forma alegre:** o Carlito sorri; a forma alegre toma conta; a crisálida se fecha; a última imagem é o Carlito rindo, como antes, enquanto o “Ele” veste o corpo frio dele. A fita termina com uma risada que soa errada. (Final “piedade” — a misericórdia falsa.)
- **Olhar/filmar:** o Carlito levanta a câmera e filma o “Ele” de frente. A forma alegre grita; o Carlito frio diz: “Eu não sou mais ele.” A crisálida se abre; a fita queima; a tela vai a estática. (Final “resistir”.)
- Os dois finais terminam com a mesma frase da Voz: “Obrigado pelo seu trabalho, Carlito. Nos vemos em sua crisálida.” A diferença é o tom: no “aceitar”, a voz é gentil; no “olhar”, ela falha.
- **A última linha do Carlito:** “Cuida das minhas câmeras.” **O “Ele”:** “Elas já são minhas.” A câmera cai; a lente vê o teto; uma mão a pega; o “Ele” diz: “Agora eu vou falar.” Preto.

**O epílogo:**
- O vídeo termina. O player fecha; a tela volta ao **desktop do laptop do Kali**. O arquivo `FITA_01` está marcado como `VISTO`; o `FITA_02 — ORIBELA NARCISO` aparece; o `FITA_03 — KALI MINERVA` continua `GRAVANDO` (não abre). (No final “olhar”, a fita do Carlito queima dentro da ficção; o laptop ainda tem a cópia — é a Eris quem está assistindo.)
- Ao lado do laptop, em cima da caixa, há uma **câmera antiga** que não estava ali antes. A lente está rachada; o `REC` ainda pisca. A Eris não toca nela. [PROPOSTA]
- Um chiado nos alto-falantes do laptop. A voz da Oribela: “Não olhe. Prossiga.”
- A bateria cai para 9%. A luz da tela pisca. Atrás da Eris, fora do círculo de luz, uma silhueta alta espera. O desktop fica parado; ela pode abrir a Fita 02 ou fechar o laptop. Se fechar, o Labirinto fica ainda mais escuro; se ficar, a tela pisca uma vez e volta.

**Pós-créditos (se o jogador esperar 30 s):** a tela do laptop volta sozinha. Uma janela de texto do sistema abre: `FITA_02 — ORIBELA NARCISO · DISPONÍVEL`. Atrás da janela, o reflexo da Eris no vidro; atrás dela, a silhueta alta, imóvel, fora do alcance da luz. A imagem corta. A frase: `O ARQUIVO CONTINUA.` (a mesma ideia do RAM, agora no laptop do Kali).

---

## 7. Os nove locais (fichas de produção)

| # | Local | Função | Visual | Som | Puzzle | Ameaça | Save |
|---|---|---|---|---|---|---|---|
| 1 | **Corredor de Pedra** | tutorial / prólogo | pedra úmida, lâmpada industrial, elevador de aço | gotejamento, zumbido, passos | pegar o mapa | nenhuma (tensão) | não |
| 2 | **Labirinto** | hub / primeira exploração | concreto, canos, fluorescentes, arquivos | eco, passos, respiração, rádio | navegar pelo mapa | vulto / “Ele” scriptado | sim (após a porta sumir) |
| 3 | **Escritório do Linus** | sala segura / lore | madeira, couro, papel, laptop, telefone | relógio, lâmpada, telefone | login do laptop; bilhete; armário | nenhuma (selo) | sim |
| 4 | **Achados e Perdidos** | primeiro item / primeira perseguição | prateleiras, malas, roupas, etiquetas | sino, passos, respiração | cadeado 0712; fechadura PERDICAO | “Ele” (perseguição) | sim (entrada) |
| 5 | **Arquivo Morto** | lore central / fita | estantes compactas, microfilme, TV | zumbido, papel, fita | fechadura PERDICAO; caixa 13; tocador de fitas | “Ele” (scriptado) | sim |
| 6 | **Capela de Agaleon** | sala segura / item | azulejo, ouro, estátua, velas | eco, água, sino | ordem das velas | nenhuma (selo) | sim |
| 7 | **Enfermaria / Berçário** | horror / item | hospital, berços, móbile, brinquedos | caixa de música, fluorescente, choro distante | caixa de música; fusível | “Ele” (corredor escuro) | sim (entrada) |
| 8 | **Sala de Máquinas** | puzzle / perseguição | caldeiras, vapor, passarelas, vermelho | vapor, metal, gerador | 3 fusíveis; válvulas A-B-C | “Ele” (perseguição) | sim (entrada) |
| 9 | **“Quarto?” + Crisálida** | clímax / revelação | estúdio/darkroom do Carlito + casa sem escadas → catedral de metal e ouro | revelador, filme, fluido, respiração | recibo de Jericó / grampo de Oribela | “Ele” (final) | sim (entrada) |

**A moldura não conta como um dos nove.** A cena 6.0 (o canto do Labirinto com o laptop do Kali) é uma sala de moldura, não um nível; ela aparece antes da Fita 01 e entre as fitas.

**Extras opcionais (para chegar a 3–3,5 h):** a **Observação** (sala cirúrgica atrás do vidro, acessível por uma porta lateral da Enfermaria), o **Depósito de Fitas** (uma sala trancada no Arquivo, com fitas de outros guias), e a **Sala do Relógio** (uma sala do Labirinto que só abre depois do Arquivo; contém a ficha da Oribela e uma fita da Glados). Nenhum é obrigatório.

---

## 8. Enigmas e documentos

### 8.1 Tabela de enigmas (v2 — mais caminhada, menos brute force)

**Regra:** nenhum enigma é resolvido no mesmo cômodo em que a pista está. O jogador precisa cruzar pelo menos dois cômodos; os grandes, três ou quatro.

| # | Enigma | Onde a pista está | Onde a solução é usada | Caminhada obrigatória | Anti-brute-force | Recompensa |
|---|---|---|---|---|---|---|
| 1 | **Cadeado 0712** | calendário do Escritório: **12/07** circulado (`DD/MM`; a gaveta pede `MMDD`); etiqueta `VOLTORN, G.` sem número | gaveta de metal nos **Achados e Perdidos** | Escritório → Achados | 4 dígitos; 3 erros = 60 s de bloqueio e o “Ele” se aproxima; sem dica | caderno dos Achados; grampo; fita 02 |
| 2 | **Porta do Arquivo** | missal da **Capela**: a oração termina em “Agaleon… Piedade… Perdição” | fechadura de **letras** na porta do **Arquivo** | Achados e Perdidos → Arquivo Morto → Enfermaria → Capela | 8 letras; sem teclado numérico; 3 erros = o “Ele” na porta | entrada do Arquivo |
| 3 | **Caixa 13** | caderno dos Achados: “chave transferida para o Arquivo, caixa 13”; ficha C-13 no laptop | caixa de metal no **Arquivo** | Arquivo + Achados (chave de fenda) | envelope selado com o selo de Agaleon; **não** é código; precisa da chave de fenda da gaveta dos Achados | chave do armário; fusível 3; recibo de Jericó |
| 4 | **Armário do Linus** | bilhete da Glados (Escritório) + caderno dos Achados (a chave foi transferida) | armário no **Escritório** | Arquivo → Escritório | chave física; sem código; o jogador precisa **voltar** | fusível 1; foto dos cinco; fita da Oribela |
| 5 | **Login do laptop** | nota `POEOERR` (Escritório); `AGALEON` (missal da Capela); tabela de Vigenère (Arquivo); `2004` (foto do peixe) | laptop no **Escritório** | Escritório → Capela → Arquivo → Escritório | **senha de texto** de 11 caracteres; 3 tentativas; 30 s de bloqueio; sem feedback parcial | ficha C-13; diagrama das válvulas; documento “Piedade” |
| 6 | **Velas de Agaleon** | cartão de hino (Escritório) + mural (Capela) | capela | Escritório → Capela | ordem de 3; erro = gás e o “Ele” na porta; sem morte | chave de fenda (o cabo está no confessionário) |
| 7 | **Caixa de música** | partitura (Escritório): 3 primeiras notas; lullaby (Enfermaria): 2 últimas | caixa na **Enfermaria** | Escritório → Enfermaria | melodia de 5 notas; erro = a caixa trava 10 s | fusível 2; cassete da Oribela |
| 8 | **Válvulas** | diagrama no **laptop** (Escritório) + manômetros (Sala de Máquinas) | painel da **Sala de Máquinas** | Escritório → Sala de Máquinas | ordem `C → A → B`; erro = vapor e perseguição; sem morte | energia; elevador de carga |
| 9 | **“Quarto?”** | foto dos cinco (Escritório), diário de Jericó (Arquivo), ficha C-12 (Achados) | bancada de três slots no **“Quarto?”** | Escritório + Achados + Arquivo → “Quarto?” | três slots; erro = o “Ele” se aproxima; sem morte | parede aberta; crisálida; final |

### 8.2 O mapa de dependências

```text
Escritório (bilhete da Glados, calendário 12/07, nota POEOERR, foto 2004, laptop)
   │ 0712
   ▼
Achados e Perdidos (gaveta → caderno: "Arquivo, caixa 13; a porta abre com a terceira palavra da oração")
   │
   ▼
Capela (missal → PERDICAO; velas → chave de fenda + cabo de válvula)
   │ PERDICAO
   ▼
Arquivo Morto (porta → caixa 13 → chave do armário + fusível 3 + recibo; tabela de Vigenère)
   │
   ▼
Escritório (armário → fusível 1 + foto + fita; laptop → C-13 + diagrama das válvulas)
   │
   ▼
Enfermaria (caixa de música → fusível 2 + cassete)
   │
   ▼
Sala de Máquinas (3 fusíveis + válvulas C → A → B → energia)
   │
   ▼
"Quarto?" (3 slots → parede → crisálida)
```

### 8.3 O puzzle da senha (laptop)

O único enigma de **senha criptografada** do capítulo. O jogador não pode bruteforcear: o campo é texto, a senha tem 11 caracteres, não há feedback parcial e o laptop bloqueia por 30 s após 3 erros.

- **Usuário:** `linus` (placa na mesa: `L. LYNNUS`).
- **Cifra:** `POEOERR` na nota amarela (Escritório).
- **Chave:** `AGALEON` (missal da Capela; a primeira palavra da oração).
- **Método:** tabela de Vigenère no livro de criptografia do Arquivo.
- **Ano:** `2004` na foto do peixe (“Piedade — 1998–2004”).
- **Senha:** `PIEDADE2004`.
- **Conta:** `POEOERR` com a chave `AGALEON` → `PIEDADE`; o ano entra no fim.
- **Recompensa:** ficha C-13, o diagrama das válvulas e o documento “Piedade”. O diagrama é necessário para a Sala de Máquinas; sem ele, o jogador pode tentar as válvulas no escuro, mas o erro causa perseguição.

**Por que não dá para bruteforcear:** não é um teclado numérico; é um campo de texto com 11 caracteres, sem máscara de “certo/errado” por dígito, e o jogo pune a tentativa com a aproximação do “Ele”, não com uma dica. O jogador precisa **decifrar**, não chutar.

### 8.4 A regra dos três cômodos

- A **chave** do armário não está nos Achados e Perdidos; está no **Arquivo**, caixa 13. O bilhete da Glados diz que ela foi para os Achados — o caderno dos Achados corrige: foi transferida para o Arquivo.
- O **código 0712** está no calendário do **Escritório** (12/07); o teclado está nos **Achados**. O jogador precisa lembrar/voltar.
- A **porta do Arquivo** é uma fechadura de letras, não um keypad: `PERDICAO`, a terceira palavra da oração. A oração completa está no **missal da Capela**; o jogador precisa ler o missal e voltar.
- A **caixa 13** está selada com o selo de Agaleon; a **chave de fenda** está na Capela, atrás do puzzle das velas. Sem a Capela, a caixa não abre.
- O **fusível 1** está no armário do Escritório; o **fusível 2**, na caixa de música da Enfermaria; o **fusível 3**, na caixa 13 do Arquivo. Os três são necessários na Sala de Máquinas; o jogador volta a salas anteriores.
- As **válvulas** têm duas fontes: o diagrama no laptop e os manômetros da sala (`A=2`, `B=3`, `C=1`). O laptop é o caminho mais claro; os manômetros são o plano B. O jogador pode tentar sem nenhum dos dois, mas o erro é caro.
- O **“Quarto?”** exige três slots e objetos de três salas: a câmera (dele), a foto (armário do Escritório), o grampo (gaveta dos Achados) e o recibo (caixa 13 do Arquivo). O jogador escolhe um para cada slot; a ordem está na foto e no diário.

### 8.5 Princípios de design dos enigmas

- **Nenhum enigma depende de pixel hunting.** A pista está em um documento, em uma etiqueta ou em uma fala; o jogador pode resolver sem adivinhar.
- **Nenhum enigma é um bloqueio permanente.** Se o jogador errar, ele pode tentar de novo; o custo é tempo/tensão, não progresso perdido.
- **A caminhada é o puzzle.** O jogador precisa voltar; o mapa não marca a solução, só as salas visitadas. O objetivo é fazer o caminho valer.
- **O erro tem consequência, não punição.** O “Ele” se aproxima, a luz pisca, o gás sobe; o jogador recua e tenta de novo. Não há game over por puzzle.
- **O puzzle ensina o tema.** O login é sobre confiança; o cadeado é sobre burocracia; as velas são sobre fé; o “Quarto?” é sobre memória; a crisálida é sobre escolha.

### 8.6 Enigmas cruzados com o site (6 opcionais)

Seis enigmas que ligam o site do RAM ao jogo: a **pergunta** fica no site (Setor 07 — As Fitas ou página `/arquivo-cruzado`); a **resposta** só existe no jogo. O site guarda o digest, não a resposta. Nenhum dos seis bloqueia a Fita 01.

| EC | Pergunta no site | Resposta no jogo | Onde, no jogo | Minigame? |
|---|---|---|---|---|
| EC-01 | Quem está no centro da foto — e qual é a ficha? | `JERICÓ C-11` | “Quarto?”, darkroom | sim: ampliador |
| EC-02 | O que o espectrograma revela? | `ELE ESTÁ ATRÁS DE VOCÊ` | Arquivo, tocador + laptop | sim: espectrograma |
| EC-03 | Qual é o código e quantos dias ele comprou? | `4513 135` | Sala de Máquinas, rádio | sim: sintonia + morse invertido |
| EC-04 | Quais são os três números e a palavra? | `33 21 29 CAOS` | Enfermaria, armário | não: aritmética + tabela |
| EC-05 | Qual é a frase da última foto? | `ISSO É UM PURGATÓRIO` | Escritório, laptop | sim: gerenciador de arquivos |
| EC-06 | Qual é a frase final do terminal? | `TENHAM CORAGEM CÓSMICA` | Arquivo, terminal | sim: 8 minigames |

**Fonte:** `ENIGMAS-CRUZADOS.md` (texto completo das perguntas, pistas, recompensas e implementação no site/Godot). Base: os três últimos enigmas de cada setor — RAM-006/004/002, RAM-011/012/010, RAM-015/016/017.

**Regra de implementação:** as respostas ficam em `_gabarito/answers.json` (fora do bundle) e viram digest com `node tools/selos.mjs`; `puzzles.js` recebe só `brief`, `fields` e `hints`. No jogo, os seis são interações opcionais; a resposta é lida no mundo, não digitada no jogo.

---

## 9. Textos do jogo

### 9.1 Bilhete da Glados (canônico, texto exato)

> **Sr. Linus**
>
> Encontrei a chave do seu armário nos corredores. Creio que tenha caído de seu jaleco. Irei levá-la a sala de achados e perdidos, pois não é seguro deixar ela apenas em sua sala.
>
> Encarecidamente, Glados Voltorn

### 9.2 Logs do Dr. Linus [PROPOSTA]

**Log 1 — “O que a crisálida faz”**
> A crisálida não preserva. Ela substitui. O corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou. Eu escrevi isso no relatório e ninguém leu. O comitê queria resultados. Eu dei resultados.

**Log 2 — “C-13”**
> C-13 não é um paciente. É um guia. Ele traz os outros. O problema é que ele ainda acredita que está salvando alguém. Eu tentei contar. Ele não quis ouvir. A memória recente foi apagada por protocolo; o corpo lembra. O corpo sempre lembra.

**Log 3 — “Se você está lendo isso”**
> Se você está lendo isso, não olhe para ele. Ele aprende pelo olhar. A câmera é uma testemunha; enquanto ela grava, ele não pode tomar tudo. Não sei por quê. Talvez ele goste de ser visto. Talvez ele tenha medo de ser esquecido.

**Log 4 — “Não escute Ele” (Grupo 2 — Dr. Lynnus, do seu arquivo)**
> Independente do que você escutar, não confie Nele. Você não vai conseguir enganar Ele. Muito menos arrancar algo Dele. Independente do que ele disser, não escute Ele.

**Nota de grafia:** o seu arquivo grafa “Dr. Lynnus”; o brief grafa “Linus”. Mantive “Linus” no roteiro; a variante fica registrada.

**Log 5 — “A forma alegre”**
> A forma alegre do C-13 não é um sintoma. É uma defesa. Enquanto ele ri, ele não lembra. O problema é que o “Ele” aprendeu a rir também.

### 9.3 Memorando da T.U.R. [PROPOSTA]

> **EXPEDIÇÃO DE RECUPERAÇÃO — NÍVEL -3**
> Objetivo: reconhecimento e coleta.
> Não há sobreviventes previstos.
> O guia C. Pascoal está autorizado a recrutar até cinco voluntários.
> Pagamento: 45 dias por cabeça.
> A direção agradece a sua colaboração.

**Nota de continuidade:** o seu arquivo coloca Carlito nos grupos 3 e 9; esta é a expedição final dele, sem número. O “13” fica como C-13 e canal 1313. **[PROPOSTA]**

### 9.4 Fichas [PROPOSTA]

**C-13**
> Nome: Carlito Pascoal. Idade: 34. Função: guia. Estado: cooperativo. Memória recente: 87% intacta. Observação: ele não se lembra de Oribela nem de Jericó. Manter assim. A forma alegre ainda tenta; sedar se necessário.

**C-12**
> Nome: Oribela Narciso. Idade: 29. Função: Estudante. Classificação: vaso. Estado: estável. Observação: ela ainda chama por Jericó. Não deixar os dois no mesmo corredor.

**C-11**
> Nome: Jericó. Idade: 31. Função: vaso. Estado: arquivado. Observação: consertou a câmera do guia. O guia escolheu ele. Manter o recibo na sala de memória.

### 9.5 Oração de Agaleon [PROPOSTA]

> Agaleon, que sela o ninho;
> Piedade, que fecha os olhos;
> Perdição, que abre a boca.
> Que o que está dentro não saia;
> que o que está fora não entre;
> que a crisálida se lembre de nós.

### 9.6 O pedido de Piedade — Grupo 4 (autor desconhecido)

> É tudo que eu peço a quem estiver lendo isso. Piedade.
>
> Minha alma... ela foi corrompida pelo vazio capaz de preencher até o maior vão. O vazio está em mim. E se você está aqui, o vazio está em você. Ele te consumirá, lentamente, pouco a pouco.
>
> Suas palavras não serão apenas suas. Suas vontades não serão as suas vontades. Você não será mais você.
>
> A resposta para o vazio está lá. Além desses portões. Além do limite que nos foi posto. Além do mundo que nos foi criado.
>
> Porém, a salvação do vazio irá fazer você se perder de si mesmo. Há um mito no mundo. Um mito que se prova não mais apenas um mito depois do que eu vi, li, ouvi, senti. A Perdição. Ela... ela é a chave.
>
> A chave para se manter é se perder de si mesmo. Uma mente incapaz de pensar. Uma alma incapaz de sentir.
>
> O que você escolhe? Não ser você, ou se perder de si mesmo? Se deseja a salvação, perante os riscos da perdição, abra os portões.

**Onde encontrar:** na Capela, dentro do sarcófago da Piedade; é o texto que dá nome à deusa e à falsa misericórdia do “Ele”. **Nota:** o arquivo atribui o texto a “Desconhecido”; mantive assim.

### 9.7 Falas do “Ele” no capítulo [PROPOSTA]

> “Não olhe. Prossiga.”
>
> “Você trilhou um caminho cosmicamente perfeito.”
>
> “As pessoas que você sacrificou foram de grande ajuda.”
>
> “Mas creio que você guarda certo remorso, não é?”
>
> “Pensei que teria algo a dizer dessa vez.”
>
> “Não há nada atrás de você. Prossiga.”
>
> “Você serviu um bom trabalho.”
>
> “Seu fim servindo a um grande propósito será de grande ajuda.”
>
> “Obrigado pelo seu trabalho, Carlito.”
>
> “Nos vemos em sua crisálida.”
>
> “Você chegou. Eu sabia.”
>
> “A porta não abre para quem entra. A porta abre para quem fica.”
>
> “Não é uma morte. É uma troca. Você fica; eu saio.”
>
> “Você pode olhar. Ou pode fechar os olhos. Os dois funcionam. Um dói menos.”
>
> “Não é um castigo. É uma promoção.”
>
> “Ela ainda está aqui. Você a trouxe.”

### 9.8 Anotação do Carlito — Grupo 3 (do seu arquivo)

> Já que o pessoal do Refúgio vai ler essas anotações, queria enfatizar A MISÉRIA DE SUPRIMENTO. VTNC T.U.R. EMPRESA DE MERDA.

**Onde encontrar:** no escritório do Linus, presa no quadro de cortiça; é a primeira vez que o jogador ouve o Carlito de antes.

### 9.9 Diário do Carlito — Grupo 9 (do seu arquivo)

> Eu não queria ter feito isso. Eu não queria ter feito isso. Eu não queria ter feito isso. [...]
>
> As pessoas. As estacas. Foi culpa minha. Me forçaram a fazer isso. Eu não queria. Eu não queria um pedido realizado. Eu não queria saber a verdade. Tira isso da minha mente.
>
> Comer é nojento.
>
> Meus dedos coçam. Ele era tão gentil comigo. Por que eu escolhi ele? Ele só queria meu bem. Por que eu escolhi ele? **Ele consertou minha câmera. Por que eu escolhi ele?**
>
> [...]
>
> A voz Dele. Ele não para de falar comigo. A voz Dele ecoa. Me coage. Eu tenho medo. Medo do que Ele vai me fazer passar. Medo do que Ele vai me falar para fazer. Medo de falar não.
>
> [...]
>
> **Queria que alguém cuidasse bem das minhas câmeras.**

**Onde encontrar:** no Arquivo Morto, dentro de uma caixa de efeitos pessoais; a página está molhada e o cheiro é de revelador. É o documento que dá ao jogador a prova do que Carlito fez — e do que ele perdeu.

### 9.10 Diário da Bela — Oribela (do seu arquivo)

> ALÔ! Eu tô saindo hoje em expedição! Parece emocionante!!!! Viajar, ver coisas novas, tirar foto de novas coisas... TÃO LEGAL!
>
> [...]
>
> O Jericó é bem legal. E BONITO TAMBÉM! Espero que nos demos bem.
>
> [...]
>
> Nos vemos jaja diarinho :3

**Onde encontrar:** nos Achados e Perdidos, dentro da mochila dela; a letra é grande, colorida, e o caderno tem adesivos. É o contraste que o Cap. 1 precisa: a alegria que o Carlito perdeu, ainda intacta.

### 9.11 Análise do Exterior — Jericó (do seu arquivo)

> Ele é agressivo, impulsivo e pelo jeito um pouco ritualístico. Todas as conversas que tivemos, Ele dizia poucas palavras, como se não tivesse muito vocabulário. [...] Não tentem dialogar com Ele. Ele não parece alguém capaz de compreender o que dizemos.
>
> [...]
>
> Tenham coragem cósmica. Não sejam o Pietro da história.

**Onde encontrar:** no Arquivo Morto, junto ao recibo de conserto da câmera; é a única descrição “de campo” do “Ele” e a deixa para a Fita 02.

**Membros (do seu arquivo):** Sunny Dantas, Oribela Narciso, Jericó, Dottir Canvas, Kevin Carballo — Refúgio Camaleão. São os cinco da expedição; **Carlito entregou três:** Jericó, Oribela e **Sunny** **[PROPOSTA]**. Dottir e Kevin morreram no Exterior; o arquivo não diz que ele os entregou.

**Nota:** os textos 9.8–9.11 são **adaptados do seu arquivo** (`lost_expeditions.js`); recortei e pontuei para caber no jogo. Se você quiser o texto integral, ele está no arquivo original.

---

## 10. O “Ele” — regras narrativas e de encontro

### 10.1 O que ele é

O “Ele” é o **Curador**: o primeiro guia (C-01) que se entregou à crisálida e voltou como a coisa que a mantém. Ele não é onipotente; ele é **paciente**. Ele não quer matar o Carlito; ele quer que o Carlito **escolha** ficar. Um guia que se entrega por vontade própria é o único material que a crisálida aceita.

### 10.2 O que ele quer

- Que o Carlito entre na crisálida **sem ser forçado**.
- Que o Carlito **lembre** do que fez (o remorso é o que torna a entrega válida).
- Que o Carlito **não olhe** para ele com os próprios olhos — porque o olhar humano é a única coisa que ainda o machuca.

### 10.3 Regras de encontro

| Situação | O “Ele” faz | O jogador faz |
|---|---|---|
| O jogador olha a olho nu (câmera abaixada) | avança um passo a cada 1,5 s; fica mais nítido | deve desviar o olhar, correr ou levantar a câmera |
| O jogador filma (câmera levantada) | recua; não desaparece; espera | gasta bateria; pode filmar para abrir caminho |
| O jogador faz barulho (correr, derrubar, porta) | vai para o local do barulho | pode usar isso para distrair |
| O jogador se esconde (armário, mesa, biombo) | procura por 10–20 s; se não achar, vai embora | deve ficar quieto; a câmera pode denunciar (luz/bateria) |
| O jogador entra em sala com o Selo de Agaleon | não entra; espera na porta | está seguro; pode salvar |
| O jogador olha demais (mais de 3 s acumulados) | corre; pega; estática; reload | deve evitar o olhar direto |

### 10.4 Aparições scriptadas

1. **Labirinto:** vulto no fim do corredor; primeira lição.
2. **Achados e Perdidos:** primeira perseguição; a chave.
3. **Arquivo:** aparece atrás do vidro; observa; não ataca.
4. **Enfermaria:** corredor escuro; o “não olhe” com a bateria baixa.
5. **Sala de Máquinas:** perseguição; usa a voz do Carlito.
6. **“Quarto?”:** revelação; rosto do Carlito.
7. **Crisálida:** escolha final.

### 10.5 O que ele nunca faz

- Nunca aparece em uma sala segura.
- Nunca fala enquanto o jogador está no desktop ou na pausa do player (o jogo pausa de verdade).
- Nunca quebra a regra do olhar: se o jogador filma, ele recua; se olha, avança.
- Nunca mata sem uma saída: toda perseguição tem um esconderijo ou uma porta.
- Nunca explica o universo: ele só deixa escapar.

---

## 11. Atmosfera, direção visual e sonora

### 11.1 Visual

**Paleta:** pedra cinza-azulada, concreto sujo, papel amarelado, ferrugem, verde-hospital, vermelho de emergência, ouro doente. O jogo não é monocromático; ele tem **três zonas de cor** para o jogador se orientar:
- **Fria** (pedra/concreto): labirinto, arquivo.
- **Quente** (madeira/âmbar): escritório, “Quarto?”.
- **Doente** (verde/ouro): capela, enfermaria, crisálida.

**Câmera:** found footage, mas não é “shake cam” o tempo todo. O jogador anda com a câmera no rosto; a imagem tem leve instabilidade, grain, chroma, scanlines e vignette. Quando a câmera é abaixada, o overlay some e a imagem fica mais nítida — e o “Ele” fica mais nítido também.

**A câmera como personagem:** a filmadora tem um corpo visível no canto inferior direito, uma luz vermelha de REC, um microfone que capta o ambiente, uma bateria que drena. Ela é a única coisa entre o Carlito e o “Ele”. O jogador deve cuidar dela.

**Cenários:** nada de corredor genérico. Cada sala tem uma história:
- O corredor de pedra é **antigo** (a estação foi construída sobre algo).
- O labirinto é **burocrático** (arquivos, carrinhos, etiquetas).
- O escritório é **pessoal** (fotos, peixe, cartão de oração).
- Os achados e perdidos são **uma vala comum de objetos**.
- O arquivo é **o cérebro** (fichas, microfilme, fitas).
- A capela é **a fé** (azulejo, ouro, velas).
- A enfermaria é **o corpo** (camas, berços, fluidos).
- A sala de máquinas é **o coração** (vapor, pistões).
- O “Quarto?” é **a memória** (casa sem escadas, estúdio, câmeras, fotos).
- A crisálida é **o útero** (musgo, ouro, fluidos).

### 11.2 Som

**Camadas:**
1. **Room tone** — cada sala tem um zumbido próprio (fluorescente, vapor, água, vento).
2. **Ambiente** — gotas, passos distantes, papel, metal, respiração.
3. **Música** — drone graves, cordas dissonantes, coro invertido; entra e sai; não é melodia de filme.
4. **Voz** — a Voz Misteriosa, o Carlito, a Oribela, a Glados; blips tipo Undertale; eco.
5. **Silêncio** — o jogo usa silêncio real; o susto é a quebra do silêncio, não o volume.

**A voz tipo Undertale:** cada personagem tem um “blip” curto (10–30 ms), uma onda quadrada ou triangular, com pitch próprio:
- **Voz Misteriosa:** 70–90 Hz, levemente detuned, sem emoção; cada sílaba é um blip; o texto é vermelho.
- **Carlito:** 110–130 Hz, mais humano, com variação; o texto é branco.
- **Oribela:** 180–200 Hz, distante, com reverb; o texto é azul-pálido.
- **Glados:** 150 Hz, sintética, com clique; o texto é verde-terminal.
- **Linus:** 100 Hz, cansada; o texto é cinza.

**Regra de mixagem:** a música nunca cobre a voz; a voz nunca cobre um som de perigo; o som de perigo nunca é mais alto que o necessário. O jogador deve ouvir os passos do “Ele” antes de vê-lo.

### 11.3 Ritmo

- **Silêncio** (30–60 s) → **estranho** (um som, um objeto) → **errado** (uma porta, um vulto) → **corrida** (30–90 s) → **silêncio** (save).
- O jogo não usa jumpscare a cada 2 min. Ele usa **um susto grande por sala** e **sustos pequenos** entre eles.
- O jogador precisa de tempo para ler, explorar e sentir que a sala é um lugar, não um corredor de obstáculos.

---

## 12. O final e as fitas 02/03

### 12.1 O que o Capítulo 1 resolve

- O jogador entende **onde** está: uma estação da T.U.R., o Nível -3, um arquivo de pessoas.
- Entende **quem** o Carlito era: um jovem de 34 anos, animado, com alma velha, apaixonado por câmeras, que virou frio; a forma alegre ainda tenta voltar, e o “Ele” a usa como isca.
- Entende **o que** o Carlito fez: ele entregou três pessoas — **Jericó, Oribela e Sunny Dantas [PROPOSTA]** — por 45 dias por cabeça (135 no total); Dottir e Kevin morreram no Exterior.
- Entende **o que** o “Ele” é: o primeiro guia, o Curador, o que o Carlito vai se tornar.
- Entende **o preço**: a crisálida não mata; ela promove. O ciclo continua.
- Não entende **o Vazio**, **a PGPM**, **o Intervalo** ou **o Kali** — isso é para as próximas fitas.

### 12.2 O que o Capítulo 1 deixa em aberto

- **A Oribela está viva?** Sim, o suficiente para ser a Fita 02. O jogador encontra o grampo, o recibo, a fita e a ficha; a voz atrás da parede.
- **O Carlito vira o “Ele”?** Sim, se o jogador escolher **aceitar a forma alegre**; ele vira o próximo Curador sorrindo. Se escolher **olhar/filmar**, a fita queima e o ciclo é interrompido — mas o Carlito não sai. O final “olhar” é a semente da Fita 03: alguém precisa terminar o que ele começou.
- **Quem é o Kali?** A Fita 03. O nome aparece em uma ficha, em um bilhete, no arquivo `GRAVANDO` do laptop. O “Ele” pronuncia o nome com nojo. A Fita 03 é a gravação do próprio Kali; a Eris precisa terminar as duas primeiras para que a gravação feche.
- **Por que o laptop do Kali está no Labirinto?** O Kali deixou o laptop no 4º andar e saiu para testar uma teoria; o `LEIA-ME` e a gravação da Fita 03 são o que ele deixou. Se ele voltou, o jogo não diz.
- **O que é o Intervalo?** O Labirinto onde a Eris encontrou o laptop. O menu é o desktop; o jogador está assistindo às fitas; o “arquivo continua” é a mesma ideia do RAM, agora como um aviso do sistema.

### 12.3 As três fitas (arco macro)

| Fita | Protagonista | O que ele é | O que ele quer | O que ele descobre | Final | Como a Eris a encontra |
|---|---|---|---|---|---|---|
| **01** | Carlito | guia / colecionador de câmeras | sair, voltar para casa | ele entregou Jericó, Oribela e Sunny; Dottir e Kevin morreram no Exterior; ele é o próximo Curador | aceita a forma alegre (piedade) ou olha/filma (resistir) | primeiro arquivo do laptop; ela abre para entender o lugar |
| **02** | Oribela | vaso / sobrevivente | ser lembrada | o Carlito a entregou; ela é a chave | ela sai? (a definir com você) | segundo arquivo; destrava depois da Fita 01 |
| **03** | Kali | o homem que sabe demais | sair do 4º andar e testar a teoria | o “Ele” é o Carlito; o arquivo é o Intervalo | o ciclo termina? (o RAM) | gravação do peito; `GRAVANDO`; é a visão do Kali |

**Nota de continuidade:** a Fita 02 e a Fita 03 ainda não estão escritas. O Cap. 1 planta as sementes: o grampo, a fita, a ficha, a voz, o nome do Kali, o `LEIA-ME` e a gravação da Fita 03. Nada é resolvido; tudo é prometido.

### 12.4 A Fita 04 — E. FORTUNA [PROPOSTA]

No fim do jogo inteiro, depois da Fita 03, o desktop do laptop ganha um quarto arquivo: `FITA_04 — E. FORTUNA`. O ícone é uma câmera. A webcam do laptop acende sozinha; a tela mostra o rosto da Eris, iluminado pelo próprio laptop; atrás dela, a silhueta do “Ele” está mais perto do que ela pensava. A Voz, pelos alto-falantes, diz: “Obrigado pelo seu trabalho, Eris. Nos vemos em sua crisálida.” A tela fica preta. A frase: `A DIMENSÃO CONTINUA.` (a mesma do RAM; agora a fita é a Eris).

**Por que isso é só uma proposta:** a Fita 04 não está no seu material; ela é a consequência lógica da moldura (a Eris encontrou o laptop, a Fita 03 é do Kali, a próxima é dela). Se você não quiser essa conclusão, a Fita 04 pode ser apenas um arquivo corrompido, sem nome, e o jogo termina na Fita 03.

---

## 13. Conteúdo sensível e classificação

- **Violência:** psicológica, body horror, sangue contido; não há combate; as mortes são fora de quadro ou em estática.
- **Crianças:** a Enfermaria/Berçário tem berços e um feto de musgo; **não** há violência gráfica contra crianças; a imagem é sugestiva, não explícita.
- **Suicídio/automutilação:** não há representação direta; a crisálida é uma metáfora de entrega, não um método.
- **Classificação sugerida:** 16 anos (Brasil: 16) ou 18 se você quiser enfatizar o body horror. A página do jogo deve avisar: “terror psicológico, morte, crianças doentes, body horror”.
- **Acessibilidade:** legendas para sons importantes, opção de reduzir VHS/grain, opção de reduzir flashes, sensibilidade do mouse, FOV, contraste, escala de UI. O terror não precisa ser inaccessible.

---

## 14. Apêndice A — mapa da estação

```
                    [ELEVADOR -3]
                          |
                    [LABIRINTO] ——————— [ESCRITÓRIO]
                          |                    |
                   [ACHADOS E PERDIDOS]        |
                          |                    |
                     [ARQUIVO] ——————— [CAPELA]
                          |                    |
                   [ENFERMARIA] ————— [SALA DE MÁQUINAS]
                          |                    |
                     [OBSERVAÇÃO]       [ELEVADOR DE CARGA]
                                               |
                                          ["QUARTO?"]
                                               |
                                          [CRISÁLIDA]
```

**Legenda:** setas = portas; `[ ]` = sala; o elevador de carga é a única ligação entre a estação e o “Quarto?”; a crisálida não está no mapa (o mapa não a mostra; ela aparece depois do “Quarto?”). A moldura (o canto com o laptop do Kali) não está no mapa; ela é a cena 6.0.

---

## 15. Apêndice B — flags e estados

| Flag | Quando liga | Efeito |
|---|---|---|
| `has_map` | pegar o mapa | abre o mapa; libera a missão |
| `elevator_gone` | sair do elevador sem olhar | autosave; porta vira parede |
| `office_visited` | entrar no escritório | missão “Vá para o escritório” concluída |
| `note_glados_read` | ler o bilhete | missão “Vá até os achados e perdidos” |
| `laptop_unlocked` | login `linus`/`PIEDADE2004` | lore; diagrama das válvulas; flag opcional |
| `cabinet_unlocked` | usar a chave | fusível 1; foto; fita 02 |
| `drawer_open` | abrir a gaveta `0712` | caderno de transferências; grampo; fita 02 |
| `archive_open` | fechadura `PERDICAO` | acesso ao Arquivo |
| `tape_01_played` | tocar a fita 01 | lore; flag opcional |
| `candles_lit` | ordem correta | chave de fenda (o cabo está no confessionário) |
| `nursery_fuse` | tocar `3-1-4-2-5` | fusível 2; cassete |
| `power_on` | 3 fusíveis + válvulas `C → A → B` | elevador de carga; luzes |
| `quarto_open` | três slots corretos | crisálida; revelação |
| `final_look` | escolher olhar/filmar | final “resistir” |
| `final_accept` | escolher a forma alegre | final “piedade” |
| `tape_02_unlocked` | terminar o capítulo | desktop: Fita 02 |
| `frame_laptop_found` | a Eris encontra o laptop | abre o desktop |
| `tape_01_watched` | termina a Fita 01 | a Fita 02 destrava; o arquivo fica `VISTO` |
| `tape_03_recording` | sempre, até o fim | o arquivo do Kali fica `GRAVANDO` |
| `frame_battery` | 13% no início; cai | a luz e a tensão da moldura |
| `ele_proximity` | olhar para trás | a silhueta avança |

---

## 16. Apêndice C — cronologia interna (Cap. 1)

| Quando | O quê |
|---|---|
| **5860** | criação da PGPM (pano de fundo; não explicado) |
| **5871** | 4ª Expedição do Refúgio Cigarra; abandono de Kali (pano de fundo) |
| **5889** | abertura do arquivo psicológico de Eris (pano de fundo) |
| **5913** | ano corrente do índice; a expedição final de Carlito |
| **5913, 12/07** | a entrega de Oribela (data do registro `0712`) |
| **5913, 13/07** | o Carlito entra na Estação Véspera (data do registro) |
| **5913, 13/07 + algumas horas** | o jogo começa |

**Nota:** a cronologia é da dimensão de Atheosis; não converta para anos reais. O jogo não mostra datas absolutas; ele mostra **12/07** e **13/07** nas etiquetas, e o jogador monta a linha do tempo se quiser.

---

## 17. Apêndice D — checklist de escrita (para o próximo capítulo)

1. Antes de escrever, decida **o que o protagonista acabou de perder**. Todo texto nasce de uma perda.
2. Comece no meio do pensamento. “Ok…” e “Então tá.” valem mais que uma introdução.
3. Se a frase ficou redonda, quebre em duas. Se ficou curta demais, deixe.
4. Toda equação (ou termo técnico) entra crua e leva uma reação humana depois.
5. Nunca explique o que ele está sentindo. Mostre o que ele faz com a mão.
6. O leitor/jogador é a Eris. O personagem não escreve para ela; escreve para ninguém — e é isso que faz o jogador se sentir intruso.
7. Uma fita = uma perda. Carlito perdeu Jericó e Oribela; Oribela perdeu Jericó e a confiança; Kali perdeu a chance de salvar alguém.
8. O “Ele” nunca mente; ele só não conta tudo.
9. O horror está no que o jogador **faz**, não no que aparece na tela.
10. Se o jogador não sente vontade de parar e continuar ao mesmo tempo, a cena não está pronta.

---

*Fim do roteiro do Capítulo 1. O documento técnico (`TECNICO-CAP1.md`) continua a partir daqui.*

````

## 7. Inventário bruto por arquivo

> Todas as strings não técnicas dos arquivos de script, com linha. Serve para conferir se alguma fala de tela não entrou nas seções acima.

### `asfitas_main.gd`

- **asfitas_main.gd:7** — Quarto?
- **asfitas_main.gd:110** — FITA 01
- **asfitas_main.gd:111** — 03/12/2026  03:13
- **asfitas_main.gd:112** — FITA 01  ·  ARQUIVO  ·  M MAPA
- **asfitas_main.gd:120** — A fechadura travou. Algo se aproxima do corredor.
- **asfitas_main.gd:164** — ThreatDirector
- **asfitas_main.gd:167** — RewindBuffer
- **asfitas_main.gd:183** — --ui=
- **asfitas_main.gd:184** — =
- **asfitas_main.gd:217** — --look=
- **asfitas_main.gd:218** — =
- **asfitas_main.gd:239** — --loc=
- **asfitas_main.gd:240** — =
- **asfitas_main.gd:245** — --ui=
- **asfitas_main.gd:246** — =
- **asfitas_main.gd:312** — GlobalFill
- **asfitas_main.gd:324** — GlobalFill
- **asfitas_main.gd:411** — ◀◀  REWIND
- **asfitas_main.gd:427** — R SOLTA  ·  O MUNDO CONTINUA  ·  8 s
- **asfitas_main.gd:443** — A fita ainda não tem imagem suficiente para rebobinar.
- **asfitas_main.gd:469** — REBOBINADO. O MUNDO NÃO VOLTOU.
- **asfitas_main.gd:656** — [SMOKE] locations ok
- **asfitas_main.gd:666** — [SMOKE] rewind ok
- **asfitas_main.gd:666** — [SMOKE] rewind FAIL
- **asfitas_main.gd:668** — TESTE
- **asfitas_main.gd:671** — TESTE
- **asfitas_main.gd:671** — Uma nota de fumaça.
- **asfitas_main.gd:671** — SMOKE
- **asfitas_main.gd:674** — TESTE
- **asfitas_main.gd:680** — TESTE
- **asfitas_main.gd:680** — Escolha de fumaça.
- **asfitas_main.gd:680** — A
- **asfitas_main.gd:680** — B
- **asfitas_main.gd:683** — [SMOKE] UI ok
- **asfitas_main.gd:718** — ELEVATOR_TEST point=%s closed_hit=%s open_hit=%s back_hit=%s side_hit=%s center_hit=%s capsule_hit=%s threshold_cap_hit=%s wall_hits=%s no_map=%s interact_only_e=%s inputmap_only_e=%s
- **asfitas_main.gd:749** — PAUSE_TEST before=%s opened=%s mode=%s modal=%s paused=%s
- **asfitas_main.gd:755** — PAUSE_TEST closed=%s modal=%s paused=%s
- **asfitas_main.gd:767** — MAP_TEST before=%d after=%d paper=%s
- **asfitas_main.gd:778** — USAR O PAINEL INTERNO
- **asfitas_main.gd:790** — USAR O PAINEL INTERNO
- **asfitas_main.gd:791** — PAD_TEST loc=%s reach=%s prompt=%s
- **asfitas_main.gd:798** — PAD_TEST opened=%s zoomed=%s fov=%.2f modal=%s paused=%s
- **asfitas_main.gd:805** — PAD_TEST closed=%s fov_restored=%s fov=%.2f cinematic=%s modal=%s paused=%s
- **asfitas_main.gd:864** — [SMOKE] AI FAIL (nodes missing)
- **asfitas_main.gd:880** — [SMOKE] AI ok
- **asfitas_main.gd:882** — [SMOKE] AI FAIL hidden=%s breath=%s stalk=%s state=%s mult=%.2f dist=%.2f
- **asfitas_main.gd:893** — [FLOW] title
- **asfitas_main.gd:901** — [FLOW] boot
- **asfitas_main.gd:907** — [FLOW] desktop
- **asfitas_main.gd:916** — [FLOW] game
- **asfitas_main.gd:922** — [FLOW] pause
- **asfitas_main.gd:925** — [FLOW] ok
- **asfitas_main.gd:930** — [FLOW] FAIL at
- **asfitas_main.gd:930** — mode=
- **asfitas_main.gd:936** — [CHAIN] ok
- **asfitas_main.gd:938** — [CHAIN] FAIL at
- **asfitas_main.gd:960** — TESTE
- **asfitas_main.gd:977** — glados note
- **asfitas_main.gd:982** — cabinet gate
- **asfitas_main.gd:986** — GAVETA — VOLTORN, G.
- **asfitas_main.gd:990** — drawer 0712
- **asfitas_main.gd:997** — PIEDADE2004
- **asfitas_main.gd:1010** — PORTA DO ARQUIVO
- **asfitas_main.gd:1010** — PERDICAO
- **asfitas_main.gd:1011** — PERDICAO
- **asfitas_main.gd:1014** — archive PERDICAO
- **asfitas_main.gd:1021** — candles reject
- **asfitas_main.gd:1027** — candles order
- **asfitas_main.gd:1033** — archive box
- **asfitas_main.gd:1042** — CAIXA DE MÚSICA
- **asfitas_main.gd:1046** — music box
- **asfitas_main.gd:1054** — freight gate
- **asfitas_main.gd:1063** — valve handle
- **asfitas_main.gd:1066** — A
- **asfitas_main.gd:1068** — valve reject
- **asfitas_main.gd:1070** — C
- **asfitas_main.gd:1071** — A
- **asfitas_main.gd:1072** — B
- **asfitas_main.gd:1074** — valves C-A-B
- **asfitas_main.gd:1079** — freight to quarto
- **asfitas_main.gd:1084** — quarto memory
- **asfitas_main.gd:1094** — ending choice
- **asfitas_main.gd:1098** — tape01 done
- **asfitas_main.gd:1101** — [CHAIN] ok
- **asfitas_main.gd:1109** — BILHETE — TESTE
- **asfitas_main.gd:1109** — Uma nota de teste. ⏎  ⏎ O papel não é um painel de website. Ele ocupa a tela, tem dobra e a letra é de máquina.
- **asfitas_main.gd:1111** — TESTE  ·  UI
- **asfitas_main.gd:1116** — GAVETA — TESTE
- **asfitas_main.gd:1116** — Quatro dígitos. A etiqueta pede MMDD.
- **asfitas_main.gd:1121** — PORTA — TESTE
- **asfitas_main.gd:1121** — Oito discos. A terceira palavra da oração.
- **asfitas_main.gd:1121** — PERDICAO
- **asfitas_main.gd:1173** — A CRISÁLIDA
- **asfitas_main.gd:1173** — O rosto do “Ele” é o seu, mais velho, com os olhos fechados. A pergunta não é sobre ele. É sobre o que você aceita carregar daqui para fora.
- **asfitas_main.gd:1173** — MEU
- **asfitas_main.gd:1173** — DELES
- **asfitas_main.gd:1203** — INVENTORY_TEST close1=%s open2=%s close2=%s hud=%s
- **asfitas_main.gd:1211** — TABLET_TEST open=%s active=%s video_pos=%s
- **asfitas_main.gd:1217** — TABLET_TEST direct_closed=%s esc_synthetic=untested
- **asfitas_main.gd:1225** — FLOOR_TEST open=%s active=%s buttons=%d
- **asfitas_main.gd:1228** — FLOOR_TEST closed=%s
- **asfitas_main.gd:1238** — BOX_TEST box=%s tablet=%s code_len=%d
- **asfitas_main.gd:1265** — TRAVEL_TEST gate_no_map=%s panel_with_map=%s dead8=%s eleven_enabled=%s refused11=%s lab=%s loc=%s floor=%s pos=%s
- **asfitas_main.gd:1272** — TRAVEL_TEST at7=%s loc=%s floor=%s visited=%s
- **asfitas_main.gd:1279** — TRAVEL_TEST back=%s loc=%s floor=%s
- **asfitas_main.gd:1302** — ARQUIVISTA
- **asfitas_main.gd:1317** — EO_TEST eo02=%s eo04=%s eo05=%s eo06=%s
- **asfitas_main.gd:1345** — Ainda funciona, velha.
- **asfitas_main.gd:1348** — ...Ótimo.
- **asfitas_main.gd:1360** — A bateria da câmera morreu.
- **asfitas_main.gd:1369** — ESCONDIDO. C PRENDE A RESPIRAÇÃO. E SAI.
- **asfitas_main.gd:1371** — FORA DO ESCONDERIJO.
- **asfitas_main.gd:1375** — MICROFONE LIGADO.
- **asfitas_main.gd:1375** — MICROFONE DESLIGADO.
- **asfitas_main.gd:1381** — FOCO.
- **asfitas_main.gd:1381** — FOCO LIBERADO.
- **asfitas_main.gd:1388** — FITA 01
- **asfitas_main.gd:1389** — 03/12/2026  03:13
- **asfitas_main.gd:1390** — FITA 01  ·  M MAPA  ·  MIC  ·  R REBOBINAR
- **asfitas_main.gd:1404** — World
- **asfitas_main.gd:1414** — DevLight
- **asfitas_main.gd:1463** — OBJETIVO:
- **asfitas_main.gd:1480** — MAZE_TEST no_layout
- **asfitas_main.gd:1510** — %s ray %s->%s
- **asfitas_main.gd:1517** — %s capsule %s->%s
- **asfitas_main.gd:1530** — spawn %s at %s
- **asfitas_main.gd:1531** — MAZE_TEST rays=%d hits=%d spawns=%d
- **asfitas_main.gd:1533** — MAZE_HIT
- **asfitas_main.gd:1541** — hit_door_*
- **asfitas_main.gd:1541** — Area3D
- **asfitas_main.gd:1716** — A porta atrás de você não está mais lá.
- **asfitas_main.gd:1755** — HideSpot
- **asfitas_main.gd:1760** — ElePresence
- **asfitas_main.gd:1786** — ARQUIVO CONFIDENCIAL  ·  T.U.R.
- **asfitas_main.gd:1822** — Você ainda não tem um mapa.
- **asfitas_main.gd:1848** — O tablet foi guardado. A tela ainda está quente.
- **asfitas_main.gd:1854** — [ASFITAS]
- **asfitas_main.gd:1864** — A lanterna de mesa está apagada. Acenda-a antes de tentar ler o verso.
- **asfitas_main.gd:1867** — TÍQUETE A-0417 — VERSO
- **asfitas_main.gd:1867** — Você vira o tíquete e encosta o papel no vidro da lanterna de mesa. A luz atravessa a fibra. ⏎  ⏎ A grafite aparece no avesso, ainda invertida: ⏎  ⏎ SAMOHT ⏎  ⏎ A dobra esconde o começo do nome. O resto do balcão está vazio. A lanterna continua quente.
- **asfitas_main.gd:1873** — ACHADOS E PERDIDOS  ·  BALCÃO
- **asfitas_main.gd:1877** — CADERNO DE REGISTRO
- **asfitas_main.gd:1877** — Tíquetes de Achados e Perdidos. As datas estão borradas, mas as séries não. ⏎  ⏎ A-0417 — 17/04/5863. Nome coberto pela dobra. ⏎ B-1123 — data ilegível; o nome foi apagado. ⏎ C-0091 — etiqueta rasgada; não dá para ler o nome. ⏎  ⏎ O verso do A-0417 está escrito ao contrário. Há uma lanterna de mesa no balcão, ao lado do caderno. A luz pode revelar a grafite. ⏎  ⏎ A gaveta ao lado tem um cadeado de quatro dígitos. O adesivo diz MMDD.
- **asfitas_main.gd:1885** — ACHADOS E PERDIDOS  ·  BALCÃO
- **asfitas_main.gd:1891** — A lanterna de mesa acende. O vidro está sujo; a luz é suficiente para o papel.
- **asfitas_main.gd:1896** — CARTÃO DE HINO — FRENTE E VERSO
- **asfitas_main.gd:1896** — FRENTE: ⏎ AGALEON → PIEDADE → PERDIÇÃO. ⏎ Acender nesta ordem. A terceira palavra abre a boca do Arquivo. ⏎  ⏎ VERSO: ⏎ O selo de Agaleon tem quatro símbolos. ⏎ Triângulo = Agaleon. ⏎ Olho fechado = Piedade. ⏎ Boca aberta = Perdição. ⏎ Mão virada = o que fica. ⏎  ⏎ A carta do confessionário usa a mesma legenda. Compare os símbolos antes de concluir.
- **asfitas_main.gd:1907** — CAPELA  ·  ALTAR
- **asfitas_main.gd:1912** — MANUAL DE CRIPTOGRAFIA
- **asfitas_main.gd:1912** — Tabela de Vigenère — exemplo de campo. ⏎  ⏎ Chave: AGALEON. ⏎ Texto: POEOERR. ⏎  ⏎ A gaveta do arquivista tem uma fechadura de palavra. O texto cifrado e a chave estão no site; aqui só está o método. ⏎  ⏎ A tabela não resolve a nota por você. A primeira palavra da oração é a chave. A foto do peixe dá o ano.
- **asfitas_main.gd:1919** — ARQUIVO MORTO  ·  MESA DE LEITURA
- **asfitas_main.gd:1924** — A gaveta está aberta. Só o cheiro de papel úmido.
- **asfitas_main.gd:1927** — A gaveta tem uma fechadura de palavra. O manual na mesa explica o método.
- **asfitas_main.gd:1932** — GAVETA DO ARQUIVISTA
- **asfitas_main.gd:1932** — A palavra decifrada. Oito letras. O manual e as quatro conclusões são a chave.
- **asfitas_main.gd:1932** — ARQUIVISTA
- **asfitas_main.gd:1937** — PLANTA DA CASA
- **asfitas_main.gd:1937** — A casa de madeira mede 9,2 m por 5,6 m. Quatro janelas: duas na sala, uma na cozinha, uma no quarto. ⏎  ⏎ A cozinha e a sala não têm porta entre si; o quarto tem. Na parede sul, há uma porta que a maquete não mostra. ⏎  ⏎ A maquete sobre a mesa está na escala 1:50. O papel está úmido e cheira a serragem.
- **asfitas_main.gd:1941** — QUARTO?  ·  MESA DE APOIO
- **asfitas_main.gd:1946** — A maquete tem uma parede a menos que a planta. Leia a planta primeiro.
- **asfitas_main.gd:1949** — MAQUETE — ESCALA 1:50
- **asfitas_main.gd:1949** — Você mede a maquete com a régua de papel. ⏎  ⏎ 18,4 cm × 11,2 cm. Em 1:50, isso dá 9,2 m × 5,6 m — a mesma casa da planta. ⏎  ⏎ A maquete tem três janelas visíveis; a planta tem quatro. A quarta está atrás da parede sul, que tem uma junta fina e não combina com as outras. A parede é falsa. ⏎  ⏎ Atrás dela, uma fita cassete gira ao contrário. O áudio, invertido, diz: “Eu construí isso.”
- **asfitas_main.gd:1955** — QUARTO?  ·  MAQUETE
- **asfitas_main.gd:1960** — A fita está presa atrás da parede falsa. A maquete ainda não foi medida.
- **asfitas_main.gd:1963** — FITA REVERSA
- **asfitas_main.gd:1963** — A fita gira ao contrário. A voz do Carlito, gravada de dentro da casa, se desenrola: ⏎  ⏎ “Eu construí isso. Eu construí isso. Eu construí isso.” ⏎  ⏎ A última repetição é mais nova. A fita continua girando depois que você solta o botão.
- **asfitas_main.gd:1967** — QUARTO?  ·  PAREDE FALSA
- **asfitas_main.gd:1972** — ARQUIVO MORTO — DOCUMENTOS
- **asfitas_main.gd:1972** — FICHA C-13: “Nome: Carlito Pascoal. Idade: 34. Função: guia. Estado: cooperativo. Memória recente: 87% intacta. Observação: ele não se lembra de Oribela nem de Jericó. Manter assim.” ⏎  ⏎ FICHA C-12: “Nome: Oribela Narciso. Idade: 29. Entrada: 5874. Função: Estudante. Classificação: vaso. Estado: estável. Observação: ela ainda chama por Jericó. Não deixar os dois no mesmo corredor.” ⏎  ⏎ LOG DO LINUS: “A crisálida não preserva. Ela substitui. O corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou.” ⏎  ⏎ MEMORANDO T.U.R.: “EXPEDIÇÃO DE RECUPERAÇÃO. Objetivo: reconhecimento do Nível -3. Pagamento: 45 dias.”
- **asfitas_main.gd:1978** — ARQUIVO MORTO  ·  MESA DE LEITURA
- **asfitas_main.gd:1982** — C-13
- **asfitas_main.gd:1983** — FICHA C-13
- **asfitas_main.gd:1983** — PASCOAL, CARLITO. ⏎ Idade: 34. Função: guia. Estado: cooperativo. ⏎ Memória recente: 87% intacta. ⏎ Remorso: sim. ⏎ Observação: a forma alegre ainda tenta. Sedar se necessário.
- **asfitas_main.gd:1987** — ARQUIVO MORTO  ·  FICHA
- **asfitas_main.gd:1989** — FICHA C-12
- **asfitas_main.gd:1989** — NARCISO, ORIBELA. ⏎ Idade: 29. Entrada: 5874. Função: vaso. Estado: estável. ⏎ Observação: ela ainda chama por Jericó. Não deixar os dois no mesmo corredor.
- **asfitas_main.gd:1991** — ARQUIVO MORTO  ·  FICHA
- **asfitas_main.gd:1996** — TOCADOR DE FITAS
- **asfitas_main.gd:1996** — A fita da Oribela gira. ⏎  ⏎ “Eles não são crianças. Eles são o que sobra depois que a crisálida termina.” ⏎  ⏎ A voz não está com raiva. É pior: está cansada.
- **asfitas_main.gd:2000** — ARQUIVO MORTO  ·  VHS
- **asfitas_main.gd:2002** — TOCADOR DE FITAS
- **asfitas_main.gd:2002** — A fita FITA 02 — O. NARCISO não deve ser reproduzida. ⏎  ⏎ Você insere mesmo assim. A tela mostra a Oribela de costas, olhando para uma parede de metal. ⏎  ⏎ “Carlito, eu confiei em você.”
- **asfitas_main.gd:2006** — ARQUIVO MORTO  ·  VHS
- **asfitas_main.gd:2008** — O tocador está vazio. O cabo da TV ainda está quente.
- **asfitas_main.gd:2021** — ENTRE NO ELEVADOR E APERTE O PAINEL
- **asfitas_main.gd:2024** — CHAMAR ELEVADOR
- **asfitas_main.gd:2025** — APERTAR O PAINEL
- **asfitas_main.gd:2026** — USAR O PAINEL INTERNO
- **asfitas_main.gd:2028** — Mapa de arquivo. Escala de merda, mas dá pra ler. O painel do elevador acendeu.
- **asfitas_main.gd:2043** — As portas abriram. O painel está aceso; escolha o andar.
- **asfitas_main.gd:2049** — CinematicCamera
- **asfitas_main.gd:2092** — CAMERA_TEST pos_saved=%s yaw_saved=%s cinematic_restored=%s cine_null=%s
- **asfitas_main.gd:2098** — hit_door_*
- **asfitas_main.gd:2098** — Area3D
- **asfitas_main.gd:2125** — DOOR_TEST name=%s ok=%s side=%s prompt=%s live=%s
- **asfitas_main.gd:2126** — DOORS_TEST total=%d passed=%d
- **asfitas_main.gd:2156** — CALL_TEST lift_floor=%d open=%s prompt=%s prompt_enabled=%s panel_before=%s panel_after=%s panel_again=%s pad_enabled=%s
- **asfitas_main.gd:2166** — MAP_OPEN active=%s layer=%s player_floor=%s
- **asfitas_main.gd:2180** — A caixa já foi aberta. O tablet não está mais aqui.
- **asfitas_main.gd:2186** — CAIXA 034 — DEPÓSITO 7
- **asfitas_main.gd:2187** — Três dígitos. O áudio do arquivo separou o andar do fecho; aqui só o fecho importa.
- **asfitas_main.gd:2206** — ELEVADOR JÁ ESTÁ AQUI
- **asfitas_main.gd:2207** — ELEVADOR JÁ ESTÁ AQUI
- **asfitas_main.gd:2208** — USAR O PAINEL INTERNO
- **asfitas_main.gd:2209** — O elevador já está neste andar. Entre e use o painel interno.
- **asfitas_main.gd:2218** — O elevador está vindo. Aguarde as portas.
- **asfitas_main.gd:2224** — ELEVADOR JÁ ESTÁ AQUI
- **asfitas_main.gd:2225** — ELEVADOR JÁ ESTÁ AQUI
- **asfitas_main.gd:2226** — USAR O PAINEL INTERNO
- **asfitas_main.gd:2232** — As portas abriram. Entre e aperte o painel interno.
- **asfitas_main.gd:2240** — O painel interno está sem energia. O mapa na parede é a única coisa que resta.
- **asfitas_main.gd:2286** — O painel está morto. O mapa na parede é a única coisa que resta.
- **asfitas_main.gd:2298** — O 11 está sem carga. O elevador recusa o destino.
- **asfitas_main.gd:2306** — Este andar não tem parada.
- **asfitas_main.gd:2346** — ELEVADOR JÁ ESTÁ AQUI
- **asfitas_main.gd:2347** — APERTAR O PAINEL
- **asfitas_main.gd:2348** — USAR O PAINEL INTERNO
- **asfitas_main.gd:2367** — floor_%d
- **asfitas_main.gd:2373** — Não responde.
- **asfitas_main.gd:2375** — O painel está morto. O mapa na parede é a única coisa que resta.
- **asfitas_main.gd:2382** — VÁ ATÉ OS ACHADOS E PERDIDOS
- **asfitas_main.gd:2383** — BILHETE — G. VOLTORN
- **asfitas_main.gd:2383** — Sr. Linus, ⏎  ⏎ Encontrei a chave do seu armário nos corredores. Creio que tenha caído de seu jaleco. Irei levá-la a sala de achados e perdidos, pois não é seguro deixar ela apenas em sua sala. ⏎  ⏎ Encarecidamente, ⏎ Glados Voltorn
- **asfitas_main.gd:2388** — PAPEL AMASSADO  ·  MESA DO ESCRITÓRIO
- **asfitas_main.gd:2392** — QUADRO DE CORTIÇA
- **asfitas_main.gd:2392** — Fotos da equipe. Um mapa da estação com o nível -3 riscado. Um recorte de jornal: “DESAPARECIMENTOS NO SUBTERRÂNEO — T.U.R. NÃO COMENTA”. ⏎  ⏎ No canto, a foto de Linus com um peixe dourado. No verso, a caneta: “Piedade — 1998–2004”.
- **asfitas_main.gd:2394** — ESCRITÓRIO  ·  PAREDE NORTE
- **asfitas_main.gd:2398** — NOTA AMARELA
- **asfitas_main.gd:2398** — POEOERR ⏎  ⏎ (tabela do Arquivo) ⏎  ⏎ A letra é miúda e apressada. É a única coisa na mesa que não parece burocracia.
- **asfitas_main.gd:2402** — ESCRITÓRIO  ·  MESA DO LINUS
- **asfitas_main.gd:2407** — CALENDÁRIO
- **asfitas_main.gd:2407** — Um calendário de 5913, preso com fita. ⏎  ⏎ Dia 12 de julho circulado a caneta. Ao lado, a anotação: “ENTREGA”. ⏎  ⏎ O resto dos dias está borrado. A única data legível é 12/07.
- **asfitas_main.gd:2411** — ESCRITÓRIO  ·  PAREDE SUL
- **asfitas_main.gd:2416** — FOTO DO PEIXE
- **asfitas_main.gd:2416** — Linus e um peixe dourado, num aquário pequeno demais. ⏎  ⏎ No verso, em tinta azul: “Piedade — 1998–2004”. ⏎  ⏎ O peixe é a única coisa na foto que parece feliz.
- **asfitas_main.gd:2420** — ESCRITÓRIO  ·  QUADRO DE CORTIÇA
- **asfitas_main.gd:2424** — Não há linha externa. A voz do outro lado é a sua.
- **asfitas_main.gd:2430** — DESKTOP DO LINUS
- **asfitas_main.gd:2430** — CHRYSALIS_PROTOCOL.txt ⏎ SUBJECTS.csv ⏎ FITA_01.log ⏎ CARTA_GLADOS.txt ⏎ FE-009.txt ⏎  ⏎ O diagrama das válvulas está aberto no canto da tela.
- **asfitas_main.gd:2436** — L. LYNNUS  ·  SESSÃO ATIVA
- **asfitas_main.gd:2446** — ENCONTRE A CHAVE DO ARMÁRIO NO ARQUIVO
- **asfitas_main.gd:2447** — Trancado. A chave não está aqui. O bilhete fala dos Achados; o caderno dos Achados corrige: Arquivo, caixa 13.
- **asfitas_main.gd:2454** — ARMÁRIO DO DR. LINUS
- **asfitas_main.gd:2454** — Um fusível de porcelana. ⏎ Uma Polaroid do Carlito com cinco pessoas. Oribela está no canto, sorrindo. Atrás: “A ÚLTIMA — ANTES”. ⏎ Uma fita VHS sem etiqueta. ⏎ Um cartão de oração: AGALEON → PIEDADE → PERDIÇÃO.
- **asfitas_main.gd:2457** — ARMÁRIO  ·  ESCRITÓRIO
- **asfitas_main.gd:2462** — A gaveta está vazia. Só o cheiro de metal.
- **asfitas_main.gd:2467** — GAVETA — VOLTORN, G.
- **asfitas_main.gd:2467** — A etiqueta pede MMDD: mês e dia. O calendário da parede do Escritório marca a data.
- **asfitas_main.gd:2475** — Oito discos. A palavra não está aqui. A capela é o único lugar onde ele não entra.
- **asfitas_main.gd:2480** — PORTA DO ARQUIVO
- **asfitas_main.gd:2480** — Oito discos. A terceira palavra da oração abre a boca.
- **asfitas_main.gd:2480** — PERDICAO
- **asfitas_main.gd:2486** — ABRA O ARQUIVO
- **asfitas_main.gd:2487** — MISSAL DE AGALEON
- **asfitas_main.gd:2487** — Agaleon, que sela o ninho; ⏎ Piedade, que fecha os olhos; ⏎ Perdição, que abre a boca. ⏎  ⏎ Que o que está dentro não saia; que o que está fora não entre; que a crisálida se lembre de nós. ⏎  ⏎ A terceira palavra está sublinhada a lápis: PERDICAO.
- **asfitas_main.gd:2493** — CAPELA  ·  ALTAR
- **asfitas_main.gd:2498** — O confessionário está vazio.
- **asfitas_main.gd:2501** — O confessionário está trancado. A ordem das velas do cartão de hino ainda não foi cumprida.
- **asfitas_main.gd:2505** — CONFESSIONÁRIO
- **asfitas_main.gd:2505** — Um cabo de válvula, ainda com graxa. ⏎  ⏎ Uma nota do Linus, presa na madeira: “Eu não sou religioso. Mas essa capela é o único lugar onde ele não entra. Se você chegou até aqui, pegue o cabo. A máquina precisa dele. E não confie na Piedade.” ⏎  ⏎ Sob a nota, uma carta antiga: “A salvação era um acordo, não uma promessa. — Agaleon.” Os quatro símbolos do selo estão no rodapé.
- **asfitas_main.gd:2509** — CAPELA  ·  CONFESSIONÁRIO
- **asfitas_main.gd:2514** — As velas já estão acesas.
- **asfitas_main.gd:2525** — As velas apagam. Um coro invertido vem da porta. Ele espera.
- **asfitas_main.gd:2534** — ABRA A CAIXA 13 NO ARQUIVO
- **asfitas_main.gd:2535** — ALTAR DE AGALEON
- **asfitas_main.gd:2535** — As três velas acendem na ordem. ⏎  ⏎ O compartimento sob o altar abre com um clique seco. Dentro, uma chave de fenda, ainda fria. ⏎  ⏎ Atrás de você, a porta da capela range. Ninguém entra.
- **asfitas_main.gd:2539** — CAPELA  ·  ALTAR
- **asfitas_main.gd:2541** — A vela de
- **asfitas_main.gd:2541** — acende. A ordem continua.
- **asfitas_main.gd:2546** — A caixa 13 está vazia.
- **asfitas_main.gd:2549** — O selo de Agaleon está intacto. A chave de fenda está na capela.
- **asfitas_main.gd:2555** — VOLTE AO ESCRITÓRIO E ABRA O ARMÁRIO
- **asfitas_main.gd:2556** — CAIXA 13
- **asfitas_main.gd:2556** — O selo racha e a caixa abre. ⏎  ⏎ Dentro: ⏎ — a chave do armário do Dr. Linus; ⏎ — um fusível de porcelana; ⏎ — um recibo de Jericó, com a data da última entrega. ⏎  ⏎ No fundo, uma etiqueta: C-13 — PASCOAL, CARLITO.
- **asfitas_main.gd:2563** — ARQUIVO MORTO  ·  FUNDO
- **asfitas_main.gd:2568** — A caixa de música está aberta. O fusível já foi levado.
- **asfitas_main.gd:2573** — CAIXA DE MÚSICA
- **asfitas_main.gd:2573** — Cinco teclas. As três primeiras notas vieram da partitura; as duas últimas, do móbile. Digite os números na ordem.
- **asfitas_main.gd:2579** — fusivel_%d
- **asfitas_main.gd:2582** — Faltam fusíveis. O painel tem três slots; você tem %d.
- **asfitas_main.gd:2585** — Os três fusíveis entram. O painel ainda está apagado. A válvula principal precisa ser fechada.
- **asfitas_main.gd:2586** — FECHE A VÁLVULA: C → A → B
- **asfitas_main.gd:2593** — A válvula não gira. Falta o cabo do confessionário.
- **asfitas_main.gd:2596** — O painel está morto. Três fusíveis primeiro.
- **asfitas_main.gd:2599** — C
- **asfitas_main.gd:2599** — A
- **asfitas_main.gd:2599** — B
- **asfitas_main.gd:2603** — Vapor. A ordem está errada. Os manômetros dizem A=2, B=3, C=1.
- **asfitas_main.gd:2609** — ENTRE NO ELEVADOR DE CARGA
- **asfitas_main.gd:2610** — O vapor para. O gerador liga. O elevador de carga abre.
- **asfitas_main.gd:2615** — BANCADA DE REVELAÇÃO
- **asfitas_main.gd:2615** — Três slots gravados na madeira: MEU, DELES, O QUE NÃO É MEU. ⏎  ⏎ A câmera pertence a Carlito. ⏎ A foto pertence a Jericó e Oribela. ⏎ O recibo e o grampo não pertencem a ele. ⏎  ⏎ Quando a combinação se encaixa, a parede atrás da bancada se abre.
- **asfitas_main.gd:2621** — QUARTO?  ·  ESTÚDIO
- **asfitas_main.gd:2623** — ATRAVESSE A PAREDE
- **asfitas_main.gd:2624** — A parede se abre. O corredor de metal e ouro espera.
- **asfitas_main.gd:2629** — O elevador de carga está morto. A válvula principal ainda não foi fechada.
- **asfitas_main.gd:2636** — A parede ainda está fechada. A bancada espera uma resposta.
- **asfitas_main.gd:2647** — A CRISÁLIDA
- **asfitas_main.gd:2647** — O rosto do “Ele” é o seu, mais velho, com os olhos fechados. ⏎  ⏎ “Você chegou. Eu sabia.” ⏎ “A porta não abre para quem entra. A porta abre para quem fica.” ⏎ “Você pode olhar. Ou pode fechar os olhos. Os dois funcionam. Um dói menos.” ⏎  ⏎ A forma alegre espera dentro da crisálida.
- **asfitas_main.gd:2654** — FECHAR OS OLHOS E ACEITAR A FORMA ALEGRE
- **asfitas_main.gd:2655** — FILMAR O “ELE” DE FRENTE
- **asfitas_main.gd:2672** — FINAL — RESISTIR
- **asfitas_main.gd:2672** — Você levanta a câmera e filma o rosto dele de frente. ⏎  ⏎ A forma alegre grita. O Carlito frio diz: “Eu não sou mais ele.” ⏎  ⏎ A crisálida se abre. A fita queima. A tela vai a estática. ⏎  ⏎ A Voz falha: “Obrigado pelo seu trabalho, Carlito. Nos vemos em sua crisálida.” ⏎  ⏎ A câmera cai. Uma mão a pega. “Agora eu vou falar.”
- **asfitas_main.gd:2682** — FINAL — PIEDADE
- **asfitas_main.gd:2682** — Você fecha os olhos e deixa a forma alegre voltar. ⏎  ⏎ O Carlito sorri. A crisálida se fecha. A última imagem é ele rindo, como antes, enquanto o “Ele” veste o corpo frio. ⏎  ⏎ A Voz é gentil: “Obrigado pelo seu trabalho, Carlito. Nos vemos em sua crisálida.”
- **asfitas_main.gd:2694** — FITA 01  ·  FIM DO ARQUIVO
- **asfitas_main.gd:2741** — DESKTOP DO LINUS
- **asfitas_main.gd:2741** — CHRYSALIS_PROTOCOL.txt ⏎ SUBJECTS.csv ⏎ FITA_01.log ⏎ CARTA_GLADOS.txt ⏎ FE-009.txt ⏎  ⏎ O diagrama das válvulas está aberto no canto da tela. ⏎  ⏎ C-13 — PASCOAL, CARLITO. ⏎ C-12 — NARCISO, ORIBELA. Entrada: 5874.
- **asfitas_main.gd:2750** — L. LYNNUS  ·  SESSÃO ATIVA
- **asfitas_main.gd:2753** — ABRIR O TABLET
- **asfitas_main.gd:2754** — O que? O meu video? Por que ele ta aqui?
- **asfitas_main.gd:2759** — GAVETA DO ARQUIVISTA
- **asfitas_main.gd:2759** — A palavra MINERVA entra nos discos. A gaveta abre. ⏎  ⏎ Dentro, uma ficha sem número e uma fotografia de Oribela com a ficha C-12. No verso: “A última — antes”. ⏎  ⏎ O arquivista não assina. O nome está carimbado na madeira, como se alguém o tivesse arrancado.
- **asfitas_main.gd:2763** — ARQUIVO MORTO  ·  GAVETA
- **asfitas_main.gd:2769** — VÁ À CAPELA E LEIA O MISSAL
- **asfitas_main.gd:2770** — GAVETA — VOLTORN, G.
- **asfitas_main.gd:2770** — Dentro não está a chave. Está um caderno de transferências: ⏎  ⏎ “Chave do armário do Dr. Linus — recebida em 12/07; transferida para o Arquivo Morto, caixa 13. A porta do Arquivo abre com a terceira palavra da oração de Agaleon.” ⏎  ⏎ Também: um grampo de cabelo da Oribela e uma fita VHS: FITA 02 — O. NARCISO — NÃO REPRODUZIR.
- **asfitas_main.gd:2774** — ACHADOS E PERDIDOS  ·  GAVETA
- **asfitas_main.gd:2777** — PORTA DO ARQUIVO
- **asfitas_main.gd:2777** — Os oito discos giram. A palavra PERDICAO abre a boca. ⏎  ⏎ A porta cede com um clique hidráulico. O corredor de estantes se abre no escuro.
- **asfitas_main.gd:2779** — ARQUIVO MORTO  ·  PORTA
- **asfitas_main.gd:2784** — LEVE OS TRÊS FUSÍVEIS À SALA DE MÁQUINAS
- **asfitas_main.gd:2785** — CAIXA DE MÚSICA
- **asfitas_main.gd:2785** — A melodia 3-1-4-2-5 toca uma última vez. ⏎  ⏎ A caixa abre: um fusível de porcelana e uma fita cassete. ⏎  ⏎ A voz da Oribela, baixa: “Eles não são crianças. Eles são o que sobra depois que a crisálida termina.”
- **asfitas_main.gd:2789** — ENFERMARIA  ·  BERÇÁRIO
- **asfitas_main.gd:2793** — A fechadura recusa. Tentativa %d. O corredor parece mais perto.

### `room.gd`

- **room.gd:18** — Sala
- **room.gd:70** — Escritório
- **room.gd:72** — Sala dos Arquivos
- **room.gd:74** — Saída
- **room.gd:76** — Arquivo Morto
- **room.gd:78** — Enfermaria
- **room.gd:80** — Livraria
- **room.gd:82** — Capela
- **room.gd:84** — Caldeira
- **room.gd:86** — Quarto de Carlito
- **room.gd:88** — Manutenção
- **room.gd:108** — RAM-99%d
- **room.gd:110** — O registro desta sala não foi encontrado no arquivo.
- **room.gd:111** — CÓDIGO
- **room.gd:112** — Nada. A sala estava vazia.
- **room.gd:324** — DeskCRT_L
- **room.gd:325** — DeskCRT_R
- **room.gd:400** — WallClock
- **room.gd:401** — Radio
- **room.gd:402** — Plant
- **room.gd:403** — Box
- **room.gd:405** — WallClock
- **room.gd:407** — Box
- **room.gd:409** — Box
- **room.gd:410** — Box
- **room.gd:413** — WallClock
- **room.gd:414** — Plant
- **room.gd:416** — WallClock
- **room.gd:417** — Books
- **room.gd:419** — WallClock
- **room.gd:420** — Plant
- **room.gd:422** — SecurityCamera
- **room.gd:423** — Barrel
- **room.gd:425** — Barrel
- **room.gd:426** — Box
- **room.gd:428** — Plant
- **room.gd:435** — FloorPapers
- **room.gd:442** — Shelf
- **room.gd:448** — ShelfBooks
- **room.gd:450** — Binder
- **room.gd:475** — OfficeDesk
- **room.gd:478** — DeskPapers
- **room.gd:479** — Clipboard
- **room.gd:480** — Stationery
- **room.gd:481** — DeskBinder
- **room.gd:485** — Bed
- **room.gd:490** — Cabinet
- **room.gd:492** — CabinetBox
- **room.gd:496** — OfficeSafe
- **room.gd:513** — SafeDocument
- **room.gd:543** — COFRE 04
- **room.gd:578** — ABRIR COFRE
- **room.gd:611** — CHAVE DO ARQUIVO obtida. Ela abre a Sala dos Arquivos.
- **room.gd:613** — O cofre está aberto. A chave do Arquivo já está com você.
- **room.gd:618** — Chair
- **room.gd:622** — DeskLamp
- **room.gd:735** — Wardrobe
- **room.gd:742** — Crate
- **room.gd:919** — FireExit
- **room.gd:937** — SAÍDA
- **room.gd:964** — SAÍDA — TRANCADA
- **room.gd:964** — VOLTAR AO CORREDOR
- **room.gd:968** — A SAÍDA ESTÁ TRANCADA. A chave de latão está na Sala dos Arquivos.
- **room.gd:983** — TerminalDesk
- **room.gd:984** — TerminalCRT
- **room.gd:1007** — REGISTRO\n%s
- **room.gd:1007** — RAM
- **room.gd:1024** — CONSULTAR REGISTRO
- **room.gd:1071** — ARQUIVO // TERMINAL 04
- **room.gd:1080** — [ ON-LINE ]
- **room.gd:1087** — > ABRINDO REGISTRO... OK
- **room.gd:1129** — RESPOSTA
- **room.gd:1137** — …
- **room.gd:1172** — ENVIAR
- **room.gd:1174** — FECHAR
- **room.gd:1178** — ENTER ENVIA  ·  ESC FECHA  ·  CAMPO 01/%02d
- **room.gd:1198** — [ %s ]
- **room.gd:1255** — ERRO 0x04 // REGISTRO REJEITADO — CAMPO %s
- **room.gd:1260** — OK // REGISTRO GRAVADO
- **room.gd:1262** — O arquivo registrou sua resposta.
- **room.gd:1267** — ·
- **room.gd:1268** — RAM
- **room.gd:1269** — registro:%s
- **room.gd:1269** — RAM
- **room.gd:1271** — CHAVE DA SAÍDA obtida. A placa verde está no fim do corredor.
- **room.gd:1283** — á
- **room.gd:1283** — à
- **room.gd:1283** — â
- **room.gd:1283** — ã
- **room.gd:1283** — é
- **room.gd:1283** — ê
- **room.gd:1283** — í
- **room.gd:1283** — ó
- **room.gd:1283** — ô
- **room.gd:1283** — õ
- **room.gd:1283** — ú
- **room.gd:1283** — ç
- **room.gd:1290** — Registro %s anexado ao seu arquivo.
- **room.gd:1300** — SFX

### `world_builder.gd`

- **world_builder.gd:322** — ANDAR %d
- **world_builder.gd:323** — ENTRE NO ELEVADOR
- **world_builder.gd:329** — ANDAR %d
- **world_builder.gd:336** — SAÍDA PELO ELEVADOR
- **world_builder.gd:340** — ANDAR 7 — DEPÓSITO
- **world_builder.gd:341** — ABRIR A CAIXA 034
- **world_builder.gd:347** — ANDAR 7  ·  DEPÓSITO
- **world_builder.gd:380** — ABRIR A CAIXA 034
- **world_builder.gd:388** — SAÍDA PELO ELEVADOR
- **world_builder.gd:451** — ABRIR —
- **world_builder.gd:463** — A porta está emperrada. A caixa de música ainda não foi aberta.
- **world_builder.gd:466** — O elevador de carga não responde. Feche a válvula principal primeiro.
- **world_builder.gd:469** — A parede está fechada. A bancada espera uma resposta.
- **world_builder.gd:473** — A fechadura cede.
- **world_builder.gd:476** — Trancada.
- **world_builder.gd:476** — A chave não está aqui.
- **world_builder.gd:476** — Não cede.
- **world_builder.gd:492** — EXTINTOR
- **world_builder.gd:494** — MANUTEN
- **world_builder.gd:496** — SAÍDA
- **world_builder.gd:498** — ARMÁRIO
- **world_builder.gd:500** — GAVETA
- **world_builder.gd:502** — MAPA DO LABIRINTO
- **world_builder.gd:504** — ANDAR
- **world_builder.gd:504** — ELEVADOR
- **world_builder.gd:671** — RETIRAR MAPA
- **world_builder.gd:736** — [ASFITAS] GLTF falhou: %s (%s)
- **world_builder.gd:746** — *
- **world_builder.gd:746** — MeshInstance3D
- **world_builder.gd:761** — Door_
- **world_builder.gd:772** — Elevator
- **world_builder.gd:779** — LiftDoorBlocker
- **world_builder.gd:877** — ANDARES
- **world_builder.gd:883** — USAR O PAINEL INTERNO
- **world_builder.gd:890** — VinishElevator
- **world_builder.gd:894** — Door_L
- **world_builder.gd:895** — Door_R
- **world_builder.gd:919** — sombra de contato
- **world_builder.gd:921** — ELEVADOR
- **world_builder.gd:927** — ABRIR ELEVADOR
- **world_builder.gd:927** — CHAMAR ELEVADOR
- **world_builder.gd:931** — APERTAR O PAINEL
- **world_builder.gd:935** — Elevator
- **world_builder.gd:942** — Elevator
- **world_builder.gd:949** — Elevator
- **world_builder.gd:956** — Elevator
- **world_builder.gd:963** — Elevator
- **world_builder.gd:974** — Elevator
- **world_builder.gd:982** — [LIFT] open ignored left=%s right=%s
- **world_builder.gd:987** — [LIFT] opening
- **world_builder.gd:1008** — ARMÁRIO
- **world_builder.gd:1059** — EXAMINAR —
- **world_builder.gd:1082** — CORREDOR DE PEDRA
- **world_builder.gd:1083** — PROCURAR UMA SAÍDA
- **world_builder.gd:1180** — MAPA DO LABIRINTO
- **world_builder.gd:1207** — A porta está soldada por dentro. O cheiro de óleo vem da fresta.
- **world_builder.gd:1209** — PORTA DA MANUTENÇÃO — TRANCADA
- **world_builder.gd:1210** — MANUTENÇÃO
- **world_builder.gd:1247** — EXTINTOR
- **world_builder.gd:1278** — LABIRINTO
- **world_builder.gd:1279** — VÁ PARA O ESCRITÓRIO
- **world_builder.gd:1282** — [ASFITAS] data/labyrinth_layout.json ausente ou inválido
- **world_builder.gd:1326** — S
- **world_builder.gd:1330** — W
- **world_builder.gd:1332** — E
- **world_builder.gd:1334** — N
- **world_builder.gd:1341** — VOLTAR AO CORREDOR
- **world_builder.gd:1341** — ENTRAR —
- **world_builder.gd:1358** — ESCUTAR O RÁDIO
- **world_builder.gd:1359** — O rádio chia. Uma voz muito baixa: “...não olhe...”
- **world_builder.gd:1361** — ScriptedShadow
- **world_builder.gd:1366** — OLHAR
- **world_builder.gd:1367** — A silhueta não se move enquanto você filma. A voz: “Não olhe. Prossiga.”
- **world_builder.gd:1401** — S
- **world_builder.gd:1402** — W
- **world_builder.gd:1404** — E
- **world_builder.gd:1406** — N
- **world_builder.gd:1426** — ACHADOS E PERDIDOS
- **world_builder.gd:1427** — ENCONTRAR A CHAVE DO ARMÁRIO
- **world_builder.gd:1452** — TOCAR O SINO
- **world_builder.gd:1453** — O sino toca sozinho. A luz pisca. Alguma coisa parou na porta.
- **world_builder.gd:1458** — LER O CADERNO
- **world_builder.gd:1463** — ACENDER A LANTERNA
- **world_builder.gd:1467** — ABRIR A GAVETA
- **world_builder.gd:1470** — LABIRINTO
- **world_builder.gd:1470** — VOLTAR AO LABIRINTO
- **world_builder.gd:1478** — EXAMINAR O URSO
- **world_builder.gd:1479** — Um urso de pelúcia com etiqueta C-09. A criança não está aqui.
- **world_builder.gd:1487** — LostShadow
- **world_builder.gd:1492** — OLHAR
- **world_builder.gd:1493** — Ele não atravessa o selo da capela. A voz: “Ele gosta de pessoas.”
- **world_builder.gd:1498** — CAPELA DE AGALEON
- **world_builder.gd:1499** — LEIA O MISSAL
- **world_builder.gd:1513** — CAPELA
- **world_builder.gd:1513** — VOLTAR AO LABIRINTO
- **world_builder.gd:1541** — EXAMINAR AGALEON
- **world_builder.gd:1542** — Um olho fechado dentro de um triângulo. A pedra está morna.
- **world_builder.gd:1545** — LER O MISSAL
- **world_builder.gd:1548** — LER O CARTÃO DE HINO
- **world_builder.gd:1552** — ENTRAR NO CONFESSIONÁRIO
- **world_builder.gd:1569** — ACENDER
- **world_builder.gd:1573** — TOCAR O SINO
- **world_builder.gd:1574** — O sino ecoa por toda a estação. A corda quebra. O corredor escuta.
- **world_builder.gd:1727** — ESCRITÓRIO DO DR. LINUS
- **world_builder.gd:1728** — PROCURAR A CHAVE DO ARMÁRIO
- **world_builder.gd:1743** — ESCRITÓRIO
- **world_builder.gd:1743** — VOLTAR AO LABIRINTO
- **world_builder.gd:1776** — USAR O LAPTOP
- **world_builder.gd:1800** — LER A NOTA AMARELA
- **world_builder.gd:1802** — LER O BILHETE
- **world_builder.gd:1804** — ARMÁRIO
- **world_builder.gd:1835** — EXAMINAR O QUADRO
- **world_builder.gd:1837** — EXAMINAR O CALENDÁRIO
- **world_builder.gd:1838** — EXAMINAR A FOTO
- **world_builder.gd:1872** — ATENDER / DISCAR
- **world_builder.gd:1889** — ARQUIVO MORTO
- **world_builder.gd:1890** — ENCONTRE A CAIXA 13
- **world_builder.gd:1904** — LER O MANUAL DE CRIPTOGRAFIA
- **world_builder.gd:1908** — GAVETA 03
- **world_builder.gd:1909** — ABRIR A GAVETA 03
- **world_builder.gd:1935** — COLOCAR UMA FITA
- **world_builder.gd:1944** — ABRIR A CAIXA 13
- **world_builder.gd:1949** — LER OS DOCUMENTOS
- **world_builder.gd:1952** — LER A FICHA C-13
- **world_builder.gd:1952** — C-13
- **world_builder.gd:1954** — LER A FICHA C-12
- **world_builder.gd:1954** — C-12
- **world_builder.gd:1956** — ARQUIVO MORTO
- **world_builder.gd:1956** — VOLTAR AO LABIRINTO
- **world_builder.gd:1969** — OLHAR
- **world_builder.gd:1970** — O vulto está entre as estantes. Quando a câmera sobe, ele já não está.
- **world_builder.gd:1975** — ENFERMARIA
- **world_builder.gd:1976** — RESTAURE A ENERGIA
- **world_builder.gd:1999** — TOCAR A CAIXA DE MÚSICA
- **world_builder.gd:2006** — LER O QUADRO DE MEDICAÇÃO
- **world_builder.gd:2007** — C-13 está riscado. C-12 tem uma flor desenhada ao lado. Os outros nomes foram apagados.
- **world_builder.gd:2009** — EXAMINAR O URSO
- **world_builder.gd:2010** — Urso de pelúcia com etiqueta C-09. O pelo está úmido.
- **world_builder.gd:2012** — SALA DE MÁQUINAS
- **world_builder.gd:2012** — ENTRAR NA SALA DE MÁQUINAS
- **world_builder.gd:2022** — OLHAR PELO VIDRO
- **world_builder.gd:2023** — O vulto está atrás do vidro. Você levanta a câmera. Ele recua.
- **world_builder.gd:2028** — SALA DE MÁQUINAS
- **world_builder.gd:2029** — RESTAURE A ENERGIA
- **world_builder.gd:2037** — CALDEIRA 1
- **world_builder.gd:2037** — CALDEIRA 2
- **world_builder.gd:2037** — CALDEIRA 3
- **world_builder.gd:2049** — INSERIR OS FUSÍVEIS
- **world_builder.gd:2051** — C
- **world_builder.gd:2051** — A
- **world_builder.gd:2051** — B
- **world_builder.gd:2057** — GIRAR VÁLVULA
- **world_builder.gd:2078** — CARGA
- **world_builder.gd:2079** — ENTRAR NO ELEVADOR DE CARGA
- **world_builder.gd:2122** — LABIRINTO
- **world_builder.gd:2122** — VOLTAR AO LABIRINTO
- **world_builder.gd:2245** — BoilerCollision_
- **world_builder.gd:2387** — FUSÍVEIS
- **world_builder.gd:2391** — QUARTO?
- **world_builder.gd:2392** — SEPARE O QUE É SEU
- **world_builder.gd:2406** — QUARTO?
- **world_builder.gd:2406** — VOLTAR ÀS MÁQUINAS
- **world_builder.gd:2415** — EXAMINAR A BANCADA
- **world_builder.gd:2436** — LER A PLANTA DA CASA
- **world_builder.gd:2456** — MEDIR A MAQUETE
- **world_builder.gd:2474** — OUVIR A FITA REVERSA
- **world_builder.gd:2514** — ATRAVESSAR A PAREDE
- **world_builder.gd:2523** — CRISÁLIDA
- **world_builder.gd:2524** — OLHE OU FECHE OS OLHOS
- **world_builder.gd:2571** — ENCARAR A CRISÁLIDA
- **world_builder.gd:2593** — [AUDIT-ROOM] %s spawn=%s yaw=%s
- **world_builder.gd:2596** — [AUDIT-HIT] %s pos=%s
- **world_builder.gd:2604** — *
- **world_builder.gd:2604** — MeshInstance3D
- **world_builder.gd:2610** — *
- **world_builder.gd:2610** — StaticBody3D
- **world_builder.gd:2612** — [AUDIT-PROP] %s pos=%s aabb_min_y=%.3f size=%s bodies=%d dist_spawn=%.3f

### `desktop_ui.gd`

- **desktop_ui.gd:5** — menu de jogo
- **desktop_ui.gd:14** — Eris, ⏎  ⏎ Só você teria o acesso pra ler isso então... Você estar aqui e ler isso é porque deu muita merda, não é? Não vou me precipitar e pensar que você veio parar aqui. Então vou ser rápido. ⏎  ⏎ Basicamente, eu achei duas fitas aqui. Uma do Carlito e uma da Oribela. Não sei se você já sabe sobre mas Carlito era uma pessoa que eu achei uns vídeos a um tempo atrás. Tava tudo no server da base. Os da Oribela também. Provavelmente se você já saiu você já leu mas ok ta bom. Enfim, tem fitas. ⏎  ⏎ Eu vou sair do 4 andar e tentar concluir uma teoria minha. Vou deixar uma câmera no peito gravando minha visão e deixar aqui a gravação. Se der bosta então você vai ver o porquê.
- **desktop_ui.gd:129** — KALI-OS  //  ARQUIVO PESSOAL
- **desktop_ui.gd:141** — ⊘ SEM REDE
- **desktop_ui.gd:148** — BAT 13%
- **desktop_ui.gd:172** — ▣
- **desktop_ui.gd:172** — FITAS
- **desktop_ui.gd:173** — ▤
- **desktop_ui.gd:173** — LEIA-ME.txt
- **desktop_ui.gd:174** — ▶
- **desktop_ui.gd:174** — PLAYER
- **desktop_ui.gd:175** — ⚙
- **desktop_ui.gd:175** — SISTEMA
- **desktop_ui.gd:176** — ▧
- **desktop_ui.gd:176** — LIXEIRA
- **desktop_ui.gd:176** — A lixeira contém 1 arquivo: nao_abra.txt
- **desktop_ui.gd:177** — ⏻
- **desktop_ui.gd:177** — DESLIGAR
- **desktop_ui.gd:235** — FITAS   ·   LEIA-ME.txt   ·   PLAYER
- **desktop_ui.gd:243** — 4º ANDAR  //  LABIRINTO
- **desktop_ui.gd:273** — FITAS
- **desktop_ui.gd:273** — LEIA-ME.txt
- **desktop_ui.gd:273** — SISTEMA
- **desktop_ui.gd:273** — DESLIGAR
- **desktop_ui.gd:279** — ◈  INICIAR
- **desktop_ui.gd:293** — FITAS
- **desktop_ui.gd:293** — LEIA-ME
- **desktop_ui.gd:293** — PLAYER
- **desktop_ui.gd:293** — SISTEMA
- **desktop_ui.gd:312** — ⊘ SEM REDE   ·   03:13
- **desktop_ui.gd:333** — LEIA-ME.txt
- **desktop_ui.gd:336** — LEIA-ME FECHADO  ·  FITAS DISPONÍVEIS
- **desktop_ui.gd:353** — ARQUIVO ABERTO NA INICIALIZAÇÃO  ·  [ESC] FECHA
- **desktop_ui.gd:362** — FITAS
- **desktop_ui.gd:371** — 3 ARQUIVOS  ·  1 BLOQUEADO  ·  1 EM GRAVAÇÃO
- **desktop_ui.gd:394** — SISTEMA > CONFIGURAÇÕES
- **desktop_ui.gd:402** — VOLUME GERAL
- **desktop_ui.gd:406** — MÚSICA
- **desktop_ui.gd:410** — INTENSIDADE VHS
- **desktop_ui.gd:413** — LEGENDAS
- **desktop_ui.gd:416** — FOTOSSENSIBILIDADE
- **desktop_ui.gd:421** — SAIR DO JOGO
- **desktop_ui.gd:434** — A gravação da FITA_03 continua em segundo plano.\nA bateria cai enquanto a tela está ligada.
- **desktop_ui.gd:454** — LEIA-ME ABERTO  ·  [ESC] FECHA
- **desktop_ui.gd:477** — A TELA APAGOU.\n\nALGO SE MOVE FORA DO CÍRCULO DE LUZ.\n\nCLIQUE PARA ACENDER.
- **desktop_ui.gd:498** — Root
- **desktop_ui.gd:523** — ×
- **desktop_ui.gd:533** — Content
- **desktop_ui.gd:542** — Body
- **desktop_ui.gd:572** — Body
- **desktop_ui.gd:598** — LEIA-ME.txt  ·  [ESC] FECHA
- **desktop_ui.gd:605** — FITAS  ·  SELECIONE UM ARQUIVO
- **desktop_ui.gd:609** — PLAYER DE MÍDIA  ·  NENHUM ARQUIVO ABERTO
- **desktop_ui.gd:617** — FITA_01 — VISTO  ·  FITA_02 — DISPONÍVEL  ·  A BATERIA CAIU
- **desktop_ui.gd:618** — O arquivo terminou. A FITA_02 está disponível.
- **desktop_ui.gd:624** — SISTEMA  ·  CONFIGURAÇÕES
- **desktop_ui.gd:630** — FITA_01 — C. PASCOAL  ·  VISTO
- **desktop_ui.gd:635** — O arquivo está bloqueado até a FITA_01 terminar.
- **desktop_ui.gd:637** — FITA_02 — O. NARCISO  ·  CAPÍTULO 2 AINDA NÃO GRAVADO.
- **desktop_ui.gd:639** — O arquivo está em uso. Não é possível reproduzir\nenquanto a gravação não terminar.
- **desktop_ui.gd:645** — ▶  FITA_01 — C. PASCOAL
- **desktop_ui.gd:645** — [VISTO]
- **desktop_ui.gd:645** — [ABRIR]
- **desktop_ui.gd:648** — ▶  FITA_02 — O. NARCISO            [DISPONÍVEL]
- **desktop_ui.gd:651** — ▣  FITA_02 — O. NARCISO            [BLOQUEADA]
- **desktop_ui.gd:653** — ●  FITA_03 — K. MINERVA             [GRAVANDO]
- **desktop_ui.gd:653** — %.1f MB
- **desktop_ui.gd:674** — SISTEMA REINICIADO  ·  A BATERIA CAIU
- **desktop_ui.gd:710** — [X]
- **desktop_ui.gd:710** — [ ]
- **desktop_ui.gd:719** — [X]
- **desktop_ui.gd:719** — [ ]
- **desktop_ui.gd:744** — BAT %d%%
- **desktop_ui.gd:746** — FITA_03  GRAVANDO  ·  %.1f MB
- **desktop_ui.gd:751** — FITAS  ·  SELECIONE UM ARQUIVO
- **desktop_ui.gd:751** — LEIA-ME ABERTO  ·  [ESC] FECHA
- **desktop_ui.gd:800** — KALI + ERIS  ·  4º ANDAR
- **desktop_ui.gd:801** — ARQUIVO PESSOAL  //  NÃO REDIMENSIONAR

### `boot_sequence.gd`

- **boot_sequence.gd:10** — KALI-OS 0.13  //  T.U.R. SECURE BOOT
- **boot_sequence.gd:12** — MEM CHECK .......... 640K OK
- **boot_sequence.gd:13** — CPU ............... MINERVA 1.3
- **boot_sequence.gd:14** — MOUNT /LABIRINTO ... OK
- **boot_sequence.gd:15** — CHECKSUM .......... 0x0A13
- **boot_sequence.gd:17** — USER: KALI
- **boot_sequence.gd:18** — PASSWORD: ********
- **boot_sequence.gd:19** — [ ENTER ]
- **boot_sequence.gd:20** — SENHA INCORRETA
- **boot_sequence.gd:22** — USER: ERIS
- **boot_sequence.gd:23** — PASSWORD: ********
- **boot_sequence.gd:24** — [ ENTER ]
- **boot_sequence.gd:25** — BEM-VINDA, ERIS
- **boot_sequence.gd:113** — ▌
- **boot_sequence.gd:131** — KALI-OS  //  ESPAÇO PULA APÓS 3 s
- **boot_sequence.gd:186** — POST .......... OK\nUSER: ERIS ...... LOGADO\n
- **boot_sequence.gd:244** — T.U.R.
- **boot_sequence.gd:268** — T.U.R.
- **boot_sequence.gd:269** — PATRIMÔNIO
- **boot_sequence.gd:270** — NÃO REMOVER

### `title_ui.gd`

- **title_ui.gd:77** — T.U.R.  //  ARQUIVO 01
- **title_ui.gd:82** — ▮  13%
- **title_ui.gd:90** — DreamMaze
- **title_ui.gd:91** — TitleLabel
- **title_ui.gd:98** — ──  CAPÍTULO 1  ·  FITA 01  ─────────────────
- **title_ui.gd:121** — NOVO JOGO
- **title_ui.gd:122** — NewGameAction
- **title_ui.gd:123** — CONTINUAR
- **title_ui.gd:124** — ContinueAction
- **title_ui.gd:131** — OPÇÕES
- **title_ui.gd:132** — CRÉDITOS
- **title_ui.gd:133** — SAIR
- **title_ui.gd:146** — AVISO: distorção, som alto e perseguição. Use fones.
- **title_ui.gd:150** — ARQUIVO 01  //  4º ANDAR
- **title_ui.gd:163** — MenuAction
- **title_ui.gd:213** — TitleLabel
- **title_ui.gd:227** — INICIAR GRAVAÇÃO
- **title_ui.gd:235** — VOLTAR
- **title_ui.gd:257** — SEM GRAVAÇÃO
- **title_ui.gd:262** — FITA 01
- **title_ui.gd:274** — FITA 01  ·  %s  ·  %02d:%02d
- **title_ui.gd:274** — ARQUIVO
- **title_ui.gd:280** — SOBRESCREVER GRAVAÇÃO?
- **title_ui.gd:280** — ANTES DE GRAVAR
- **title_ui.gd:281** — Distorção de imagem, som alto e perseguição.\nNão há combate. Correr faz barulho.\nA bateria da câmera é finita.
- **title_ui.gd:281** — Já existe uma gravação. Começar uma nova apaga o checkpoint atual.
- **title_ui.gd:282** — SOBRESCREVER
- **title_ui.gd:282** — INICIAR GRAVAÇÃO
- **title_ui.gd:299** — OPÇÕES
- **title_ui.gd:300** — VÍDEO  ·  ÁUDIO  ·  CONTROLES  ·  ACESSIBILIDADE\n\nOs controles de acessibilidade e áudio ficam no desktop do KALI-OS durante a fita.
- **title_ui.gd:301** — VOLTAR
- **title_ui.gd:307** — CRÉDITOS
- **title_ui.gd:308** — DreamMaze\nCapítulo 1 — Fita 01: Carlito Pascoal\n\nAssets CC0/CC BY listados em CREDITS.md.\nFontes: Cinzel, IBM Plex Mono, Cormorant Garamond, Special Elite e Oswald.\n\nObrigado por jogar.
- **title_ui.gd:309** — VOLTAR
- **title_ui.gd:315** — ENCERRAR A GRAVAÇÃO?
- **title_ui.gd:316** — A gravação será encerrada e o jogo fechará.
- **title_ui.gd:317** — SAIR

### `tablet_ui.gd`

- **tablet_ui.gd:71** — OBELISK // ARQUIVO DE VÍDEO
- **tablet_ui.gd:79** — FECHAR  [ESC]
- **tablet_ui.gd:99** — VÍDEO INDISPONÍVEL NESTA BUILD.\n\nO arquivo privado não foi incluído.\nO tablet continua no inventário; não há substituto.
- **tablet_ui.gd:109** — “O que? O meu video? Por que ele ta aqui?”
- **tablet_ui.gd:122** — ASSISTIR
- **tablet_ui.gd:129** — GUARDAR NO INVENTÁRIO

### `floor_panel.gd`

- **floor_panel.gd:70** — T.U.R. // ELEVADOR DE SERVIÇO
- **floor_panel.gd:77** — SELETOR DE ANDAR
- **floor_panel.gd:90** — 15 PARADAS  ·  -3 A 11  ·  O MAPA LIBERA O ACESSO
- **floor_panel.gd:141** — [ESC] FECHAR
- **floor_panel.gd:149** — -3/-1/8: SEM ACESSO  ·  11: RECUSA
- **floor_panel.gd:181** — ANDAR ATUAL: %d  ·  %s
- **floor_panel.gd:183** — MAPA NA MÃO: 7 LIBERADO
- **floor_panel.gd:183** — ANDAR 7 PRECISA DO MAPA
- **floor_panel.gd:194** — INTERDITADO — SEM CARGA
- **floor_panel.gd:194** — SEM CARGA — O ELEVADOR RECUSA
- **floor_panel.gd:194** — PRECISA DO MAPA
- **floor_panel.gd:194** — ANDAR ATUAL
- **floor_panel.gd:194** — ANDAR %d
- **floor_panel.gd:199** — B%d
- **floor_panel.gd:200** — %02d

### `map_ui.gd`

- **map_ui.gd:10** — CORREDOR
- **map_ui.gd:11** — ESCRITÓRIO
- **map_ui.gd:11** — ACHADOS E PERDIDOS
- **map_ui.gd:11** — CAPELA
- **map_ui.gd:11** — ARQUIVO MORTO
- **map_ui.gd:11** — ENFERMARIA
- **map_ui.gd:11** — SALA DE MÁQUINAS
- **map_ui.gd:73** — [M] FECHAR   ·   ← → ANDAR
- **map_ui.gd:118** — SEM SALAS MAPEADAS
- **map_ui.gd:118** — ,
- **map_ui.gd:119** — ANDAR %d  ·  %s
- **map_ui.gd:191** — PLANTA INDISPONÍVEL
- **map_ui.gd:196** — ANDAR %d  ·  %s
- **map_ui.gd:196** — PLANTA ESQUEMÁTICA · SEM ESCALA
- **map_ui.gd:196** — PORTA
- **map_ui.gd:196** — ENTRADA
- **map_ui.gd:199** — SEM PLANTA MAPEADA NESTE ANDAR
- **map_ui.gd:203** — ·
- **map_ui.gd:206** — VOCÊ ESTÁ NESTE ANDAR
- **map_ui.gd:214** — NÍVEL -3
- **map_ui.gd:219** — PLANTA DO LABIRINTO  ·  NÍVEL %d
- **map_ui.gd:231** — VOCÊ

### `pause_ui.gd`

- **pause_ui.gd:73** — ||  PAUSA
- **pause_ui.gd:80** — FITA_01  //  C. PASCOAL  //  ARQUIVO 03/12/2026
- **pause_ui.gd:88** — SP 00:00
- **pause_ui.gd:105** — RETOMAR
- **pause_ui.gd:108** — CONFIGURAÇÕES
- **pause_ui.gd:109** — FECHAR A FITA
- **pause_ui.gd:122** — ESC RETOMA  ·  O MUNDO ESTÁ CONGELADO  ·  A CÂMERA CONTINUA GRAVANDO
- **pause_ui.gd:165** — CONFIGURAÇÕES DA FITA
- **pause_ui.gd:171** — VOLUME
- **pause_ui.gd:171** — MÚSICA
- **pause_ui.gd:171** — SFX
- **pause_ui.gd:195** — A gravação não para.\nA bateria não volta.
- **pause_ui.gd:244** — FECHAR A FITA
- **pause_ui.gd:258** — CONFIRMAR?
- **pause_ui.gd:262** — FECHAR A FITA
- **pause_ui.gd:273** — FECHAR A FITA
- **pause_ui.gd:279** — SP

### `inventory_ui.gd`

- **inventory_ui.gd:9** — PLANTA DO LABIRINTO
- **inventory_ui.gd:10** — CHAVE DO ARMÁRIO
- **inventory_ui.gd:11** — FUSÍVEL DE PORCELANA I
- **inventory_ui.gd:12** — FUSÍVEL DE PORCELANA II
- **inventory_ui.gd:13** — FUSÍVEL DE PORCELANA III
- **inventory_ui.gd:14** — POLAROID — A ÚLTIMA
- **inventory_ui.gd:15** — CARTÃO DE HINO
- **inventory_ui.gd:16** — FITA VHS SEM ETIQUETA
- **inventory_ui.gd:17** — CABO DE VÁLVULA
- **inventory_ui.gd:18** — CHAVE DE FENDA
- **inventory_ui.gd:19** — RECIBO — JERICÓ
- **inventory_ui.gd:20** — CADERNO DE TRANSFERÊNCIAS
- **inventory_ui.gd:21** — GRAMPO DE CABELO
- **inventory_ui.gd:22** — FITA 02 — O. NARCISO
- **inventory_ui.gd:23** — CASSETE — ORIBELA
- **inventory_ui.gd:24** — DIAGRAMA DAS VÁLVULAS
- **inventory_ui.gd:25** — CIFRA — MINERVA
- **inventory_ui.gd:26** — TABLET
- **inventory_ui.gd:30** — A planta que estava na parede do corredor. Sem rota.
- **inventory_ui.gd:31** — Chave pequena, fria, com a etiqueta do Dr. Linus.
- **inventory_ui.gd:32** — Porcelana, contatos escuros. Um dos três.
- **inventory_ui.gd:33** — Porcelana, contatos escuros. Um dos três.
- **inventory_ui.gd:34** — Porcelana, contatos escuros. Um dos três.
- **inventory_ui.gd:35** — Cinco pessoas. Oribela no canto, sorrindo.
- **inventory_ui.gd:36** — AGALEON → PIEDADE → PERDIÇÃO.
- **inventory_ui.gd:37** — A etiqueta foi arrancada. A fita ainda gira.
- **inventory_ui.gd:38** — Cabo de ferro com rosca. Serve no painel.
- **inventory_ui.gd:39** — Ferramenta curta, gasta nas pontas.
- **inventory_ui.gd:40** — Uma entrega antiga, com o nome de Jericó.
- **inventory_ui.gd:41** — Transferências de chaves e objetos.
- **inventory_ui.gd:42** — Um grampo de cabelo. Ainda tem fio escuro.
- **inventory_ui.gd:43** — O. NARCISO — NÃO REPRODUZIR.
- **inventory_ui.gd:44** — Uma cassete de áudio. A fita está tensa.
- **inventory_ui.gd:45** — Um desenho técnico do painel das máquinas.
- **inventory_ui.gd:46** — O nome decifrado na gaveta do arquivo. A palavra que abre o que estava escondido.
- **inventory_ui.gd:47** — A tela ainda tem carga. O vídeo está guardado.
- **inventory_ui.gd:103** — PERTENCES
- **inventory_ui.gd:110** — O QUE VOCÊ CARREGA  ·  TAB / ESC FECHA
- **inventory_ui.gd:158** — VOCÊ NÃO CARREGA NADA.
- **inventory_ui.gd:159** — 0 ITENS
- **inventory_ui.gd:164** — %d %s
- **inventory_ui.gd:164** — ITEM
- **inventory_ui.gd:164** — ITENS
- **inventory_ui.gd:201** — Sem descrição registrada.

### `threat_director.gd`


### `ele_presence.gd`

- **ele_presence.gd:3** — Ele

### `hide_spot.gd`

- **hide_spot.gd:66** — Interaction
- **hide_spot.gd:72** — ESCONDER-SE

### `hud.gd`

- **hud.gd:111** — ●
- **hud.gd:111** — HudAlert
- **hud.gd:114** — REC
- **hud.gd:114** — HudLabel
- **hud.gd:116** — FITA 01
- **hud.gd:116** — HudDim
- **hud.gd:123** — BAT
- **hud.gd:123** — HudDim
- **hud.gd:128** — NV
- **hud.gd:128** — HudLabel
- **hud.gd:132** — MIC
- **hud.gd:132** — HudAlert
- **hud.gd:135** — FOCO
- **hud.gd:135** — HudLabel
- **hud.gd:139** — PRENDE
- **hud.gd:139** — HudLabel
- **hud.gd:143** — SP 00:00
- **hud.gd:143** — HudValue
- **hud.gd:184** — E
- **hud.gd:186** — HudLabel
- **hud.gd:194** — SubtitleLabel
- **hud.gd:205** — 03/12/2026  02:14
- **hud.gd:205** — HudDim
- **hud.gd:211** — FITA 01  ·  ARQUIVO  ·  M MAPA
- **hud.gd:211** — HudDim
- **hud.gd:225** — ▣ HD
- **hud.gd:225** — AUTO
- **hud.gd:225** — F2.4
- **hud.gd:226** — HudLabel
- **hud.gd:226** — ▣
- **hud.gd:248** — RoomTitle
- **hud.gd:266** — SINAL PERDIDO
- **hud.gd:266** — HudAlert
- **hud.gd:271** — FITA CORROMPIDA  //  REBOBINANDO
- **hud.gd:271** — HudDim
- **hud.gd:308** — SP
- **hud.gd:331** — BAT!
- **hud.gd:331** — BAT
- **hud.gd:340** — [E] para interagir —
- **hud.gd:347** — SAÍDA
- **hud.gd:347** — VOLTAR
- **hud.gd:349** — ENTRAR
- **hud.gd:349** — ABRIR
- **hud.gd:351** — MAPA
- **hud.gd:353** — REGISTRO
- **hud.gd:353** — CONSULTAR
- **hud.gd:369** — MIC
- **hud.gd:369** — MIC OFF

### `game.gd`

- **game.gd:157** — Não consegui abrir o save: %s
- **game.gd:298** — %02d:%02d

### `player.gd`

- **player.gd:84** — Head
- **player.gd:89** — Camera
- **player.gd:105** — CamcorderProp
- **player.gd:109** — CameraBody
- **player.gd:121** — CameraLens
- **player.gd:133** — CameraRec
- **player.gd:148** — CameraArm
- **player.gd:160** — CameraGrip
- **player.gd:175** — HeldCamcorder
- **player.gd:180** — --camrot=
- **player.gd:181** — =
- **player.gd:193** — FpsArms
- **player.gd:214** — --campos=
- **player.gd:215** — =
- **player.gd:215** — ,
- **player.gd:218** — --camscale=
- **player.gd:219** — =
- **player.gd:221** — --armspos=
- **player.gd:222** — =
- **player.gd:222** — ,
- **player.gd:229** — SFX
- **player.gd:233** — SFX
- **player.gd:237** — UI
- **player.gd:276** — GLTF load failed: %s (%s)
- **player.gd:313** — vis=
- **player.gd:464** — USAR

## 8. Notas de escopo

- Este documento não inventa andares para as salas. O `data/labyrinth_layout.json` atual coloca as salas no nível `-2`; a distribuição por andar continua pendente de decisão do autor.

- Textos de sistema que são apenas caminhos de arquivo, IDs internos, formatos (`res://`, `.png`, `%s`) foram omitidos do inventário; eles não aparecem ao jogador.

- O `LEIA-ME` e o roteiro são reproduzidos como estão no repositório; qualquer revisão de canon deve ser feita na fonte e o arquivo deve ser gerado novamente.


---

## Atualizações 17/12/2026 (pós-feedback)

- **Partitura:** o interato virou **zoom na imagem** (sem caixa de texto); fecha com E/ESC/clique. Prompt: “INSPECIONAR A PARTITURA”.
- **Quadro do escritório:** fotos pregadas — equipe (`cork_team.png`), mapa da estação com o nível -3 riscado (`cork_map.png`), recorte de jornal “DESAPARECIMENTOS NO SUBTERRÂNEO” (`cork_news.png`) e a foto do peixe (`fish_photo.png`).
- **Paredes do escritório:** calendário de verdade (`calendar.png` — JULHO 5913, dia 12 circulado + “ENTREGA”) e foto do peixe (`fish_photo.png`, legenda “Piedade — 1998–2004”).
- **Bilhete da mesa (LER O BILHETE):** ganhou papel visível (antes só existia a área de interação).
- **Gaveta:** o objetivo não entrega mais o código (“ABRA A GAVETA”, sem 0712) e a dica do teclado não diz mais 12/07 (“A etiqueta pede MMDD: mês e dia. O calendário da parede do Escritório marca a data.”).
- **Nota amarela / manual / dica de login:** texto reescrito sem “tabela do Arquivo” e sem “no site”.
- **Textos longos (capela):** o leitor de notas mede com o texto inteiro e diminui a fonte (26→14) até caber; a folha também se ajusta à altura da tela (1280×720).
- **Morte:** `_on_caught` fecha qualquer modal aberto (teclado, painel do elevador, mapa, inventário, nota, zoom), congela mundo+Drifter (PAUSABLE), faz fade até o preto e mostra a escolha sobre o preto com guarda de 450 ms.
- **ESC:** a pausa agora congela de verdade o mundo, o jogador e o Drifter (`world`/`player` em PROCESS_MODE_PAUSABLE).
- **Drifter:** nasce longe do elevador/jogador (caminho 20–32 m E linha reta ≥ 11 m, fora da área de entrada), segue o rastro com predição (`hunt_lead` 0.45 s) e encara o jogador enquanto o vê (`chase_face_range` 10 m), sem ficar parado no ponto antigo.


---

## Cutscene do final (18/12/2026) — falas na tela

O final deixou de ser uma folha de papel (`NoteReader`) e virou **cutscene** na
Crisálida: barras de cinema (letterbox), câmera de cinema com travellings,
falas com **nome de quem fala** (âmbar, mono) e **texto aparecendo letra a
letra** (Cormorant, 28 px, contorno preto), e no fim um cartão de título sobre
preto com "FINAL — ...". E / Espaço / Enter / Esc / clique **adianta a fala
atual** (completa a digitação; se já terminou, passa para a próxima). O jogo
fica travado para os outros inputs (pausa, mapa, R, interação) durante a
cutscene. Câmera cinematográfica em `scripts/asfitas_main.gd`
(`_play_ending_cutscene`, `_cine_move`); HUD em
`scripts/asfitas/ending_cutscene.gd` (`AsFitasEndingCutscene`).

A escolha "A CRISÁLIDA" (2 botões) continua igual: **Se tornar uma mácula**
(ramo MACULADO) e **Negar seu destino** (ramo SOZINHO).

### Comum aos dois finais (planos 1–4)

1. *(plano 1 — plano geral, aproximação lenta no caixão preto no centro do anel)*
   - **Narrador:** O caixão preto está no centro do anel. Sem marcas. Sem nome.
   - **Narrador:** Algo é forçado em você, como se pedisse uma escolha. Você entende, como um pensamento intrusivo, o que aquilo significa: este é o fim da jornada de um sacrificante.
2. *(plano 2 — três quartos, médio)*
   - **Carlito:** Três placas. Três nomes.
   - **Carlito:** Carlito. Oribela. Kali.
   - **Narrador:** A sua mente conecta com eles, involuntariamente. Você possui conhecimento sobre eles. E eles, sobre você.
3. *(plano 3 — o anel de cápsulas visto do alto/lado)*
   - **Voz Misteriosa:** O que você gostaria de se tornar agora, Carlito?
4. *(plano 4 — close frontal no caixão)* → escolha do ramo

### Ramo MACULADO — "Se tornar uma mácula"

   - **Carlito:** Eu entendo o que isso significa. Eu entendo o que eu devo fazer.
   - *(som de porta; a câmera mergulha na abertura do caixão e a tela fecha em preto)*
   - **Narrador:** A porta do caixão se abre. Você deixa a sua câmera para trás e entra.
   - **Voz Misteriosa:** Obrigado por cumprir seu propósito, Carlito.
   - *(stinger; fade para preto)*
   - **Cartão:** `FINAL — MACULADO` · `FITA 01 · FIM DO ARQUIVO` · *Mácula para o Sacrifício Final.*

### Ramo SOZINHO — "Negar seu destino"

   - **Carlito:** Não.
   - **Carlito:** Eu não vou entrar. Que seja o fim, então — mas não do jeito que eles querem.
   - *(a câmera vira devagar: do caixão para o vão da saída, atrás)*
   - **Narrador:** Você se afasta do caixão e deixa aquela sala para trás. Você entende que irá morrer — mas prefere não fazer parte daquilo.
   - **Narrador:** Você deixa um espaço em branco, que futuramente será preenchido por outro sacrificante.
   - **Voz Misteriosa:** Não será necessário. Eu possuo outros planos sobre isso.
   - **Voz Misteriosa:** Logo logo, um novo personagem entrará em cena.
   - *(fade para preto)*
   - **Cartão:** `FINAL — SOZINHO` · `FITA 01 · FIM DO ARQUIVO` · *O lugar fica vazio.*

Depois do cartão: fade, `_finish_chapter()` → desktop com epílogo (como antes).


---

## Designs dos papéis (18/12/2026) — mostra o papel, não uma folha explicando

Mudança de apresentação pedida pelo autor: **todo papel interativo que tem
design próprio é MOSTRADO** — o zoom abre a imagem do documento (o papel em si:
ficha, aviso, carta, diário, cartão, bilhete, recibo, quadro…), no lugar da
folha de texto (`NoteReader`) que descrevia o objeto. `main._show_note(title, …)`
consulta `AsFitasDocs.design_for_title(title)` (`scripts/asfitas/documents.gd`,
`const DESIGNS`): se existe `res://assets/docs/<arquivo>.png`, abre o `zoom`
(`AsFitasZoom`, layer 132: só a imagem + título + local + `[E]/[ESC] FECHAR`);
senão cai no leitor de notas (o que não é papel: tela do desktop do Dr. Lynnus,
móbile, tocador de fitas, caixa 13, altar, painel, porta etc.).

Os designs foram gerados por `tools/gen_doc_designs.py` (Pillow, fontes do
jogo: Special Elite para datilografado, Cormorant Itálico para manuscrito,
Cinzel para missal/hino/mural, IBM Plex Mono para cabeçalhos/rodapés, Oswald
para etiquetas). Os que usam arte já existente apontam direto para
`assets/props/` (calendário, foto do peixe) ou são composições
(`quadro_cortica.png`, `planta_casa.png`).

Papéis que agora abrem o DESIGN (36 títulos):
- Escritório: QUADRO DE CORTIÇA, NOTA AMARELA, CALENDÁRIO, FOTO DO PEIXE, LISTA DE RAMAIS, REQUISIÇÃO DE MATERIAL, ANOTAÇÃO DO CARLITO, BILHETE — G. VOLTORN.
- Achados e Perdidos: TÍQUETE A-0417 — VERSO, CADERNO DE REGISTRO, AVISO DAS PRATELEIRAS, FICHA DE OBJETO — MOCHILA, DIÁRIO DA BELA — O. NARCISO.
- Arquivo Morto: FICHA C-13, FICHA C-12, FICHA C-11, FICHA C-01, ARQUIVO MORTO — DOCUMENTOS, LOG DO LYNNUS — TRECHO, DIÁRIO DO CARLITO — ÚLTIMA PÁGINA, ANÁLISE DO EXTERIOR — JERICÓ, GAVETA — VOLTORN, G. (caderno de transferências).
- Enfermaria: QUADRO DE MEDICAÇÃO, ETIQUETA DE BERÇO.
- Capela: MISSAL DE AGALEON, CARTÃO DE HINO — FRENTE E VERSO, O PEDIDO DE PIEDADE, A QUARTA PALAVRA.
- Máquinas: ORDEM DE SERVIÇO — TURNO DA NOITE, CADERNO DO MAQUINISTA.
- Quarto?: PLANTA DA CASA (planta + legenda), RECIBO DE CONSERTO — JERICÓ.
- Labirinto: AVISO DE LACRE — SETOR LESTE, AVISO AOS FUNCIONÁRIOS.
- Crisálida: AVISO NA ENTRADA.
- (A PARTITURA já abria só o zoom, desde o feedback de 17/12.)

Continuam no leitor de notas (não são papel / não têm design): DESKTOP DO DR.
LYNNUS (tela com os 5 arquivos), MÓBILE, TOCADOR DE FITAS, ARMÁRIO, CAIXA 13,
BANCADA DE REVELAÇÃO, GAVETA DO ARQUIVISTA, PAINEL/PORTA DO ARQUIVO,
CONFESSIONÁRIO, ALTAR DE AGALEON, CAIXA DE MÚSICA, FITA REVERSA, MAQUETE.


---

## Mudanças de 18/12/2026 (2ª leva) — gameplay, saves, inventário e GUI

### Data da câmera
- A HUD mostra **`17/12/5912  03:13`** (data da câmera da Fita do Carlito), no lugar de 03/12/2026.

### Save só quando conclui objetivo + rebobinar
- `Game.new_run()` **não grava mais** ao começar; a gravação acontece **apenas quando o
  jogador conclui um objetivo** (`Game.check_objective_save()` chamado no `_process` e após
  interações; `record_objective_save()`). A HUD pisca **`● SALVO · OBJETIVO CONCLUÍDO`**
  (`hud.flash_saved()`).
- Cada objetivo concluído gera um **ponto de rebobinar** da run: `Game.run_saves[]` com
  snapshot do estado (`index, step, label, objective, saved_at, playtime, snapshot`).
  APIs: `Game.get_run_saves()`, `Game.rewind_to_run_save(index)`.
- No desktop, janela **FITAS** ganhou a seção **REBOBINAR** (símbolo `◀◀` desenhado):
  lista os saves desta run (`◀◀ 01 — OBJETIVO CONCLUÍDO · <objetivo> (mm:ss)`); escolher
  um chama `Game.rewind_to_run_save(i)`, emite `run_rewound(i)` e o Main recarrega o jogo
  naquele ponto (`_on_run_rewound` → `_start_immediate(loc, false)`).
- **FITA_02 — ORIBELA NARCISO** no menu de fitas está **bloqueada por senha de texto**:
  modal `FITA PROTEGIDA` com campo de senha; a senha é **`Aurora Narciso`** (ignora
  maiúsculas/minúsculas e espaços nas pontas). Acerto grava `tape_oribela_unlocked = true`
  e a linha vira `[DESBLOQUEADA]`; erro mostra `SENHA INCORRETA`.
- Fechar a janela do jogo não grava mais save (regra: só objetivo salva).

### Inventário
- Redesenhado (`inventory_ui.gd`): fundo escuro com scanlines/vinheta, grade de slots
  à esquerda (acento ciano na seleção), ficha do item à direita (nome em serif + descrição
  mono), botão `ABRIR / USAR` e rodapé de teclas (`[↑↓←→] SELECIONAR · [E] ABRIR/USAR ·
  [TAB]/[ESC] FECHAR`). Navegação por setas/WASD; clique seleciona e (duplo) usa.
- **Sempre acessível**: `TAB` abre o inventário a qualquer momento do jogo — mesmo com
  outro modal aberto (fecha o modal e abre). Bloqueado só na cutscene do final, na morte
  e na escolha da Crisálida.
- **Itens interagíveis**: `item_used(id)` → `main._on_inventory_item_used(id)`:
  papéis (`doc_<id>`) abrem o design no zoom; `mapa` abre a planta; `tablet` o vídeo;
  cartão de hino, missal, diagrama, cifra, recibo, caderno, polaroid abrem o respectivo
  texto/design; demais itens avisam "Não há onde usar isso agora."
- **Papéis recolhidos**: ler um dos 21 documentos novos pega o papel —
  `Game.add_item("doc_<id>")`, o mesh some da mesa/parede (`world.take_doc(id)`) e o
  interato é desligado. Ao voltar à sala, o papel não está mais lá (build pula pelo item).

### Drifter (Ele)
- **Spawn mais longe possível do jogador** (`ele_presence._relocate_far`): BFS de distância
  de caminho no grid de navegação; escolhe a célula alcançável de maior distância do
  jogador (piso de 12 m em linha reta; fora de `spawn_exclude`). No B2 35×26 o canto NW
  fica a ~130 m de caminho do elevador.
- **Sempre virado para o jogador**: `_face_player()` no `_process` gira o corpo (lerp do
  ângulo mais curto, frente em −Z) mesmo parado/patrulhando/perdido; a locomoção só translada.
- **Primeira aparição**: os eventos `enemy_spawn`/`enemy_activate` só valem depois de o
  jogador **entrar no Escritório e concluir o objetivo de lá** (`office_note_read`).
  Antes disso o Drifter não existe; em `story_bypass` (QA) fica liberado.
- Config do labirinto atualizada em `data/story_events.json` (grade 35×26: centro
  `[43, 0, 32]`, meias extensões 36.8/27.8, exclusão do elevador `[36, 53.5, 50, 65]`).

### Labirintos +120%
- `data/labyrinth_layout.json` regenerado por `tools/gen_labyrinth_layout.py`: grade
  **35×26** células (2,2× nas duas dimensões; 70×52 m, origem 8,6; 910 células, braided
  sem becos sem saída, 0 ilhas). Elevador na coluna 17; portas das salas nas novas bordas
  (`escritorio [8,21]`, `achados [8,47]`, `capela [23,58]`, `arquivo [78,39]`,
  `enfermaria [78,17]`, `maquinas [31,6]`). `MazeGen` e `map_ui` derivam a grade do layout
  (andares 1..10 também 35×26). Painel do corredor (`map_board.png`) regerado.
- `world_builder` usa `gen_ecol = cols/2`, spawn do labirinto e lâmpada do saguão
  calculados pela entrada; cenário do B2 (cadeira, rádio, caixas, papéis, vulto) reancorado.

### Elevador que some ("A porta atrás de você não está mais lá")
- Agora **acontece de verdade**: quando o jogador anda para longe (> 3,6 m) do elevador do
  labirinto e a câmera não está virada para ele, `world.seal_elevator()` esconde o
  `Elevator` inteiro (portas, cabine, luzes, colisão), desliga os interatos e sobe uma
  parede de concreto no vão — sem som, sem efeito. Só então o subtítulo
  "A porta atrás de você não está mais lá." aparece e `elevator_disappeared` é gravado.

### Crisálida: nova cutscene + porta trancada
- Interagir com a Crisálida (`start_final()`) **começa a cutscene na hora**; os planos
  mostram primeiro o **texto do documento da Crisálida** (AVISO NA ENTRADA:
  "Antes de entrar, deixe a câmera." / "O que fica não precisa dela."), depois o caixão,
  os três nomes e a pergunta.
- As **opções aparecem no meio da cutscene** (`choice.open`, mundo sem pausar):
  1) *Se tornar uma mácula — abrir a Crisálida e entrar*: a tampa da Crisálida abre
     (`world.open_chrysalis()`), Carlito entra e a câmera mergulha → FINAL — MACULADO;
  2) *Negar seu destino — dar meia volta*: Carlito recusa, a câmera gira até a porta, ela
     abre (`world.open_chrysalis_door()`) e ele sai → FINAL — SOZINHO.
- A sala da Crisálida ganhou uma **porta na parede sul** (atrás do spawn), **trancada
  durante o jogo** (`interact "chrysalis_door"` → "A porta está trancada. Ela fechou atrás
  de você."). Ela só abre na cutscene do final.

### GUI redesenhada (skill analog-found-footage-horror + referências "Game GUI")
- **Menu principal** (`title_ui.gd`): backdrop 3D + gradiente escuro, camada procedural
  `TapeFx` (grão animado, scanlines, vinheta), marca `DreamMaze` em Cinzel 128, ações em
  linhas (barra + caret `>` + acento ciano-gelo), keycaps `[ENTER]`/`[ESC]`, foco inicial e
  navegação por setas; modais (aviso/opções/créditos/sair) editoriais à esquerda; ESC no
  título abre "ENCERRAR A GRAVAÇÃO?".
- **Tela de morte / escolha** (`choice_ui.gd`): `black=true` (morte) = preto opaco com
  tracking à deriva, dropouts, chroma e `SINAL PERDIDO` em Cinzel com fantasmas RGB;
  opções como linhas `[1]`/`[2]` com caret; escolhas normais mantêm a cena congelada
  visível; teclado 1/2, setas, Enter.
- **Pausa** (`pause_ui.gd`): deck ancorado à esquerda com `|| PAUSA` em Cinzel, timecode
  `SP mm:ss`, meta da fita, ações em linhas, configurações inline (sliders) com foco
  restaurado ao voltar.


---

## UI found-footage v3 (18/12/2026) — textos e telas

Substitui a seção de UI v2 acima (mantida como histórico). Regras: OSD em **VCR OSD Mono**,
etiquetas de papel em **Special Elite**, corpo/legendas em **Plex Mono**; seleção = bloco
invertido (`> ` + fundo claro/texto escuro); `❚❚ PAUSA`/`● REC` piscam a 1 Hz; sem cards,
gradientes nem teal.

- **Título** (`title_ui.gd`): etiqueta `DREAMMAZE — FITA 01`; lista `1 NOVO JOGO / 2 CONTINUAR /
  3 OPÇÕES / 4 CRÉDITOS / 5 SAIR` (`SEM GRAVAÇÃO` sem save); `II PAUSE`, data `17/12/5912`,
  `SP 0:00:00`, rodapé `▲▼ SELECIONAR   ENTER CONFIRMAR   ESC VOLTAR`; abertura `PLAY ▶`;
  modal com foco inicial em `VOLTAR`.
- **HUD** (`hud.gd`): `REC ●`/`❚❚` + contador + `SP FITA 01` (topo esq.), bateria desenhada
  `BAT`/`BAT!` e `▣ HD`/`AUTO`/`F2.4`/olho NV (topo dir.), data âmbar 28 px, retícula 12 px + 4
  cantos de foco só com interativo, prompt `▸ [E] TEXTO` sem caixa, título de lugar transitório,
  legenda Plex Mono 30 sobre backplate 70% (máx. 2 linhas). Sem barras de vida/stamina.
- **Acervo** (`inventory_ui.gd`): `ACERVO — FITA 01 · PROVAS cc/tt · ❚❚ PAUSA`; abas `[F1] ITENS`
  / `[F2] ESCRITOS` (`[F3] MEMÓRIAS` só com dados); linhas `> 02  NOME` + selo `NOVO` vermelho;
  monitor 4:3 com design do papel ou `SEM REGISTRO`; ficha com etiqueta de papel inclinada,
  descrição Plex Mono 26, `> [E] LER O DOCUMENTO`, `ESC FECHAR`; dicas no rodapé; sem
  COMBINAR/DESCARTAR.
- **Pausa** (`pause_ui.gd`): `❚❚ PAUSE` 96 px piscando, contador `0:mm:ss` + `SP` + data âmbar,
  `CONTINUAR / OPÇÕES / FECHAR A FITA` (2º Enter em até 3 s = `CONFIRMAR?`), etiqueta
  `FITA 01 — CARLITO PASCOAL`, dicas; Esc em Opções volta à pausa; Esc na pausa retoma.
- **Opções** (`options_ui.gd`, tela azul de VCR): `VOLUME GERAL`, `MÚSICA`, `SFX` (barras
  `[###-] nn%`, passo 10%), `SENSIBILIDADE DO MOUSE` (0,2–2,5×), `ESCALA DE OSD` (100/125/150%),
  `LEGENDAS`, `OSD LEGÍVEL`, `FOTOSSENSIBILIDADE`, `REDUZIR VHS`, `MOLDURA 4:3 ORIGINAL`;
  `↑↓←→` ajustam, Enter alterna, Esc volta; persiste em `dreammaze_settings.json`.
- **Documentos filmados** (`zoom_view.gd`, `note_reader.gd`, `map_ui.gd`): moldura OSD
  `❚❚ PAUSA 0:mm:ss` + `FITA 01`/`FITA 01 — SETOR xx` + data âmbar + dica + 4 colchetes de foco
  nos cantos da folha/página; leitura direta (sem typewriter); papéis com design aparecem como o
  design; mapa com `[M] FECHAR · ← → ANDAR`; `[E] / [ESC] FECHAR`.
- **Escolha / morte** (`choice_ui.gd`): título 64 px OSD, corpo Plex Mono 30, opções `[1]`/`[2]`
  em VCR (foco invertido), `↑↓ SELECIONAR   ENTER CONFIRMAR`; morte = preto cheio, título
  vermelho piscando, `END OF TAPE` no rodapé e `❚❚ PAUSA` no topo; escolha esconde o HUD.
- **Desktop KALI-OS** (`desktop_ui.gd`): OSD `● REC` + contador, `BAT [###-] nn%`, data âmbar,
  `TELA: KALI-OS`, scanlines/vinheta leves; FITAS/LEIA-ME/PLAYER/SISTEMA/LIXEIRA/DESLIGAR.
- **Cadeado** (`lock_ui.gd`): `● REC` + `ZOOM 3,2×`, colchetes no painel, teclas em VCR OSD com
  foco invertido; erro: shake ±2 px ×2 + 2 piscadas (`CÓDIGO INCORRETO · TENTATIVA n/m`); senha
  nunca aparece.
