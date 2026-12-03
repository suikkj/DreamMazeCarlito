# Marketplace do Hermes — skills e plugins para o projeto

**Data:** 03/12/2026
**Ferramenta:** `manage_catalog` (busca e instalação no perfil `default`).

## 1. Como busquei

Consultas por palavra-chave, separando plugins e skills:
`godot`, `game`, `gamedev`, `horror`, `first person`, `shader`, `procedural`, `level design`, `sound design`.

Resultado: **não há skill oficial de Godot** no catálogo. Há um ecossistema comunitário grande, com duas
famílias principais:

- `gamedev-skills/awesome-gamedev-agent-skills` — skills curtas e opinativas por área (godot-3d-essentials,
  godot-audio, game-ai, procedural-gen etc.).
- `thedivergentai/game-dev-agentic-skills` — skills de Godot por sistema (3D world building, câmera, animação).
- `jwynia/agent-skills` — godot-best-practices (padrões de GDScript).
- `arjun988/blender-skills` — estética (analog horror, PSX, body horror) para direção de arte.

## 2. Skills instaladas (10)

| Skill | O que entrega | Uso no DreamMaze |
|---|---|---|
| **godot-3d-essentials** | Câmera, luzes, Environment, materiais, GridMap, checklist headless de cena 3D; verificado contra 4.7.2 | Base do `main.gd` (Environment, luzes, materiais) |
| **godot-3d-world-building** | Blocagem de mundo 3D, grid, composição de level | Estrutura do labirinto e das salas |
| **godot-camera-systems** | Câmera em primeira/terceira pessoa, feel, sensibilidade | Player FPS + tremor de mão |
| **godot-audio** | Buses, players 2D/3D, efeitos, loops | Drone, passos, batimento, caçada |
| **godot-best-practices** | Convenções GDScript, signals, resources, save, pooling, anti-patterns | Todo o código |
| **game-ai** | FSM, percepção, steering, A* em grade vs navmesh, armadilhas | "Ele" (AStarGrid2D + FSM) |
| **procedural-gen** | Geração procedural (mapas, salas, conteúdo) | Labirinto braided e distribuição de props |
| **analog-found-footage-horror** | VHS, CRT, found footage: câmera, grão, tracking | Shader VHS + HUD de camcorder |
| **level-design-checklist-skill** | Checklist de revisão de level design | Revisão dos corredores e das salas |
| **game-architecture** | Separação de sistemas, loop, estado, dados | Autoload `Game`, Maze/Room/Player/Entity |

### O que cada uma mudou na prática

- **godot-3d-essentials**: confirmou que o editor tem sol de preview e o runtime não; por isso o
  `WorldEnvironment` e as luzes são criados em código. Também alertou sobre `current` da câmera e
  `material_override`.
- **game-ai**: definiu o uso de `AStarGrid2D` com `DIAGONAL_MODE_NEVER` e a ordem `update()` → marcar sólidos;
  separou percepção (cone + raycast) de decisão (FSM) e de movimento.
- **godot-best-practices**: tipos explícitos, `@onready`, sinais tipados, `is_instance_valid`, save JSON.
- **analog-found-footage-horror**: os cinco princípios (câmera na mão, timestamp, VHS blur/chroma/tracking,
  espaço mundano errado, menos monstro e mais implicação) guiaram o HUD e o shader.

## 3. Skills que existem mas não instalei

- `godot-2d-animation`, `godot-2d-movement`, `godot-characterbody-2d` — o jogo é 3D.
- `godot-animation` — sem personagem animado por enquanto (a criatura é primitiva).
- `godot-asset-generator` — geração de asset por IA; preferi gerar localmente com Python.
- `godot-shaders` / `shader-programming` — o shader VHS é simples; posso instalar se for fazer o passe PSX.
- `ai-behavior-trees-utility-ai` — a FSM de 4 estados não precisa de behavior tree.
- `psx-horror-style`, `horror-style` (Blender) — estética; `analog-found-footage-horror` já cobre o essencial.

## 4. Plugins vistos no catálogo

| Plugin | Por que não instalei |
|---|---|
| **Godot Studio** | Provável integração com editor/ferramentas externas; não sei o que expõe e não é necessário para rodar headless |
| **Gameforge** | Idem; pipeline próprio |
| **Game Dev** | Genérico, sem detalhe |
| **Assetrizz / Tripo / Mixar** | Geração de assets por serviço externo; o projeto gera localmente |
| **Argos / Hermes64 / Swarm Studio** | Não relacionados a Godot |

Se quiser, posso instalar **Godot Studio** numa próxima etapa para inspecionar as ferramentas que ele expõe;
o projeto atual não depende dele.

## 5. Observação importante

As skills comunitárias são **material de referência**, não verdade absoluta. A `godot-3d-essentials` cita
verificação contra 4.7.2 e foi a mais alinhada; ainda assim, todo código foi validado rodando o projeto
(`godot --headless`) e gerando frames reais, não só por leitura da skill.
