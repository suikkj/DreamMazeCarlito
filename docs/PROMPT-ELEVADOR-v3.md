# PROMPT — ELEVADOR INTERATIVO, 15 ANDARES E TABLET — v3

> **Status:** aprovado em 2026-12-06; painel/andar 7/caixa implementados parcialmente. Cabine, portas animadas, 15 labirintos e visual do “Ele” continuam pendentes.
> **Substitui:** `PROMPT-ELEVADOR-v2.md` no fluxo de gameplay; as especificações de cabine, portas, colisão e animação do v2 continuam válidas.
> **Mudança de canon:** o elevador deixa de ser “morto até o mapa” e passa a ter painel interativo com 15 andares (`-3` a `11`). Isso contradiz o `ROTEIRO-CAP1.md` atual; é decisão do usuário, não fato implementado.

## 1. Painel

- **15 botões:** andares `-3` a `11`; `7` é o destino do EO-01; `11` fica apagado.
- Botão `7` indisponível até o mapa do corredor ser retirado; os demais andares só abrem conforme a cadeia.
- Display de 7 segmentos acima da porta: `▲/▼`, andar atual, `—` parado.
- Botões têm luz própria, som de relé e estado aceso/apagado; não são HUD.
- O painel externo e o interno usam o mesmo estado persistente.

## 2. Viagem

- Fechar portas (0,8 s), travar input, mover a cabine e o jogador por 2,4 s com shake leve (0,03–0,05 m, 8–12 Hz).
- Fade de 0,25 s; trocar a cena do andar; abrir portas.
- Cada andar carrega um labirinto próprio; não reciclar a mesma malha.
- Se o jogador estiver no vão, a porta não fecha.
- Estado: `Game.run["floor"]`, `elevator_unlocked`, `floor7_visited`.

## 3. Andar 7 — caixa, cadeado e tablet

- Em frente ao elevador, uma caixa de metal com cadeado de **3 dígitos**. Código: `034`.
- O áudio do site codifica `7-034` em binário disfarçado de Morse: ponto = `0`, traço = `1`.
- Dentro da caixa: tablet ligado, com o vídeo “Obelisk - The House With No Windows”.
- Ao abrir: Carlito fala **“O que? O meu video? Por que ele ta aqui?”**.
- Duas ações: `ASSISTIR` (até o fim) ou `GUARDAR` (tablet vai para o inventário; o vídeo pode ser revisto).
- O inventário atual é só dados (`Game.run["inventory"]`), sem UI; sem UI, a opção “guardar” não é jogável. Isso precisa ser resolvido antes do tablet.

## 4. Vídeo — restrição real do Godot

- Godot 4 não reproduz YouTube nativamente. Para tocar dentro do jogo, o vídeo precisa ser um `.ogv` (Theora) em `VideoStreamPlayer`, com áudio separado ou embutido.
- Alternativa: abrir o link no navegador com `OS.shell_open()`; o jogo perde o enquadramento de found footage.
- Decisão pendente: `.ogv` local privado (não versionado) ou link externo. Não baixar nem converter sem autorização.
- O vídeo é de terceiros; uso privado, nunca redistribuído. Manter em `assets_sourced/private/`, fora do Git.

## 5. Aceite

- [ ] 15 botões; `7` só após o mapa; `11` apagado.
- [ ] Viagem com portas fechadas; jogador não atravessa.
- [ ] Andar 7 com labirinto próprio e caixa `034`.
- [ ] Tablet abre o vídeo ou guarda no inventário.
- [ ] Fala do Carlito sincronizada com o primeiro frame.
- [ ] Nenhuma resposta do site fica no jogo ou no `puzzles.js`.

Nada disso foi implementado ou testado.
