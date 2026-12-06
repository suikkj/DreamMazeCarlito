# BUILD LOG — contrato v2

> Este é um log de milestone, não um relatório de vitória. O contrato
> `docs/PROMPT-OPUS-v2.md` é maior que uma sessão; abaixo está o que foi
> realmente implementado e verificado.

## 2026-12-05 — UI0/UI1: rename e Title

**Branch:** `ui-v2` (a partir de `8bfa924`, depois do commit dos docs v2).

### Feito

- Projeto renomeado de `Entre Monstros e Máquinas — As Fitas` para **DreamMaze**
  em `project.godot`, README, comentário do fluxo, título da abertura e Title.
- `ArchiveTokens` atualizado para a paleta v2 (`RECORD #B3261E`,
  `AMBER #C9A227`, `MUTED #8C8375`, `PAPER/PAPER_INK`) e tamanhos-base 18/14.
- `scenes/ui/title.tscn` + `scripts/asfitas/title_ui.gd`: Title com fundo 3D do
  `MenuBackdrop`, menu `NOVO JOGO / CONTINUAR / OPÇÕES / CRÉDITOS / SAIR`,
  aviso de conteúdo, modal de confirmação, créditos, opções (placeholder),
  safe area de 5%, foco visível e navegação por teclado.
- `asfitas_main.gd` abre no Title por padrão. `NOVO JOGO` confirma e entra no
  desktop existente (placeholder de UI2); `CONTINUAR` carrega `load_run()` e
  retoma a última localização salva; `--ui=title` e `--desktop` permitem QA.
- `LEIA-ME` perdeu a assinatura inventada “— Kali”.
- Strings legadas de `FITA 04` em componentes de mapa/fita foram corrigidas.

### Verificação executada

```bash
godot --headless --editor --path . --quit     # exit 0, sem parse error
godot --headless --path . --fixed-fps 30 --quit-after 600 -- --smoke --loc=corredor
# [SMOKE] locations ok
# [SMOKE] UI ok
```

Screenshots do Title em **1280x720, 1920x1080 e 2560x1080** via
`--write-movie`; a pasta de cada milestone fica em `shots/ui_title_<largura>/`.

### Limitações e riscos conhecidos

- **UI2 não implementada:** o Title ainda leva ao desktop atual; não existem
  `BootSequence`, `Login`, `SubViewport` do laptop, `boot_seen` nem a sequência
  KALI → ERIS. Não considere os critérios 1–3 do contrato completos.
- **UI3/UI4, M0-AI, M, A e QA não implementados.**
- OPÇÕES e CRÉDITOS ainda são modais informativos; não há abas/sliders reais.
- O Theme ainda é gerado por `ArchiveTheme.theme()`; o arquivo
  `ui/theme/archive_theme.tres` e a migração completa para `.tscn` dos outros
  painéis ficam para os próximos milestones.
- O save em `%APPDATA%/Godot/app_userdata/DreamMaze/` foi criado/alterado por
  testes de QA e está com uma localização de Crisálida. **Não foi apagado nem
  tratado como progresso real.** O save antigo em
  `Entre Monstros e Máquinas — As Fitas/` ficou órfão pela mudança de nome.
- `scripts/menu.gd`, `scripts/main.gd`, `ui/map/map_view.gd` e
  `ui/components/tape_deck.gd` são legado e ainda contêm strings antigas
  (`MORTES`, `SEED`, `FITA 04`). Não são usados pelo fluxo canônico; a remoção
  para `_legacy/` exige paridade e fica pendente.
- O gate de strings do contrato ainda falha se rodado em `scripts/`/`ui/`
  inteiros por causa desse legado.
- Nenhuma captura de boot/login existe porque a cena não foi construída.

## 2026-12-05 — UI2: boot/login

- `scripts/asfitas/boot_sequence.gd` (+ `.uid`) e gancho em `asfitas_main.gd`:
  `NOVO JOGO` agora abre o boot/login antes do desktop.
- POST → KALI-OS → `USER: KALI` / `SENHA INCORRETA` → `USER: ERIS` →
  `BEM-VINDA, ERIS`; `boot_seen` é gravado em `Game.settings` e a segunda
  abertura encurta para ~1,5 s, com skip após 3 s.
- Fallback declarado: a moldura do laptop e a tela são **2D desenhadas**, não um
  `SubViewport` 3D como o texto principal do contrato pedia. Fica registrado
  como desvio consciente, não como cumprimento.
- Login é cenográfico (não há digitação de usuário/senha); a senha `0313`
  continua `[PROPOSTA]` e não foi confirmada pelo usuário.
- `--ui=boot`, `--ui=login`, `--ui=boot_seen` e `--ui=boot_persist` para QA.
- `boot_seen` foi testado com `--ui=boot_persist`; o arquivo de settings foi
  restaurado ao backup depois do teste.

### Verificação UI2

- Sequência completa confirmada no log: `[BOOT] BEM-VINDA, ERIS` após KALI.
- Editor e `--smoke` exit 0.
- Frames de POST/login/desktop em `shots/ui_boot_accept/`.
- Duração teórica: 15 linhas × 0,8 s + 1,0 s ≈ **13 s**, dentro de 12–18 s;
  o relógio de parede headless não é confiável por causa do `--fixed-fps`.

## 2026-12-06 — corredor de teste com kit PSX (fora do canon)

- `scenes/test/corridor_bunker_test.tscn` + `scripts/test/corridor_bunker_test.gd`:
  corredor de 24 m × 3,2 m × 2,6 m montado com o **PSX Soviet Bunker Pack (CC0)**
  (63 GLB, 1 atlas, 1 material) e 6 decals do **PSX Surfaces 05** (sangue, mão,
  ferrugem, vazamento, trinca, pichação), 4 luminárias com uma oscilando, fog
  volumétrico e sala vermelha atrás da porta.
- **Isto não é o corredor do Capítulo 1** e não toca em `world_builder.gd`: é uma
  cena isolada para julgar escala, luz e clima do kit.
- Três defeitos encontrados e corrigidos com captura: parede lateral deslocada
  (a face visível da peça fica em z=0 local, não no centro), decal da parede
  direita enterrado dentro da geometria, e fresta preta na junção parede/piso
  (piso e teto agora 15 cm mais largos).
- QA: `--headless --quit-after 30` exit 0 sem avisos; 6 capturas 1920×1061 em
  `shots_corr_bunker/` (entrada, oblíqua, porta, close da pichação, vista de ré,
  close da mão de sangue). `project.godot` restaurado (1280×720) e `git diff`
  vazio depois de renderizar.

## Próximo milestone

- **UI3 — Desktop:** ícones de 64 px e labels de 14 px; janelas arrastáveis;
  FECHAR maior; FITA_02 bloqueada e FITA_03 GRAVANDO; LEIA-ME sem assinatura.
