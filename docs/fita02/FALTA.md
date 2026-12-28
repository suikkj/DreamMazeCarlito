# Fita 02: o que falta, com a prova de cada item

Lista do goal aberto em 24/12/2026. Um item só sai daqui com execução de verdade: robô, medida, captura vista ou build aberta. As provas abaixo são de 26/12/2026, repetidas com o código final.

| Nº | Item | Situação | Prova |
|---|---|---|---|
| 1 | Telefones do salão do Fliperama e da mesa do juiz | pronto | robôs d (80 passos) e j (89) sem falha; fotos `d2_telefone`, `j8_telefone` |
| 2 | Placar 009, motorista do bate-bate, escala da fantasia, cargo no livro do Hotel | pronto | robôs d, h (164) e j; fotos `d9_motorista`, `d6_escala`, `j1_placar009` e janela do livro |
| 3 | Diário: páginas 506, 510, 511 e 512 | pronto | robôs f (249) e k (86); páginas em ordem numérica no caderno |
| 4 | Áudios originais do RAM-509 e do RAM-512 | pronto | 509: os três canais tocam no projetor e o desenho segue o tempo do WAV; 512: alavanca da caixa de música no meio |
| 5 | Perseguições com ameaça ligada | pronto | doze andares com as criaturas ligadas: 1.132 passos, 0 falhas, 0 capturas. Como a ronda é sorteada, os andares de perseguição foram repetidos de três a oito vezes. O Jardim, refeito na 4.0.1, rodou 240 vezes no projeto (3 com captura: uma perseguição e dois castigos por plantar a muda errada, que o teste faz de propósito) e 8 no executável (sem captura). Quem quebra a regra é pego nas onze situações testadas e acorda longe da criatura |
| 6 | Salvar e voltar no meio de cada andar | pronto | o robô fechou e reabriu o jogo 180 vezes, de 2 a 31 por andar, e terminou os doze sem falha; fechando no meio das cenas, onze andares sem falha |
| 7 | 14 escadas nos dois sentidos; andar resolvido continua resolvido | pronto | escadas: 123 passos, 0 falhas. Com a fita já jogada, voltar a cada andar: 67 verificações, 0 falhas |
| 8 | A fita inteira num save só, dois finais | pronto | robô `tudo`: 1.135 passos, 0 falhas, 79 min de jogo. Ponta a ponta com mouse e teclado, do título aos dois finais: 47 passos, 0 falhas |
| 9 | Seis minijogos: ganhar, perder, recorde, meta que cai | pronto | 54 verificações, 0 falhas. No Comilão um robô simples bate a meta da história em 12 de 20 partidas |
| 10 | Controle (gamepad) | pronto | 60 passos só com o controle, do título às janelas e ao fliperama, 0 falhas. Eventos simulados: falta um controle de verdade na mão |
| 11 | Fotossensibilidade e opções | pronto | 108 verificações de opção, 0 falhas; 23 gravações com a fotossensibilidade ligada, nenhuma com mais de 3 clarões por segundo |
| 12 | Desempenho por andar e memória | pronto | 398 vistas em 1080p, qualidade ALTA: a pior custa 6,1 ms (164 quadros por segundo); a pior foto, 35 ms. Jogando, 15 de 567 mil quadros passaram de 33 ms. Em quatro voltas pelos doze andares o vídeo estaciona e a memória comum sobe de 1 a 2 MB por volta inteira, sem objeto órfão |
| 13 | Terraço do Hotel | pronto | fotos `h16_terraco`, `h16_letreiro`, `h16_escada`: piso legível pela luz do letreiro, saída marcada pela lanterna; céu preto de propósito |
| 14 | Textos | pronto | doze andares, minijogos, janelas e diário relidos; `tools/static_checks.py` sem acusação (termo proibido, resposta do site, diário em terceira pessoa, exigência do fluxograma que o jogo não cobra) |
| 15 | Revisão visual final | pronto | 407 fotos tiradas pela própria versão exportada, vistas em folhas e comparadas com as do projeto: nenhuma peça ou textura faltando. Caderno, mapa, diário e janelas vistos em três formatos de tela |
| 16 | Documentação batendo com o jogo | pronto | `static_checks.py` compara o fluxograma (140 salas, 14 escadas) com o código: 151 exigências, todas cobradas. Plano v4 e `IMPLEMENTACAO-FITA02.md` revistos |
| 17 | Versão final para Windows | pronto | versão 4.0.1 assinada. No próprio executável: fita inteira 1.135 passos, escadas 123, do título aos dois finais e de volta à área de trabalho 47, só com o controle 60, todos com 0 falhas; abre e fecha pela janela sem erro. O instalador (1,46 GB) extrai o mesmo arquivo, conferido por hash. Fita 01 no executável, medida na 4.0 (a 4.0.1 não mexe nela): 125 de 129 fases; as outras 4 leem arquivo-fonte, que não vai no pacote, e passam no projeto com o mesmo código |

## Defeitos achados no caminho

**História e travas** (o robô não via, porque só anda para a frente)
- Shopping e Escola: a trava do crachá tinha sumido. O aviso estava pregado no RH, então ninguém precisava voltar à Secretaria. Agora o RH só tem o bilhete, e o aviso está atrás da porta que o crachá abre.
- Vila, Shopping e Hotel prontos pediam de novo o que ela já tinha gasto.
- Quem saísse de um andar sem a corda, a chave da raia, a lente, a estaca, o carbono ou a chave de casa não descobria onde eles tinham ficado. As 17 situações agora dizem. Na porta de casa sem a chave, a fala dizia que a porta era a errada.

**Regras das criaturas** (só apareceram repetindo a mesma rodada: a ronda é sorteada)
- Jardim: quem era pego acordava a 11 m da Bailarina e era pego de novo na primeira curva. Ela agora recomeça do outro lado, a 65 m, e só caça depois de ter sido vista uma vez.
- Jardim, 4.0.1: a dica manda passar pela Bailarina quando a corda dela acaba, mas a sebe só deixa passar a 1,13 m, ela pega a 1,15 e pegava no mesmo quadro em que acordava. Agora toma 1 s de embalo, com som, antes de enxergar e de pegar.
- Jardim, 4.0.1: o plano diz que ela corre até acabar a corda, e a dica diz que ela para, mas na perseguição a corda nunca se gastava. Agora correr gasta: em no máximo 23 s de corrida ela para onde estiver, por 7 s. As regras das outras dez criaturas foram conferidas contra o código e batem.
- Hotel: a dica diz que quarto fechado protege, mas a rouparia, que é um beco com porta, não protegia. Agora protege.
- Shopping: "baixar portas" dava 2 s de folga; dá 9.

**Movimento, nas duas fitas** (4.0.2; só apareceu repetindo a mesma fuga centenas de vezes)
- Em quina de parede a personagem podia ficar presa com a tecla apertada, sem sair do lugar. São dois defeitos do motor: às vezes ele só acusa o chão, e a velocidade segue inteira com o corpo parado; às vezes toca dois cantos no mesmo quadro e zera a velocidade. O segundo vale para toda esquina feita de duas paredes. Na perseguição do Jardim, 18 de 960 fugas paravam assim, e parar ali é ser pega. Com a correção, 0 de 960.
- A correção está em `player.gd` (`solta_da_quina`) e serve à jogadora e às criaturas. Ela só age quando o corpo andou menos da metade do que daria para deslizar, e nunca contra algo que o motor acabou de tocar. As primeiras versões empurravam a personagem contra borda de degrau e o motor a devolvia: a câmera sacudia até 7,7 mm por quadro. Em 9.351 empurrões contra parede nos doze andares, a final treme em 25, no máximo 2,2 mm por quadro. O motor sozinho treme em 20. É da ordem do balanço da mão.
- Provas: `scenes/test/quina2.tscn` trava 166 de 7.434 vezes sem a correção e 0 com ela; `--robo=quina` encosta a personagem nos dois pontos do Jardim em que ela parou, com 189 presas de 624 na 4.0.1 e 0 agora; `--robo=<andar> --empurra` empurra parede em todos os cantos do andar e reprova se a câmera sacudir (reprovou a primeira correção em 5 andares).
- Hotel: o Atendente enroscava numa esquina e, para se soltar, pulava 10 m de uma vez. Em 64 rodadas com as criaturas ligadas, nenhum enrosco.
- Bailarina, Atendente e Salva-vidas chegavam aonde tinham visto a personagem e marchavam no lugar por até 1,7 s. Agora param e procuram. No Ginásio, os Ausentes também ficam parados quando ela sai da quadra.

**Formato do monitor, nas duas fitas** (4.0.2)
- Até a 4.0.1, os testes de tela em 21:9 e 4:3 não valiam: o jogo voltava a janela para 1280x720 e as fotos saíam todas nesse tamanho. Agora `--qa-fora` trava o tamanho, põe a janela fora da tela e não deixa o mouse de quem usa o computador mudar o resultado.
- Na resolução de verdade apareceram quatro defeitos. Fita 02, em 21:9: as tiras das máquinas cobriam o botão e o rodapé, e a grade de cartões cobria o cartão grande. Fita 01: em 21:9 a transcrição do bilhete caía em cima do papel; em 16:10 e 4:3 o nome do documento ampliado caía no pé da folha.
- A roda do mouse rola o papel com o ponteiro em qualquer lugar da tela, não só em cima do texto.
- Provas: todas as telas da Fita 02 em cinco formatos (16:9, dois 21:9, 16:10 e 4:3), 97 de 97 em cada; 26 fases de tela da Fita 01 em 21:9 e 4:3, com as 264 fotos olhadas em folha de contato.

**Save e volta**
- Ginásio: fechar o jogo durante o placar deixava o placar mudo e a história parada.
- Hotel: ao chegar à cobertura, a troca de piso acendia tudo o que era daquele piso, até o que só devia aparecer depois.
- Senha, terminal e fechadura ficavam mudos depois do primeiro Enter; o aviso de abertura saía preto.

**Só na versão exportada, ou só para quem entra pela tela inicial** (os testes no projeto não viam)
- Quem continuava uma fita salva na Vila ou nas Piscinas via tudo leitoso, com o sol atravessando parede: a névoa nascia antes da primeira sombra.
- O filtro de exportação tirava cinco texturas usadas por modelos nossos, entre elas o sapê do quiosque da Praia.

**Imagem e som**
- 335 modelos entravam brancos; 4.128 faces no mesmo plano piscavam (restam 9, somando 0,7 m²).
- A primeira foto de uma sala travava até 606 ms; agora a pior custa 36.
- A leitora de cartões do Fliperama travava 180 ms no clique; agora o pior quadro do andar custa 17.
- A trilha nunca tocava. A Vila estava quase muda.
- A mochila aparecia como uma folha em branco; objetos afundados no sótão da Vila; relógios e placas longe da parede.
- Cada andar guardava a memória de vídeo do anterior: 3,5 GB caíram para 2,4.

**Testes que acusavam errado** (o jogo estava certo)
- Escada E1: o teste descia pelo alçapão sem puxar o piso de borracha que o cobre. Falhava sempre, 20 em 20 com o código daquela bateria.
- Trilha: o teste usava um cronômetro que, com a máquina cheia, contava 1 s em 0,02 s. Agora soma o tempo do jogo e passa com nove jogos abertos.
- Jardim: o robô perseguido fugia bem e depois dava meia-volta para cima dela. Agora foge até ela desistir. E "encarar a Bailarina" olhava para o norte, não para ela.

- Reabrir no meio de um gesto: o robô fechava a fita dentro do sinal do quadro, e a janela pendente acordava num andar já desmontado. Eram 12 erros de script em 3 de 8 rodadas do Hotel com a máquina cheia; fechando depois do sinal, 0 de 8. No jogo só se sai pela pausa, que não abre com janela aberta.
- Fita 01, história inteira: o robô conferia o aviso antes da foto e apertava depois. Com a máquina cheia, a mira assentava na parede riscada do andar 3, que fica na frente do elevador. Agora confere na hora de apertar.

**Texto**
- Shopping: a fala dizia "trezentos nomes" para uma folha de oito.
- Ginásio: o placar do túnel tapava a palavra QUADRA pintada na parede.
- Uma resposta do site aparecia no livro do Hotel; hoje ele só diz "recusou".
