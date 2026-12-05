# GUI — referências e assets

> **OBSOLETO (v1) — ver `UI-ART-DIRECTION.md`.** Este arquivo defendia “não substituir o HUD inteiro” e “não usar asset de terceiros”; a v2 revoga as duas regras. Mantido apenas como referência histórica.

O HUD atual do DreamMaze já tem a estrutura certa: REC, timecode, bateria,
visão noturna, prompt e mapa. A próxima etapa não é trocar tudo por um kit; é
**usar referências melhores e detalhar as camadas** sem perder a legibilidade.

## Sites de referência

| Site | O que estudar | Link |
|---|---|---|
| **Game UI Database** | 1.988 jogos / 79 mil telas; filtros por HUD, menu, mapa, cor, textura, padrões e plataforma | <https://www.gameuidatabase.com/> |
| **Interface In Game** | 406 jogos catalogados tela a tela, com vídeos e filtros por gênero e elemento | <https://interfaceingame.com/> |
| **HUDS+GUIS** | HUDs diegéticos de filmes e games; ótimo para camcorder, cockpit e terminal | <https://www.hudsandguis.com/> |
| **Dribbble — game UI** | Direção visual, conceitos e microinterações | <https://dribbble.com/tags/game-ui> |
| **Behance — horror game UI** | Cases completos, processos e mockups | <https://www.behance.net/search/projects?search=horror%20game%20ui> |
| **GDC Vault** | Palestras de UI/UX e estudos de caso | <https://gdcvault.com/> |
| **MobyGames — Outlast** | Capturas reais do camcorder, documentos e menus | <https://www.mobygames.com/game/63409/outlast/screenshots/> |
| **Outlast Wiki — Camcorder** | Estados do visor e função de cada elemento | <https://outlast.fandom.com/wiki/Camcorder> |

## Jogos para estudar (princípios, não copiar assets)

- **Outlast** — o HUD é o viewfinder: REC, bateria, data, timecode e night vision.
  O medo vem de limitar o que o visor mostra.
- **Alien: Isolation** — terminais retrô, âmbar sobre preto, scanlines e informação
  revelada em camadas; a interface parece construída por engenheiros.
- **Dead Space** — UI diegética: vida na coluna, munição na arma, nenhum painel
  flutuante. Bom princípio para o terminal e o mapa.
- **Return of the Obra Dinn** — papel, tinta, dossiê e dithering; referência para
  a planta do arquivo e os documentos.
- **IMSCARED** — tela de computador, texto corrompido e silêncio; referência para
  o terminal e a abertura.
- **Control / Fallout** — brutalismo, CRT, tipografia monoespaçada e sinais de
  manutenção; referência para o corredor e a sinalização.

## Assets gratuitos de GUI

| Pack | Licença | O que aproveitar |
|---|---|---|
| [DEAD CHANNEL — VHS & CRT Horror UI](https://nitecritterfx.itch.io/dead-channel-ui) | Grátis para uso comercial; **não revender o pack** | 34 elementos: overlay de camcorder (PLAY/REC/data/timecode/cantos), tracking, NO SIGNAL, terminal CRT âmbar/verde, menu, barras, 12 ícones e scanlines. PNG 1x/2x + SVG editável. |
| [VHS UI Free — heyheythere](https://heyheythere.itch.io/vhs-ui-free) | **CC BY 4.0** | Cena Godot 4.3–4.7 pronta: REC piscando, bateria, data, contador, zoom, 11 ícones OSD, fonte e neve. Excelente para comparar/medir o HUD atual. |
| [PSX Horror UI Free](https://godotengine.org/asset-library/asset/5560) | **CC BY 4.0** | Tema Godot + PNGs 9-slice: menus, inventário, mapa, arquivos, save, monitor cardíaco, 9 ícones e fonte pixel. |
| [Kenney UI Pack](https://kenney.nl/assets/ui-pack) | **CC0** | 430 sprites de botões, painéis, sliders e abas; base neutra para menus. |
| [Kenney Game Icons](https://kenney.nl/assets/game-icons) | **CC0** | Ícones simples de UI para protótipos. |
| [Kenney Input Prompts](https://kenney.nl/assets/input-prompts) | **CC0** | Teclas E/F/M, mouse e gamepad em PNG/SVG; substitui texto de tecla por glifo. |
| [Game-icons.net](https://game-icons.net/) | **CC BY 3.0** | 4.180 ícones SVG/PNG: olho, bateria, câmera, chave, fita, porta, aviso, REC. Crédito obrigatório. |
| [Retro Screen FX Free](https://heyheythere.itch.io/retro-screen-fx-free) | Ver licença do pack | Presets CRT/VHS/Film/Arcade para Godot 4.3–4.7; testar contra o shader VHS atual. |
| [Godot Shaders — VHS/CRT](https://godotshaders.com/shader/vhs-and-crt-monitor-effect/) | **CC0** | Shader clássico de CRT/VHS com scanlines, curvatura e ruído. |
| [Godot Shaders — Analog Horror VHS](https://godotshaders.com/shader/analog-horror-vhs-tracking-chroma-grain/) | Código MIT | Tracking, chroma, grain e head-switch noise. |

### Packs pagos úteis como referência

- [Horror Theme Kit — Rasterloom](https://rasterloom.itch.io/horror-theme-kit) —
  6 estilos, 27 peças 9-slice, terminal, camcorder, documentos e shader.
- [VHS Horror UI Kit — SaucyCandy](https://saucycandy.itch.io/vhs-horror-ui-kit-unity) —
  camcorder, VCR e NO SIGNAL; Unity.
- [Analog Horror UI Kit — Lowbit Lab](https://lowbitlab.itch.io/analog-horror-ui-kit) —
  63 peças e 30 ícones; sample grátis.
- [Gridwright Survival Horror UI](https://v3su.itch.io/survival-horror-ui-pixel-art-16x16-inventory-hud) —
  597 sprites, camcorder HUD e sample grátis.

## Direção para o DreamMaze

Não substituir o HUD inteiro: ele já está legível e coerente. O ganho vem de
**camadas**:

1. **Viewfinder atual** ganha cantos, marcas de gate, poeira e tracking do
   DEAD CHANNEL; o texto continua em IBM Plex Mono.
2. **Terminal CRT** usa o painel âmbar/verde do DEAD CHANNEL como moldura, mas
   mantém o conteúdo e a navegação do terminal atual.
3. **Menu/pausa** continua com a fita, mas pode ganhar botões/estados do
   VHS UI Free ou do PSX Horror UI Free.
4. **Ícones** de bateria, olho, câmera e chave vêm do Game-icons.net (crédito)
   ou do Kenney (CC0).
5. **Prompts** `E`, `F`, `M` viram glifos do Kenney Input Prompts, não letras
   dentro de caixas genéricas.
6. **Mapa/documentos** continuam em papel; usar `Office Notepads`, `Clipboard`
   e texturas de papel do ambientCG para o suporte físico, sem UI de dashboard.

## O que evitar

- Recolorir um painel de site e chamar de HUD.
- Usar o mesmo tipo/condensação para título, menu, terminal e legenda.
- Colocar o menu inteiro dentro de uma janela flutuante.
- Copiar o layout do Outlast: pegar o princípio (visor limita informação), não
  o desenho.
- Deixar o pack de UI por cima do jogo sem adaptar contraste, safe area e
  resolução.

## Ordem de teste

1. Screenshot do HUD atual em 1280×720, 1920×1080 e 2560×1080.
2. Comparar com DEAD CHANNEL e VHS UI Free; escolher apenas 3–5 elementos.
3. Medir contraste do texto sobre cena escura; 4.5:1 para informação.
4. Testar com legendas, prompt e mapa abertos ao mesmo tempo.
5. Só depois trocar fontes/ícones — não misturar tema antes de fechar layout.
