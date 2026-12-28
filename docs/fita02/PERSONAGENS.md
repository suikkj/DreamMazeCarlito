# Personagens da Fita 02

22 personagens e 10 manequins de vitrine, todos do mesmo gerador: `tools/fita02/bonecos/`. Low poly com textura pintada, um atlas de 2048 px por personagem (1024 nos manequins).

A regra que separa este gerador do antigo: **a roupa é o corpo**. Cada peça nasce na medida da pessoa. Não existe corpo escondido embaixo, então nada fura nem fica solto quando ela se mexe.

## Quem é quem

| Modelo | Quem | O que não pode perder |
|---|---|---|
| `cri_oribela` | Oribela Narciso, 1,68 m | Vem de `M&M Artes/Oribela.png`: cabelo preto ondulado com franja em gancho, orelha pontuda, sombra vermelha nos olhos, camisa cinza de manga bufante, colete preto, laço vermelho. Da cintura para baixo, a skin do vídeo: faixa clara, calça preta, botas douradas |
| `cri_eris` | Eris Fortuna | Cabelo vinho sobre um olho, olho azul-gelo, casaco preto-azulado com prata |
| `cri_aurora` | Aurora, a mãe | Cabelo preso, vestido florido, avental, a mesma orelha da filha |
| `cri_jerico`, `cri_sunny`, `cri_exp3`, `cri_exp4` | Jericó, Sunny, Dottir, Kevin | Barba e jaqueta · chapéu, sardas e corda · tranças e óculos · cicatriz e gola de pele. Os cinco da expedição usam botas douradas |
| `cri_magrelo` | Pátio | Sem olhos, boca aberta, caixinha de som no peito |
| `cri_salvavidas` | Piscinas | Touca, óculos de natação, bandoleira, boia |
| `cri_mascote` | Fliperama | Fantasia vazia de coelho médico, boca costurada, olho oco, uma orelha dobrada |
| `cri_professora`, `cri_aluno_1..5` | Escola | Óculos brancos, coque com lápis · Bento, Clara, Helena, Damião, Ícaro |
| `cri_rasurado`, `cri_rasurado_nome` | Shopping | O mesmo homem com o rosto riscado e com o rosto de volta |
| `cri_faroleiro` | Praia | Capa amarela, barba branca, lampião na mão esquerda |
| `cri_atendente`, `cri_manequim` | Hotel | Casaca vinho, sorriso, telefone preso à orelha · gesso articulado |
| `cri_bailarina` | Jardim | Porcelana rachada, corpete, coroa, chave de corda |
| `f02_uni_*`, `f02_maneq_1..4` | Vitrines | O uniforme de cada cargo, igual ao da criatura; o terno do Rasurado precisa ser idêntico ao dos manequins em volta dele |

## Conferir no jogo

- `--gente`: corpo e rosto de cada personagem do andar, com a luz da cena.
- `--bote`: a captura de cada monstro, quadro a quadro. No Fliperama, `--bote=vidro` testa o Mascote pegando ela sentada na máquina.

```
Godot --path . scenes/fita02.tscn -- --vistas=e --saida=C:/pasta --gente
```

## Pintar por cima, no Photoshop

1. Abra `assets/fita02/tex/bon_<nome>.jpg`. É o atlas inteiro, com luz e sombra já pintadas.
2. Salve a sua versão em `tools/fita02/bonecos/pintadas/bon_<nome>.png`.
3. Gere o personagem de novo. O gerador usa a sua pintura no lugar da dele.

O desenho do atlas só muda se a receita do personagem mudar. Se mexer na forma, confira a pintura.

## Mexer na forma

- Receitas: `oribela.py`, `elenco_gente.py`, `elenco_monstros.py`, `elenco_turma.py`, `elenco_mascote.py`, `elenco_vitrine.py`.
- Peças comuns: `rosto.py`, `cabelo.py`, `roupa.py`, `vestir.py`. Poses: `poses.py`. Medidas do corpo: `medidas.py`.

```
python gente.py oribela --ver          # prévia, sem abrir o Blender
python gente.py oribela                # malha e atlas
blender -b --factory-startup --python tools/fita02/bonecos/monta.py -- oribela     # assets/fita02/mod/cri_oribela.glb
```

Depois, reimporte no Godot. O Python precisa de numpy, scipy, pillow e numba.

## O que usa a imagem deles

Se um personagem mudar, refaça os retratos (`tools/fita02/blender/retrato.py`) e estas artes:

- `gerar_arte_shopping2.py func caixas`: parede do funcionário do mês e caixas da Coleção Andares
- `gerar_arte_escola.py sombras turma funcionarios`: foto da 7B, quadro da Professora, sombras
- `gerar_arte_fliperama.py`: cartaz da fachada
- `gerar_foto_cinco.py`: a foto dos cinco no quarto dela
- `gerar_molde.py`: o vão dentro da Crisálida, que tem o contorno da Oribela
