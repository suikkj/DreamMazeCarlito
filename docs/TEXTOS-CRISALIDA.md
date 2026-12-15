# Crisálida — o que está escrito quando o jogador interage

Fonte: `scripts/asfitas_main.gd` (`start_final()`, `_on_ending_choice()`,
`chrysalis_choice()`, `_show_ending()`) e `scripts/asfitas/world_builder.gd`
(`interact("chrysalis", ...)`).

## 1. Prompt na crisálida

    [E] para interagir — ENCARAR A CRISÁLIDA

## 2. Tela de escolha (título e corpo)

**Título:** A CRISÁLIDA

**Corpo:**

    O rosto do “Ele” é o seu, mais velho, com os olhos fechados.

    “Você chegou. Eu sabia.”
    “A porta não abre para quem entra. A porta abre para quem fica.”
    “Você pode olhar. Ou pode fechar os olhos. Os dois funcionam. Um dói menos.”

    A forma alegre espera dentro da crisálida.

**Opções:**

1. FECHAR OS OLHOS E ACEITAR A FORMA ALEGRE
2. FILMAR O “ELE” DE FRENTE

## 3. Fim — opção 1: FECHAR OS OLHOS E ACEITAR A FORMA ALEGRE

**Título:** FINAL — PIEDADE

**Corpo:**

    Você fecha os olhos e deixa a forma alegre voltar.

    O Carlito sorri. A crisálida se fecha. A última imagem é ele rindo, como antes, enquanto o “Ele” veste o corpo frio.

    A Voz é gentil: “Obrigado pelo seu trabalho, Carlito. Nos vemos em sua crisálida.”

## 4. Fim — opção 2: FILMAR O “ELE” DE FRENTE

**Título:** FINAL — RESISTIR

**Corpo:**

    Você levanta a câmera e filma o rosto dele de frente.

    A forma alegre grita. O Carlito frio diz: “Eu não sou mais ele.”

    A crisálida se abre. A fita queima. A tela vai a estática.

    A Voz falha: “Obrigado pelo seu trabalho, Carlito. Nos vemos em sua crisálida.”

    A câmera cai. Uma mão a pega. “Agora eu vou falar.”

## 5. Rodapé das duas telas de fim

    FITA 01  ·  FIM DO ARQUIVO

## 6. Caminho até a Crisálida (paredes e avisos)

- Parede secreta no Quarto? — prompt: `ATRAVESSAR A PAREDE` (interação `secret_wall` → `enter_chrysalis()`).
  - Sem `memory_done`: `A parede ainda está fechada. A bancada espera uma resposta.`
  - Com `memory_done`: `A parede se abre. O corredor de metal e ouro espera.`
- Qualquer escolha no diálogo grava `tape01_done` e `tape02_unlocked`, e volta ao desktop com a Fita 02 liberada.
