# Referências visuais e de interface

Projeto pessoal, sem monetização. Os jogos abaixo foram usados **como referência de linguagem**:
texturas, paleta, ritmo de UI e mecânicas. Nenhum arquivo proprietário (textura, som, código ou
modelo) foi copiado para `assets/`; o que entrou no jogo é geração procedural original inspirada
nos princípios observados.

## Bad Parenting 1: Mr. Red Face (Unity)

Caminho inspecionado: `F:\SteamLibrary\steamapps\common\Bad Parenting 1 Mr. Red Face`.
Extraí apenas para uma pasta de referência fora do repositório as texturas de parede/piso/teto,
papel de parede, `DoorFrame`, `RedFaceHead`, `Card` e `Icon`.

O que foi aprendido e aplicado:

- paredes domésticas baratas (papel de parede, gesso manchado) em vez de concreto limpo;
- grime de baixa frequência e contraste, com sujeira "cozida" no albedo;
- decalques raros e chocantes sobre superfícies mundanas;
- paleta de neutros envelhecidos + dois ou três acentos;
- UI/props diegéticos (cartão, ícone, etiqueta) em vez de HUD moderno.

Aplicado em: `wall_wallpaper.png` (padrão e manchas gerados por código), decalques de pôster/seta/
mancha, e nos adesivos/labels diegéticos do labirinto.

## Stigmatized Property 事故物件 (Unity)

Caminho inspecionado: `F:\SteamLibrary\steamapps\common\Stigmatized Property  事故物件`.
Analisei os filtros/LUTs de câmera (`Kelvin`, `Hudson`, `Nashville`, etc.), os overlays `dirt1..5`,
`grungeBorder` e `flareNoise`.

O que foi aprendido e aplicado:

- filtro fotográfico sujo, com leve puxada química e grão;
- sujeira e arranhões nas bordas do quadro, não no centro da leitura;
- sobreposição de "dirt" com alpha baixo para dar idade à imagem.

Aplicado em: `grunge_overlay.png` (gerado, não copiado), poeira/riscos ocasionais no shader VHS e
leve grade âmbar.

## IMSCARED (GameMaker)

Caminho inspecionado: `F:\SteamLibrary\steamapps\common\Imscared`.
Analisei `data.win`, `english.lang`, `pt-br.lang` e a estrutura de `models/`.

O que foi aprendido e aplicado:

- texto diegético e direto ("Press E"), com quebra de quarta parede;
- terminal com log de boot, status `ON-LINE` e erro de sistema;
- UI de fita/arquivo em vez de menus genéricos;
- o horror vem da interrupção e do erro, não de explicar tudo.

Aplicado em: terminal CRT (`ARQUIVO // TERMINAL 04`, `> ABRINDO REGISTRO... OK`, `ERRO 0x04`),
prompts `[ E ]`, e na tela de morte `FITA CORROMPIDA // REBOBINANDO`.

## Limite

Se o projeto algum dia for distribuído, os arquivos dos jogos acima não podem ir junto. Para uso
estritamente pessoal, a referência visual acima é o que foi feito; para publicar, o caminho é
substituir qualquer aproximação restante por arte original ou licenciada.

## Direção de GUI found footage (2026-12-18)

A pesquisa e os conceitos de interface da v2 (OSD de camcorder/VCR, artefatos de fita, Desktop
KALI-OS, Biblioteca de Fitas) estão em `docs/PESQUISA-GUI-FOUND-FOOTAGE-2026-12-18.md`; os
mockups (HTML/CSS → PNG 1920×1080, **não** UI implementada) em `docs/img/gui-conceito/` e
`docs/gui-conceito-html/`. A direção teal anterior foi arquivada em `docs/img/gui-conceito-v1-generico/`.
Fontes externas de UI/OSD citadas ali (Game UI Database, Interface In Game, manuais Sony Handycam,
Godot Docs/Shaders, packs itch.io) são referência de linguagem; nada foi copiado para `assets/`.
