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

## Próximo milestone

**UI2 — Boot/Login:** `BootSequence`, `Login`, `SubViewport` 1280x960 dentro do
frame do laptop, sequência POST/KALI-OS/KALI→ERIS, senha `0313` marcada
`[PROPOSTA]`, `boot_seen` e skip após 3 s. Só então ligar `NOVO JOGO` ao frame
em vez do desktop.
