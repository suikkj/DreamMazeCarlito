# Direção de arte da UI v5 — "a TV na sala escura" (18/12/2026)

Substitui a v4 ("Ritual + filmadora"), que foi arquivada em `docs/_arquivo-gui/v4-ritual-*`. A base é o menu v7, que já roda no jogo (`title_ui.gd` + `menu_backdrop.gd`).
**São mockups HTML/CSS. Não estão implementados no jogo.**

## Regras
- Quase nenhuma interface: sem caixas, painéis ou molduras. A cena fica escura e com vinheta, e a luz vem de uma fonte fria só.
- Tipografia: **Cinzel** nos títulos, **Cormorant Garamond** no texto e nas opções (itálico para falas e anotações), **IBM Plex Mono** pequeno para metadados e teclas, **VCR OSD** apenas no `● REC` e no timecode.
- Seleção: o item fica branco e ganha um traço `—` vermelho. Os itens não selecionados ficam em 36% de opacidade; os indisponíveis, em 13%.
- Cores: tinta `#DBD6CB`; vermelho-sangue `#B8140F` só em REC, traço de seleção, bateria e tentativas; azul da TV `#9DB4E8` só como brilho dos objetos 3D.
- Itens: render 3D sem caixa, com o brilho frio da TV.
- Textos de canto secos e curtos, no tom do menu (ex.: "a fita continuou gravando depois disso."). Sem texto de canto na tela de pausa: o autor pediu para tirar em 20/12/2026.

## Telas
01 menu (captura real v7) · 02 HUD · 03 inventário · 04 leitura · 05 inspeção · 06 pausa · 07 mapa · 08 cadeado · 09 sinal perdido · 10 KALI-OS.

Gerar de novo: `python3.12 docs/gui-conceito-html/build_v5.py` (Chrome headless). Saída em `docs/img/gui-conceito/`.
