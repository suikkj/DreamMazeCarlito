# PROMPT DE GUI + HUD — v3
## *Entre Monstros e Máquinas — As Fitas* · imagem de verdade, HUD de câmera e NV escura

> **Status:** contrato de arte e integração. Esta é a fonte visual para o Opus; ela **substitui as instruções text-only** de `UI-ART-DIRECTION.md` e a seção 5/8 do `PROMPT-OPUS-v2.md` no que diz respeito a HUD, menu, laptop e pós-processamento.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`, branch `ui-v2`.
>
> **Estado real (Dez/2026):** o Title e o boot/login já existem como cena/scripts, mas ainda usam a UI de texto; a integração das imagens v3 e a NV **não** estão aplicadas. `assets/ui/v3/` tem uma **prancha de conceito procedural**, não arte final. O shader de NV v3 **não está aplicado no estado atual**: outra sessão reverteu as edições; a captura que existe é inválida. Reaplicar e medir no engine antes de qualquer aceite. Nada aqui autoriza dizer que a UI v3 está pronta.

---

## 0. O pedido, em uma frase

Trocar a interface que parece “site escuro com textos” por **placas de imagem** com materialidade de câmera, CRT, papel e fita; usar **texto apenas para o que é dinâmico/localizável**; e fazer a visão noturna parecer **Outlast / I'm Not Human**: escura, com preto preservado, verde baixo e altas pálidas — nunca um verde estourado.

**Regra de ouro:** se a tela pode ser resolvida por uma imagem, ela é imagem. Se o valor muda (hora, bateria, nome do arquivo, opção selecionada), o valor é um `Label`/`AtlasTexture` vivo sobre a imagem. Nunca os dois ao mesmo tempo, duplicados.

---

## 1. Referências — o que copiar é o princípio, não o asset

| Referência | O que observar | O que **não** fazer |
|---|---|---|
| **Outlast** (captura do usuário) | REC no canto; timecode; bateria segmentada; OSD técnico discreto; focus bracket; prompt contextual; HUD não cobre o centro. | Não copiar o frame, os ícones ou a tipografia do jogo. Não transformar a tela num dashboard. |
| **I'm Not Human** (captura do usuário) | Preto profundo; verde só no fosforescente; silhuetas somem antes de virar “cinza”; vinheta e grão. | Não usar verde neon, não lavar as sombras, não iluminar a cena com uma lanterna verde. |
| **SOMA** (captura do usuário) | Menu assimétrico: logo/lista à esquerda, figura/rosto corrompido à direita, espaço negativo enorme; tipografia limpa sobre imagem. | Não copiar o rosto, o logo ou a composição 1:1; não usar painel de dashboard. |

**Direitos:** o jogo é privado e não monetizado, mas as imagens deste projeto são originais. Não colocar arquivos de Outlast/SOMA no repositório; registrar qualquer sample em `CREDITS.md` e em `assets_sourced/private/`.

---

## 2. Inventário de arte gerada (conceito)

Tudo em `DreamMazeCarlito/assets/ui/v3/`. A prancha é `contact_sheet.png`; os mockups são `mockups/*.png`. **Estes arquivos são scaffold**: servem para provar composição e para o Opus integrar; a arte final pode substituí-los mantendo nomes e dimensões.

| Arquivo | Tamanho | Uso | Regra |
|---|---:|---|---|
| `hud/hud_frame_1920.png` | 1920×1080 | cantos, gate marks, poeira de lente | alpha; esticar full-rect; não cobre o centro |
| `hud/hud_rec_on.png` / `_off.png` | 180×48 | REC + ponto | trocar por estado, não redesenhar |
| `hud/hud_battery_atlas.png` | 1200×48 | 12 células de 100×48 (0–10 + vazio) | usar `AtlasTexture`; não usar `ProgressBar` |
| `hud/hud_digits_atlas.png` | 448×50 | 14 glifos de 32×50 (`0-9 : / - espaço`) | timecode por atlas ou Label mono |
| `hud/hud_osd_left.png` | 340×132 | HD / AUTO / F2.4 | texto estático permitido; não duplicar em Label |
| `hud/hud_reticle_128.png` | 128×128 | foco central | alpha; centro limpo |
| `hud/hud_prompt_key.png` | 64×64 | keycap `E` | o texto da ação é Label ao lado |
| `hud/hud_tape_icon.png` | 64×64 | fita | contorno forte |
| `hud/hud_nv_icon.png` | 64×64 | NV | contorno forte |
| `hud/hud_mic_icon.png` | 64×64 | MIC | contorno forte |
| `hud/hud_grain_512.png` / `hud_scanlines_512.png` | 512×512 | grão e scanlines tileáveis | alpha; não é textura de cena |
| `hud/hud_vignette_1920.png` | 1920×1080 | vinheta de HUD | alpha; não substitui a vinheta do VHS |
| `title/title_bg_1920.png` | 1920×1080 | fundo do Title | imagem própria; banda preta no topo/base para remover HUD da captura |
| `title/title_logo_1100.png` | 1100×300 | wordmark | imagem; **não** `Label` gigante |
| `title/title_panel_780.png` | 780×620 | scrim do menu | alpha; preserva o corredor |
| `title/title_select_600.png` | 600×64 | barra de seleção | alpha; estados podem ser gerados |
| `title/title_figure_620.png` | 620×940 | presença à direita | placeholder; ideal = render do `ele.glb`/pintura |
| `laptop/laptop_bezel_1600.png` | 1600×1200 | bezel frontal | furo transparente 1280×960; placeholder chapado |
| `laptop/wallpaper_1280x960.png` | 1280×960 | wallpaper do Kali | sem texto dinâmico |
| `laptop/crt_overlay_1280x960.png` | 1280×960 | glass/scanlines | alpha |
| `laptop/window_9slice_192.png` | 192×192 | janela | nine-patch 12/32/12/12; título é Label |
| `laptop/taskbar_1280x40.png` | 1280×40 | barra do sistema | estático; relógio é Label |
| `laptop/boot_logo_900.png` | 900×300 | splash `KALI-OS` | logo estático |
| `laptop/icons_atlas_576x96.png` | 576×96 | 6 ícones de 96×96 | `AtlasTexture`; rótulos em Label |
| `paper/note_paper_1200x900.png` | 1200×900 | papel | sem texto; texto é Label/typewriter |
| `paper/keypad_panel_480x640.png` | 480×640 | painel do keypad | placeholder; teclas/rótulos são nós |
| `pause/pause_panel_640x900.png` | 640×900 | deck de pausa | sem labels de ação; texto é Label |
| `nv/nv_grade_after_1920.png` | 1920×1080 | alvo offline do NV | referência, não screenshot de engine |
| `nv/nv_grade_compare_1920.png` | 1920×1080 | antes/depois | referência |
| `mockups/title_mock_1920.png` | 1920×1080 | prova de composição | **conceito**, não asset |
| `mockups/hud_mock_1920.png` | 1920×1080 | prova de HUD | **conceito** |
| `mockups/hud_nv_mock_1920.png` | 1920×1080 | prova de NV | **conceito** |
| `mockups/laptop_mock_1920.png` | 1920×1080 | prova do laptop | **conceito** |

**Texto cozido:** o logo, o OSD estático e a etiqueta de patrimônio podem ser imagem. **Não** cozinhar valores dinâmicos, opções de menu, nomes de arquivo, bateria, timecode ou o texto do LEIA-ME. A prancha atual tem texto cozido em alguns placeholders; a integração deve usar as versões em branco/atlas descritas acima.

---

## 3. HUD — câmera, não dashboard

### 3.1 Composição (1920×1080; safe area 5%)

| Elemento | Âncora | Alvo |
|---|---|---|
| REC + FITA | top-left, x=3,75 %, y=5,5 % | 180×48; REC vermelho, FITA em BONE |
| Timecode | top-right, x=93 %, y=5,5 % | mono 18 px; `00:00:00:00` |
| Bateria | top-right, abaixo do timecode | atlas 100×48 + Label `BAT` |
| OSD técnico | bottom-left, x=3,75 %, y=84 % | 340×132; HD/AUTO/F2.4 |
| Reticle | centro | 96–128 px; alpha 0.75; não cobre o centro |
| Prompt contextual | bottom-center, y=88 % | keycap 64 + Label de ação; 1 linha; aparece só quando há alvo |
| NV/MIC/FOCO | top-right, alinhados | ícone + Label; nunca linha permanente de status |
| Vinheta/grão | fullscreen | abaixo dos labels; alpha baixo |

**Remover do HUD:** objetivo persistente, nome de sala permanente, “T.U.R. // CAM 01” duplicado, contador de mortes, seed, versão, painel lateral. `REC` não é decoração: pisca a 1 Hz, para quando a fita para.

### 3.2 Godot

- `Hud` continua `CanvasLayer`; o frame é um `TextureRect` full-rect, não `_draw()` como solução final.
- Bateria: `TextureRect` + `AtlasTexture`; nenhum `ProgressBar` arredondado.
- Timecode: atlas de dígitos **ou** `Label` com IBM Plex Mono; escolha uma fonte de verdade.
- O frame fica abaixo dos Labels e acima do VHS; vinheta de HUD não substitui a vinheta do shader.
- Não usar `Control.new()` + `position` para a composição final; usar `Anchor`/`MarginContainer`/`HBox` e as posições acima como alvo.
- O HUD não deve obscurecer o centro; o reticle é a única coisa no centro.

---

## 4. Night vision v3 — escura, não fluorescente

### 4.1 O que estava errado

O shader anterior fazia `gain = pow(lum * 2.9, 0.72)` e mapeava para `vec3(gain*0.13, gain*1.10, gain*0.22)`. Isso satura o verde e estoura as luzes; o `OmniLight3D` verde (`NightVisionFill`) somava uma lanterna que a ficção não tem. A captura de referência do usuário tem preto profundo, verde fosforescente **baixo** e altas pálidas.

> **Repo:** `assets/ui/v3/` está ignorado por `.gitignore` e tem um `.gdignore`; o Godot não importa o scaffold enquanto isso existir. Remover os dois apenas quando a arte for integrada; o conceito (mockups, contact sheet e `nv_grade_*`) pode ficar fora do build. `title_select_760.png` é resíduo de uma versão anterior; a barra canônica é `title_select_600.png`.

### 4.2 Shader canônico (proposto; **não aplicado** no estado atual)

```glsl
if (nv > 0.001) {
    float lum = dot(col, vec3(0.299, 0.587, 0.114));
    float gain = pow(clamp(lum * 2.40, 0.0, 1.0), 0.92);
    gain = min(gain, 0.94);
    vec3 shadow = vec3(0.004, 0.012, 0.006);
    vec3 mid    = vec3(0.050, 0.320, 0.100);
    vec3 high   = vec3(0.580, 0.800, 0.560);
    vec3 nvc = mix(shadow, mid, smoothstep(0.0, 0.48, gain));
    nvc = mix(nvc, high, smoothstep(0.48, 1.0, gain));
    col = mix(col, nvc, nv);
    col += (n - 0.5) * 0.032 * nv;
    col *= 1.0 - 0.042 * nv * (0.5 + 0.5 * sin(uv.y * 1800.0));
}
```

- `_nv_light`/`NightVisionFill` **ainda existe** em `player.gd` no estado atual. Remover quando reaplicar o shader. **Não reintroduzir** um `SpotLight3D`/`OmniLight3D` verde.
- `nv_blend` continua em 4,5/s; a transição é fade, não snap.
- O `CameraExposureFill` existe para tirar o breu absoluto; se ele estiver com energia >0, meça e reduza antes de culpar o shader. Não é lanterna.
- O `vhs` aplica o NV depois do grade e antes da vinheta/scanline; não colocar outro full-screen pass.

### 4.3 Aceite medido

Capturar com o jogo, não com o mockup:

```bash
Godot --path . --write-movie shots/nv_v3/f.png --fixed-fps 10 --quit-after 30 -- --loc=corredor --nv
# o hook `--nv` também foi revertido; só rodar depois de reintroduzi-lo no `asfitas_main.gd`
```

- Nenhum pixel com canal 255; máximo de canal ≤ 0,94.
- Média de luminância entre 0,03 e 0,08; p99 entre 0,40 e 0,60.
- Pretos preservados; nenhum verde `#00ff00`; a HUD continua legível.
- Se ficar plano: adicionar falloff por profundidade (mais escuro a 12–18 m), **não** aumentar um fill verde.
- Comparar com `nv/nv_grade_compare_1920.png`; diferença de composição é esperada, mas a curva deve ser a mesma.

---

## 5. Título — SOMA-like, identidade M&M

- Fundo: `title_bg_1920.png` (corredor do próprio jogo, sem HUD residual). Não usar preto chapado nem screenshot antigo de menu.
- **Wordmark:** `title_logo_1100.png` à esquerda. **Decidido:** o nome do jogo é **DreamMaze**; “Entre Monstros e Máquinas — As Fitas” é o nome do universo/documento, não do título. O wordmark deve conter apenas “DreamMaze”, sem o subtítulo “AS FITAS”; regenerar o PNG atual, que ainda tem o nome longo.
- Lista: `NOVO JOGO`, `CONTINUAR`, `OPÇÕES`, `CRÉDITOS`, `SAIR`; `title_select_600.png` atrás do item focado; labels em IBM Plex Mono.
- À direita: `title_figure_620.png` é **placeholder**; o ideal é um render do `ele.glb` ou pintura com grão/scanline. Não deixar um boneco de geometria perfeita no build final.
- HUD de canto do Title: no máximo `ARQUIVO 01` e `03:13 / 13%`; sem controles de gameplay.
- O menu não é uma janela de dashboard; não criar painel de estatísticas, mortes, seed, versão.

---

## 6. Laptop / KALI-OS

- O frame 3D do laptop ainda não existe. Ordem: primeiro o fallback 2D com `laptop_bezel_1600.png` + `wallpaper_1280x960.png` + `crt_overlay_1280x960.png`; depois o `SubViewport` 1280×960 no monitor 3D.
- O bezel procedural é **placeholder**: para o build final, renderizar um laptop com base, dobradiça, espessura, sombra e reflexo; não deixar um retângulo chapado.
- `window_9slice_192.png` é nine-patch (12/32/12/12); o título, caminho e lista são Labels.
- `icons_atlas_576x96.png`: 6 células de 96×96; `AtlasTexture`; labels 14 px.
- `boot_logo_900.png` é splash; o texto de POST/BIOS é Label mono, não imagem.
- O desktop continua sendo o menu **in-game**; o Title é o menu principal.

---

## 7. Pausa, papel, keypad e mapa

- Pausa: `pause_panel_640x900.png` como deck/objeto à esquerda; labels `RETOMAR`, `OPÇÕES`, `DESLIGAR` em `Label`; não usar texto cozido para ações.
- Notas: `note_paper_1200x900.png` é o papel; o texto do LEIA-ME é `Label`/typewriter; não cozinhar a nota.
- Keypad: painel como imagem, teclas como `Button` com `StyleBoxTexture`; o valor é `Label`; 3 erros/60 s.
- Mapa: papel; desenhar o plano em `Control`/`Line2D` com textura de papel; não usar minimapa de dashboard.

---

## 8. Pipeline de arte — honesto

### O que existe

`tools/gen_ui_v3.py` (PIL/numpy) gera as placas, atlas, ícones, papel, painel, mockups e o alvo de NV. É determinístico e serve para **bloquear composição**. Ele **não** produz arte de produção: o bezel é chapado, a figura é um placeholder e alguns painéis têm texto cozido.

### O que falta para arte final

1. **Gerador de imagem** (Comfy Cloud, outro serviço ou o gerador do usuário) para: fundo do Title, figura/rosto à direita, bezel 3D do laptop, papel/grunge e texturas de metal.
2. **Pintura/Photoshop** para retoques, costuras, adesivos e iluminação.
3. **Render 3D** do `ele.glb` para a figura do Title, se possível.
4. Substituir os PNGs mantendo nomes e dimensões; a integração não muda.
5. Gerar versões **sem texto** de OSD/pausa/keypad e manter Labels vivos.

Não há GPU NVIDIA nem ComfyUI nesta máquina (verificado: `nvidia-smi` ausente, `comfy` ausente). Não instalar um modelo gigante sem o usuário decidir. O scaffold atual é o fallback; o prompt não deve fingir que é arte final.

### Prompt de imagem (quando houver gerador)

- Fundo: “dark brutalist stone corridor, single receding ceiling light, cold desaturated green-grey, found-footage, no HUD, no text, 16:9, deep black edges, subtle grain”.
- Figura: “tall thin humanoid silhouette at right edge, almost swallowed by darkness, two pale infrared eye reflections, no face detail, no cartoon, analog horror”.
- Bezel: “front view of a worn black laptop bezel, 4:3 screen cutout, hinge and base visible, chipped plastic, T.U.R. asset sticker, orthographic-ish, transparent screen, 1600×1200”.
- Negativo: “text, UI, HUD, logo, cartoon, anime, neon green, bloom, oversaturated, glossy plastic, clean render, symmetrical doll”.

---

## 9. Integração no Godot — ordem

1. **V0:** importar `assets/ui/v3`; criar `Theme` de texturas e `AtlasTexture`s; rodar `--headless --editor --quit`.
2. **V1 (Title):** usar `title_logo_1100.png` (regenerado só com “DreamMaze”); adicionar `title_bg`, `title_panel`, `title_select`; manter labels de ação. O nome já está decidido: **DreamMaze**.
3. **V2 (Laptop fallback):** `laptop_bezel` + wallpaper + CRT; `Desktop.tscn` 1280×960; depois o `SubViewport` 3D.
4. **V3 (HUD):** `hud_frame`, REC, bateria atlas, timecode, OSD, prompt, reticle; remover objetivo permanente e strings duplicadas.
5. **V4 (NV):** shader v3 + remoção do fill verde + `--nv`; capturar 3 resoluções.
6. **V5 (Pausa/nota/keypad):** trocar painéis text-only por placas; labels vivos.
7. **V6:** screenshots e aceite; atualizar `BUILD_LOG.md`; não declarar “UI v3 pronta” sem NV capturado no engine.

**Não tocar:** lógica de puzzles, save, IA, áudio, roteiro. A UI não muda o canon.

---

## 10. Aceite

- [ ] Title: fundo é imagem, logo é imagem, menu tem seleção visível e labels legíveis; nenhum painel de dashboard.
- [ ] HUD: REC/timecode/bateria/OSD/reticle/prompt; nada de objetivo permanente; centro limpo; labels ≥18 px equivalentes.
- [ ] NV: sem `NightVisionFill`; sem pixel 255; média 0,03–0,08; p99 0,40–0,60; pretos preservados; HUD legível na captura.
- [ ] Laptop: bezel + wallpaper + CRT; 1280×960; janela nine-patch; ícones atlas; nenhum texto dinâmico cozido.
- [ ] 1280×720, 1920×1080 e 2560×1080 sem clipping.
- [ ] `REC` pisca; prompt aparece/desaparece; foco de teclado/gamepad visível.
- [ ] Nenhum asset de Outlast/SOMA no repositório; créditos registrados.
- [ ] `BUILD_LOG.md` diz o que foi testado e o que é placeholder.

---

## 11. Não fazer

- Não resolver a tela com `Control.new()` + `Label` + `StyleBoxFlat` como resultado final.
- Não usar “verde neon” de NV; não usar lanterna/spotlight verde.
- Não colocar um painel retangular permanente no centro; não usar dashboard de estatísticas.
- Não cozinhar texto dinâmico/localizável em PNG.
- Não chamar o mockup procedural de arte final.
- Não copiar assets de Outlast/SOMA; não redistribuir o build com eles.
- Não declarar a UI pronta sem captura real e sem o frame 3D/fallback do laptop.

---

## 12. Decisões que o usuário precisa confirmar

1. **Nome na tela:** **DreamMaze** (decidido; “Entre Monstros e Máquinas — As Fitas” é o nome do universo/documento).
2. **Arte final:** gerador de imagem externo, pintura manual ou render 3D? O scaffold atual não é final.
3. **Figura do Title:** render do `ele.glb` ou silhueta abstrata?
4. **NV:** a captura no engine será feita com `--nv`; se a cena não tiver luz prática suficiente, ajustar a exposição da cena, não o fill verde.
5. **Escopo:** o Opus deve integrar só Title/HUD/NV ou também desktop/laptop 3D nesta rodada?

---

**Este documento é o prompt. Ele não é o build.** O próximo passo é o Opus ler este arquivo e `PROMPT-OPUS-v2.md`, importar `assets/ui/v3/`, e executar V0→V6 com capturas.
