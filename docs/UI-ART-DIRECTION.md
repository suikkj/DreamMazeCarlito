# DIREÇÃO DE ARTE DA INTERFACE — v2
## *Entre Monstros e Máquinas — As Fitas* · menu, boot, login, desktop e HUD

> **Status:** especificação canônica de UI. Substitui a seção 8 do `TECNICO-CAP1.md` e o `docs/GUI-REFERENCES.md` do projeto. O alvo é a build real em `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`, não um projeto novo em `game/`.
>
> **Regra:** a interface não é “um site escuro com tema de fita”. É um objeto físico (laptop, camcorder, papel, CRT) com camadas materiais distintas. Se uma tela não puder ser explicada por um desses objetos, ela não entra.

---

## 0. Diagnóstico do que existe hoje

As capturas abaixo são do build atual e mostram por que a interface foi criticada como “mal feita, mal encaixada, simplória”:

| Captura | Problema concreto |
|---|---|
| `shots_ui_final/menu00000000.png` | Metadados **FITA 04 / SETOR 04 / MORTES / SEED** — fora do canon. O título em si é **DREAMMAZE**, que é o nome correto. Texto de 10–14 px, contraste baixo, barra de seleção larga demais, painel de cassete competindo com o menu, versão de build visível. |
| `shots_desktop/frame00000002.png` | Desktop em 1280×960 com ícones de 58 px e rótulos de 11 px; janela do LEIA-ME de 650×570 com texto de 17 px; três barras de status redundantes; assinatura **“— Kali”** no fim do LEIA-ME (o texto canônico não tem assinatura); nenhum boot/login. |
| `shots_ui_final/room00000003.png` | HUD com textos de 10–14 px, `REC` sem ponto vermelho ativo, contraste irregular sobre o piso, informações sem agrupamento; parece mockup, não viewfinder. |
| `shots_ui/pause00000000.png` | Pausa em faixa inferior com três níveis de texto minúsculos, foco fraco e “FECHAR A FITA” sem confirmação; o olho vai para a filmadora, não para a ação. |

**Causa estrutural:** a UI é montada em código com `Control.new()` e posições absolutas (`position = Vector2(...)`, `size = Vector2(...)`). Isso não escala, não reflui e produz encaixes diferentes em 720p, 1080p e 21:9. A v2 migra as telas para `.tscn` + `Theme .tres`, com containers, anchors e safe area.

---

## 1. Princípios

1. **Diegético, não decorativo.** O menu principal é o Labirinto visto de fora; o boot é o laptop ligando; o desktop é o KALI-OS; o HUD é o viewfinder; a pausa é o player de mídia; a nota é papel.
2. **Legibilidade primeiro.** O terror não justifica texto ilegível. Corpo ≥18 px a 1080p; metadados ≥14 px; contraste ≥4.5:1; backplate quando o texto cair sobre cena clara.
3. **Hierarquia em três níveis.** Título → ação → metadado. Nunca quatro níveis com o mesmo peso.
4. **Foco visível.** Teclado e mouse devem mostrar o item ativo com barra, `>` e mudança de cor; não usar `StyleBoxEmpty` como único estado de foco.
5. **Nada de card genérico.** Sem cantos arredondados, sombras de dashboard, gradientes de SaaS, ícones de biblioteca moderna ou botões de site.
6. **A fita é a prova.** Todo texto importante é um arquivo, uma etiqueta, um OSD ou um documento; não um tooltip de jogo.
7. **O silêncio também é interface.** A tela pode ficar quase vazia; o vazio é tensão, não falta de conteúdo.

---

## 2. Tokens

### 2.1 Cor

| Token | Hex | Uso |
|---|---|---|
| `INK` | `#080A07` | fundo absoluto, bezel, vinheta |
| `BONE` | `#D8D1BC` | texto principal, papel, OSD |
| `RECORD` | `#B3261E` | REC, Voz, erro, ação destrutiva |
| `AMBER` | `#C9A227` | foco, seleção, aviso, ouro doente |
| `PHOSPHOR` | `#A6B79A` | terminal CRT, login, textos de sistema |
| `COLD` | `#6E858B` | NV, água, metal, informação fria |
| `LINE` | `#3B4034` | filetes, bordas de 1 px |
| `MUTED` | `#8C8375` | metadados, textos desabilitados |
| `PAPER` | `#E6DFC8` | corpo de documentos |
| `PAPER_INK` | `#1B1712` | texto sobre papel |

**Regra:** nenhuma cor hard-coded fora de `ui/theme/archive_tokens.gd` (exceto shaders). Substituir o `RECORD` atual `#B5342A` por `#B3261E` e o `AMBER` atual `#C79B4B` por `#C9A227`.

### 2.2 Tipografia

| Papel | Fonte | Tamanho 1080p | Peso | Uso |
|---|---|---|---|---|
| Display | **Cinzel SemiBold** | 72–96 px | 600 | título do jogo, “FITA 01” |
| Prosa | **Cormorant Garamond** | 24–30 px | 500 | cartas, créditos, descrições |
| Terminal/OSD | **IBM Plex Mono Medium** | 16–20 px | 500 | timecode, HUD, login, botões |
| Papel | **Special Elite** | 20–24 px | 400 | LEIA-ME, notas, fichas |
| UI auxiliar | **Oswald** | 14–16 px | 500 | labels de ícone, metadados |

**Mínimos:** corpo 18 px; metadados 14 px; nunca 9–11 px. Line-height 1.45 para prosa; 1.2 para OSD. Tracking 0.08–0.16 em caixa alta; não usar tracking largo em textos longos.

**Escala real:** os mínimos valem no **pixel final do screenshot**, não no SubViewport. O monitor ocupa ~78% de 1080p e o CRT reduz a nitidez; se o texto de 14/18 px não passar no screenshot, aumente a fonte do desktop ou use o fallback 2D com bezel. Meça no PNG, não no editor.

### 2.3 Espaço e forma

- Grid base: **8 px**; subgrid de 4 px para ícones.
- Safe area: **5%** nas quatro bordas (96 px em 1920×1080; 64 px em 1280×720).
- Bordas: 1 px `LINE`; foco 2–3 px `AMBER`; erro 2 px `RECORD`.
- Raio: **0 px**. Nada de cantos arredondados.
- Sombra: só em janelas do desktop (offset 0 12, blur 24, alpha 0.45); nunca em botões.
- Ícones: 48×48 e 96×96; traço 4 px; dois tons (BONE + AMBER/RECORD).

---

## 3. Layout global

- Referência: **1920×1080**, `canvas_items`, `expand`.
- Testar em **1280×720**, **1920×1080** e **2560×1080**.
- Cada tela é uma cena `.tscn` com root `Control` e `theme = ArchiveTheme.theme()`.
- Containers obrigatórios: `MarginContainer` → `VBoxContainer`/`HBoxContainer` → `PanelContainer`. Não posicionar botões com `position` absoluto.
- `CanvasLayer` não tem `theme`: aplicar no `Control` raiz.
- `SubViewport` do laptop: **1280×960 (4:3)**; o desktop é renderizado nele e o `crt.gdshader` é aplicado no monitor 3D.
- HUD: `CanvasLayer` 70; VHS: `CanvasLayer` 60; o HUD fica acima do VHS.
- Nada de UI 3D no mundo, exceto o monitor do laptop e o papel físico; o resto é 2D sobre a câmera.

---

## 4. Tela 01 — Menu principal (Title)

> **Nota de implementação:** as coordenadas da tabela abaixo são **alvos visuais a 1920×1080**, não `position` absoluto. Implemente com `MarginContainer` + safe area + anchors; em 720p/21:9 a composição reflui, o texto não.

**Função:** o jogador escolhe novo jogo, continuar, opções, créditos ou sair. É o único lugar com “Novo Jogo”.

**Fundo:** cena 3D do Labirinto, não uma imagem estática. O laptop do Kali está fechado sobre a caixa, no centro-direita; a câmera faz um dolly lento de 12 s, com breathing de 1–2 px. A luz da tela está apagada; uma silhueta no limite da luz se move uma vez a cada 20–30 s. Sem VHS; apenas grain sutil e vinheta.

```
┌────────────────────────────────────────────────────────────────────┐
│ T.U.R. // ARQUIVO 01                                    03:13  ▮▮▮ │
│                                                                    │
│   DREAMMAZE                                                        │
│   ── CAPÍTULO 1 · FITA 01 ────────────────────                     │
│                                                                    │
│   > NOVO JOGO                                                      │
│     CONTINUAR              FITA 01 · ESCRITÓRIO · 00:42            │
│     OPÇÕES                                                         │
│     CRÉDITOS                                                       │
│     SAIR                                                           │
│                                                                    │
│   AVISO: distorção, som alto e perseguição. Use fones.             │
│   ARQUIVO 01 // 4º ANDAR                                         │
└────────────────────────────────────────────────────────────────────┘
```

### Especificação

| Elemento | Posição | Tamanho | Estilo |
|---|---|---|---|
| título | x 96, y 160 | 1 linha, 78 px | Cinzel, BONE, tracking 2 px |
| subtítulo | x 96, y 340 | 22 px | IBM Plex Mono, AMBER, `── CAPÍTULO 1 · FITA 01 ──` |
| lista | x 96, y 500 | 5 itens, 56 px de altura | IBM Plex Mono 22 px, BONE |
| item ativo | — | barra 3 px à esquerda + `>` | AMBER, fundo `rgba(201,162,39,0.08)` |
| continuar | — | metadado à direita | 14 px, MUTED; se não há save, `[SEM GRAVAÇÃO]` e desabilitado |
| rodapé | x 96, y 980 | 14 px | MUTED, aviso + versão + andar |
| câmera | — | dolly 12 s | `sin()` suave; sem cortes |

**Estados:** normal (BONE), hover (AMBER + `>` + barra), foco (mesmo, 3 px), pressionado (RECORD 80 ms), desabilitado (MUTED 45%, sem hover). Hover: 120 ms; clique: 80 ms + som de fita.

**Novo Jogo:** abre um modal de aviso (não começa direto):
```
┌ ANTES DE GRAVAR ─────────────────────────────┐
│ Distorção de imagem, som alto e perseguição.  │
│ Não há combate. Correr faz barulho.           │
│ A bateria da câmera é finita.                 │
│                                              │
│ [ INICIAR GRAVAÇÃO ]        [ VOLTAR ]        │
└──────────────────────────────────────────────┘
```
Botão primário AMBER; “Voltar” BONE; `Esc` volta. Se já houver save, “Novo Jogo” pede confirmação de sobrescrita.

**Continuar:** carrega o save e vai direto ao ponto salvo (frame/desktop ou sala), sem repetir boot/login; mostra `FITA 01 · ESCRITÓRIO · 00:42` no item. Não mostrar `MORTES`, `SEED` ou `SALAS`.

**Opções:** tela própria com abas `VÍDEO`, `ÁUDIO`, `CONTROLES`, `ACESSIBILIDADE`; 18 px de corpo; sliders de 24 px; foco visível; botão `VOLTAR`. Nada de opções espremidas no rodapé.

**Créditos:** uma folha de papel (PAPER) com fonte Special Elite 18–20 px; lista de assets, fontes, licenças e agradecimentos. `Esc` volta.

**Sair:** confirmação “A GRAVAÇÃO SERÁ ENCERRADA. SAIR?” com `SAIR` em RECORD e `CANCELAR` em BONE.

---

## 5. Tela 02 — Boot do laptop

**Função:** a Eris liga o laptop do Kali; é uma cena, não um menu. Tudo acontece no `SubViewport` 1280×960 da tela do laptop, com `crt.gdshader`.

### Sequência e tempos

| Tempo | Evento | Visual | Áudio |
|---|---|---|---|
| 0,0 s | dedo no botão | tela preta; luz do LED acende | clique seco; ventoinha sobe |
| 0,5 s | CRT aquece | linha horizontal branca abre para o frame | whine de 15,7 kHz; estática curta |
| 1,2 s | POST | texto verde/phosphor rolando | bipes de BIOS; HDD |
| 2,0–5,5 s | memória/teclado | `MEM CHECK 640K OK`, `T.U.R. SECURE BOOT`, `MOUNT /LABIRINTO` | cliques de HDD; ventoinha |
| 5,5–7,0 s | splash | `KALI-OS 0.13` + logo de olho/linha | drone baixo entra |
| 7,0–8,0 s | login | `USER: KALI` (último usuário); `PASSWORD:`; cursor piscando | teclado; respiração da Eris |
| 8,0–9,0 s | falha | `SENHA INCORRETA`; a Eris troca para `USER: ERIS` | tecla; bipe curto |
| 9,0–10,8 s | senha | `USER: ERIS`; `********`; um backspace; `ENTER` | teclas; clique; ventoinha |
| 10,8–11,6 s | aceito | `BEM-VINDA, ERIS`; barra de carregamento | nota de piano detuned |
| 11,6–12,4 s | LEIA-ME | papel em tela cheia; abre antes do desktop | papel; fita |
| 12,4 s | desktop | após fechar o LEIA-ME; wallpaper + ícones em stagger | fan; room tone |

**Primeira vez:** completa; **depois:** 1,5 s de “KALI-OS” e vai ao desktop; `Space`/`Esc` pula **somente após 3 s** e só se `boot_seen` estiver no save. Não permitir pular antes de a senha ser aceita na primeira vez.

### Conteúdo exato da tela

```
KALI-OS 0.13  //  T.U.R. SECURE BOOT
MEM CHECK .......... 640K OK
CPU ............... MINERVA 1.3
MOUNT /LABIRINTO ... OK
CHECKSUM .......... 0x0313
USER: KALI
PASSWORD: ********
[ ENTER ]
SENHA INCORRETA
USER: ERIS
PASSWORD: ********
[ ENTER ]
BEM-VINDA, ERIS
```
Não usar logo de Windows/macOS/Linux real; `KALI-OS` é fictício. Não mostrar “Pressione qualquer tecla”.

### Senha

Nenhum texto canônico define a senha. **Proposta:** `0313` — a hora do relógio do laptop e a hora em que Kali e Eris combinaram de se encontrar; um Post-it no bezel diz “a hora que a gente combinou”. A Eris digita sozinha; o jogador só assiste. Se o jogador optar por digitar (modo acessível), a senha é a mesma e há dica no Post-it; errar não bloqueia: a Eris assume e digita. Marcar **`[PROPOSTA]`** até o usuário confirmar.

### Câmera e enquadramento

- O jogador vê a tela de frente, com o teclado e as mãos da Eris na borda inferior; a câmera faz um push-in de 1,2 s e para com a tela ocupando 78% do frame.
- A luz da tela é a única fonte forte; o rosto da Eris fica no reflexo, não modelado em detalhe.
- O `SubViewport` tem 1280×960; a tela 3D tem bordas, parafusos, adesivos e um risco no canto.
- O `crt.gdshader` aplica scanlines, phosphor, curvatura e glare; o HUD do jogo não aparece.

---

## 6. Tela 03 — Desktop do KALI-OS

**Função:** o menu in-game depois do login: LEIA-ME, FITAS, PLAYER, SISTEMA, LIXEIRA, DESLIGAR. Não é o menu principal.

```
┌ KALI-OS // ARQUIVO PESSOAL ─────────────────── 03:13  BAT 13% ─┐
│                                                                │
│  [FITAS]     ┌ FITAS ───────────────────────────────────────┐  │
│  [LEIA-ME]   │ ▶ FITA_01 — C. PASCOAL             [ABRIR]  │  │
│  [PLAYER]    │ ▣ FITA_02 — O. NARCISO             [BLOQ.]  │  │
│  [SISTEMA]   │ ● FITA_03 — K. MINERVA   [GRAVANDO] 184,2 MB│  │
│  [LIXEIRA]   └──────────────────────────────────────────────┘  │
│  [DESLIGAR]                                                    │
│                                                                │
│  LEIA-ME ABERTO · [ESC] FECHA        FITA_03 GRAVANDO · 4º ANDAR│
└────────────────────────────────────────────────────────────────┘
```

- **Ícones:** 64×64, rótulo 14 px, grid de 96 px, coluna a 48 px da borda; hover com borda AMBER 1 px; seleção com barra 2 px; duplo clique abre; `Enter` abre.
- **Janelas:** 900×640; o `LEIA-ME` abre **em tela cheia** (papel 1280×960 dentro do SubViewport) na primeira vez; quando reaberto pelo ícone, vira janela 900×700; title bar 32 px; botão fechar 28×28; borda 1 px; sombra baixa; sem minimizar/maximizar; arrastar pelo title bar; `Esc` fecha a janela ativa.
- **Taskbar:** 40 px; `KALI-OS`, hora, bateria, `REC` da FITA_03; sem abas de site.
- **LEIA-ME:** papel `PAPER`, Special Elite 20 px, line-height 32 px, margem 40 px, typewriter 40 chars/s; **sem “— Kali”**; o texto termina em “Se der bosta então você vai ver o porquê.”; `Esc` fecha.
- **FITAS:** lista, não grid de cards; `FITA_01` `[ABRIR]`, `FITA_02` `[BLOQUEADA]` até o fim da 01, `FITA_03` `[GRAVANDO]` com tamanho subindo; clicar na 03 mostra “O arquivo está em uso…”.
- **SISTEMA:** `CONFIGURAÇÕES`, `CRÉDITOS`, `SAIR`; configurações em abas; `SAIR` confirma.
- **LIXEIRA:** `nao_abra.txt`; abrir causa um glitch curto de 0,4 s e fecha; não é puzzle.
- **DESLIGAR:** fecha a tampa; a tela apaga; a silhueta se aproxima; clicar de novo reacende. Não é quit.
- **Cursor:** seta custom de 24×24, 1-bit, com sombra; cursor de texto no login; cursor de mão no link; não usar cursor do sistema.

---

## 7. Tela 04 — HUD da fita

```
● REC  FITA 01       ▮▮▮▮▮▮▯▯▯▯  BAT 62%       SP 00:14:32
──────────────────────────────────────────────────────────────
                                                              
                        [ cena ]                              
                                                              
──────────────────────────────────────────────────────────────
HD  AUTO  F2.4                                 [E] EXAMINAR
03/12/2026 03:13                    FITA 01 · ARQUIVO · M MAPA
```

| Elemento | Especificação |
|---|---|
| `● REC` | 18 px; ponto RECORD pisca 0,8 s on / 0,4 s off; sem background |
| `FITA 01` | 16 px BONE; separado por 12 px |
| bateria | 10 segmentos de 12×14 px; cheio BONE, vazio LINE; ≤20% RECORD; label 14 px |
| timecode | 18 px IBM Plex Mono; `SP hh:mm:ss:ff`; alinhado à direita |
| sala | 32 px Cinzel, AMBER, aparece 2,5 s ao entrar; não fica permanente |
| prompt | `[E]` keycap 24×24 + texto 18 px; centralizado; fundo `rgba(8,10,7,0.72)`; some ao soltar |
| subtitles | 22 px, 2 linhas, máximo 760 px; backplate `rgba(8,10,7,0.78)`; acima do prompt |
| OSD inferior | 14 px; `HD`, `AUTO`, `F2.4`, data; não competir com prompt |
| cantos | marcas de gate 1 px, alpha 0.35; nada de crosshair de tiro |
| VHS | somente no `CanvasLayer` 60; o HUD em 70 fica nítido |

**Contraste:** todo texto sobre cena deve ter backplate ou outline de 1 px; medir 4.5:1. Não usar texto cinza `MUTED` sobre piso de madeira ou parede clara.

---

## 8. Tela 05 — Pausa

**Forma:** player de mídia ancorado embaixo, 100% da largura, 220 px de altura; não é modal central.

```
┌──────────────────────────────────────────────────────────────────┐
│ || PAUSA   FITA_01 // C. PASCOAL // ARQUIVO 03/12/2026   SP 00:42 │
│ ──────────────────────────────────────────────────────────────── │
│  [ RETOMAR ]   [ CONFIGURAÇÕES ]          [ FECHAR A FITA ]      │
│  ESC RETOMA · O MUNDO ESTÁ CONGELADO · A CÂMERA CONTINUA GRAVANDO │
└──────────────────────────────────────────────────────────────────┘
```

- Altura 220 px; margem 48 px; título 24 px; botões 18 px; hint 14 px.
- `RETOMAR` foco AMBER 3 px; `CONFIGURAÇÕES` abre painel à direita; `FECHAR A FITA` fica separado por 48 px e abre confirmação (“A gravação será encerrada. Voltar ao desktop?”).
- `Esc` retoma; `Tab` navega; `Enter` ativa; mouse funcional.
- O mundo congela; o áudio da fita continua baixo; o `REC` continua piscando.

---

## 9. Notas, keypad, mapa e escolha

### Nota / documento

- Papel 900×700, PAPER, textura de fibra, dobra central, mancha de café no canto.
- Special Elite 20–22 px, line-height 32 px, margem 48 px; título 28 px; meta 14 px.
- Typewriter 40 chars/s; `Space` acelera; `Esc`/`E` fecha; o mundo pausa; o HUD some.
- Não usar `AcceptDialog` nem painel escuro; é papel, não modal de site.

### Keypad

- 3×4, teclas 72×72 px, display 4 dígitos 40 px phosphor; `*` cancela, `#` confirma; setas + Enter; mouse opcional.
- Erro: shake 120 ms, display RECORD; **3 erros = bloqueio de 60 s + o “Ele” se aproxima se o `ThreatDirector` existir; se a sala ainda for scripted, use stinger/estática**. Sem dica automática que entregue a resposta.
- Fechadura de letras: 8 discos de 56 px, letra 28 px, seta acima/abaixo; `PERDICAO`.

### Mapa

- Papel 100% da tela, desenhado com `_draw()`; 20 px labels; `VOCÊ` em AMBER; sem marcador do inimigo.
- `M` abre; `Esc` fecha; o mundo pausa; o HUD some.
- Dobre o mapa em 4; manchas longe dos rótulos; não usar minimapa.

### Escolha final

- Sem HUD; a imagem congela; dois botões centrais 28 px, um AMBER e um RECORD; confirmação; não há “game over”.
- `FECHAR OS OLHOS E ACEITAR A FORMA ALEGRE` / `FILMAR O “ELE” DE FRENTE`.

---

## 10. Ícones

**Estilo:** 1-bit/linha de 4 px, cantos retos, dois tons; SVG fonte + PNG 48/96; sem emoji, sem FontAwesome, sem ícone moderno de SaaS. Grid 24×24; traço alinhado ao pixel.

| Nome | Uso | Estados |
|---|---|---|
| `ic_fitas` | pasta FITAS | normal, hover, aberto |
| `ic_fita` | fita VHS | normal, visto, bloqueado, gravando |
| `ic_leia_me` | LEIA-ME | normal, lido |
| `ic_player` | player de mídia | normal, sem mídia |
| `ic_sistema` | engrenagem/terminal | normal, hover |
| `ic_lixeira` | lixeira | vazia, cheia |
| `ic_desligar` | power | normal, hover |
| `ic_pasta` | pasta genérica | normal, aberto |
| `ic_cadeado` | bloqueado | fechado, aberto |
| `ic_bateria` | bateria | cheia, média, baixa, vazia |
| `ic_rec` | REC | on, off |
| `ic_cursor` | cursor | seta, texto, mão |
| `ic_mapa` | mapa | normal |
| `ic_microfone` | microfone direcional | off, on |
| `ic_rewind` | rebobinar | normal, ativo |
| `ic_olho` | olhar/filmar | normal, alerta |

**Regras:** ícone nunca é a única informação; sempre rótulo ou tooltip; estados desabilitados em 45% de opacidade; `FITA_03` tem `REC` animado, não um ícone estático.

---

## 11. Movimento

| Evento | Duração | Easing | Observação |
|---|---|---|---|
| dolly do title | 12 s loop | sine in/out | 1–2 px de breathing |
| título entra | 1.200 ms | cubic out | fade + 8 px |
| itens do menu | 80 ms stagger | cubic out | 5 itens |
| hover | 120 ms | linear | barra + `>` |
| clique | 80 ms | quad out | som de fita |
| transição title → frame | 600 ms | cubic in/out | fade preto |
| push-in do laptop | 1.200 ms | cubic out | tela a 78% |
| boot | 12–18 s | — | ver tabela §5 |
| login aceito | 700 ms | sine | “BEM-VINDA, ERIS” |
| login → LEIA-ME (1ª vez) | 300 ms | cubic out | papel em tela cheia; reabre em janela |
| fita → preto | 500 ms | linear | chiado |
| pausa | 220 ms | cubic out | barra sobe |
| erro de senha | 120 ms | shake | 4 px |

**Regra:** nenhuma animação bloqueia input por mais de 1,2 s, exceto boot/login na primeira vez; toda animação tem versão reduzida em `photosensitivity`.

---

## 12. Implementação

- Migrar as telas de UI para `.tscn` + `Theme .tres`; não continuar montando telas inteiras com `Control.new()` e posições absolutas.
- `Title.tscn`, `BootSequence.tscn`, `Login.tscn`, `Desktop.tscn`, `HUD.tscn`, `Pause.tscn`, `NoteReader.tscn`, `Keypad.tscn`, `Map.tscn`, `Choice.tscn`.
- `Theme` único em `ui/theme/archive_theme.tres`; variações `TitleLabel`, `MenuAction`, `HudLabel`, `HudDim`, `DocLabel`, `TerminalLabel`.
- Containers e anchors; `custom_minimum_size` em vez de `size` fixo; `size_flags` para expandir.
- `CanvasLayer` sem theme; aplicar no `Control` raiz.
- `SubViewport` 1280×960 para o laptop; `crt.gdshader` no monitor 3D.
- Foco: `focus_neighbor_*` em todos os menus; `grab_focus()` no primeiro item; `focus_mode = FOCUS_ALL`.
- Testes de layout em 1280×720, 1920×1080, 2560×1080; screenshot e inspeção visual.
- Remover strings legadas: `FITA 04`/`FITA_04`, `MORTES`, `SEED %`; `— Kali` do LEIA-ME. **`DREAMMAZE` é o título exibido, não é string legada.** **`SETOR 04` fica** como lore do RAM nos mapas/prologue até decisão do usuário; o gate não inclui `SETOR 04`.
- Gate: `! grep -RInE "FITA[ _]04|MORTES|SEED %|— Kali" scripts scenes ui --exclude-dir=_legacy`.
- Escolher um fluxo: `asfitas_main.gd` é o canônico; `main.gd`/`menu.gd`/`scenes/main.tscn`/`entity.gd`/`tape_deck.gd`/`ui/map/map_view.gd`/`prologue_map.gd` são legado e vão para `_legacy/` com `.gdignore`. **`menu_backdrop.gd` fica** (usado pelo `asfitas_main.gd`). Gate: `--exclude-dir=_legacy` apenas.

---

## 13. Critérios de aceite

1. O menu principal existe e tem `NOVO JOGO`, `CONTINUAR`, `OPÇÕES`, `CRÉDITOS`, `SAIR`.
2. `NOVO JOGO` leva ao frame 3D, ao boot e ao login; não começa direto no desktop.
3. O boot tem POST, splash, login, senha, “BEM-VINDA, ERIS” e LEIA-ME; dura 12–18 s; pode ser pulado após a primeira vez.
4. O desktop tem ícones 64 px, labels 14 px, janelas com title bar e taskbar; o LEIA-ME não tem “— Kali”.
5. O HUD tem corpo ≥18 px, contraste ≥4.5:1, REC com ponto, bateria em segmentos, prompt com keycap e legenda com backplate.
6. A pausa tem 220 px, botões 18 px, foco visível e “Fechar a fita” com confirmação.
7. Nenhuma tela usa posições absolutas para o layout principal; tudo reflui em 720p/1080p/21:9.
8. Nenhuma string `FITA 04`/`FITA_04`, `MORTES`, `SEED %` ou `— Kali` aparece no build. O título exibido é `DREAMMAZE`. `SETOR 04` fica como lore do RAM até decisão do usuário.
9. Screenshots em três resoluções; nenhum texto cortado ou sobreposto; foco sempre visível.
10. O jogo continua jogável do menu ao fim da Fita 01, com os puzzles e flags preservados.

---

## 14. O que não fazer

- Não usar o menu antigo com HUD de cassete como base; ele é legado.
- Não usar `Control.new()` + `position` para a tela inteira.
- Não usar cards arredondados, sombras de dashboard, gradientes de SaaS ou ícones modernos.
- Não colocar o menu principal dentro do desktop; são camadas diferentes.
- Não usar o mesmo tipo/tratamento para título, menu, terminal e papel.
- Não esconder opções de acessibilidade atrás de puzzle.
- Não usar `ProgressBar` para bateria; segmentos desenhados.
- Não usar fonte menor que 14 px em metadados ou 18 px em corpo.
- Não deixar `FITA_03` abrir; ela está `GRAVANDO` e não tem senha.
