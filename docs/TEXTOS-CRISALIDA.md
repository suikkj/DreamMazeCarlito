# Crisálida — o que está escrito quando o jogador interage

Fonte: `scripts/asfitas_main.gd` (`start_final()`, `_on_ending_choice()`,
`chrysalis_choice()`, `_show_ending()`) e `scripts/asfitas/world_builder.gd`
(`interact("chrysalis", ...)`).

## 1. Prompt na crisálida

    [E] para interagir — ENCARAR A CRISÁLIDA

## 2. Tela de escolha (título e corpo)

**Título:** A CRISÁLIDA

**Corpo:**

    Você se depara com algo que não consegue explicar. Um caixão preto, sem marcas, sem nomes. Algo é forçado em você, como se pedisse para você fazer uma escolha. Você entende, como um pensamento intrusivo, o que aquilo significa. Esse é o fim da Jornada de um sacrificante. Todos eles, eventualmente, passam pela crisálida. No momento em que você entende isso, palavras surgem do caixão. 3 Placas. Uma com um nome.

    Carlito

    Oribela

    Kali

    3 Sacrificantes. A sua mente conecta com eles, involuntariamente. Você possui conhecimento sobre eles. E eles, sobre você.

    O que você gostaria de se tornar agora, Carlito?

**Opções:**

1. Se tornar uma mácula
2. Negar seu destino

## 3. Fim — opção 1: Se tornar uma mácula

**Título:** FINAL - MACULADO

**Corpo:**

    Você entende o que isso significa. Você entende o que deve fazer. A porta do caixão abre. Você deixa para trás sua câmera e entra no caixão, se tornando agora uma Mácula para o Sacrifício Final.

    Voz Misteriosa: Obrigado por cumprir seu propósito, Carlito.

## 4. Fim — opção 2: Negar seu destino

**Título:** FINAL - SOZINHO

**Corpo:**

    Você se afasta do caixão e deixa aquela sala para trás. Você entende que irá morrer, mas você aceita pois não quer fazer parte de qualquer parte sombria que envolva entrar naquele caixão. Você deixa um espaço em branco, que futuramente irá ser encaixado por outro sacrificante.

    Voz Misteriosa: Não será necessário. Eu possuo outros planos sobre isso. Logo logo, um novo personagem entrará em cena.

## 5. Rodapé das duas telas de fim

    FITA 01  ·  FIM DO ARQUIVO

## 6. Caminho até a Crisálida (paredes e avisos)

- Parede secreta no Quarto? — prompt: `ATRAVESSAR A PAREDE` (interação `secret_wall` → `enter_chrysalis()`).
  - Sem `memory_done`: `A parede ainda está fechada. A bancada espera uma resposta.`
  - Com `memory_done`: `A parede se abre. O corredor de metal e ouro espera.`
- Qualquer escolha no diálogo grava `tape01_done` e `tape02_unlocked`, e volta ao desktop com a Fita 02 liberada.
