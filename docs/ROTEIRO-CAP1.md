# ENTRE MONSTROS E MÁQUINAS — AS FITAS

> **CANON DO BUILD (correção de auditoria):** a ordem linear é `Corredor → Escritório → Achados e Perdidos → Arquivo Morto → Enfermaria → Capela → Sala de Máquinas → Quarto? → Crisálida`. A chave de fenda e a palavra `PERDICAO` estão na gaveta dos Achados; o missal da Capela é pista redundante. Depois da caixa 13 o jogador volta ao Escritório para abrir o armário (fusível 1) antes de ir à Enfermaria; na Capela precisa pegar o cabo da válvula antes de ir às Máquinas.A senha da gaveta é `MINERVA`; `PERDICAO` abre o Arquivo. O Andar 7 (Depósito) é extra, fora da história. A ficha C-12 usa `Função: Estudante` e `Classificação: vaso`.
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
- **A nota amarela:** sobre a mesa, uma nota com `POEOERR` e, embaixo, “tabela do Arquivo”. É a cifra.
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
