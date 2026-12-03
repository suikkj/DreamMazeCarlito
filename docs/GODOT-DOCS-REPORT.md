# Relatório de leitura — documentação Godot 4.7

**Projeto:** DreamMaze: Carlito
**Motor instalado:** Godot **4.7.2.stable.official.ed1daf0bf** (`C:/Users/lucas/tools/godot/4.7.2/`)
**Documentação usada:** cópia offline oficial do branch **4.7** (1.598 páginas HTML, fontes `.rst.txt`), baixada de
`https://nightly.link/godotengine/godot-docs/workflows/build_offline_docs/master/godot-docs-html-stable.zip`
**Método:** baixei e indexei o manual inteiro; li integralmente os capítulos que decidem a arquitetura do jogo
(primeiros passos, GDScript, 3D, física, navegação, áudio, inputs, shaders, viewports, save, export, performance,
organização de cena, Asset Library). As 1.598 páginas incluem a referência de classes, que não foi lida linha a linha —
o que está abaixo é o que foi lido e o que virou decisão de projeto.

## 1. Modelo mental da engine

- Um jogo Godot é uma **árvore de nós**; nós agrupados viram **cenas** (`.tscn`), que são reutilizáveis como
  "prefabs" e podem ser aninhadas. A cena principal é apenas a raiz carregada no boot.
  Fonte: `getting_started/introduction/key_concepts_overview`, `getting_started/step_by_step/nodes_and_scenes`.
- **Sinais** são o mecanismo de desacoplamento (observer pattern). Sinais tipados (`signal x(v: int)`) dão
  autocomplete e evitam erros de string. Fonte: `getting_started/step_by_step/signals`,
  `tutorials/best_practices/scene_organization`.
- **Autoloads** são singletons de verdade: sobrevivem a `change_scene_to_file()`. A documentação recomenda usá-los
  só para serviços (áudio, save, input), não para lógica de jogo.
  Fonte: `tutorials/best_practices/autoloads_versus_regular_nodes`.
- Cenas devem ser **autossuficientes**; comunicação com o contexto por sinais ou injeção de dependência.
  Fonte: `tutorials/best_practices/scene_organization`.

## 2. GDScript

- Linguagem **gradualmente tipada**, sintaxe por indentação, `class_name`, `@export`, `@onready`, `await`.
  Fonte: `tutorials/scripting/gdscript/gdscript_basics`.
- Convenções: `PascalCase` para classes, `snake_case` para variáveis/funções, `ALL_CAPS` para constantes;
  prefixo `_` para privado. Fonte: `tutorials/scripting/gdscript/gdscript_styleguide`.
- `@export` expõe no inspector e serializa junto da cena. Fonte: `gdscript_exports`.
- `Callable` é first-class: métodos podem ser passados como valor (`func` sem chamar). Lambda captura o
  ambiente local **por valor** no momento da criação.
- `await` substituiu `yield`; corrotinas são a forma de sequenciar animações/eventos sem `Timer` manual.

**Decisão:** todo o código do protótipo usa tipos explícitos, sinais tipados e `class_name`; o estado global fica
no autoload `Game`.

## 3. 3D e transformações

- Godot é **Y-up** e **-Z para frente**. `position`/`rotation` são relativos ao pai; `global_position` e
  `look_at()` são mundo.
- **Euler angles têm ordem**; para FPS, girar primeiro em Y (yaw) e depois em X (pitch). No código, o corpo gira
  em Y e a cabeça em X — exatamente para evitar gimbal lock.
  Fonte: `tutorials/3d/using_transforms`.
- Limitações de render: texturas > 8192 px podem falhar; banding é reduzido com debanding ou ruído.
  Fonte: `tutorials/3d/3d_rendering_limitations`.
- Cena 3D precisa de **câmera current**, luz e `WorldEnvironment` no runtime: o sol de preview do editor não existe
  no jogo. Fonte: `tutorials/3d/introduction_to_3d`, `environment_and_post_processing`, `lights_and_shadows`.

**Decisão:** `WorldEnvironment` com fundo cor, ambient color, AgX, glow baixo, neblina e fog volumétrico;
câmera com spot + fill; chão/teto/paredes com `StandardMaterial3D`; `cull_mode = CULL_DISABLED` nas paredes
geradas (a malha é de face única e o winding do `SurfaceTool` não é confiável para os dois lados).

## 4. Física e personagem

- Quatro corpos: `Area3D` (detecção/influência), `StaticBody3D` (cenário), `RigidBody3D` (simulado),
  `CharacterBody3D` (movido por código, com colisão). Fonte: `tutorials/physics/physics_introduction`.
- `CharacterBody3D` **não tem gravidade embutida**: é preciso somar `velocity.y` e chamar `move_and_slide()`.
  `is_on_floor()` só é válido depois do movimento. Fonte: `tutorials/physics/using_character_body_2d` (os
  conceitos valem para 3D).
- Formas primitivas (cápsula, caixa, esfera) são as mais confiáveis para personagens; trimesh é para cenário.
  Fonte: `tutorials/physics/collision_shapes_3d`.
- Raycast por código: `get_world_3d().direct_space_state.intersect_ray()` só é seguro dentro de
  `_physics_process` (o espaço pode estar travado). Fonte: `tutorials/physics/ray-casting`.
- Camadas/máscaras: o jogador é camada 2, cenário 1, interativos 4, criatura 8.

**Decisão:** jogador `CharacterBody3D` (cápsula 0.32 × 1.72), aceleração/atrito manuais, corrida com Shift,
agachar com Ctrl, interação por `RayCast3D` em `Area3D` (camada 4) usando um `Callable` no metadata.

## 5. Geometria procedural e labirinto

- `ArrayMesh` + `SurfaceTool` é o caminho para gerar geometria em runtime; arrays de vértices, normais e UV.
  Fonte: `tutorials/3d/procedural_geometry/arraymesh`.
- `MeshDataTool` serve para alterar geometria existente (faces/arestas), não para gerar do zero.
  Fonte: `meshdatatool`.
- `GridMap` + `MeshLibrary` é o "Lego" de levels; `MultiMeshInstance3D` repete uma malha com performance.
  Fontes: `tutorials/3d/using_gridmaps`, `using_multi_mesh_instance`.
- Colisão de cenário grande: trimesh estático é aceitável; para muitos objetos, formas primitivas.
  Fonte: `collision_shapes_3d`.

**Decisão:** labirinto 21×21, célula 4,2 m, parede 3,1 m; piso/teto/paredes em três superfícies `ArrayMesh`;
colisão única `ConcavePolygonShape3D`; props como `BoxMesh`/`CylinderMesh` com corpos estáticos só nos grandes.
O labirinto é reconstruído a cada saída de sala (custo baixo, estado determinístico pela seed).

## 6. Navegação e IA

- `NavigationServer3D` + `NavigationRegion3D` + `NavigationAgent3D` para navmesh; a navmesh descreve **onde o
  centro do agente pode andar** e ignora colisão/visual. Fonte: `navigation_using_navigationmeshes`,
  `navigation_using_navigationagents`.
- `AStarGrid2D` é melhor para grade: `region`, `cell_size`, `update()`; **`update()` limpa os pontos sólidos**,
  então marque paredes depois. `diagonal_mode` padrão corta cantos; use `DIAGONAL_MODE_NEVER` ou
  `ONLY_IF_NO_OBSTACLES`. Fonte: `tutorials/navigation/navigation_introduction_3d` e a skill `game-ai`.
- IA deve separar percepção (distância/cone/raycast) de decisão (FSM) e de movimento (steering/path).
  Fonte: skill `game-ai` + `navigation_using_navigationagents`.

**Decisão:** criatura "Ele" usa `AStarGrid2D` sobre a grade do labirinto, FSM
`DORMANT → PATROL → LISTEN → HUNT → STUNNED`, visão por cone + raycast e escuta por passos. Sem navmesh bake
em runtime (caro e desnecessário numa grade).

## 7. Áudio

- `AudioStreamPlayer` é não-posicional; `AudioStreamPlayer3D` é posicional; `AudioStreamRandomizer` varia
  pitch/volume. Fonte: `tutorials/audio/audio_streams`.
- Buses em dB: 0 dB é o máximo digital; -6 dB dobra/divide a amplitude; faixa útil -60..0 dB.
  Fonte: `tutorials/audio/audio_buses`.
- Efeitos por bus (reverb, filtro, compressor) e `AudioEffectCapture` para análise.
- WAVs podem ser postos em loop via `AudioStreamWAV.loop_mode`.

**Decisão:** buses `Master`, `Music`, `SFX`, `Creature`, `Ambience`; trilha só no menu; no jogo: drone,
passos, batimento cardíaco, respiração, caçada e stingers. Todo o áudio é sintetizado por nós
(`tools/gen_audio.py`), sem samples de terceiros.

## 8. Input

- Ações no `InputMap` são melhores que teclas cruas; `Input.is_action_pressed()` para estado contínuo e
  `_input()`/`_unhandled_input()` para eventos. Fonte: `tutorials/inputs/input_examples`.
- Captura de mouse: `Input.mouse_mode = MOUSE_MODE_CAPTURED`; liberar em menus/pause.
- O projeto cria as ações em runtime (WASD, Shift, Ctrl, E, F, J, Esc) para não depender de editar o InputMap
  no editor — decisão de protótipo, documentada em `scripts/game.gd`.

## 9. Shaders e pós-processamento

- Pós-processo simples: `CanvasLayer` + `ColorRect` full rect com `ShaderMaterial`; `hint_screen_texture` dá
  acesso ao quadro renderizado; `SCREEN_UV` é a coordenada. Fonte: `tutorials/shaders/custom_postprocessing`,
  `screen-reading_shaders`.
- Para usar o **depth buffer**, o caminho é um `MeshInstance3D` com `QuadMesh` e vertex shader em clip space,
  não um `ColorRect`. Fonte: `tutorials/shaders/advanced_postprocessing`.
- `SubViewport` serve como render target para texturas dinâmicas; útil para baixa resolução e HUD separado.
  Fonte: `tutorials/shaders/using_viewport_as_texture`, `tutorials/rendering/viewports`.
- `CanvasItem` shader só tem acesso ao frame e aos buffers expostos; não há múltiplos passes.
  Fonte: `shader_reference/canvas_item_shader`.

**Decisão:** VHS em `CanvasLayer` (layer 8) com shader `canvas_item` lendo `hint_screen_texture`; HUD em layer 70
(acima do VHS); menu com shader procedural próprio. A resolução 3D é reduzida por `rendering/scaling_3d/scale = 0.62`
para o look PSX; texturas em `NEAREST_WITH_MIPMAPS_ANISOTROPIC`.

## 10. Save, arquivos e export

- `res://` é o projeto (somente leitura no export); `user://` é gravação (Windows:
  `%APPDATA%/Godot/app_userdata/<projeto>`). Fonte: `tutorials/io/data_paths`.
- Save em JSON com `FileAccess` + `JSON.stringify/parse_string` é simples e versionável; `ResourceSaver` é
  alternativa para Resources. Fonte: `tutorials/io/saving_games`, `binary_serialization_api`.
- Export Windows: `data.pck` + binário otimizado; arquiteturas x86_64/x86_32/arm64; requer **export templates**.
  Fonte: `tutorials/export/exporting_for_windows`, `exporting_projects`.
- Export web existe, mas o projeto é desktop (Forward+, VHS, áudio 3D); não é alvo agora.

**Decisão:** save JSON versionado em `user://dreammaze_save.json` (versão 2), com seed, portas, respostas,
notas, inventário, flags, checkpoint e mortes. Save automático em transições e respostas.

## 11. Performance

- Culling: frustum automático; oclusão por `OccluderInstance3D` é mais eficaz em interiores com muitas salas.
  Fonte: `tutorials/3d/occlusion_culling`, `optimizing_3d_performance`.
- Muitos objetos iguais: `MultiMeshInstance3D`; muitos materiais: ordenar por material; transparência custa.
- Luzes com sombra são caras: limitar shadow casting; usar `visibility_range`/LOD.
  Fonte: `tutorials/performance/optimizing_3d_performance`.

**Decisão:** 14 luzes no labirinto, sombra em no máximo 2; sala com 3 luzes, sombra em 1; props sem sombra;
malha em três draw calls; VHS é um único passe 2D; resolução interna 62%.

## 12. Asset Library

- A Asset Library é acessível pelo editor (AssetLib) e pela API pública
  `https://godotengine.org/asset-library/api/asset`.
- O filtro `godot_version` limita pelos metadados declarados pelo autor; muitos addons funcionam em 4.7 mesmo
  marcados 4.3/4.4. Fonte: `community/asset_library/*`, `community/asset_store`.
- Licenças variam (MIT, CC0, CC-BY, GPL); CC-BY exige atribuição, GPL contamina o projeto.

**Decisão:** ver `ASSET-LIBRARY-REPORT.md`. O protótipo não integra addons de terceiros; texturas e áudio são
gerados por nós. Addons candidatos ficam listados para depois.

## 13. O que isso mudou no projeto

| Área | Decisão tomada por causa da documentação |
|---|---|
| Renderer | Forward+ (desktop), sem Compatibility |
| Câmera | yaw no corpo + pitch na cabeça (ordem Y→X) |
| Movimento | `CharacterBody3D` + `move_and_slide`, gravidade manual |
| Labirinto | `ArrayMesh`/`SurfaceTool` + trimesh estático, não GridMap |
| Salas | cenas separadas, teleporte, maze liberado (performance) |
| Criatura | `AStarGrid2D` + FSM, sem navmesh bake |
| Áudio | buses em dB, loops WAV, tudo procedural |
| Pós-processo | `CanvasLayer` + `ColorRect` + `hint_screen_texture` |
| Save | JSON versionado em `user://` |
| UI | `Control` com fontes de sistema (Consolas/Georgia) |

## 14. Fontes lidas (URLs)

Manual 4.7 (todas as páginas abaixo foram abertas na cópia offline; o caminho online equivalente está indicado):

- https://docs.godotengine.org/en/4.7/
- https://docs.godotengine.org/en/4.7/getting_started/introduction/key_concepts_overview.html
- https://docs.godotengine.org/en/4.7/getting_started/step_by_step/nodes_and_scenes.html
- https://docs.godotengine.org/en/4.7/getting_started/step_by_step/instancing.html
- https://docs.godotengine.org/en/4.7/getting_started/step_by_step/scripting_first_script.html
- https://docs.godotengine.org/en/4.7/getting_started/step_by_step/signals.html
- https://docs.godotengine.org/en/4.7/tutorials/scripting/gdscript/gdscript_basics.html
- https://docs.godotengine.org/en/4.7/tutorials/scripting/gdscript/gdscript_styleguide.html
- https://docs.godotengine.org/en/4.7/tutorials/scripting/gdscript/gdscript_exports.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/introduction_to_3d.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/using_transforms.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/3d_rendering_limitations.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/environment_and_post_processing.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/lights_and_shadows.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/occlusion_culling.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/standard_material_3d.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/using_gridmaps.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/using_multi_mesh_instance.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/resolution_scaling.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/procedural_geometry/arraymesh.html
- https://docs.godotengine.org/en/4.7/tutorials/3d/procedural_geometry/meshdatatool.html
- https://docs.godotengine.org/en/4.7/tutorials/physics/physics_introduction.html
- https://docs.godotengine.org/en/4.7/tutorials/physics/collision_shapes_3d.html
- https://docs.godotengine.org/en/4.7/tutorials/physics/ray-casting.html
- https://docs.godotengine.org/en/4.7/tutorials/physics/using_character_body_2d.html
- https://docs.godotengine.org/en/4.7/tutorials/navigation/navigation_introduction_3d.html
- https://docs.godotengine.org/en/4.7/tutorials/navigation/navigation_using_navigationmeshes.html
- https://docs.godotengine.org/en/4.7/tutorials/navigation/navigation_using_navigationagents.html
- https://docs.godotengine.org/en/4.7/tutorials/audio/audio_streams.html
- https://docs.godotengine.org/en/4.7/tutorials/audio/audio_buses.html
- https://docs.godotengine.org/en/4.7/tutorials/inputs/input_examples.html
- https://docs.godotengine.org/en/4.7/tutorials/shaders/custom_postprocessing.html
- https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html
- https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html
- https://docs.godotengine.org/en/4.7/tutorials/shaders/using_viewport_as_texture.html
- https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/canvas_item_shader.html
- https://docs.godotengine.org/en/4.7/tutorials/rendering/viewports.html
- https://docs.godotengine.org/en/4.7/tutorials/rendering/multiple_resolutions.html
- https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html
- https://docs.godotengine.org/en/4.7/tutorials/io/saving_games.html
- https://docs.godotengine.org/en/4.7/tutorials/io/data_paths.html
- https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_windows.html
- https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html
- https://docs.godotengine.org/en/4.7/tutorials/performance/optimizing_3d_performance.html
- https://docs.godotengine.org/en/4.7/tutorials/best_practices/scene_organization.html
- https://docs.godotengine.org/en/4.7/tutorials/best_practices/autoloads_versus_regular_nodes.html
- https://docs.godotengine.org/en/4.7/about/list_of_features.html
- https://docs.godotengine.org/en/4.7/community/asset_library/index.html

Referências de release: https://godotengine.org/releases/4.7 e
https://github.com/godotengine/godot/releases/tag/4.7.2-stable
