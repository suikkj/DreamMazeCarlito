# Textos novos da reforma — para revisão do autor (20/12/2026)

> Tudo que o jogador lê e que foi escrito ou reescrito na reforma de GUI/missões. **Edite à vontade**: os textos das missões moram em `scripts/missions.gd` (tabela `CHAIN`, um registro por missão); os demais, nos arquivos indicados na seção 2. As **72 dicas** são novas (3 por missão, reveladas só quando o jogador pede, em [J]); os títulos seguem o estilo `LUGAR: AÇÃO` porque o QA procura essas palavras (MAPA, ELEVADOR, ESCRITÓRIO, ACHADOS, ARQUIVO, ARMÁRIO, ENFERMARIA, CAPELA, CABO, MÁQUINAS, VÁLVULA, CARGA, CRISÁLIDA) — se trocar um título, mantenha a palavra-chave ou ajuste o teste.
>
> **Intenção das dicas:** a 1ª só orienta o olhar, a 2ª aponta o lugar, a 3ª diz o que fazer. A 3ª é a rede de segurança do jogador travado e **sempre descreve a solução**: em 5 missões ela traz a senha/ordem literal (dígitos, palavra ou melodia — marcadas com ⚠ abaixo) e nas demais descreve o procedimento (ex.: Câmara Escura, maquete). Se preferir que a rede de segurança só oriente e nunca entregue a resposta, troque as 3ªs dicas.

## 1. Missões e dicas (`scripts/missions.gd`)


### CORREDOR

**RETIRE O MAPA DA PAREDE**  
`mapa` · andar 0 · CORREDOR
- dica 1: Olhe as paredes do corredor.
- dica 2: Há uma planta do prédio presa na parede, perto do elevador.
- dica 3: Chegue perto da planta e aperte E para retirá-la.

**ENTRE NO ELEVADOR E APERTE O PAINEL**  
`elevador` · andar 0 · CORREDOR
- dica 1: O painel interno do elevador só acorda com o mapa em mãos.
- dica 2: O elevador fica no fim do corredor, com as portas abertas.
- dica 3: Entre na cabine, aperte E no painel e escolha o andar 1.


### ESCRITÓRIO E ACHADOS

**ESCRITÓRIO: LEIA O BILHETE DE GLADOS**  
`bilhete` · andar 1 · ESCRITÓRIO
- dica 1: A planta marca o Escritório de Lynnus, no andar 1.
- dica 2: O bilhete está sobre a mesa, perto do laptop.
- dica 3: Aperte E no bilhete de Glados. O que está escrito nele abre o laptop.

**ACHADOS E PERDIDOS: ABRA A GAVETA**  
`gaveta` · andar 2 · ACHADOS E PERDIDOS
- dica 1: O calendário do Escritório está marcado em uma data.
- dica 2: A gaveta dos Achados e Perdidos, no andar 2, pede quatro dígitos: dia e mês.
- dica 3: A data do calendário é 12/07: a gaveta abre com 0712. ⚠


### ARQUIVO MORTO

**ARQUIVO MORTO: ABRA A PORTA DO ARQUIVO**  
`arquivo_acesso` · andar 3 · ARQUIVO MORTO
- dica 1: O elevador não para no andar 3 (SOBRECARGA).
- dica 2: A escada de emergência dos Achados desce até o labirinto do andar 3.
- dica 3: A porta do Arquivo abre com a terceira palavra da oração de Agaleon: PERDICAO. ⚠

**ARQUIVO MORTO: ABRA A CAIXA 13**  
`caixa13` · andar 3 · ARQUIVO MORTO
- dica 1: O caderno de transferências fala da caixa 13, nas estantes do Arquivo.
- dica 2: O selo de Agaleon não cede com as mãos.
- dica 3: Use a chave de fenda da gaveta dos Achados na caixa 13.

**VOLTE AO ESCRITÓRIO E ABRA O ARMÁRIO**  
`armario` · andar 1 · ESCRITÓRIO
- dica 1: A caixa 13 guardava a chave do armário do Dr. Linus.
- dica 2: O armário fica no Escritório, no andar 1.
- dica 3: Com a chave no inventário, aperte E no armário.


### ENFERMARIA E CAPELA

**ENFERMARIA: ABRA A CAIXA DE MÚSICA**  
`caixa_musica` · andar 4 · ENFERMARIA
- dica 1: O cartão do hino que estava no armário tem uma melodia.
- dica 2: A caixa de música está na Enfermaria, no andar 4.
- dica 3: São cinco teclas. A melodia é 3-1-4-2-5. ⚠

**CAPELA: ACENDA AS VELAS NA ORDEM**  
`velas` · andar 5 · CAPELA
- dica 1: A ordem das velas vem da oração de Agaleon.
- dica 2: AGALEON, depois PIEDADE, depois PERDIÇÃO.
- dica 3: Acenda as velas do altar da Capela nessa ordem.

**CAPELA: PEGUE O CABO DA VÁLVULA**  
`cabo` · andar 5 · CAPELA
- dica 1: Algo ficou escondido perto do altar.
- dica 2: O cabo da válvula estava atrás do altar da Capela.
- dica 3: Aperte E atrás do altar para pegar o cabo.


### SALA DE MÁQUINAS

**SALA DE MÁQUINAS: REÚNA OS TRÊS FUSÍVEIS**  
`fusiveis` · andar 6 · SALA DE MÁQUINAS
- passos mostrados: fusível 1 → fusível 2 → fusível 3 → painel das máquinas
- dica 1: Lynnus escondeu os três fusíveis pelo labirinto do andar 6.
- dica 2: O primeiro está numa caixa parafusada; o segundo, num cano escuro; o terceiro, num nicho da rota do Drifter.
- dica 3: A chave de fenda abre a caixa, a visão noturna (F) mostra o cano e esconder-se por um segundo revela o nicho.

**FECHE A VÁLVULA: C → A → B**  
`valvulas` · andar 6 · SALA DE MÁQUINAS
- dica 1: O diagrama das válvulas está no laptop de Lynnus.
- dica 2: A ordem de fechamento tem três letras.
- dica 3: Feche as válvulas na ordem C, A, B. ⚠

**ENTRE NO ELEVADOR DE CARGA**  
`carga` · andar 6 · SALA DE MÁQUINAS
- dica 1: O gerador ligou e o elevador principal caiu.
- dica 2: O elevador de carga fica na própria Sala de Máquinas.
- dica 3: As portas do elevador de carga abriram: aperte E dentro dele.


### POÇO DE CARGA

**POÇO DE CARGA: ACENDA AS TRÊS LUZES**  
`poco` · andar 6 · POÇO DE CARGA
- passos mostrados: disjuntor → grade pantográfica → manivela (três voltas)
- dica 1: A plataforma está morta: três luzes precisam acender.
- dica 2: Disjuntor, grade pantográfica e manivela (três voltas). Ao abaixar o disjuntor, uma figura começa a andar.
- dica 3: Não demore: a figura anda devagar, mas não para.

**POÇO DE CARGA: DESÇA PELA PLATAFORMA**  
`descer` · andar 6 · POÇO DE CARGA
- dica 1: As três luzes estão acesas.
- dica 2: A plataforma fica no meio do poço.
- dica 3: Aperte E na plataforma para descer até o andar 8.


### LAVANDERIA

**LAVANDERIA: ABRA O TAMBOR 02** _(opcional)_  
`tambor` · andar 8 · LAVANDERIA
- dica 1: A Lavanderia cheira a sabão barato e a algo escuro.
- dica 2: As máquinas de lavar ficam ao longo da parede.
- dica 3: Aperte E no tambor 02 da máquina de lavar.

**LAVANDERIA: ABRA A CALHA DE ROUPA**  
`calha` · andar 8 · LAVANDERIA
- dica 1: Uma grade na parede leva a um duto de roupa.
- dica 2: O cadeado pede dois dígitos: o número do lençol que falta no varal.
- dica 3: O lençol que falta é o 04. ⚠

**CALHA: CHEGUE À PORTA "QUARTO?"**  
`corredor_calha` · andar 9 · CORREDOR
- dica 1: A calha desce por um corredor estreito de metal.
- dica 2: No fim do corredor há uma porta de madeira com uma placa torta.
- dica 3: Abra a porta marcada "QUARTO?" a giz.


### QUARTO?

**QUARTO?: REVELE A POLAROID NA CÂMARA ESCURA** _(em paralelo (quarto))_  
`camara` · andar 9 · CÂMARA ESCURA
- passos mostrados: revelador → interruptor → fixador
- dica 1: O Quarto? tem uma porta para a Câmara Escura.
- dica 2: São três bandejas: revelador, interruptor e fixador. Fora de ordem, a imagem vela.
- dica 3: Revelador (bandeja da esquerda), depois o interruptor, depois o fixador.

**QUARTO?: MEÇA A MAQUETE CONTRA A PLANTA** _(em paralelo (quarto))_  
`maquete` · andar 9 · QUARTO?
- passos mostrados: planta da casa → maquete medida
- dica 1: A mesa de apoio tem uma planta e uma maquete.
- dica 2: Leia a planta da casa antes de medir a maquete: ela está em escala 1:50.
- dica 3: A planta tem quatro janelas e a maquete, três. A parede sul é falsa.

**QUARTO?: TOQUE A VITROLA AO CONTRÁRIO** _(em paralelo (quarto))_  
`vitrola` · andar 9 · QUARTO?
- passos mostrados: agulha → disco ao contrário
- dica 1: A vitrola está sem agulha.
- dica 2: O cassete de Oribela, que estava na caixa de música, guarda uma agulha.
- dica 3: Use a vitrola duas vezes: primeiro para pôr a agulha, depois para tocar o disco.

**QUARTO?: REVELE A MEMÓRIA NA BANCADA**  
`bancada` · andar 9 · QUARTO?
- dica 1: A bancada tem três encaixes: MEU, DELES, O QUE NÃO É MEU.
- dica 2: A foto Polaroid, o recibo de Jericó e o grampo de Oribela ocupam os encaixes.
- dica 3: A bancada só fecha depois da polaroid revelada, da maquete medida e da vitrola tocada.


### CRISÁLIDA

**ATRAVESSE A PAREDE ATÉ A CRISÁLIDA**  
`atravesse` · andar 10 · CRISÁLIDA
- dica 1: A parede atrás da bancada se abriu.
- dica 2: Um corredor de metal e ouro espera do outro lado.
- dica 3: Atravesse a parede: a Crisálida está no fim do corredor.

**CRISÁLIDA: ENCARE O QUE RESTA**  
`crisalida` · andar 10 · CRISÁLIDA
- dica 1: Não há mais para onde ir.
- dica 2: A Crisálida está no centro da sala.
- dica 3: Aperte E na Crisálida e escolha o que ser.


_24 missões · 72 dicas · 5 dicas finais com a senha/ordem literal (⚠)._


## 2. Rótulos de interface

| Onde | Texto |
|---|---|
| HUD (rastreador, canto superior esquerdo) | `▸ <título da missão>` e, abaixo em cinza, `ANDAR 03` (ou `ANDAR 03 · SALA` quando o título não cita a sala); `+N` quando há missões em paralelo |
| Opções (`scripts/asfitas/options_ui.gd`) | **objetivo na tela**: `SEMPRE` · `AO MUDAR` · `NUNCA` |
| Diário [J] (`scripts/asfitas/journal_ui.gd`) | `DIÁRIO DE MISSÕES` · `A NOITE DE CARLITO · 13 DE DEZEMBRO · FITA 01 · T.U.R. / KALI-OS` · `PERGUNTA` · `MISSÕES n/N` · `+ N a descobrir` · `OBJETIVO ATUAL` / `FEITA` / `OPCIONAL` · `DICAS` · `[ENTER] PEDIR A PRIMEIRA DICA (0/3)` / `PEDIR OUTRA DICA` / `SEM MAIS DICAS` · `PISTAS` · `SUSPEITAS` · `FITA 01 — 7 TRECHOS` · `n/7` |
| Diário, estados vazios | `Nenhuma pista ainda. Explore as salas com [E] e leia os papéis.` · `Ainda sem suspeitas. Cruze duas pistas para formar uma.` · `A noite acabou. Não há mais o que fazer aqui.` |
| Diário, rodapé de teclas | `[J] / [Esc] fechar · [↑] [↓] missões · [Enter] dica · [M] mapa · [TAB] inventário · [R] rebobinar` |
| Painel do elevador (`floor_panel.gd`) | `DESTINO DA MISSÃO · ANDAR 04 · ENFERMARIA` · `DESTINO DA MISSÃO · você já está no andar certo` · `Escolha um andar.` |
| Elevador, motivos de bloqueio | `SOBRECARGA — o elevador não para no andar 3. Use a escada de emergência dos Achados.` · `SOBRECARGA — religue o painel no Arquivo Morto primeiro.` · `QUEDA — o elevador principal está fora de serviço. O caminho é o elevador de carga, na Sala de Máquinas.` (os demais já existiam: `PRECISA DO MAPA`, `SEM CARGA — O ELEVADOR RECUSA`, `CARGA — Quarto? só pelo elevador de carga`, `LAVANDERIA — SEM CARGA (religue a energia)`) |
| Mapa [M] (`map_ui.gd`) | `ANDARES` · legenda `DESTINO` / `VOCÊ` · `DESTINO DA MISSÃO` · `← → TROCAR ANDAR` |
| Pausa (`pause_ui.gd`) | linha `objetivo · <título em minúsculas>` abaixo de `fita 01 · <sala> · <tempo>` |
| Título → CONTINUAR (`title_ui.gd`) | `FITA 01 · <SALA POR EXTENSO> · mm:ss` e, numa linha pequena abaixo, o título da missão em que a gravação parou |
| Título → OPÇÕES | agora abre a tela de opções de verdade (antes: um aviso dizendo que ficavam "no desktop durante a fita") |

## 3. Pendente do autor

- Aprovar ou trocar as dicas marcadas com ⚠ (a rede de segurança entrega a senha?).
- `provas 01/26` no Acervo (contador de coletáveis) ficou como estava: o plano (G10) sugere um nome menos técnico, ex. `registros 01/26`.
- O vídeo do tablet continua legendado em inglês (plano G10) — decisão de conteúdo, não mexi.

## 4. Textos novos da leva da madrugada (20/12, noite) — para revisar

### Cartaz "OPERAÇÃO DA CÂMERA" (parede esquerda do corredor, ao lado do spawn; imagem `assets/textures/tutorial_poster.png` + 17 Label3D lidas do InputMap)
- Cabeçalho esq.: `T.U.R. · DEPARTAMENTO DE REGISTRO E CAMPO` · Cabeçalho dir.: `FORMULÁRIO 14-B · CIRCULAÇÃO INTERNA`
- Título: `OPERAÇÃO DA CÂMERA` · Subtítulo: `Instruções de campo — leia antes de seguir.` · Carimbo: `USO OBRIGATÓRIO`
- Coluna esquerda: `[W][A][S][D]` ANDAR · `[MOUSE]` OLHAR · `[SHIFT]` CORRER · `[CTRL]` AGACHAR · `[E]` INTERAGIR · `[F]` VISÃO NOTURNA
- Coluna direita: `[M]` MAPA · `[TAB]` INVENTÁRIO · `[J]` DIÁRIO · `[Z]` FOCO · `[R]` REBOBINAR · `[C]` FÔLEGO · `[ESC]` PAUSAR
- Rodapé: `T.U.R. · ARQUIVO DO SETOR 04` · `SEM MAPA NÃO HÁ SAÍDA` (vermelho) · `AFIXE NA PAREDE · NÃO REMOVA`

### HUD do tutorial (10 passos, uma vez por gravação; avança com a tecla real ou após ~11–13 s; `ENTER` dispensa)
`[W][A][S][D]` andar → `[MOUSE]` olhar em volta → `[SHIFT]` correr → `[CTRL]` agachar → `[E]` interagir → `[F]` visão noturna → `[M]` mapa → `[TAB]` inventário → `[J]` diário → `[ESC]` pausa
- Rodapé fixo da cápsula: `ENTER  dispensa`
- As teclas vêm do InputMap (remapear em Opções troca no cartaz e nas dicas na hora).

### Bilhete da Glados reescrito (`AsFitasDocs.DOCS.desk_carta_glados`; design `assets/docs/bilhete_glados.png`, meta `BILHETE — G. VOLTORN`)
```
Sr. Linus,

Encontrei a chave do seu armário nos corredores. Creio que tenha caído do seu jaleco.

Levei a chave aos Achados e Perdidos, como manda o protocolo. Não é seguro deixar a chave na sua sala.

Se o senhor está lendo este bilhete, é porque o meu acordo já não está de pé. Eu cumpri a minha parte.

Não confie no que o guia da expedição lembra. A memória dele já não é dele.

Encarecidamente,
Glados Voltorn
```

### Missão "ESCRITÓRIO: LEIA O BILHETE DE GLADOS" — 3ª dica (`scripts/missions.gd`)
- `Aperte E no bilhete de Glados. O bilhete diz que a chave do armário do Dr. Linus foi para os Achados e Perdidos.`

### Pista do Diário ligada ao bilhete (`scripts/game.gd`)
- `O bilhete de Glados diz que a chave do armário de Linus foi levada aos Achados e Perdidos — e avisa: não confie no que o guia da expedição lembra.`

### Painel interno do elevador (modelo novo do b01, `scripts/asfitas/elevator_keypad.gd`)
- Gravado na chapa: `ANDARES` · botões decorativos `ALARME` e `PORTA` · rodapé `CAPACIDADE 6 PESSOAS · 450 kg`
- Visor de 7 segmentos com a mesma convenção de rótulo do andar (`00` corredor, `B2` labirinto, `01`…).

### Prompts alterados
- Laptop (Escritório): `laptop — abrir` (fechado) / `E usar` (aberto), em vez de `E examinar` (`scripts/interact/laptop_lid.gd`).
- Elevador: prompts inalterados (`ABRIR ELEVADOR` / `CHAMAR ELEVADOR` / `USAR O PAINEL INTERNO`).
