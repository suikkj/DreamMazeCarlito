# Direção de áudio — Capítulo 1

> **OBSOLETO (v1) — ver `AUDIO-TRILHA-v2.md`.** Este arquivo dizia “não usamos samples desses jogos”; o usuário autorizou uso privado, e a v2 define a trilha original + foley opcional. Mantido como referência histórica.

## Referências de escuta (sem copiar assets)

- **IMSCARED** — silêncio como ameaça, interface de fita/CRT e sons secos que
  parecem vir de dentro do computador.
- **Phasmophobia** — foley de passos e objetos com espaço real; a criatura é
  ouvida antes de ser vista.
- **Resident Evil Requiem** — foley pesado, portas e madeira com corpo.
- **Control** — drone brutalista, ar-condicionado e metal distante.
- **The Room Two** — objetos táteis, cliques e dobradiças pequenas.

A regra é sempre a mesma: o som deve dizer onde o jogador está e o que está
fora do campo de visão. Não usamos samples desses jogos; a inspiração é de
ritmo, camadas e mixagem.

## Camadas do jogo

| Barramento | Conteúdo |
|---|---|
| `Master` | mix final e duck de pausa |
| `Music` → `MusicDuck` | trilha adaptativa |
| `SFX` | portas, cofre, terminal, papel, câmera |
| `Voice` | sussurro da Voz Misteriosa |
| `Creature` | respiração/passos da criatura |
| `Ambience` | corredor, ar-condicionado, metal |
| `UI` | hover, clique, fita |

## Foley

- **Passos de concreto** (`step_concrete_1..8`): ataque de calcanhar, corpo
  ressonante em 70–90 Hz, grão de brita em 2,4–8,5 kHz e reflexo curto de
  corredor.
- **Passos de madeira** (`step_wood_1..6`): a madeira cede, estala e só depois
  o peso cai.
- **Respiração** (`breath.wav`): ciclo de 10 s, inalação em 520–2.600 Hz,
  exalação em 180–1.200 Hz; o volume sobe com ruído e corrida.
- **Câmera** (`camera_on.wav`): clique, motor de fita e auto-foco.
- **Portas** (`door_creak`, `door_locked`), **cofre** (`safe_open`), **papel**
  (`map_paper`) e **terminal** (`switch`).

## Trilha

O motivo do capítulo é uma queda de terça menor (D–F–E–C) que nunca resolve.
Cada faixa usa o mesmo motivo em uma densidade diferente:

- `music_menu` — cordas graves, piano de feltro e fita, 78 s;
- `music_explore` — drone, respiração do prédio e passos distantes, 92 s;
- `music_office` — zumbido de lâmpada, relógio e rádio abafado, 80 s;
- `music_safe` — sala abafada, piano escasso e cordas, 68 s;
- `music_tension` — pulso cardíaco e cluster dissonante, 58 s;
- `music_chase` — 146 BPM, bumbo seco, baixo distorcido e cordas sem
  resolução, 52 s.

Os loops têm 52–92 s, micro-fades nas bordas e são crossfaded por dois players
no autoload `Music`, para a faixa antiga não ser cortada. A mixagem de
referência fica em **−15 dB** para a música, deixando o foley e a respiração à
frente.

## Geradores

```bash
python3.12 tools/gen_chapter1_audio.py
python3.12 tools/gen_chapter1_music_v2.py
```

Tudo é procedural, reproduzível e sem samples de terceiros. Para regerar todos
os assets antigos também: `tools/gen_audio.py` e `tools/gen_music.py`.
