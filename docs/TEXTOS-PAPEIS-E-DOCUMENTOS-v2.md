# DreamMaze — Papéis e documentos, lote 2

**Status:** [PROPOSTA]. Nada aqui foi aplicado ao jogo. Base: o catálogo `TEXTOS-PAPEIS-E-DOCUMENTOS.md`, os 26 de `scripts/asfitas/documents.gd`, o `ROTEIRO-CAP1.md` e o que está no `asfitas_main.gd` hoje (18/12, 20h29).

Regras seguidas: nenhuma resposta de enigma nova, nenhum nome do antagonista, nenhum número proibido em texto novo; todos os corpos cabem na carta (≤600 caracteres, ≤14 linhas); sem aspas retas.

---

## Parte 1 — Reescritas

Só entraram aqui os textos com erro de lógica, contradição com outro documento, pista entregue de mão beijada ou frase quebrada. O resto está bom e fica como está.

### LISTA DE RAMAIS  ·  _ESCRITÓRIO  ·  MESA DO LYNNUS_

**Problema:** o texto atual põe o Arquivo Morto no ramal 13 e repete o número (“13 de novo”). É pista nova usando o número proibido. Também tem “Diretoria — 0 (não há externo)”, que não quer dizer nada.

RAMAIS — NÍVEL -3
Diretoria — 01
Achados e Perdidos — 09
Enfermaria — 04
Capela — 05
Sala de Máquinas — 08
Arquivo Morto — (riscado)

Alguém escreveu a lápis, ao lado do Arquivo: “não ligar. ele atende.”

### QUADRO DE MEDICAÇÃO  ·  _ENFERMARIA  ·  POSTO_

**Problema:** o quadro diz que C-01 a C-10 estão “em observação”, mas o `SUBJECTS.csv` diz que C-01 está fora do arquivo e que C-02 a C-10 foram arquivados. Os dois não podem estar certos ao mesmo tempo.

C-02 a C-10 — alta
C-11 — suspenso
C-12 — uma flor desenhada a lápis, ao lado do número
C-01 — não consta

A linha do guia foi apagada com borracha até o papel ficar fino.

Os horários estão borrados.

### CARTA_GLADOS.txt  ·  _L. LYNNUS  ·  DESKTOP_

**Problema:** hoje ela é uma paráfrase do bilhete canônico da Glados, que já existe palavra por palavra no Escritório. A mesma carta duas vezes, com texto diferente, parece erro. A proposta faz dela a resposta que a Glados mandou depois.

Sr. Lynnus,

A chave está nos Achados e Perdidos, como avisei no bilhete. Até agora o senhor não foi buscar.

O guia passou pelo balcão ontem. Perguntou por uma câmera e não disse de quem era. Eu respondi que não tinha nenhuma.

Tinha.

Encarecidamente,
Glados Voltorn

### FICHA C-11  ·  _ARQUIVO MORTO  ·  FICHA_

**Problema:** “Nome: Jericó. C-11.” repete o número, e “O guia escolheu ele” sai da voz de ficha clínica (as outras usam “Observação:” seco). Mantive todos os fatos.

JERICÓ.
Idade: 31. Função: vaso. Estado: arquivado.
Observação: consertou a câmera do guia antes da entrega.
Foi escolhido pelo guia.
O recibo fica na sala de memória.

### GAVETA DO ARQUIVISTA  ·  _ARQUIVO MORTO  ·  GAVETA_

**Problema:** “O nome está carimbado na madeira, como se alguém o tivesse arrancado” não fecha. Ou o nome foi carimbado, ou foi arrancado. O MINERVA e a ficha C-12 continuam.

A palavra MINERVA entra nos discos. A gaveta abre.

Dentro, uma ficha sem número e uma fotografia de Oribela com a ficha C-12. No verso: “A última”.

A ficha não tem assinatura. Só a marca de um carimbo na madeira do fundo, raspada até sair o verniz.

### PAINEL — ARQUIVO MORTO  ·  _PAINEL  ·  ANDAR 3_

**Problema:** o texto é uma cópia da PORTA DO ARQUIVO (“Os oito discos giram...”), e “espera no labirinto do andar 3” tem cara de log de jogo.

A palavra PERDICAO encaixa. Os oito discos param juntos.

O botão do 3 acende, primeiro fraco, depois firme. Em algum lugar abaixo, um cabo começa a puxar.

### TOCADOR DE FITAS — FITA 02  ·  _ARQUIVO MORTO  ·  VHS_

**Problema:** “A fita FITA 02 — O. NARCISO” repete a palavra fita. A reescrita do catálogo (“Ela não se vira.”) ainda não entrou no jogo.

FITA 02 — O. NARCISO. A etiqueta diz para não reproduzir.

Você insere mesmo assim. Na tela, a Oribela está de costas, olhando para uma parede de metal. Ela não se vira.

“Carlito, eu confiei em você.”

### NOTA AMARELA  ·  _ESCRITÓRIO  ·  MESA DO LYNNUS_

**Problema:** a versão que está no jogo acaba com “chave — a primeira palavra da oração”. Isso entrega a solução, que o Manual de Criptografia já explica. Tirei a nota a lápis.

POEOERR

Sete letras que não formam palavra nenhuma. A letra é miúda e apressada, a única coisa na mesa que não parece burocracia.

O papel foi dobrado duas vezes, para caber num bolso de jaleco.

### CARTÃO DE HINO — FRENTE E VERSO  ·  _CAPELA  ·  ALTAR_

**Problema:** a versão do jogo ainda tem “A terceira palavra abre a boca do Arquivo” e “Compare os símbolos antes de concluir”. A ordem das velas continua aqui, porque é a única fonte dela.

FRENTE:
AGALEON → PIEDADE → PERDIÇÃO.
Nesta ordem, uma vela por nome.

VERSO:
O selo de Agaleon tem quatro símbolos:
triângulo — Agaleon;
olho fechado — Piedade;
boca aberta — Perdição;
mão virada — o que fica.

A mesma legenda aparece no rodapé da carta do confessionário.

### Posições trocadas no `documents.gd`

O texto está certo; o lugar, não. DIÁRIO DO CARLITO tem o cabeçalho “CAIXA DE EFEITOS PESSOAIS”, mas fica na mesa de leitura. ANÁLISE DO EXTERIOR tem o cabeçalho “MESA DE LEITURA”, mas fica na caixa. Basta trocar os dois de lugar no jogo (ou trocar os cabeçalhos).

### Duas contradições que eu não resolvi sozinho

1. **Duas fichas C-13 diferentes.** A ficha da pasta (ARQUIVO MORTO — DOCUMENTOS) diz “não se lembra de Oribela nem de Jericó. Manter assim.” A ficha avulsa (FICHA C-13) diz “Remorso: sim. Clama por Desi às vezes.” Dá para ler como duas datas da mesma ficha, mas nada no texto marca isso. Se for intencional, sugiro pôr uma data em cada uma.
2. **Calendário.** A foto do peixe diz “Piedade — 1998–2004”, e o 2004 é parte da senha do laptop. Todo o resto da estação usa datas como 5863, 5874 e 5913. Se o salto de três mil anos for de propósito (outra era, outro mundo), ótimo. Se não for, é a maior contradição do capítulo. Não mexi porque a senha depende dele.

---

## Parte 2 — Documentos novos (16)

Escritos a partir do que já existe: a expedição do Refúgio Camaleão (Sunny Dantas, Oribela, Jericó, Dottir Canvas, Kevin Carballo), os 45 dias por cabeça, o relatório interno 0417, o elevador de −3 a 11 e a casa de madeira.

## CORREDOR DE PEDRA
### PLACA DE OBRA  ·  _CORREDOR DE PEDRA  ·  ENTRADA_

T.U.R. — TACTICAL UNIT FOR RESTORATION
ESTAÇÃO -3 — OBRA CONCLUÍDA

Este corredor foi escavado à mão.
Nenhum operário se feriu durante a obra.

Embaixo, riscado com algo pontudo: “nenhum operário saiu.”

### NORMA DE ACESSO  ·  _CORREDOR DE PEDRA  ·  PORTÃO_

Acesso restrito a pessoal credenciado e a guias de expedição.

Visitantes entram acompanhados e saem acompanhados.

Visitantes não saem desacompanhados.

A última linha foi datilografada depois, com outra fita, mais escura.

## ELEVADOR
### AVISO NO PAINEL  ·  _ELEVADOR  ·  CABINE_

Em caso de parada entre andares, mantenha a calma e aguarde.

Não force a porta.

O elevador não para no andar 11. Se parar, não saia.

Alguém colou fita isolante sobre o botão do 11. A fita está descolando de dentro para fora.

## ESCRITÓRIO
### ESCALA DE TURNO — JULHO  ·  _ESCRITÓRIO  ·  PAREDE SUL_

T.U.R. — ESCALA, JULHO DE 5913

Balcão (Achados) — G. Voltorn — todas as noites
Arquivo — L. Lynnus
Capela — vago
Enfermaria — vago
Guia de expedição — C. Pascoal — sob demanda

No dia 12, o nome de Glados está escrito duas vezes, a segunda com outra caneta.

### RELATÓRIO INTERNO Nº 0417 — VERSO  ·  _ESCRITÓRIO  ·  ARQUIVO DE AÇO_

No verso do relatório datilografado, à mão, com a letra do Dr. Lynnus:

Três entregas neste ciclo. Duas no prazo.

O guia pediu para escolher a terceira. Eu deixei. Não devia ter deixado; ele escolheu bem demais.

Pagar como de costume.

## ACHADOS E PERDIDOS
### ETIQUETA — CANTIL  ·  _ACHADOS E PERDIDOS  ·  PRATELEIRA 2_

CANTIL DE ALUMÍNIO — S. DANTAS.
Amassado de um lado. Meio cheio.

A água tem cheiro de ferrugem e de terra molhada, como se tivesse vindo de fora há pouco.

O nome foi escrito com esmalte vermelho, já descascando.

### CADERNO DE ACHADOS — ÚLTIMA PÁGINA  ·  _ACHADOS E PERDIDOS  ·  BALCÃO_

Mochila — O. Narciso — guardada.
Cantil — S. Dantas — guardado.
Câmera de ombro — sem dono — não recebida.

A letra é a mesma das outras páginas, mas a última linha foi escrita com força. A ponta do lápis rasgou o papel no “não”.

## ARQUIVO MORTO
### LISTA DE EXPEDIÇÃO — REFÚGIO CAMALEÃO  ·  _ARQUIVO MORTO  ·  PASTA DO GUIA_

EXPEDIÇÃO DE RECUPERAÇÃO — GUIA: C. PASCOAL

Sunny Dantas — ✓
Oribela Narciso — ✓
Jericó — ✓
Dottir Canvas — óbito no Exterior
Kevin Carballo — óbito no Exterior

Três vistos, a caneta. Nenhum deles foi feito com régua; o terceiro passou um pouco da linha.

### COMPROVANTE DE PAGAMENTO  ·  _ARQUIVO MORTO  ·  PASTA DO GUIA_

T.U.R. — COMPROVANTE
Beneficiário: C. Pascoal, guia de expedição.

Entregas: 3.
Valor por entrega: 45 dias.
Total creditado: 135 dias.

Assinatura do beneficiário: em branco.

Carimbo: QUITADO.

### RELATÓRIO DO EXTERIOR — PÁGINA SOLTA  ·  _ARQUIVO MORTO  ·  ESTANTE_

Dia 12. Sunny e Oribela saíram para buscar água há dois dias. O guia disse que elas voltariam.

Dia 23. Somos eu e o Carballo. Os outros foram para as estacas. Eu não consigo escrever mais do que isso.

Se alguém do Refúgio ler: o guia não tem culpa do Exterior. Do resto, eu não sei.

— J.

## ENFERMARIA
### PRONTUÁRIO — SEM NÚMERO  ·  _ENFERMARIA  ·  ARMÁRIO DE PRONTUÁRIOS_

Paciente: não identificado.
Procedência: crisálida.
Responde a nome: sim, a qualquer um.
Reconhece rosto: não.
Fala: repete a última frase ouvida, na voz de quem a disse.

Conduta: não conversar com o paciente sobre a família dele.

Ele não tem família. Tem as nossas.

### TERMO DE VISITA  ·  _ENFERMARIA  ·  PORTA DO BERÇÁRIO_

Visita autorizada a: C. Pascoal.
Paciente: —
Duração: 5 minutos.
Observações: o visitante não deve tocar no vidro.

Embaixo, em outra letra: “tocou.”

## SALA DE MÁQUINAS
### ETIQUETA DO FUSÍVEL  ·  _SALA DE MÁQUINAS  ·  CAIXA DE FUSÍVEIS_

FUSÍVEL DE PORCELANA — USO EXCLUSIVO DO POÇO.
Não substituir por fusível comum.
Não substituir com a válvula principal aberta.

Na tampa, raspado com chave de fenda: três traços, depois um quarto mais curto.

## CAPELA
### LIVRO DE VISITAS  ·  _CAPELA  ·  ATRIL_

A maioria das páginas tem nomes que não dá para ler, assinados com a mesma pressa.

A última página tem um nome só, repetido de cima a baixo:

L. Lynnus. L. Lynnus. L. Lynnus.

A tinta vai clareando linha por linha, como se a caneta estivesse acabando. Ou a mão.

## QUARTO?
### LISTA DE MATERIAL — CASA DE MADEIRA  ·  _QUARTO?  ·  MESA DE APOIO_

Tábuas de pinho — 60
Pregos 18×27 — 2 kg
Dobradiças — 3
Vidro para janela — 4

Na margem, com a letra do Carlito: “a quarta janela é para olhar para dentro.”

### BILHETE NA MAQUETE  ·  _QUARTO?  ·  MAQUETE_

Preso com alfinete no telhado da maquete, um papel do tamanho de um selo:

“Para eles terem onde morar quando voltarem.”

Não tem assinatura. A letra treme no fim da frase.

---

## Onde encaixar (sugestão)

| Documento | Lugar no jogo | Liga com |
|---|---|---|
| PLACA DE OBRA | entrada do corredor de pedra | abertura; tom da T.U.R. |
| NORMA DE ACESSO | portão do corredor | o guia leva visitantes |
| AVISO NO PAINEL | cabine do elevador | botão 11 apagado (EO v7/v8) |
| ESCALA DE TURNO — JULHO | Escritório, parede sul | Glados no balcão; dia 12 |
| RELATÓRIO Nº 0417 — VERSO | Escritório, arquivo de aço | 0417 do `gen_documents.py`; Carlito escolheu Jericó |
| ETIQUETA — CANTIL | Achados, prateleira 2 | Sunny Dantas |
| CADERNO DE ACHADOS — ÚLTIMA PÁGINA | Achados, balcão | mochila, cantil, a câmera |
| LISTA DE EXPEDIÇÃO | Arquivo Morto, pasta do guia | os cinco do Refúgio Camaleão |
| COMPROVANTE DE PAGAMENTO | Arquivo Morto, pasta do guia | memorando T.U.R. (45 dias) |
| RELATÓRIO DO EXTERIOR — PÁGINA SOLTA | Arquivo Morto, estante | relatório de Jericó (dias 12 e 23) |
| PRONTUÁRIO — SEM NÚMERO | Enfermaria, armário | “o que sobra depois que a crisálida termina” |
| TERMO DE VISITA | porta do berçário | Carlito diante do vidro |
| ETIQUETA DO FUSÍVEL | Sala de Máquinas | fusíveis de porcelana, válvula principal |
| LIVRO DE VISITAS | Capela, atril | “o único lugar onde ele não entra” |
| LISTA DE MATERIAL — CASA DE MADEIRA | Quarto?, mesa de apoio | planta, quatro janelas |
| BILHETE NA MAQUETE | Quarto?, maquete | “Eu construí isso.” |

## Pontos que dependem de você

- **Sunny como a terceira entrega** ainda é [PROPOSTA] no roteiro. A LISTA DE EXPEDIÇÃO e o COMPROVANTE (3 entregas, 135 dias) partem dela. Se não for a Sunny, troco o nome e mantenho a conta.
- **“Os outros foram para as estacas”** veio do resumo do relatório do Jericó no roteiro, não do texto original. Se você tiver o original, prefiro usar a frase exata.
- **Botão 11:** no AVISO NO PAINEL, segui o v7, que diz que o 11 fica apagado. Se o elevador do build atual usa o 11 para outra coisa, esse aviso cai.
