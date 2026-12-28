# Fita 01 nova · como se constrói um andar

O motor é o da Fita 02: leia antes `docs/fita02/KIT.md` (paredes, portas, luz, lotes, navegação, robô). Aqui está só o que esta fita acrescenta.

## Arquivos
| O quê | Onde |
|---|---|
| Cena e motor | `scenes/fita01.tscn`, `scripts/fita01/fita01_main.gd` (herda `fita02_main.gd`) |
| Andares | `scripts/fita01/andares/<bloco>_<nome>.gd`, `extends Fita01Andar`, registrados em `ANDARES01` |
| Salas e itens | `data/fita01/salas.json`, `data/fita01/itens.json` (gerados por `C:/dm-work/f02/dados_f01.py`) |
| Modelos | `tools/fita01/blender/f01_modelos.py` → `assets/fita01/mod/f01_*.glb` (`bash C:/dm-work/f02/bl01.sh nome,nome`) |
| Impressos | `tools/fita01/texturas.py` → `assets/fita01/tex/` |
| Sons | `tools/fita01/som/gerar_fita01.py` → `assets/fita01/som/` (procura-se primeiro em `fita02/som`, depois aqui, depois em `assets/audio`) |
| Quintal | `scripts/fita01/andares/q_quintal.gd` (cenário) e `tools/fita01/quintal.py` (revelação): `bash C:/dm-work/f02/quintal.sh` |
| Save | `user://dreammaze_fita01t40.json` (`Fita01Save`). Não toca nos outros dois |

## A regra que manda em tudo: o mundo é função do tempo
REVER (R) toca os últimos 20 s no mesmo mundo. Por isso nada que se mexe sozinho pode acumular quadros: escreva a posição em função de `t`
em `mecanismos(t)`. O motor chama com o relógio do agora e, na fita, com o de cada segundo gravado.

## Peças
- `cortejo(id, rota, relogio, o)`: os três passageiros, que só a fita mostra. `rota` = por onde andam; `relogio(t)` = há quantos segundos o
  primeiro saiu (negativo = ninguém). `o`: `vel`, `passo` (s entre um e outro), `para`/`seg`/`encara` (quem para, por quanto tempo e olha a lente).
  Parados: `fica: "parado"` ou `"banco"` (sentado: o ponto é o meio do assento, em cima) com `lugares: [Transform3D × 3]`.
  O último a parar precisa de fundo claro atrás: contra um vão escuro o vulto some.
- `main.fita.viu(id)` avisa que a gravação mostrou um cortejo por 0,7 s; `main.fita.acabou` é a hora de reagir. Quem precisa ver, veja no `acabou`.
- `filmando(ponto, longe, ângulo)`: o ponto está no quadro dele agora, sem parede na frente?
- `sentar(olhos, yaw, inclina)`: preso a um banco, sem colisão. `inclina` desloca a cabeça quando ele olha para trás. `soltar_corpo()` devolve as pernas.
- `a_marca(em, refletor, ao_completar)`, `acender_marca(sim)` e `ver_marca(delta)` no passo de física: o X e o refletor.
- `pedir_tecla("CÂMERA — PEGAR")`: espera a tecla no meio de uma cena.
- `Fita01Ventilador`, `Fita01Cabine.criar(andar, em, yaw, destino, lotação)`: a cabine salva, cobra a cena do quintal e chama `chegou_viagem(cena)`.
- `_emprestar(ap, "aurora", "acena", "como")`: todo boneco tem o mesmo esqueleto; um gesto de um serve em outro.
- `dirigindo = true` durante uma cena: a tecla R, o menu e a mira ficam desligados.

## Passageiros
Teodora = `professora` 0,885 com coque; Ivo = `jerico` 0,965 com fone; Nara = `exp3` 0,915 com mochila. Sempre nesta ordem.
Carlito não tem rosto nem arte: quem atua é a sombra dele (`estatua_3` 0,93, só sombra, câmera na mão). O cânone fala em casaco; não há chapéu.

## Provar
```
bash C:/dm-work/f02/compila.sh
bash C:/dm-work/f02/r01.sh a                          robô do andar (77 passos)
bash C:/dm-work/f02/v01.sh <rótulo> <marcas> <vistas>  fotos do lugar
CENA=scenes/fita01.tscn bash C:/dm-work/f02/seq.sh a <rótulo> _filme_marca 1.0 30 --sem-pressa --marcas=...   cena em quadros, em tempo real
bash C:/dm-work/f02/telas01.sh                        menu, escolha da cena e pausa
bash C:/dm-work/f02/g.sh 260 --headless scenes/test/f01_ida_volta.tscn      área de trabalho → fita → sair → continuar
bash C:/dm-work/f02/qa.sh t40 tomada40                 estados e diálogo na área de trabalho
bash C:/dm-work/f02/g.sh 200 --headless scenes/test/f01_controle.tscn       só com controle, depois só com teclas de verdade
bash C:/dm-work/f02/g.sh 500 --resolution 1920x1080 scenes/fita01.tscn -- --desempenho --saida=<pasta> --andares=a --q=0,3 --voltas=2
```
Sem `--sem-pressa` a cena roda no ritmo do robô e não prova nada sobre tempo. O robô manda a ação pronta: tecla ou botão mal ligado só o
teste de controle pega.

## Armadilhas já pagas
- Cor de textura **multiplica**: madeira escura com tom marrom deu cabine preta. Meça o brilho médio da textura antes de escolher o tom.
- `find_child("andar_2*")` acha `andar_28`. Use `Fita01Andar.parte(raiz, nome)`, que tenta o nome exato primeiro.
- Fita no chão some de longe e disputa com o que já está pintado: `a_marca(..., remendo)` põe um recapeado por baixo.
- Sentado, `player.cinematic` fica ligado e o motor da Fita 02 ignora o menu: quem abre é `fita01_main._unhandled_input`.
- Textura usada só por modelo da Fita 01 precisa ser vista por `tools/fita02/limpa_export.py`, senão fica fora do executável.
- Vão sem porta: 1,6 m ou mais, ou a malha de navegação não passa.
