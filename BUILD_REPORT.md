# BUILD REPORT — DreamMaze / contrato v2

**Branch:** `ui-v2`
**Data:** 2026-12-05
**Estado:** **NÃO COMPLETO.** Este relatório existe para impedir que o
milestone de UI seja confundido com a entrega final do contrato.

## Commits desta rodada

- `036e1c7` — docs v2 importados.
- `849ca5d` — rename para DreamMaze + Title UI0/UI1.
- `056e113` — boot/login UI2.
- `9c377e3` — desktop UI3.
- `affa4fc` — pausa UI4 (barra de 220 px, confirmação de fechar).
- `1578520` — legado isolado em `_legacy/` e gate de strings limpo.
- `8c36115`, `b010e0f` — tipografia de notas/fechaduras/escolhas e UI4.

`master` não foi mesclada. Nada foi enviado ao remoto nesta rodada.

## Verificado de verdade

- `godot --headless --editor --path . --quit` → exit 0.
- `--smoke`: `[SMOKE] locations ok`, `[SMOKE] UI ok`.
- Boot tem a sequência completa `USER: KALI` → `SENHA INCORRETA` →
  `USER: ERIS` → `BEM-VINDA, ERIS`; o log de linhas foi verificado.
- Pausa medida em runtime: `[PAUSE] bar=(1816.0, 220.0)`; os 220 px são
  reais na viewport de referência. O `_bar` também tem `custom_minimum_size.y`.
- Gate de strings passa:
  `DREAMMAZE|FITA[ _]04|MORTES|SEED %|— Kali` não aparece em
  `scripts/`, `scenes/` ou `ui/` fora de `_legacy/`.
- Screenshots de Title, boot, desktop e pausa foram gerados em 1280×720 e
  1920×1080; alguns `vision_analyze` de 1920 deram timeout e foram reduzidos
  para 960×540 antes da inspeção.

## Não implementado / não verificado

- **M0-AI:** `HideSpot`, `ElePresence` e `ThreatDirector` não existem.
- **M:** foco, microfone, respiração e rewind não existem. `C`, `Q` e `R` não
  foram ligados ao player.
- **A:** os OGGs não foram auditados quanto a 48 kHz/stereo; a trilha P0 nova
  não foi produzida nesta rodada.
- **QA:** não existe `--flow`. O fluxo Title → boot → desktop → fita → pausa
  não foi percorrido por automação.
- **Mãos/viewmodel:** o `FpsArms` continua opcional (`--showhands`) e não foi
  integrado ao grip da camcorder; o viewmodel fica **desligado por padrão**.
  Isso evita mãos flutuantes, mas não entrega mãos realistas.
- **Realismo pendente da rodada anterior:** overexposure do elevador, sombra de
  contato e suportes de tubo no corredor, papel no chão.
- **UI2:** a moldura e o login são **2D desenhados**, não um `SubViewport` 3D.
  O login é cenográfico; a senha `0313` continua `[PROPOSTA]`.
- **UI4:** ainda há posições absolutas em várias telas (pause, desktop, notas);
  o critério 6 do contrato não está cumprido.
- **HUD:** `HudDim` usa 14 px; o critério de corpo ≥18 px vale para os labels
  principais, mas a auditoria completa de contraste não foi feita.
- **Save/continue:** `CONTINUAR` carrega `Game.load_run()` e a última location,
  mas não foi testado com uma fita completa. O save de QA foi movido para
  `dreammaze_save.qa-bak.json`; o save antigo de M&M ficou órfão pelo rename.
- **Screenshots:** não há captura de todas as telas/critérios em três
  resoluções; a cobertura é parcial.

## Tabela rápida do §9

| # | Critério | Estado |
|---:|---|---|
| 1 | Abre no Title; novo jogo vai ao boot | parcial (boot 2D) |
| 2 | Boot 12–18 s, POST/KALI/ERIS | parcial (login cenográfico) |
| 3 | Desktop 64/14, janelas, LEIA-ME | parcial |
| 4 | HUD 18 px, contraste, REC/bateria/prompt | parcial |
| 5 | Pausa 220 px, foco, confirmação | sim (medido) |
| 6 | Sem posições absolutas | **não** |
| 7 | Sem strings legadas no runtime | sim (gate passou) |
| 8 | Quatro mecânicas opcionais | **não** |
| 9 | Rewind 8 s/10 fps/480×270 | **não** |
| 10 | Áudio 48 kHz stereo P0 | não verificado |
| 11 | Fita 01 inteira e puzzles | não revalidado nesta rodada |
| 12 | Save/continue e não reassistir | parcial |
| 13 | Screenshots 720/1080/21:9 | parcial |
| 14 | `--smoke` e `--flow` | smoke sim; flow não |
| 15 | BUILD_REPORT honesto | este arquivo |

## Comandos usados

```bash
GODOT="C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe"
PROJ="C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"

"$GODOT" --headless --editor --path "$PROJ" --quit
"$GODOT" --headless --path "$PROJ" --fixed-fps 30 --quit-after 600 -- --smoke --loc=corredor
"$GODOT" --path "$PROJ" --write-movie shots/.../f.png --fixed-fps 12 --quit-after 160 -- --ui=boot
```

## Próximo passo correto

Não declarar vitória. Antes de uma entrega final: implementar M0-AI e M, ligar
`hide_spot`/`threat_director` ao player, validar os OGGs em 48 kHz, criar o
`--flow`, revisar as mãos/viewmodel, e só então preencher a tabela do §9 com
evidência. O contrato completo não cabe nesta rodada de UI.
