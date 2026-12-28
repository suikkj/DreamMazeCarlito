# Fita 01 nova · o que falta

| Andar | Bloco | Estado |
|---|---|---|
| 0 Túnel viário | a | jogável do começo à viagem; robô 77/0, controle e teclado 31/0 |
| 2 Aeroporto de madrugada | b | por fazer |
| 5 Metrô | c | por fazer |
| 8 Escritório sem fim | d | por fazer |
| 14 Cemitério vertical | e | por fazer |
| 17 Estúdio de televisão | f | por fazer |
| 20 Museu de cera | g | por fazer (usa o cenário do quintal) |
| 23 Zoológico fechado | h | por fazer |
| 28 Fórum | i | por fazer |
| 31 Transatlântico em doca seca | j | por fazer |
| 40 Pista de provas | k | por fazer |
| 44 Mina de sal | l | por fazer |
| 48 Guarda-móveis | m | por fazer (usa o cenário do quintal) |
| 51 O Teatro | n | por fazer |

## Presos ao fim da fita, no Túnel
- Abrir a grade (`volta_tunel`) e a câmera da tomada 39 já existem no código; falta quem os dispare.
- A fila das 39 vans está montada, mas só se vê com a grade aberta: precisa de luz própria quando a volta existir.

## Depende do autor
- Nomes e jeito dos três passageiros (Teodora, Ivo, Nara), a causa do acidente e os dois finais seguem como propostas do fluxograma v2.
- Não há arte do rosto do Carlito. Enquanto não houver, ele só aparece como sombra.

## Provas da 4.1.0 (27/12/2026, no executável exportado)
| O quê | Resultado |
|---|---|
| Tomada 40: robô do andar, da abertura à cena apagada | 77 passos, 0 falhas |
| Tomada 40: só controle, depois só teclas de verdade | 31, 0 falhas |
| Tomada 40: área de trabalho, fita, sair, continuar | 0 falhas |
| Tomada 40: 31 vistas do executável contra as do projeto | iguais; só muda o ângulo das pás |
| Tomada 40: 1080p, 31 vistas, qualidade mínima e máxima | 2,8 ms na vista mais pesada |
| Tomada 40: cinco cargas seguidas, qualidade fixa | memória de vídeo parada em 448 MB, sem vazamento |
| Fita 02: partida inteira (criaturas desligadas), escadas, revisita, faltas, minijogos | 1.135, 123, 67, 34 e 47, 0 falhas |
| Fita 02: Shopping com as criaturas ligadas | 250, 0 falhas, 3 capturas: uma na porta da loja e duas com o robô andando contra a grade depois de voltar |
| Fita 02: os outros nove andares com criatura, todas ligadas | 815, 0 falhas, 0 capturas (o robô joga pela regra de cada uma) |
| Fita 02: manequins, três sementes | 3 × 14, 0 falhas; quem volta parado e sem olhar tem 5,3 s (esta última medida é do projeto) |
| Fita 02: corda da Bailarina, quina de parede, trilha | 10, 2 e 38, 0 falhas |
| Fita 02: ponta a ponta com mouse e teclado; só com controle | 47 e 60, 0 falhas |
| Fita 01 antiga: história, partida automática, finais, volta à mesa | 94, 76, 14, 3 e 9, 0 falhas |

## Não provado
- Os 16 sons novos foram medidos (volume, duração, emenda), não ouvidos por uma pessoa.
- Medo, ritmo e dificuldade: robô não julga.
