# DreamMaze — Capítulo 1: Carlito Pascoal

## Abertura

Tela preta. Sem HUD, sem VHS, sem câmera. Uma voz e os pensamentos de Carlito
aparecem no centro, com o texto da voz em vermelho e os pensamentos em itálico.

> **VOZ MISTERIOSA:** Não olhe. Prossiga.
>
> **CARLITO:** *Eu vou morrer. Que merda. Qual é o ponto de me deixar vivo por
> todo esse tempo se eu vou morrer?*
>
> ...
>
> **CARLITO:** *Tem alguém atrás de mim.*
>
> **VOZ MISTERIOSA:** Não há nada atrás de você. Prossiga.
>
> **CARLITO:** *Merda.... Eu vou morrer.*
>
> ...
>
> **VOZ MISTERIOSA:** Obrigado pelo seu trabalho, Carlito.

`ESPAÇO` (ou clique) pula a abertura. O jogador acorda no chão de um corredor
institucional, a câmera sobe até a altura dos olhos, ele levanta o camcorder e o
visor VHS liga. A partir daí o HUD de gravação e a visão noturna ficam
disponíveis.

## Fluxo do capítulo

1. **Corredor** — o jogador começa sem mapa. O objetivo no HUD é seguir o
   corredor e encontrar o mapa.
2. **Mapa na parede** — no fim do corredor há uma planta física em um quadro.
   `[E] RETIRAR MAPA` adiciona o item `mapa`.
3. **Mapa** — `M` abre a planta. Ela mostra **somente o Escritório (D01)** e a
   rota de volta. As outras portas continuam ocultas.
4. **Escritório** — a porta fica na parede esquerda, no meio do corredor, com
   placa verde iluminada. Entrar abre a sala segura, com o cofre que entrega a
   chave do Arquivo.
5. **Saída do Escritório** — depois da sala, a fita continua no labirinto
   principal. A planta completa só é revelada depois que o Escritório é
   alcançado.

## Câmera

- **Sem lanterna**: `F` liga a visão noturna (IR) e consome bateria.
- Movimento de câmera na mão: balanço lateral, respiração, inclinação ao
  andar/correr, amortecimento do mouse e FOV que abre levemente na corrida.
- A abertura não tem efeito VHS; o shake, o HUD e a distorção entram somente
  quando o camcorder é levantado.
- Sem a câmera ligada, o jogador não pode acessar o mapa.

## Flags de teste

```bash
# abertura completa, a partir do menu (nova gravação)
... --path <projeto> -- --chapter

# abertura pulada; vai direto para o corredor com a câmera ligada
... --path <projeto> -- --chapter --skip-intro

# valida o fluxo inteiro do capítulo e encerra
... --path <projeto> -- --flow-chapter --skip-intro

# olha para o mapa / para a porta do escritório
... --path <projeto> -- --chapter --skip-intro --lookmap
... --path <projeto> -- --chapter --skip-intro --lookoffice

# abre o mapa do capítulo depois de pegar o item
... --path <projeto> -- --chapter --skip-intro --prologue-map
```

## Arquivos

- `scripts/chapter_intro.gd` — tela preta, voz, pensamentos e skip.
- `scripts/prologue_corridor.gd` — corredor, mapa físico, porta do Escritório.
- `ui/map/prologue_map.gd` — planta que mostra só o Escritório.
- `scripts/player.gd` — despertar, camcorder, câmera na mão, passos.
- `assets/audio/music_office.wav` — ambiente próprio do Escritório, gerado por
  `tools/gen_chapter1_music_v2.py` (zumbido de lâmpada, relógio e prédio).
- `tools/gen_chapter1_music_v2.py` — gerador das seis faixas; crossfade real no
  `AudioDirector`, loop com micro-fades e motivo D–F–E–C.
- `scripts/main.gd` — modos `prologue`, transição para `room` e depois `maze`.
- `assets/textures/map_board.png` — arte física da planta.
- `assets/audio/` — foley e trilha procedural do capítulo.
