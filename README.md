# DreamMaze

Survival horror found-footage em primeira pessoa, **Godot 4.7.2** — **versão 4.1.0**
(Fita 01: Carlito Pascoal; Fita 02: Oribela Narciso). Jogo privado, feito para Lucas (suikkj) e dois amigos.

O jogo abre em um **Title** com `NOVO JOGO`. O `NOVO JOGO` leva ao frame 3D (fundo “a TV na
sala escura”, com a figura que se aproxima no idle e flashes subliminares do Drifter), ao boot
do laptop KALI-OS e ao login da Eris. O desktop do laptop é o menu **in-game**, não o menu
principal: o KALI-OS v6 ocupa a tela inteira, com janelas arrastáveis (minimizar/maximizar/fechar),
explorador de arquivos, reprodutor de fitas com `REBOBINAR`, editor de texto, terminal e
configurações.

## Rodar

```bash
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64.exe" --path "C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito"
```

Builds de entrega (assinados `CN=DreamMaze`): `build/installer/DreamMaze_Setup.exe` (Windows,
instalador único por usuário, sem UAC) e `build/installer/DreamMaze_Setup_Linux.sh` (Linux x86_64).

## Controles

| Tecla | Ação |
|---|---|
| W A S D / setas | andar |
| Mouse | olhar (câmera com sway de mão e amortecimento) |
| Shift | correr (faz barulho) |
| Ctrl | agachar |
| E | interagir / arrastar (E + mouse em portas, rodas, discos, válvulas, tampa do laptop) |
| F | visão noturna do camcorder (gasta bateria) |
| C | prender a respiração |
| Q | microfone |
| R | rebobinar (voltar ao último ponto) |
| Z | foco/zoom |
| TAB | inventário |
| J | diário de missões (cadeia, passos e dicas sob demanda; ↑/↓ escolhe a missão, Enter pede a próxima dica) |
| M | mapa (marca só o **andar** do destino da missão e o andar em que você está) |
| Esc | pausa / fechar modal |
| Backspace | `ui_cancel_alt` (voltar alternativo) |

O objetivo da missão aparece em **uma linha discreta no canto superior esquerdo** (`▸ TÍTULO` e, abaixo, o
andar). Em **Opções → objetivo na tela** dá para trocar `SEMPRE` / `AO MUDAR` / `NUNCA`; as opções abrem
também a partir do título.

### Discord Rich Presence

O jogo mostra no Discord (quando ele está aberto) o que você está jogando e onde está: `No menu principal`,
`Ligando o KALI-OS`, `No KALI-OS · Escolhendo uma fita`, `Explorando: Escritório do Dr. Linus · Fita 01 · Andar 00`
— só nome de sala e andar, nada de objetivo/senha.

- **Desligar**: **Opções → presença no discord** (padrão **ligado**; no KALI-OS fica em Configurações). Também
  aceita `--no-discord` na linha de comando ou `DREAMMAZE_DISCORD=0` no ambiente.
- Application ID do jogo: `1584244495875178600` (público — está no portal do Discord; `DISCORD_APP_ID` troca só para teste).
- Transporte: no Windows uma ponte escondida em PowerShell (`OS.execute_with_pipe`) fala com o pipe `discord-ipc-N`
  do Discord; só é iniciada com a opção ligada e um pipe do Discord presente (nunca em `--qa-*`, headless ou editor).
  No Linux/macOS o jogo conecta direto no socket unix (`StreamPeerUDS`). Com o Discord fechado o jogo segue normal e
  volta a procurar a cada 20 s; ao abrir o Discord ele reconecta e reenvia a última presença.
- Arte: subir `docs/discord/dreammaze_rpc_1024.png` em **Rich Presence → Art Assets** no Discord Developer Portal com a
  chave `dreammaze` (sem ela o texto aparece igual, só a imagem não).

Senhas e logins do capítulo: gaveta `0712`; armário do Dr. Linus com a chave do Arquivo;
caixa de música `31425`; válvulas `C → A → B`; arquivo `PERDICAO` (cadeado de letras
`MINERVA` na gaveta 03); login `linus`/`lynnus`/`l lynnus` + `PIEDADE2004`; velas
`AGALEON → PIEDADE → PERDIÇÃO`; FITA_02 `Aurora Narciso`.

## Fluxo do capítulo

1. **Title** (`NOVO JOGO`) → boot do laptop KALI-OS → login da Eris → desktop in-game.
2. **Abertura** e **Corredor de pedra** → mapa e elevador.
3. **Labirinto** — hub com portas para as salas; o Drifter só aparece aqui (spawn longe,
   sempre virado para o jogador, oclusão de áudio por paredes).
4. **Escritório do Dr. Linus** — bilhete da Glados, laptop com tampa e login, armário com
   fechadura de chave (4 itens), telefone de disco, vindos de interações físicas (R4).
5. **Achados e Perdidos** — gaveta com cadeado físico de 4 rodas `0712`.
6. **Capela de Agaleon** — velas com chama/luz reais na ordem `AGALEON → PIEDADE → PERDIÇÃO`,
   confessionário, estátuas de Agaleon e da Piedade (modelos Blender), sino de bronze.
7. **Arquivo Morto** — caixa 13, fichas C-13/C-12, VCR com socket de fita, gaveta 03 com
   cadeado de 7 discos de letras `MINERVA`.
8. **Enfermaria** — 13 berços, caixa de música com 5 teclas físicas (`31425`), móbile girando.
9. **Sala de Máquinas** — 3 sockets de fusível, alavanca, 3 válvulas giráveis (`C → A → B`;
   ordem errada solta vapor e reseta), elevador de carga com porta pantográfica.
10. **Quarto?** — 3 sockets na bancada de revelação (foto/recibo/grampo), parede secreta que
    desliza para a Corredor da Crisálida.
11. **Crisálida** — cápsula orgânica com tampa que abre na cutscene; escolha final (se tornar
    uma mácula ou negar o destino).

Detalhes de arquitetura, QA e decisões: `BUILD_REPORT.md`, `docs/DECISOES-DO-AUTOR.md`,
`docs/PLANO-REALISMO-INTERACOES-2026-12-18.md`.

## Flags de desenvolvimento e QA

```bash
# abre uma sala diretamente (sem desktop/intro)
... -- --loc=corredor   # também: labirinto, escritorio, achados, capela, arquivo,
                        # enfermaria, maquinas, quarto, crisalida, floor_7

# QA headless/offscreen (sempre com APPDATA isolado; nunca pega mouse/tela do usuário)
... --resolution 1280x720 --position=9000,5000 -- --qa-offscreen --qa-playtest --qa-phase=story
... --resolution 1280x720 --position=9000,5000 -- --qa-offscreen --qa-playtest --qa-phase=perf
# 61 fases em scripts/qa_playtest.gd (diag, props, planes, views, story, floors, ending,
# machine_real, doors_real, office_real, archive_real, chapel_real, nursery_real, quarto_real,
# audio_real, visual_real, interact_lab, tape_save, facing, ...)

# QA visual
... -- --devlight --loc=escritorio
... -- --topdown --devlight --loc=escritorio
```

## Estrutura

```
scenes/asfitas.tscn            cena raiz
scripts/asfitas_main.gd        fluxo, salas, puzzles, VHS, pausa, mapa, áudio/eventos
scripts/asfitas/               world_builder, desktop_ui, note_reader, lock_ui, pause_ui,
                               map_ui, choice_ui, floor_panel, journal_ui, ele_presence, ...
scripts/asfitas/os/            KALI-OS v6: os_window, os_app_files/player/text/terminal/settings,
                               os_theme, os_icon, os_widgets, os_tile, os_wallpaper
scripts/missions.gd            FONTE ÚNICA das missões do Cap. 1 (tabela CHAIN: título, andar, passos,
                               3 dicas; o estado sai das flags — nada paralelo no save)
scripts/interact/              Interactable3D, grab_hinge/slider/rotary, grab_lid, socket,
                               push_button, music_box_keys, dial_word_lock, wheel_lock, door_hinge
scripts/items/item_def.gd      ItemDef (19 itens ativos em data/items/*.tres) + item_models.gd
scripts/player.gd              movimento, câmera, bateria, NV, passos por superfície, viewmodel
scripts/audio_manager.gd       buses, UI pool, reverb/ambiência por sala, oclusão do Drifter
scripts/audio_director.gd      música por estado com crossfade (autoload Music)
scenes/fita02.tscn             Fita 02: cena própria, save próprio (user://dreammaze_fita02.json)
scripts/fita02/                fluxo, caderno, câmera, criaturas, trilha; um arquivo por andar em andares/ e por jogo em minijogos/
scripts/test/                  robô que joga a Fita 02 inteira e os outros testes dela
data/fita02/                   salas, itens, imagens; salas.json sai de tools/fita02/fluxo.py
docs/IMPLEMENTACAO-FITA02.md   como a Fita 02 foi construída, medida e testada
assets/audio/                  pacote de áudio v2 (92 OGG) + passos metal/tile/carpete + gestos
assets/models/blender/         6 GLBs gerados por tools/gen_blender_models.py (Blender 5.0)
assets_sourced/                packs locais usados no PCK (não versionados)
docs/                          decisões, planos, pesquisas, contratos, BUILD_REPORT
installer/dreammaze.iss        Inno Setup 6 (instalador por usuário, certificado embutido)
CREDITS.md                     fontes e licenças
```

## Estado desta build

Versão **4.1.0** (27/12/2026):

- **Fita 01 refeita, primeiro andar.** O arquivo TOMADA_40, na pasta Fitas, abre o começo da nova Fita 01: o Túnel viário, da van à
  primeira viagem de elevador. A tecla R revê os últimos vinte segundos, e a fita mostra quem o olho não viu. Toda viagem apaga uma
  das quinze cenas do quintal. A Fita 01 antiga continua inteira ao lado, com o save dela.
- **Cenas da Fita 02 dirigidas.** Oribela anda, vira, hesita e tem rosto para cada momento: os dois finais, o despertar, a recusa à mãe
  Aurora e o jantar foram refeitos.
- **Eris** com modelo novo, pelas artes.
- **Shopping:** os manequins só se mexem quando ninguém olha.
- O controle abre e percorre a fita na Tomada 40.

Versão **4.0.2** (26/12/2026): em quina de parede a personagem às vezes ficava presa com a tecla apertada, sem sair do lugar. Era raro,
mas no meio de uma perseguição custava a captura. Vale para as duas fitas. Na Fita 02, a Bailarina, o Atendente e o Salva-vidas chegavam
aonde tinham visto a personagem e marchavam no lugar; agora param e procuram. Em monitor 21:9, 16:10 e 4:3, quatro telas tinham texto
ou botão coberto.

Versão **4.0.1** (26/12/2026): no Jardim, quem passava pela Bailarina parada, como a dica manda, era pego no mesmo instante em
que ela acordava. Agora ela pega embalo por 1 segundo, com som, antes de enxergar e de pegar. E perseguir gasta a corda dela:
em no máximo 23 segundos de corrida ela para onde estiver, por 7 segundos.

Versão **4.0** (26/12/2026): entra a **Fita 02, Oribela Narciso**.

- doze lugares em escala de verdade (Pátio, Vila, Piscinas, Fliperama, Escola, Shopping, Praia, Hotel, Conjunto,
  Ginásio, Jardim e o Campo da Crisálida), ligados por 14 escadas de ida e volta;
- câmera de foto com flash e álbum de dez fotos, caderno com mapa que se completa sozinho, seis minijogos completos
  no Fliperama e uma criatura com regra própria em cada andar;
- as imagens e os dois áudios do Setor 05 do site, sem nenhuma resposta dele;
- dois finais, com a volta ao KALI-OS e o álbum em Documentos;
- abre pelo KALI-OS depois da Fita 01, com a senha da etiqueta. O save é separado: um nunca mexe no outro;
- o jogo todo aceita controle, e a fotossensibilidade limita os clarões nas duas fitas.

Versão **3.2** (madrugada de 21/12/2026, feedback do autor jogando a 3.1):

- **parede piscante do elevador**: os painéis internos da frente da cabine (lambri, pintura,
  rodapé, travessa e cantoneiras) estavam exatamente no plano das paredes de aço → z-fighting
  (alternava ~0,21 ↔ ~0,03 na mesma faixa). Montados 2 cm à frente (média de oscilação caiu
  ~130×; fase nova `parede_elevador` 12/12 + `elevador_visual` 35/35);
- **Drifter na chegada pelo elevador**: adormecido é surdo e cego (não acorda por ruído nem
  visão); a grade era amostrada com as portas fechadas (cabine isolada) e ele ficava no
  fallback colado no elevador — agora o `rebuild_navigation` refaz o ponto longe quando a
  grade reconecta; no B2 (sem sala) a caçada volta pelo `activate("chase")` (fase nova
  `chegada_elevador` 37/37);
- **prompt sem barra preta** (nome em branco puro; contraste ok a 1080p), rótulo "criatura"
  sem "(drifter)", volumes gerais/criatura/trilha de caçada mais baixos (recortes fixos nos
  buses, valem para quem já tem settings salvos), e os ajustes de QA;
- **`docs/DIAGNOSTICO-COMPLETO-2026-12-21.md`**: diagnóstico completo do jogo (visual +
  mecânica + lógica) com 38 itens priorizados (0 P0, 15 P1, 23 P2), por sala e com evidências.
- Ajustes de sobra do b02: perfil de aço da soleira deixou de ficar enterrado no piso da
  cabine e as manchas de piso saíram de 0,8 mm para 1,6 mm de altura (fases `diag`/`planes`).

Versão **3.1** (madrugada de 20–21/12/2026): 27 melhorias pedidas pelo autor, todas com QA:

- GUI v6 completa (botões, abas, modais e hover animado) e Opções de jogo de verdade (tela/modo/
  tamanho, renderização, 7 buses de som, câmera, remapeamento de teclas, acessibilidade);
- mapa no M refundido (papel reto, contraste 13:1, 3 resoluções medidas), inventário no TAB e
  tutorial de teclas no corredor (cartaz "OPERAÇÃO DA CÂMERA" + 10 dicas no HUD);
- elevador refeito: cabine procedural (b02), keypad novo em aço (b01), viagem nova — portas
  fecham sem prender a câmera, som de descida + música de elevador, fade, teleporte e chegada
  (b03/b04, 13,8 s);
- Drifter encara fixo e assobia; respawn na sala salva; luz do corredor estável (−95 % de
  oscilação); bateria estilo Outlast; cápsula escura atrás do prompt; bilhete da Glados
  reescrito; bilhete deitado na mesa; laptop que abre; armário de aço; porta da manutenção
  embutida; docs de Linus/Ramais corrigidos; sons novos (UI, porta trancada, elevador,
  assobio) sintetizados no SoundCraft;
- áudio da outra frente: músicas por sala, ambiências refeitas e a voz da Misteriosa.

Versão **3.0**: Capítulo 1 completo (C1–C7: Corredor → Crisálida, Poço de Carga, Lavanderia, Quarto? em
3 cômodos, FITA 01 e FITA 02) mais a **reforma de GUI/missões de 20/12/2026** (F1–F5):

- menu v8 (título em silêncio, criatura só em flash de 1 quadro), SFX de UI em todos os botões;
- desktop KALI-OS v6 em tela cheia, boot/login em tela cheia e sons próprios do sistema;
- missões numa tabela única (`scripts/missions.gd`) com rastreador no HUD, Diário v6 de duas colunas,
  dicas em 3 níveis, destino da missão no mapa e no painel do elevador;
- cones/halos de luz suaves, auditoria de luz por sala com métrica (`light_audit`) e correção das salas
  que fugiam do padrão (corredor da calha estourado; brilho especular duro no Quarto?).

Plano e decisões: `docs/PLANO-REFORMA-GUI-DESKTOP-LUZ-MISSOES-2026-12-20.md`; textos novos para o autor
revisar: `docs/TEXTOS-NOVOS-REFORMA-2026-12-20.md`; números de QA e instaladores: `BUILD_REPORT.md`.

## Créditos

Ver `CREDITS.md`: “Lucas (suikkj)” + autores/licenças de cada pack (CC0/CC BY). Áudio v2:
síntese própria + VSCO-2 Community Edition (CC0); Drifter é asset privado, fora do repositório
e só no build local/entrega aos dois amigos.
