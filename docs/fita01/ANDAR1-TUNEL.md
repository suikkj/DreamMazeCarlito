# Fita 01 nova · Andar 1: Túnel viário (bloco `a` do fluxograma v2, visor 0)

Fonte: `C:/dm-work/f01/fluxograma-v2/FITA01-FLUXOGRAMA.md`. "Andar 1" = o primeiro andar da fita, onde ela começa.
Código em `scripts/fita01/`, dados em `data/fita01/`, modelos em `assets/fita01/`, geradores em `tools/fita01/`.
O motor é o da Fita 02 (`Fita02Andar`, `fita02_main.gd`) por herança. A Fita 01 antiga continua intacta na área de trabalho
até a nova estar completa; a nova abre pelo arquivo TOMADA_40, na pasta Fitas.

## O que o jogador aprende aqui
1. Pegar a câmera: tudo o que se vê é o que ela grava. O relógio dela nunca sai de 20:51.
2. REVER (R): os últimos vinte segundos. A fita mostra quem o olho não viu.
3. Ficar na marca: parado no X, olhando para a luz, até a fala acabar.
4. Gravar por cima: toda viagem de elevador apaga uma cena do quintal.

## Planta (metros). Frente da van = −Z, direita = +X, chão y = 0
O túnel é um anel de 320 m (32 módulos de 10 m; módulo k ocupa z de 10k−5 a 10k+5). Quem anda 320 m chega na própria van, por trás.
Emenda invisível em z = +85 ≡ −235. Depois dela há cópias só visuais (módulos 9..21 e −24..−36; van em −320; marca em +160).

| Lugar | Onde |
|---|---|
| Pista (a2) | x −7..7, altura 7, um lance de 10 m por módulo |
| Van (a1) | centro em z = 0, 6 × 2,2 × 2; traseira em z = +3 |
| Freadas | z = +4 a +34: começam no meio do asfalto, sem nada antes |
| Retorno + grade (a6) | parede esquerda, módulo −3 (z −34..−26), a 45° até o outro tubo |
| Outro tubo (a6) | centro x = −32, z −50..−230: 39 vans em duas filas viradas para +Z, a última vaga vazia |
| Nicho do SOS (a3) | parede direita, módulo −6: x 7..12, z −63..−57 |
| Galeria (a4) | x 13..37, z −64..−4: seis fileiras de 10 m, três colunas de 8 m |
| Controle (a5) | x 13..27, z +2..12; corredor até a porta da pista em z = +10 (só abre por dentro) |
| Marca (a8) | X em z = −160; refletor em −172 (atrás dele); comporta em −145 (desce com a energia) |
| Refúgio (a7) | porta corta-fogo na rocha, módulo −15 (z −150): x 8..16, z −153..−147; cabine em x 16,2..18,3 |

Galeria: salões abertos nas fileiras 0, 2 e 4, cada um com três ventiladores lado a lado; celas fechadas nas fileiras 1, 3 e 5.
Certo: coluna 2, depois 0, depois 1. A cela errada não tem saída. A fita mostra por onde os três passaram.

## Ordem
Van → pista → SOS (rever) → galeria (fusível) → controle (energia) → sai atrás da van → as lâmpadas acendem para +Z → emenda →
marca (fala) → refúgio → cabine (escolhe a cena) → visor 2.

## Marcas do save
`camera`, `sos_ouviu`, `rever` (viu os três), `galeria_1..3` (viu a fita de cada salão), `fusivel`, `fusivel_posto`, `energia`,
`fala_a`, `volta_tunel` (o fim da fita abre a grade), `fita_39`. Cenas apagadas em `quintal`.

## Falas fixas (não mudar)
- Voz: "Tomada quarenta."
- Carlito na marca: "Confiem em mim, gente. Hoje vai dar tudo certo."
- Adesivo: "Expedição Camaleão. 3 passageiros e 1 guia. Dirija olhando para a frente."
- Etiqueta: "QUINTAL. 135 min. Não gravar por cima."
- Placa: "Em caso de emergência, permaneça no veículo. Em caso de permanência, aguarde."
- Cabine: "LOTAÇÃO: 3 PASSAGEIROS", visor 3.

O rosto do Carlito não aparece: não há arte dele. Na marca, quem atua é a sombra.

## Construído (27/12/2026)
- **Abertura:** preto com motor e rádio; a câmera no colo, tombada; ele a pega (E), olha o retrovisor, vira para trás e vê os cintos fechados sobre
  bancos vazios. O retrovisor é um espelho de verdade: na fita, mostra os três.
- **Pista:** a lâmpada por onde ele passou se apaga quando ele se afasta 21 m e só volta a 125 m. Os faróis da fila se apagam quando ele chama.
- **SOS:** telefone sem fio que toca a 48 m; a Central pede para filmar por cinco segundos. Vinte segundos sem rever e a chance passa: filma de novo.
- **Galeria:** três salões, nove ventiladores (ciclo de 16,5 s, vão de 1,36 m, passa agachado; quem está no duto segura as pás). Numa cela errada há
  39 riscos; noutra, fitas com o filme puxado; noutra, um X arrancado. Tirar o fusível mata os ventiladores e deixa a galeria no vermelho.
- **Controle:** doze telas com a van filmada pelo próprio jogo (48 quadros). A de hoje é sorteada por fita e guardada no save. Ao marcar a certa,
  as doze vans entram juntas, e o freio soa aqui fora.
- **Marca:** a voz, a mão que vira a câmera, a sombra dele na comporta, as três que chegam e viram o rosto, e a sombra que acena sozinha.
- **Cabine:** só o botão 2 acende. A câmera pede fita: ele escolhe uma das quinze cenas, com imagem, e confirma. Depois da viagem o visor volta a 3.
- **Fim do trecho:** letreiro do andar 2 e volta à área de trabalho, com o arquivo marcado "parou aqui".
- **Pontos de volta:** pista, nicho, cada salão, ao lado do fusível, controle, marca, refúgio, cabine.
