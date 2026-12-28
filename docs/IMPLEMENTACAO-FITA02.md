# Fita 02: como foi construída

Escrito em 23/12/2026 como plano; reescrito em 26/12/2026 para descrever o que existe. História e salas: `PLANO-FITA02-ORIBELA-v4-2026-12-23.md`. Provas de cada item: `fita02/FALTA.md`. Manual de quem escreve andar: `fita02/KIT.md`. Personagens: `fita02/PERSONAGENS.md`.

## 1. Estrutura

| Decisão | Como ficou |
|---|---|
| **Cena própria**, fora dos arquivos gigantes da Fita 01 | `scenes/fita02.tscn` e `scripts/fita02/fita02_main.gd` |
| **Reusa** jogador, HUD, áudio, opções, controle e filtro de fita | Os mesmos arquivos da Fita 01 |
| **Save separado** | `user://dreammaze_fita02.json` e fotos em `user://fita02_fotos/`. O save da Fita 01 nunca é aberto |
| **Um arquivo por andar** | `scripts/fita02/andares/a_patio.gd` até `l_campo.gd` |
| **Andar inteiro montado de uma vez** | Por código, durante a escada. O andar anterior sai da memória com tudo o que carregou |
| **Peças de montar** | `scripts/fita02/andar.gd`: piso, parede com vão, teto, porta, escada, luz, espelho, vegetação, zona de som |
| **Salas, travas e mapa de uma fonte só** | `tools/fita02/fluxo.py` gera `data/fita02/salas.json` e o fluxograma. O jogo lê do arquivo o mapa do caderno, as escadas, o que cada uma exige e as pistas; a geometria mora no arquivo do andar |

`salas.json` não leva as descrições nem os fios da história: eles contam as soluções e ficam só no fluxograma, fora da versão exportada.

### Como ficou leve

- Objeto repetido vira um desenho só (poltronas, mesas, manequins, flores, capim).
- Detalhe pequeno some de longe; sombra só nas luzes que precisam.
- Criatura com malha de navegação por andar.
- Faces no mesmo plano são separadas por menos de 1 mm, para não piscar (`_desempate` e `data/fita02/camadas.json`).

## 2. Sistemas

| Sistema | Onde | Como foi provado |
|---|---|---|
| Troca de andar e escadas | `fita02_main.gd` | O robô percorre as 14 nos dois sentidos |
| Câmera, flash e marca | `foto.gd` | A cópia mostra a camada que o olho não vê; 10 fotos no álbum |
| Caderno: mochila, álbum, diário, mapa | `caderno.gd` | Aberto e clicado com mouse e teclado em três formatos de tela |
| Janelas dos enigmas | `janelas.gd`, `janela_*.gd`, `esfrega.gd`, `carta.gd` | Resolvidas com mouse e teclado, com erro e acerto |
| Criaturas | `ameaca.gd` e o arquivo do andar | O robô joga com elas ligadas seguindo a regra de cada uma; outro teste quebra a regra e confere a captura |
| Save | `save.gd` | O robô fecha e reabre o jogo a cada mudança, no fim e no meio dos gestos |
| Minijogos | `minijogos/`, `gabinete.gd` | §3 |
| Controle | `scripts/controle.gd` | Um teste joga só com o controle, do título às janelas |
| Trilha | `trilha.gd` | O normal é o silêncio do lugar. A música entra na chegada, no perigo, na perseguição e nos finais; um teste confere cada entrada e saída, e o volume foi medido na mistura gravada |
| Fotossensibilidade | `main.calmo` | Clarões medidos quadro a quadro: nada passa de três por segundo |
| Aviso antes da fita | `janelas.gd` | Aparece na primeira vez, com o CVV 188 |

## 3. Os seis minijogos

Todos seguem `minijogos/base.gd` e rodam numa tela de baixa resolução aplicada no vidro do gabinete 3D. O mundo continua andando em volta.

| Jogo | Gabinete do pacote | O que tem |
|---|---|---|
| Comilão | `arc_cab_cryptcrawler` | Fases com labirintos próprios, 4 enfermeiros com hábitos diferentes, pastilha que inverte a caça |
| Passo Certo | `arc_cab_stepfever` | 3 músicas; a terceira é a canção de ninar |
| Rota 13 | `arc_cab_turbohighway` | 3 voltas com trânsito; a casa laranja fica mais perto a cada uma |
| Invasão | `arc_cab_starlancer` | 6 ondas, a última contra uma bota de ouro; um de cada grupo de cinco foge |
| Encaixe | `arc_cab_stackfall` | 7 peças, 10 níveis; na última as peças são as lascas da Praia |
| Quebra-Céu | `arc_cab_brickblaster` | 5 telas, 3 bônus; no fim o céu se rasga e aparece o campo |

Em cada um foi provado: dá para ganhar, dá para perder, sair no meio funciona, o recorde sobrevive ao save e a meta da história cai depois de 3 derrotas. **Se é divertido, só você jogando pode dizer.**

Os gabinetes e os objetos do PSX Labs podem ser usados no jogo, mas os arquivos soltos não podem ser redistribuídos: ficam fora de qualquer repositório público.

## 4. Testes

Tudo roda com `APPDATA` isolado, para nunca tocar no save de verdade.

| O que testa | Opção depois de `scenes/fita02.tscn --` |
|---|---|
| Joga um andar inteiro com as próprias pernas | `--robo=<a a l>`, `--robo=tudo`, `--robo=escadas` |
| O mesmo com as criaturas ligadas | `--com-ameacas`; quebrando a regra: `--quebra` |
| Fecha e reabre a cada mudança | `--recarrega=fim` ou `--recarrega=meio` |
| Volta a cada andar com a fita já jogada: nada pede o que já foi feito nem dá o mesmo objeto de novo | `--robo=revisita --save=<save de uma partida inteira>` |
| Chega a cada trava sem o objeto que ficou para trás: o objetivo diz onde buscar | `--robo=faltas --save=<o mesmo save>` |
| A Bailarina acorda com a personagem ao lado (quem corre escapa, quem fica é pega, mas não na hora), e a corda dela acaba na perseguição | `--robo=corda` |
| Tempo de cada quadro enquanto joga | `--ritmo` (com janela) |
| Fotografa as vistas do andar | `--vistas=<andar> --saida=<pasta>` |
| Abre e usa cada janela | `--telas --saida=<pasta> --qa-fora` (sem `--qa-fora` o jogo ignora o `--resolution`) |
| Cada opção muda mesmo alguma coisa | `--opcoes --saida=<pasta>` |
| Clarões por segundo | `--clarao [--calmo] --saida=<pasta>` |
| Peso de cada vista e memória; com `--foto`, o tranco de cada foto | `--desempenho [--foto]` |
| A trilha entra e sai na hora certa | `--trilha` |
| Nada enterrado, flutuando ou cartaz longe da parede | `--assento --escondidos` (com janela) |

Cenas de teste à parte: `scenes/test/fita02_ponta.tscn` (título, senha, aviso, pausa, volta e os dois finais), `fita02_controle.tscn`, `fita02_minijogos_teste.tscn`, `fita02_jogos_a.tscn`, `fita02_comilao_teste.tscn`.

A Fita 01 tem a bateria dela (129 fases em `scripts/qa_playtest.gd` e `scripts/qa/`), repetida depois de cada mudança em arquivo compartilhado. `tools/static_checks.py` acusa texto proibido, resposta do site, nota do diário em terceira pessoa e exigência do fluxograma que o código do andar não cobra.

### Na versão exportada

O executável recusa abrir cena pela linha de comando. Os testes entram pela tela inicial:

`DreamMaze.exe -- --qa-cena=res://scenes/fita02.tscn --robo=tudo` (ou uma cena de `scenes/test/`)

Antes de entregar, rodar no próprio executável os robôs, `--vistas` nos doze andares e a cena `fita02_ponta`, e comparar as fotos com as do projeto. Foi assim que apareceram duas coisas que nenhum teste no projeto via: cinco texturas que o filtro de exportação deixava de fora e a névoa da Vila e das Piscinas, leitosa só para quem entrava pela tela inicial.

## 5. Números medidos

Em 26/12/2026, com o código final, em 1920 × 1080, qualidade ALTA, numa RX 9070 XT.

| Andar | Vistas | Quadro mediano | Pior vista | Monta em | Memória de vídeo |
|---|---|---|---|---|---|
| 11 Pátio | 34 | 1,5 ms | 2,0 ms | 1,2 s | 1,4 GB |
| 1 Vila | 36 | 3,2 ms | 6,1 ms | 2,5 s | 1,3 GB |
| 4 Piscinas | 39 | 1,8 ms | 2,2 ms | 1,3 s | 1,9 GB |
| 3 Fliperama | 33 | 1,6 ms | 5,0 ms | 3,9 s | 1,6 GB |
| 7 Escola | 39 | 1,8 ms | 4,3 ms | 3,8 s | 1,4 GB |
| 6 Shopping | 30 | 1,7 ms | 3,5 ms | 4,2 s | 2,4 GB |
| 10 Praia | 35 | 2,6 ms | 4,0 ms | 2,6 s | 1,2 GB |
| 9 Hotel | 45 | 1,6 ms | 2,7 ms | 3,4 s | 2,2 GB |
| 13 Conjunto | 33 | 3,1 ms | 4,6 ms | 2,7 s | 1,5 GB |
| 12 Ginásio | 30 | 2,6 ms | 3,3 ms | 2,1 s | 1,3 GB |
| 11 Jardim | 31 | 1,7 ms | 2,4 ms | 2,0 s | 1,3 GB |
| Campo | 13 | 1,9 ms | 2,4 ms | 0,9 s | 1,1 GB |

- 60 quadros por segundo pedem 16,7 ms: a pior vista da fita usa 6,1.
- **Memória:** quatro voltas pelos doze andares. Da segunda em diante o vídeo fica igual e a memória comum sobe de 1 a 2 MB por volta inteira. Não acumula.
- **Foto:** a pior custa 35 ms (Shopping, maquete). Antes da correção de 26/12 a primeira foto de uma sala chegava a 606 ms.
- **Jogando:** o robô atravessou os doze andares com a janela aberta, 567 mil quadros. 99 de cada 100 ficaram abaixo de 7,6 ms no pior andar; 128 passaram de 16,7 ms e 15 passaram de 33. O pior foi de 77 ms, no instante em que o livro do Jardim abre, com a personagem parada.

## 6. Limites conhecidos

- **Só foi medido numa placa forte.** Em placa fraca, começar pela qualidade BAIXA; o Shopping pede 2,4 GB de vídeo na ALTA.
- **O controle foi provado com eventos simulados,** não com um controle físico na mão.
- **Medo e diversão** não se medem: isso é com quem joga.
- A Praia não tem malha de navegação. O Faroleiro segue trilha própria, e criatura nova ali precisaria de uma.

## 7. O pacote para Windows

Versão 4.0.2: `build/DreamMaze.exe` (2,4 GB) e `build/installer/DreamMaze_Setup.exe` (1,5 GB), os dois assinados com carimbo de tempo. A versão 3.2 tinha 1 GB; o que cresceu foram os modelos e as texturas dos doze lugares.

O número da versão fica em três arquivos: `README.md`, `installer/dreammaze.iss` e `export_presets.cfg` (é o que o Windows mostra nas propriedades do jogo).

`tools/fita02/limpa_export.py` reescreve o filtro de exportação: fica de fora o modelo, a textura e o pacote baixado que nenhum script, cena ou dado do jogo cita, nem montando o nome por partes, nem pelo nome do material dos nossos modelos. Na dúvida, o arquivo fica dentro. Rodar de novo antes de cada exportação, porque um andar pode ter passado a usar algo que estava fora. Depois, `tools/build_instalador.sh`.

## 8. Regras de trabalho

- Mudou sala, trava, escada ou pista: mexer em `tools/fita02/fluxo.py` e rodar o script. Ele recusa mapa com sala sem saída ou trava sem chave.
- Andar mudado só vale com o robô em `falhas=0` e a captura vista.
- O texto da carta e o diário do Setor 05 são do autor: não reescrever.
- Mudança em arquivo compartilhado (`player.gd`, HUD, áudio, opções) pede a bateria da Fita 01 de novo.
