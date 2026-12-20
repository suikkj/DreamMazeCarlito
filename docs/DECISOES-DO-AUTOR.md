# Decisões do autor — registro oficial (Lucas)

> Respostas do autor às perguntas de planejamento (19/12/2026) + decisões anteriores
> registradas em conversa. Vale como contrato: em caso de dúvida, isto vence o mockup
> ou a preferência do assistente.

## Plano de realismo/interações (R0–R8) — respostas de 18/12/2026
- **Ordem**: GUI v5 primeiro (telas 2–10), depois o plano de realismo.
- **Portas — opção A**: abre arrastando ~35°, vestíbulo escuro, fade 0,15 s.
- **Mão visível — sim**: mão livre + item na mão (slots 1–4).
- **Fósforos infinitos** no MVP.
- **Todos os cadeados viram físicos** (rodas/discos).

## Perguntas de finalização — 12 respostas (19/12/2026)
| # | Assunto | Resposta | O que vale |
|---|---|---|---|
| 1 | “Voltar ao último ponto” na pausa | **A** | Habilitar, ligado ao rebobinar existente. |
| 2 | OSD de camcorder sobre o desktop (`● REC`/`BAT`/`TELA: KALI-OS`) | **A** | Remover — a tela do laptop é diegética, como no mockup 10. |
| 3 | Layout do desktop KALI-OS | **A** | Migrar para lista de arquivos + painel único + barra de tarefas do mockup; FITAS/rebobinar/opções/LEIA-ME viram modos do painel. |
| 4 | Modais do menu (tela 10) | **A** | Mesmo idioma v5 sem caixa: véu preto + título Cinzel + opções com `—`. |
| 5 | Documentos longos (A/D) | **A** | Páginas fixas com as dicas A/D do mockup. |
| 6 | Itens 3D (`ItemDef`) | **A** | Todos os itens de inventário ganham modelo; low-poly por código (blockout) primeiro, refino depois. |
| 7 | Cadeados físicos vs GUI | **B** | Rodas/discos físicos **e** o cadeado Cinzel 72 continua como fallback/opção de acessibilidade. |
| 8 | Packs de assets no build | **A** | Incluir os packs usados no `export_presets` (PCK ~410 MB → ~950 MB, vale o visual). |
| 9 | Instalador autossuficiente | **A** | Pedir UAC uma vez e registrar a confiança do certificado sozinho, sem `.cer`/`.bat` avulsos. |
| 10 | Builds para os 2 amigos | **A** | Instalador compartilhado inclui os assets privados (como Drifter), pois o jogo é só para ele + 2 amigos. |
| 11 | Textos novos (prompts, falas, notas) | **A** | Assistente escreve no tom atual; autor revisa antes do commit. |
| 12 | Créditos (`CREDITS.md`) | **A** | “Lucas (suikkj)” + autor/licença de cada pack; nada de anonimato. |

## Regras já firmadas (não mudam)
- PT-BR em tudo (código, HUD, falas, docs, commits); nome só “DreamMaze”; strings proibidas `FITA 04`, `MORTES`, `SEED %`, `— Kali`.
- Drifter: só no labirinto, spawn o mais longe possível e sempre virado para o jogador; não commitar/`gitignore`, não redistribuir; jogo só para Lucas + 2 amigos.
- Save real: QA e build **nunca** escrevem nele (QA sempre com `--qa-offscreen` + APPDATA isolado). O arquivo muda legitimamente quando o autor joga: o sha `377fd572…9869` era a referência de 15/12 e ficou defasado (em 20/12 o save foi regravado às 01:11:43 por uma partida normal no jogo real; o `godot.log` dessa sessão não tem nenhuma linha `[QA2]`). A conferência é **antes/depois de cada rodada** (hash + data de gravação), nunca contra um sha fixo; **não restaurar backups antigos por causa de um sha diferente**.
- Nunca `git add -A`; nunca `git init/clone/worktree` em `C:/Users/lucas`; nunca registrar credenciais (usar `[REDACTED]`).
- Cada tela UI v5 e cada sala de assets só fecha com **gate verde + captura aprovada pelo autor**; depois de cada milestone registrar em `BUILD_REPORT.md` (feito, como verificado, o que falta, riscos).
- “O mínimo de romanização”: arte é do autor (texturas pintadas por ele quando for o caso); assistente cuida de pipeline/código/encodagem.
