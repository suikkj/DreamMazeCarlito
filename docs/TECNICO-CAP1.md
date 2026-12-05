# DOCUMENTO TÉCNICO — CAPÍTULO 1
## “Entre Monstros e Máquinas — As Fitas” · Godot 4.7.2

> **Documento de engenharia.** Este é o documento que define *como* o Capítulo 1 é construído. A narrativa está em `ROTEIRO-CAP1.md`; aqui estão engine, arquitetura, assets, plugins, GUI, áudio, iluminação, performance, cronograma e testes.
>
> **Estado v2 (Dez/2026):** este documento é referência técnica, não o contrato de build. O alvo real é `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`; **não** criar `game/`. O prompt executável é `PROMPT-OPUS-v2.md`. A **seção 8** foi substituída por `UI-ART-DIRECTION.md`; a **seção 10** por `AUDIO-TRILHA-v2.md`; os caminhos, o fluxo de cenas e o `project.godot` de §1.3/§1.4/§1.6 estão superados por `PROMPT-OPUS-v2.md`. O texto antigo fica como histórico e não deve ser seguido.
>
> **Máquina de referência:** Windows 11, Godot 4.7.2-stable em `C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe`.

---

## 0. Resumo executivo

| Item | Decisão |
|---|---|
| Engine | **Godot 4.7.2-stable** (GDScript; sem C# no primeiro ciclo) |
| Renderer | **Forward+** (SDFGI/SSIL/volumetric fog disponíveis) |
| Física | **Jolt Physics** (built-in no 4.7) |
| Resolução base | **1920×1080**, stretch `canvas_items`, aspect `expand` |
| Câmera (fita) | primeira pessoa, filmadora, night vision, bateria |
| Moldura | Eris no Labirinto, laptop do Kali, desktop como menu, “não olhe para trás” |
| Combate | **nenhum**; perseguição, esconderijo, “não olhe” |
| IA | FSM própria + `NavigationAgent3D`; “Director” de tensão |
| Arte | “lo-fi realism”: PBR 1K/2K, low/mid-poly, luz volumétrica, VHS |
| GUI | 4 camadas: viewfinder (fita), CRT (laptop), desktop do Kali (menu), papel |
| Plugins mínimos | Jolt (built-in); Phantom Camera/LimboAI/Dialogic **opcionais** |
| Meta | 1080p 60 fps em GPU média; 2–2,5 h de capítulo |
| Entrega | vertical slice primeiro; depois o capítulo inteiro |

**Frase de arquitetura:** *um jogo de terror de uma pessoa, feito de salas pequenas, um inimigo, uma câmera e muito papel.* Tudo o que não serve a essa frase é escopo.

---

## 1. Engine e decisões de base

### 1.1 Versão e por que 4.7.2

O projeto usa **Godot 4.7.2-stable** (agosto de 2026). É a versão que você já tem instalada, tem Jolt embutido, `AreaLight3D`, `Control.offset_transform_*`, `VirtualJoystick` e o fluxo de Forward+ com SDFGI/SSIL/fog volumétrico. O 4.8 está em RC; **não atualize no meio do capítulo**. Fixe a versão no `project.godot` e no README.

**Comando do editor:**
```bat
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe" --path "C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito" --editor
```

**Comando de execução com log:**
```bat
"C:/Users/lucas/tools/godot/4.7.2/Godot_v4.7.2-stable_win64_console.exe" --path "...\game" --verbose
```

### 1.2 Renderer, física e resolução

| Setting | Valor | Por quê |
|---|---|---|
| `rendering/renderer/rendering_method` | `forward_plus` | SDFGI, SSIL, fog volumétrico, luzes melhores |
| `physics/3d/physics_engine` | `Jolt Physics` | estabilidade de corpos, portas, props |
| `display/window/size/viewport_width` | `1920` | base de UI e de render |
| `display/window/size/viewport_height` | `1080` | idem |
| `display/window/size/window_width_override` | `1280` | janela inicial confortável |
| `display/window/size/window_height_override` | `720` | idem |
| `display/window/stretch/mode` | `canvas_items` | UI escala junto; 3D renderiza na resolução da janela |
| `display/window/stretch/aspect` | `expand` | ultrawide ganha campo de visão, não barras |
| `rendering/anti_aliasing/quality/msaa_3d` | `2` (2×) | serrilhado em grades e canos |
| `rendering/anti_aliasing/quality/screen_space_aa` | `1` (FXAA) | complemento barato |
| `audio/buses/default_bus_layout` | `res://audio/default_bus_layout.tres` | mix organizado |
| `gui/theme/custom` | `res://ui/theme/archive_theme.tres` | uma fonte de verdade visual |

**SDFGI e fog volumétrico não são settings de projeto.** Eles são propriedades do `Environment` (ver §9.4). Não coloque `global_illumination/sdfgi/enabled` nem `environment/volumetric_fog/enabled` no `project.godot`; o `WorldEnvironment` da cena é quem liga/desliga.

**Regra:** se o SDFGI custar mais de 3 ms no seu GPU, desligue-o e use `LightmapGI` nas salas estáticas + `VoxelGI`/`ReflectionProbe` onde precisar. O jogo é indoor e escuro; luz bakeada é mais bonita e mais barata.

### 1.3 Estrutura de pastas

```
res://
  autoload/
    game_state.gd
    audio_director.gd
    scene_loader.gd
    settings.gd
    subtitles.gd
    debug.gd
  scenes/
    asfitas.tscn
    frame/FrameLabyrinth.tscn
    frame/FramePlayer.tscn
    frame/LaptopDesktop.tscn  # v1 = Desktop.tscn (v2)
    frame/TapePlayer.tscn
    player/Player.tscn
    enemy/Ele.tscn
    levels/ch1/corridor.tscn
    levels/ch1/maze.tscn
    levels/ch1/office.tscn
    levels/ch1/lost_found.tscn
    levels/ch1/archive.tscn
    levels/ch1/chapel.tscn
    levels/ch1/nursery.tscn
    levels/ch1/machine_room.tscn
    levels/ch1/quarto.tscn
    levels/ch1/crisalida.tscn
    ui/HUD.tscn
    ui/NoteReader.tscn
    ui/Inventory.tscn
    ui/Pause.tscn
    ui/Keypad.tscn
    ui/Laptop.tscn
    ui/Map.tscn
    ui/Settings.tscn
    ui/MediaPlayer.tscn
    ui/ReadMe.tscn
    ui/DesktopWindow.tscn
  scripts/
    frame/frame_player.gd
    frame/frame_director.gd
    frame/laptop_desktop.gd
    frame/tape_player.gd
    player/player.gd
    player/camera_item.gd
    interactables/interactable.gd
    interactables/door.gd
    interactables/note.gd
    interactables/pickup.gd
    interactables/keypad.gd
    interactables/laptop.gd
    interactables/save_point.gd
    ai/ele.gd
    ai/ele_senses.gd
    ai/threat_director.gd
    systems/puzzle_state.gd
    systems/objective_manager.gd
  assets/
    models/
    textures/
    materials/
    audio/
      music/
      sfx/
      ambience/
      voice/
    fonts/
    ui/
    video/
  resources/
    items/
    notes/
    tapes/
    puzzles/
  shaders/
    vhs.gdshader
    night_vision.gdshader (ou uniform no vhs)
    flicker.gdshader
    dust.gdshader
  tests/
    test_ui_layout.gd
    test_save.gd
    test_ai.gd
```

**Convenções:**
- `snake_case` para arquivos e pastas; `PascalCase` para `class_name` e nós.
- Um `class_name` por script reutilizável; scripts de sala não precisam de `class_name`.
- Sinais no topo do script; `@export` agrupados; `@onready` no fim.
- Nada de `get_node("../../..")` em lógica de jogo; use sinais, grupos ou `@export`.
- Cada sala é uma cena independente, com um `NavigationRegion3D` e um `WorldEnvironment` próprio (ou herda o global).
- Cada puzzle é um nó/serviço com estado explícito; não esconda estado em `bool` de cena.

### 1.4 Fluxo de cenas

> **v2:** o fluxo abaixo é o v2 (Title → Frame → Boot/Login → Desktop). O bloco antigo era `Boot → Frame → LaptopDesktop`; use `PROMPT-OPUS-v2.md` como contrato e este bloco apenas como histórico. **Nomes:** `LaptopDesktop` (v1) = `Desktop.tscn` (v2), instanciado dentro do `SubViewport` do `FrameLabyrinth`; o SubViewport é **1280×960** (não 1024×768).

```
Title (Novo Jogo / Continuar / Opções / Créditos / Sair)
  → FrameLabyrinth (push-in; Eris no laptop)
      → BootSequence (POST / BIOS / KALI-OS)
          → Login (USER: KALI falha → USER: ERIS)
              → LEIA-ME
                  → LaptopDesktop (FITAS; FITA_01)
          → TapePlayer (FITA_01)
              → Chapter1_Intro (tela preta / voz)
                  → Corridor
                      → Maze
                          → Office
                              → LostFound
                                  → Archive
                                      → Chapel
                                          → Nursery
                                              → MachineRoom
                                                  → Quarto
                                                      → Crisalida
                                                          → Tape01_End
                                                              → LaptopDesktop (FITA_02 destravada; bateria 9%)
                                                                  → [Fita 02 / Capítulo 2]
                                                                      → LaptopDesktop (FITA_03 GRAVANDO)
                                                                          → [Fita 03 / Capítulo 3]
                                                                              → LaptopDesktop (FITA_04 — E. FORTUNA) [PROPOSTA, Cap. 3+]
```

**O jogo começa no Title, não na moldura.** O Title é o menu principal (fora da ficção); a moldura é o `NOVO JOGO`; o desktop do Kali é o menu **in-game**; a tela preta é o primeiro frame da `FITA_01`. As fitas 02 e 03 são capítulos futuros; o fluxo acima mostra o esqueleto completo para o menu não precisar ser refeito.

**Transições:** `SceneLoader` com fade de 0,15–0,3 s; para salas grandes, `ResourceLoader.load_threaded_request` e uma tela de “CARREGANDO” em OSD de fita. O jogador nunca vê uma barra de progresso de website.

### 1.5 Autoloads

| Autoload | Responsabilidade | Sinais |
|---|---|---|
| `GameState` | flags, inventário, checkpoint, fita atual, save/load | `flag_changed`, `inventory_changed`, `tape_unlocked` |
| `FrameState` | bateria do laptop, proximidade do “Ele”, fitas assistidas, fita atual, laptop aberto; persiste no save | `battery_changed`, `ele_proximity_changed`, `tape_unlocked` |
| `SceneLoader` | troca de cena com fade, loading, reload | `scene_changed` |
| `AudioDirector` | música por estado, stingers, ducking, ambiência | `music_state_changed` |
| `Settings` | sensibilidade, FOV, volumes, VHS, legendas, idioma | `settings_changed` |
| `Subtitles` | fila de legendas, tempo, prioridade | `subtitle_shown` |
| `Debug` | flags `--novhs`, `--devlight`, `--auto`, `--room N`, `--flow` | — |

**Regra:** autoload não conhece cena. Ele guarda estado e emite sinal; a cena reage. O `GameState` é da fita; o `FrameState` é da moldura — eles se conversam por sinais, nunca por `get_node("../../")`.

### 1.6 Exemplo de `project.godot`

```ini
[application]
config/name="Entre Monstros e Máquinas — As Fitas"
run/main_scene="res://scenes/asfitas.tscn"

[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
window/size/window_width_override=1280
window/size/window_height_override=720
window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[rendering]
renderer/rendering_method="forward_plus"
anti_aliasing/quality/msaa_3d=2
anti_aliasing/quality/screen_space_aa=1

[physics]
3d/physics_engine="Jolt Physics"

[audio]
buses/default_bus_layout="res://audio/default_bus_layout.tres"

[gui]
theme/custom="res://ui/theme/archive_theme.tres"
```

---

## 2. Player e câmera

### 2.1 Árvore do player

```
Player (CharacterBody3D)
  CollisionShape3D (capsule, height 1.8, radius 0.35)
  Head (Node3D, y = 1.62)
    Camera3D (fov 74, near 0.05, far 60)
      InteractRay (RayCast3D, length 2.5, collide_with_areas = true, layer 3)
      CameraItem (Node3D) — filmadora no canto inferior direito
  Footsteps (AudioStreamPlayer3D)
  Breath (AudioStreamPlayer3D)
  CrouchShape (CollisionShape3D)
```

**Por que a câmera no `Head`:** head bob, agachar e o “acordar” tweenam o `Head`, não o `Player`. O corpo não gira no eixo X; só o `Head` (pitch), e o `Player` gira no Y (yaw).

### 2.2 Controller (esqueleto)

```gdscript
extends CharacterBody3D
class_name Player

# Carlito tem 34 anos, mas não é atleta: carrega a câmera, fuma, dorme mal.
@export var walk_speed := 2.2
@export var sprint_speed := 3.8
@export var crouch_speed := 1.4
@export var mouse_sensitivity := 0.0025
@export var gravity := 9.8
@export var head_bob_amount := 0.012
@export var head_bob_speed := 10.0

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var footsteps: AudioStreamPlayer3D = $Footsteps

var cinematic := false
var camera_raised := false
var crouching := false
var stamina := 1.0
var noise := 0.0

func _unhandled_input(event: InputEvent) -> void:
    if cinematic:
        return
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        rotate_y(-event.relative.x * mouse_sensitivity)
        head.rotate_x(-event.relative.y * mouse_sensitivity)
        head.rotation.x = clamp(head.rotation.x, deg_to_rad(-88), deg_to_rad(88))
    if event.is_action_pressed("interact"):
        _try_interact()
    if event.is_action_pressed("camera_toggle"):
        _toggle_camera()

func _physics_process(delta: float) -> void:
    if cinematic:
        velocity = Vector3.ZERO
        return
    if not is_on_floor():
        velocity.y -= gravity * delta
    var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var dir := (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
    var target_speed := walk_speed
    if Input.is_action_pressed("sprint") and stamina > 0.05 and not crouching:
        target_speed = sprint_speed
        stamina = maxf(0.0, stamina - delta * 0.18)
    elif crouching:
        target_speed = crouch_speed
        stamina = minf(1.0, stamina + delta * 0.10)
    else:
        stamina = minf(1.0, stamina + delta * 0.12)
    velocity.x = dir.x * target_speed
    velocity.z = dir.z * target_speed
    move_and_slide()
    _update_head_bob(delta, input.length())
    _update_noise(target_speed, input.length())

func _update_head_bob(delta: float, moving: float) -> void:
    if moving > 0.05 and is_on_floor():
        var t := Time.get_ticks_msec() / 1000.0 * head_bob_speed
        head.position.y = 1.62 + sin(t) * head_bob_amount
    else:
        head.position.y = lerpf(head.position.y, 1.62, delta * 8.0)

func _update_noise(speed: float, moving: float) -> void:
    var target := 0.0
    if moving > 0.05:
        target = 0.25
        if speed >= sprint_speed:
            target = 1.0
        elif crouching:
            target = 0.08
    noise = lerpf(noise, target, delta * 6.0)
    # O Ele lê `noise` via grupo/sinal; não acople o player ao inimigo.
```

**O que falta no esqueleto (e deve ser implementado):**
- Colisão do agachar (trocar a altura da cápsula, com teste de teto).
- `stamina` com HUD diegético (a câmera pisca / a respiração muda; não uma barra).
- `cinematic` para o prólogo, o elevador e as cenas de morte.
- `head.rotation.x` resetado ao sair de uma cena (evita o “snap” para baixo).
- `Input.mouse_mode` capturado ao entrar no jogo; liberado em menus/pausa.

### 2.3 Câmera: feel e “cinematic”

- **FOV 74°** (o padrão de Outlast-like); 80° em sprint; 68° ao filmar/zoom.
- **Sway** leve (0,2°) e **shake** só em eventos (passos do “Ele”, porta batendo, crisálida).
- **Head bob** sutil: 1,2 cm; não é *Call of Duty*; é uma pessoa andando com uma câmera.
- **Cinematic:** `cinematic = true` desliga movimento, look, bob, passos e bateria. Use no prólogo, no elevador, na morte e no final.
- **Prólogo:** a câmera começa em `head.position.y = 0.34`, `rotation.x = -0.7`; tween de 3–4 s para `1.62` e `0.0`; só depois o `camera_raised = true`, o HUD e o VHS ligam. Resetar `head.rotation.x` no fim, senão o primeiro frame de look volta para o chão.

### 2.4 Filmadora, night vision e bateria

**A filmadora não é uma segunda câmera.** É um estado do player + um overlay + um prop:

```gdscript
var camera_raised := false
var night_vision := false
var battery := 1.0  # 0..1

func _toggle_camera() -> void:
    camera_raised = not camera_raised
    $Head/CameraItem.visible = camera_raised
    $HUD/CameraOverlay.visible = camera_raised
    AudioDirector.play_sfx(&"camera_click")
    _apply_fov()

func _toggle_night_vision() -> void:
    if not camera_raised or battery <= 0.005:
        return
    night_vision = not night_vision
    AudioDirector.play_sfx(&"nv_click")
    $HUD/CameraOverlay.set_nv(night_vision)

func _process(delta: float) -> void:
    if camera_raised and night_vision:
        battery = maxf(0.0, battery - delta * 0.007)
        if battery <= 0.0:
            night_vision = false
            $HUD/CameraOverlay.set_nv(false)
            AudioDirector.play_sfx(&"battery_empty")
```

**Regra de design:** a night vision **não** é um spotlight. Ela é um intensificador de tela (shader) sobre a luz prática existente. Se você colocar uma `SpotLight3D` na câmera, vira lanterna e quebra a ficção. A câmera só amplifica o que já está lá.

**Bateria:** 0,7 %/s com NV ligada; recarrega 0,2 %/s com NV desligada; há pilhas espalhadas (1–2 por sala) para o jogador não ficar preso. A bateria é um recurso de **escolha**, não de punição. **v2:** `MECANICAS-v2.md` supersedes estes números; use NV 0,62%/s, recarga 0,055%/s e o limite de 2,60%/s. Os valores 0,7/0,2 ficam como histórico da v1.

**O ritual da câmera:** Carlito é um jovem de 34 anos que ama câmeras. Ao levantar a câmera pela primeira vez, ele limpa a lente com a manga, confere o encaixe da fita e murmura: “Ainda funciona, velha.” Implemente um `AnimationPlayer` de 1,2 s no `CameraItem` (mão -> pano -> lente -> encaixe); o jogador pode pular com `E`. O gesto é a primeira caracterização do personagem e a deixa para o HUD. A câmera tem nome; um botão de comentário (opcional) permite que Carlito fale com ela — e que a forma alegre responda.

### 2.5 Interação

```gdscript
func _try_interact() -> void:
    ray.force_raycast_update()
    if not ray.is_colliding():
        return
    var col := ray.get_collider()
    if col is Interactable and col.can_interact(self):
        col.interact(self)
```

`Interactable` base:

```gdscript
extends Area3D
class_name Interactable

@export var prompt := "Examinar"
@export var required_item: StringName = &""
@export var one_shot := false
@export var hold_time := 0.0

signal interacted(player)

var used := false

func can_interact(player) -> bool:
    if one_shot and used:
        return false
    if required_item != &"" and not player.inventory.has(required_item):
        return false
    return true

func interact(player) -> void:
    if not can_interact(player):
        return
    used = true
    interacted.emit(player)
    _on_interact(player)

func _on_interact(_player) -> void:
    pass
```

**Regras:**
- O prompt é uma linha + keycap (`[E] EXAMINAR`), não um painel flutuante.
- O `RayCast3D` precisa de `collide_with_areas = true` (e `collide_with_bodies = false` se só houver áreas); sem isso ele não vê o `Area3D` do `Interactable`.
- Interação com `hold_time` (ex.: 0,6 s) para portas pesadas e válvulas; um anel de progresso mínimo.
- O `RayCast3D` só colide com a layer `interactable` (layer 3), não com o mundo.
- O `Area3D` do item fica **fora** da folha da porta que se move; senão o prompt some quando a porta abre.

### 2.6 Ruído

O player calcula `noise` (0..1) e emite um sinal/pacote de ruído a cada passo:

```gdscript
signal noise_emitted(position: Vector3, intensity: float)
```

O “Ele” ouve via `ThreatDirector` (não via `get_parent().get_node("Player")`). Passos, portas, itens derrubados, tiros (não há), rádio e sino emitem ruído. O jogador pode **usar** o ruído para distrair.

### 2.7 FramePlayer — a Eris

A moldura tem um player próprio, mais simples que o da fita:

```
FramePlayer (CharacterBody3D)
  CollisionShape3D (capsule 1.7)
  Head (Node3D, y = 1.55)
    Camera3D (fov 70, near 0.05, far 20)
      InteractRay (RayCast3D, 2.0, collide_with_areas = true, layer 3)
  Breath (AudioStreamPlayer3D)
```

- **Sem câmera, sem night vision, sem HUD.** A Eris tem uma lanterna fraca (`SpotLight3D` de 2 m, sem sombra) ou nenhuma; a tela do laptop é a luz principal.
- Movimento lento (1,8 m/s), sem sprint, sem agachar; a moldura é uma cena de tensão, não de fuga.
- `cinematic` no início (a Eris senta), depois livre para olhar e interagir com o laptop.
- O `InteractRay` só vê o laptop e a tampa; o resto é cenário.
- A câmera tem um `head_bob` mínimo e um `sway` de respiração; a Eris está com medo, não correndo.
- O `FrameState` guarda a bateria e a proximidade; o `FramePlayer` não conhece o “Ele” diretamente.
- `FramePlayer` expõe `camera` e `head` como `@onready`; o `FrameDirector` lê `player.camera`.

### 2.8 FrameDirector — “não olhe para trás”

```gdscript
extends Node
class_name FrameDirector

@export var battery := 0.13
@export var drain_per_second := 0.0008
@export var proximity := 0.0
@export var advance_rate := 0.08
@export var retreat_rate := 0.15

@onready var player: FramePlayer = $"../FramePlayer"
@onready var laptop: Node3D = $"../Laptop"
@onready var silhouette: Node3D = $"../EleSilhouette"

func _process(delta: float) -> void:
    if not FrameState.laptop_open:
        proximity = minf(1.0, proximity + advance_rate * delta * 0.5)
        return
    battery = maxf(0.0, battery - drain_per_second * delta)
    FrameState.battery = battery
    var looking_at_screen := _is_looking_at(laptop.global_position, 0.92)
    if looking_at_screen:
        proximity = maxf(0.0, proximity - retreat_rate * delta)
    else:
        proximity = minf(1.0, proximity + advance_rate * delta)
    silhouette.global_position = silhouette.global_position.lerp(
        _silhouette_target(proximity), delta * 2.0)
    FrameState.proximity = proximity
    if proximity >= 1.0:
        _caught()

func _is_looking_at(target: Vector3, threshold: float) -> bool:
    var to := (target - player.camera.global_position).normalized()
    var forward := -player.camera.global_transform.basis.z
    return forward.dot(to) > threshold

func _silhouette_target(p: float) -> Vector3:
    var base := laptop.global_position
    return base + Vector3(0, 0, lerpf(-6.0, -1.2, p))

func _caught() -> void:
    AudioDirector.play_sfx(&"frame_caught")
    SceneLoader.reload_frame()
```

- **A regra:** se o jogador olha para a tela, o “Ele” recua; se olha para trás, avança. A bateria cai enquanto a tela está ligada; fechar a tampa (`FrameState.laptop_open = false`) para o dreno, mas a silhueta avança mais devagar.
- **A morte da moldura não é game over:** a tela apaga, o som de fita, e a cena recarrega no laptop; a `FITA_01` não é perdida.
- **A silhueta** é um `MeshInstance3D` simples (ou um `Sprite3D`), sem IA; ela não persegue, ela espera. O terror é a proximidade, não a corrida.
- **O “Ele” fala** pelos alto-falantes: um `AudioStreamPlayer` no laptop, com filtro de passa-baixa; a voz sai abafada. Ele só fala em dois momentos: quando o jogador olha para trás pela primeira vez e quando a Fita 01 termina.

`FrameState` expõe `battery`, `proximity`, `laptop_open`, `tapes_watched`, `current_tape`; o save grava esses campos junto com o `GameState`.

---

## 3. Interação, inventário e puzzles

### 3.1 Itens

```gdscript
extends Resource
class_name ItemResource

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
@export var icon: Texture2D
@export var mesh: Mesh
@export var stackable := false
```

**Inventário:** lista de chaves (key items), não um grid. O jogador carrega: chave do armário, cabo de válvula, três fusíveis, isqueiro, chave de fenda, pilhas, fitas, a foto, o recibo e o grampo. O inventário é uma **carteira de papel** (`Tab`), com ícones e uma descrição curta; não é um inventário de RPG.

**Examinar:** ao pegar um item, o jogador pode girá-lo (mouse) em uma visão de close-up; isso é onde os detalhes contam (a foto, o grampo, a fita). Use um `SubViewport` com uma `Camera3D` e um `MeshInstance3D`; não é um menu.

**Dependências de itens (a caminhada):**

| Item | Onde encontrar | Usado em |
|---|---|---|
| calendário `12/07` | Escritório | cadeado `0712` (Achados) |
| caderno de transferências | Achados | localização da chave; palavra do Arquivo |
| missal | Capela | `PERDICAO` |
| cartão de hino | Escritório | ordem das velas |
| chave de fenda | Capela (velas) | selo da caixa 13; painel |
| cabo de válvula | Capela (confessionário) | válvula principal |
| chave do armário | Arquivo (caixa 13) | armário do Escritório |
| fusível 1 | Escritório (armário) | painel |
| fusível 2 | Enfermaria (caixa de música) | painel |
| fusível 3 | Arquivo (caixa 13) | painel |
| nota `POEOERR` | Escritório | senha do laptop |
| tabela de Vigenère | Arquivo | senha do laptop |
| ano `2004` | Escritório (foto do peixe) | senha do laptop |
| diagrama das válvulas | Escritório (laptop) | ordem `C → A → B` |
| foto | Escritório (armário) | slot `DELES` |
| recibo | Arquivo (caixa 13) | slot `O QUE NÃO É MEU` |
| grampo | Achados | slot `O QUE NÃO É MEU` |

### 3.2 Tipos de puzzle

| Puzzle | Script | Estado | Entrada | Saída |
|---|---|---|---|---|
| Login do laptop | `laptop.gd` | `username`, `password_hash`, `attempts`, `lockout` | `LineEdit` | abre o desktop; flag |
| Cadeado 0712 | `keypad.gd` | `code := "0712"`, `attempts`, `lockout` | 4 dígitos | abre a gaveta; caderno |
| Porta do Arquivo | `letter_lock.gd` | `word := "PERDICAO"`, `attempts` | 8 letras | abre a porta |
| Velas | `candles.gd` | `order := ["agaleon","piedade","perdicao"]` | interação em ordem | chave de fenda (o cabo está no confessionário) |
| Caixa de música | `music_box.gd` | `sequence := [3,1,4,2,5]` | 5 teclas | fusível 2; cassete |
| Fusíveis | `fuse_box.gd` | `slots[3]`, `powered` | inserir itens | energia |
| Válvulas | `valve.gd` | `order := ["C","A","B"]` | girar com o cabo | fluxo; elevador |
| Slots de memória | `memory_test.gd` | `slots := {"meu": [...], "deles": [...], "nao_meu": [...]}` | arrastar itens | abre a crisálida |

### 3.3 Exemplo: keypad com bloqueio

```gdscript
extends Interactable
class_name Keypad

@export var code := "0712"  # 12/07 em DD/MM; a gaveta pede MMDD
@export var unlock_flag: StringName = &"drawer_open"
@export var max_attempts := 3
@export var lockout_seconds := 60.0
var attempts := 0
var locked_until := 0

func _on_interact(player) -> void:
    if Time.get_ticks_msec() < locked_until:
        AudioDirector.play_sfx(&"keypad_locked")
        return
    var ui := preload("res://scenes/ui/Keypad.tscn").instantiate()
    ui.code = code
    ui.accepted.connect(func():
        GameState.set_flag(unlock_flag, true)
        AudioDirector.play_sfx(&"keypad_ok")
        queue_free()
    )
    ui.rejected.connect(func():
        attempts += 1
        if attempts >= max_attempts:
            locked_until = Time.get_ticks_msec() + int(lockout_seconds * 1000.0)
            attempts = 0
            EleDirector.add_proximity(1)
            AudioDirector.play_sfx(&"keypad_lockout")
    )
    ui.cancelled.connect(func(): pass)
    get_tree().current_scene.add_child(ui)
    get_tree().paused = true
```

**Regra:** o keypad não compara strings no `_process`; ele recebe a entrada e emite `accepted`/`rejected`. O `GameState` guarda a flag; a porta lê a flag. O bloqueio é **soft**: o jogador espera, o “Ele” se aproxima, mas nada é perdido.

### 3.4 Senha de texto (Vigenère)

```gdscript
extends Interactable
class_name Laptop

@export var username := "linus"
@export var cipher_text := "POEOERR"
@export var key := "AGALEON"
@export var suffix := "2004"
@export var expected := "PIEDADE2004"
@export var max_attempts := 3
@export var lockout_seconds := 30.0
var attempts := 0
var locked_until := 0

func submit(user: String, password: String) -> bool:
    if Time.get_ticks_msec() < locked_until:
        return false
    if user.strip_edges().to_lower() != username:
        return _reject()
    if password.strip_edges().to_upper() != expected:
        return _reject()
    GameState.set_flag(&"laptop_open", true)
    AudioDirector.play_sfx(&"laptop_ok")
    return true

func _reject() -> bool:
    attempts += 1
    if attempts >= max_attempts:
        attempts = 0
        locked_until = Time.get_ticks_msec() + int(lockout_seconds * 1000.0)
        EleDirector.add_proximity(1)
    AudioDirector.play_sfx(&"laptop_wrong")
    return false
```

**Nota:** a senha não é validada por dígito; o campo é texto; a UI não mostra “faltam X letras”; o jogador decifra `POEOERR` com a tabela do Arquivo e a chave `AGALEON`, e acrescenta o ano `2004`.

### 3.5 Fechadura de letras

```gdscript
extends Interactable
class_name LetterLock

@export var word := "PERDICAO"
@export var unlock_flag: StringName = &"archive_open"
@export var max_attempts := 3
var attempts := 0

func submit(input: String) -> bool:
    if input.strip_edges().to_upper() == word:
        GameState.set_flag(unlock_flag, true)
        AudioDirector.play_sfx(&"lock_ok")
        return true
    attempts += 1
    if attempts >= max_attempts:
        attempts = 0
        EleDirector.add_proximity(1)
        AudioDirector.play_sfx(&"lock_wrong")
    return false
```

### 3.6 Caixa de música

```gdscript
extends Interactable
class_name MusicBox

@export var sequence := [3, 1, 4, 2, 5]
var input: Array[int] = []
var locked_until := 0

func press(key: int) -> void:
    if Time.get_ticks_msec() < locked_until:
        return
    input.append(key)
    if input.size() > sequence.size():
        input = input.slice(1)
    if input == sequence:
        GameState.set_flag(&"music_box_open", true)
        AudioDirector.play_sfx(&"music_box_ok")
    elif not _is_prefix():
        input.clear()
        locked_until = Time.get_ticks_msec() + 10000
        AudioDirector.play_sfx(&"music_box_wrong")

func _is_prefix() -> bool:
    for i in input.size():
        if input[i] != sequence[i]:
            return false
    return true
```

### 3.7 Slots de memória

```gdscript
extends Interactable
class_name MemorySlots

@export var accepted := {
    &"meu": [&"camera", &"screwdriver"],
    &"deles": [&"photo"],
    &"nao_meu": [&"receipt", &"hairpin"],
}
var placed := {}

func place(slot: StringName, item: StringName) -> bool:
    if item in accepted.get(slot, []):
        placed[slot] = item
        AudioDirector.play_sfx(&"slot_ok")
        return true
    EleDirector.add_proximity(1)
    AudioDirector.play_sfx(&"slot_wrong")
    return false

func is_solved() -> bool:
    return placed.size() == 3
```

### 3.8 Save/load

```gdscript
# autoload/game_state.gd
extends Node

const SAVE_FMT := "user://save_%d.json"
var flags := {}
var inventory: Array[StringName] = []
var checkpoint := "res://scenes/levels/ch1/maze.tscn"
var current_tape := 0

func save_game(slot := 0) -> void:
    var data := {
        "version": 1,
        "tape": current_tape,
        "checkpoint": checkpoint,
        "flags": flags,
        "inventory": inventory,
        "frame": {
            "battery": FrameState.battery,
            "proximity": FrameState.proximity,
            "laptop_open": FrameState.laptop_open,
            "tapes_watched": FrameState.tapes_watched,
        },
    }
    var f := FileAccess.open(SAVE_FMT % slot, FileAccess.WRITE)
    if f == null:
        push_error("Não foi possível abrir o save")
        return
    f.store_string(JSON.stringify(data, "\t"))

func load_game(slot := 0) -> bool:
    var path := SAVE_FMT % slot
    if not FileAccess.file_exists(path):
        return false
    var f := FileAccess.open(path, FileAccess.READ)
    var data = JSON.parse_string(f.get_as_text())
    if typeof(data) != TYPE_DICTIONARY:
        return false
    flags = data.get("flags", {})
    inventory.assign(data.get("inventory", []))
    checkpoint = data.get("checkpoint", checkpoint)
    current_tape = int(data.get("tape", 0))
    var frame: Dictionary = data.get("frame", {})
    FrameState.battery = float(frame.get("battery", 0.13))
    FrameState.proximity = float(frame.get("proximity", 0.0))
    FrameState.laptop_open = bool(frame.get("laptop_open", false))
    FrameState.tapes_watched = frame.get("tapes_watched", [])
    return true
```

**Checkpoints:** entrar em uma sala; pegar um item-chave; antes de uma perseguição; depois de um puzzle. **Autosave** após a porta do elevador sumir. O save é local (`user://`), não é “nuvem”; o jogo é para você e seus amigos. **Moldura:** o save guarda `frame` (bateria, proximidade, laptop aberto, fitas assistidas) junto com o estado da fita; recarregar não re-assiste à Fita 01.

### 3.9 Enigmas cruzados (site ↔ jogo)

Seis puzzles opcionais ligam o site do RAM ao jogo. A **pergunta** fica no site; a **resposta** é lida no jogo (documento, foto, áudio, terminal). O jogo não faz rede e não lê o site: o jogador copia a resposta e digita no site. O site guarda só o digest.

| EC | Script no jogo | Entrada | Saída |
|---|---|---|---|
| EC-01 | `minigames/darkroom_focus.gd` | 3 sliders (foco/exposição/tempo) | foto revelada; verso `JERICÓ — C-11` |
| EC-02 | `minigames/spectrogram.gd` | janela + resolução | frase `ELE ESTÁ ATRÁS DE VOCÊ` |
| EC-03 | `minigames/radio_tune.gd` | dial 131.3 + morse invertido | `45 13 135` |
| EC-04 | `interactables/atomic_vials.gd` | 33/21/29 + tabela periódica | `Ca O S` → `CAOS` |
| EC-05 | `minigames/file_archive.gd` | `camera_04.jpg` → abrir como arquivo | 5 metadados; último `ISSO É UM PURGATÓRIO` |
| EC-06 | `minigames/eight_locks.gd` | 8 minigames em sequência | `TENHAM CORAGEM CÓSMICA` |

**Site:** `puzzles.js` recebe só `brief`, `artifacts` (teaser), `fields` e `hints`; as respostas vão para `_gabarito/answers.json` e o `node tools/selos.mjs` gera os digests de `selos.js`. Se o site ganhar o **Setor 07 — As Fitas**, atualize a contagem de 36 para 42 e os testes; se preferir, use a página `/arquivo-cruzado` e mantenha os 36.

**Anti-brute-force:** as respostas são frases/sequências (nome + ficha, código + dias, três números + palavra, frase de metadado, frase final); o site não tem feedback parcial e pode limitar tentativas; o jogo não pune erro nos puzzles de observação e reinicia só a trava atual no EC-06.

**Assets:** negativo `NEGATIVO — JERICÓ`; rolo `ARQUIVO-03` com espectrograma; rádio da Sala de Máquinas; três frascos + tabela periódica; `camera_04.jpg` + cinco fotos; terminal de 8 travas. Nenhum bloqueia a Fita 01.

**Testes:** `test_cross_puzzle_answers` (as seis respostas existem no jogo e batem com `_gabarito`), `test_darkroom_focus`, `test_spectrogram_phrase`, `test_radio_4513`, `test_atomic_vials_caos`, `test_file_archive_purgatorio`, `test_eight_locks_checkpoint`.

---

## 4. IA do “Ele”

### 4.1 Design antes do código

O “Ele” **não é um zumbi que corre atrás**. Ele é um **curador** que testa o jogador. O objetivo dele é fazer o jogador se entregar, não matá-lo. Por isso:

- Ele **espera** em vez de perseguir sem parar.
- Ele **recua** quando o jogador filma; **avança** quando o jogador olha a olho nu.
- Ele **ouve** ruído, mas não é onisciente; ele investiga o último ponto de ruído.
- Ele **não entra** em salas com o Selo de Agaleon.
- Ele **aparece** em lugares que o jogador já olhou; o “Director” escolhe o momento.
- Ele **fala**; a voz é uma arma, não um efeito.

### 4.2 FSM

```
DORMANT
  → STALK        (jogador entra na área; distância > 12 m)
  → SCRIPTED     (evento de cena)

STALK
  → INVESTIGATE  (ouviu ruído)
  → CHASE        (viu o jogador; ou o jogador olhou demais)
  → RETREAT      (jogador filmou por > 1,5 s)

INVESTIGATE
  → CHASE        (achou o jogador)
  → SEARCH       (chegou ao ponto; não achou)
  → RETREAT      (jogador filmou)

CHASE
  → ATTACK       (distância < 1,6 m)
  → SEARCH       (perdeu de vista por > 4 s)
  → RETREAT      (jogador entrou em sala segura)

SEARCH
  → CHASE        (achou)
  → RETREAT      (tempo > 20 s)

ATTACK
  → SCRIPTED     (morte; reload)

RETREAT
  → STALK        (tempo > 8 s; jogador longe)
  → DORMANT      (jogador em sala segura)
```

### 4.3 Sentidos

```gdscript
extends CharacterBody3D
class_name Ele

enum State { DORMANT, STALK, INVESTIGATE, CHASE, SEARCH, ATTACK, RETREAT, SCRIPTED }

@export var walk_speed := 2.0
@export var chase_speed := 4.4
@export var sight_range := 22.0
@export var sight_angle_deg := 60.0
@export var hearing_range := 16.0
@export var attack_range := 1.6
@export var memory_time := 4.0

@onready var agent: NavigationAgent3D = $NavigationAgent3D
@onready var eyes: RayCast3D = $Eyes
@onready var anim: AnimationPlayer = $AnimationPlayer

var state: State = State.DORMANT
var player: Player
var last_known := Vector3.ZERO
var lost_timer := 0.0
var search_timer := 0.0
var filmed_timer := 0.0
var looked_timer := 0.0

func _physics_process(delta: float) -> void:
    if player == null:
        return
    match state:
        State.STALK: _stalk(delta)
        State.INVESTIGATE: _investigate(delta)
        State.CHASE: _chase(delta)
        State.SEARCH: _search(delta)
        State.ATTACK: _attack()
        State.RETREAT: _retreat(delta)

func _stalk(delta: float) -> void:
    if _can_see_player():
        last_known = player.global_position
        _set_state(State.CHASE)
        return
    if _heard_noise():
        last_known = _noise_position()
        _set_state(State.INVESTIGATE)
        return
    _move_towards(player.global_position, walk_speed, delta)

func _chase(delta: float) -> void:
    if _can_see_player():
        last_known = player.global_position
        lost_timer = 0.0
    else:
        lost_timer += delta
        if lost_timer > memory_time:
            _set_state(State.SEARCH)
            return
    _move_towards(last_known, chase_speed, delta)
    if global_position.distance_to(player.global_position) < attack_range:
        _set_state(State.ATTACK)

func _can_see_player() -> bool:
    var to_player := player.global_position - global_position
    if to_player.length() > sight_range:
        return false
    var forward := -global_transform.basis.z
    if rad_to_deg(forward.angle_to(to_player.normalized())) > sight_angle_deg * 0.5:
        return false
    eyes.target_position = to_local(player.global_position)
    eyes.force_raycast_update()
    return eyes.is_colliding() and eyes.get_collider() == player

func _move_towards(target: Vector3, speed: float, _delta: float) -> void:
    agent.target_position = target
    if agent.is_navigation_finished():
        return
    var next := agent.get_next_path_position()
    var dir := (next - global_position).normalized()
    velocity = dir * speed
    move_and_slide()
    if velocity.length() > 0.1:
        look_at(global_position + Vector3(velocity.x, 0, velocity.z), Vector3.UP)

func _set_state(next: State) -> void:
    state = next
    match state:
        State.CHASE: AudioDirector.set_music("chase"); anim.play("chase")
        State.SEARCH: AudioDirector.set_music("tension"); anim.play("search")
        State.RETREAT: AudioDirector.set_music("explore"); anim.play("retreat")
        State.ATTACK: AudioDirector.play_sfx(&"death")
```

**O que o esqueleto não cobre:** patrulha, pontos de interesse, animação de ataque, morte do jogador, sincronização com o `ThreatDirector`, e o “don’t look” completo. Implemente por partes; o vertical slice só precisa de `STALK` + `CHASE` + `RETREAT`.

### 4.4 O “não olhe” (mecânica assinatura)

Duas leituras do olhar:

1. **Olhar a olho nu:** a câmera está abaixada (`camera_raised == false`), e o jogador aponta o centro da tela para o “Ele”. Isso **alimenta** o inimigo.
2. **Filmar:** a câmera está levantada (`camera_raised == true`) e o centro da tela está no “Ele”. Isso **recua** o inimigo, mas gasta bateria.

```gdscript
# No Ele, por frame:
func _update_gaze(delta: float) -> void:
    if player == null:
        return
    var to_me := (global_position - player.camera.global_position).normalized()
    var cam_forward := -player.camera.global_transform.basis.z
    var dot := cam_forward.dot(to_me)
    var in_view := dot > 0.94  # ~20 graus de tolerância
    var has_los := _has_line_of_sight_to_player()
    if not (in_view and has_los):
        looked_timer = maxf(0.0, looked_timer - delta * 2.0)
        filmed_timer = maxf(0.0, filmed_timer - delta * 2.0)
        return
    if player.camera_raised:
        filmed_timer += delta
        looked_timer = maxf(0.0, looked_timer - delta)
        if filmed_timer > 1.5 and state in [State.STALK, State.CHASE, State.INVESTIGATE]:
            _set_state(State.RETREAT)
    else:
        looked_timer += delta
        filmed_timer = maxf(0.0, filmed_timer - delta)
        if looked_timer > 3.0:
            _set_state(State.CHASE)
        elif looked_timer > 0.8:
            _move_towards(player.global_position, walk_speed, delta)
```

**Regra de ouro:** a mecânica precisa ser legível sem tutorial. O jogador aprende na primeira aparição: olhar = perigo; filmar = alívio; bateria = custo. Se ele não entender em 10 s, o design falhou.

### 4.5 Threat Director

O `ThreatDirector` é um nó por sala (ou autoload) que controla **quando** o “Ele” aparece, a música e a tensão. Ele não é a FSM do inimigo; é o **diretor de cena**.

```gdscript
# scripts/ai/threat_director.gd
extends Node
class_name ThreatDirector

@export var tension := 0.0
@export var min_gap := 20.0
@export var max_gap := 45.0

var timer := 0.0
var ele: Ele
var player: Player

func _process(delta: float) -> void:
    timer += delta
    tension = clampf(tension + delta * 0.01, 0.0, 1.0)
    if timer >= lerpf(max_gap, min_gap, tension):
        _spawn_event()
        timer = 0.0

func _spawn_event() -> void:
    if ele == null or player == null:
        return
    if player.in_safe_room:
        return
    if randf() < 0.6:
        ele.scripted_appearance(_pick_offscreen_point())
    else:
        AudioDirector.play_stinger(&"distant_step")
    tension = maxf(0.0, tension - 0.25)
```

**Onde o Director ajuda:** evita que o “Ele” vire um vizinho chato; cria respiros; escala a tensão com o progresso; escolhe sustos de som quando o inimigo não aparece. **Onde ele atrapalha:** se tentar microgerenciar cada passo; deixe a FSM cuidar do corpo.

### 4.6 Tuning inicial

| Parâmetro | Valor | Nota |
|---|---|---|
| `walk_speed` | 2,0 m/s | mais lento que o jogador andando (2,2) |
| `chase_speed` | 4,4 m/s | mais rápido que o sprint (3,8); o jogador não escapa na corrida |
| `sight_range` | 22 m | corredores longos |
| `sight_angle` | 60° | cone generoso, mas não onisciente |
| `hearing_range` | 16 m | passos normais; sprint a 24 m |
| `attack_range` | 1,6 m | “pega” sem animação de luta |
| `memory_time` | 4 s | persegue o último ponto, não o jogador |
| `search_time` | 20 s | desiste e volta a stalkear |
| `filmed_timer` | 1,5 s | filmar por 1,5 s faz recuar |
| `looked_timer` | 3,0 s | olhar por 3 s faz correr |

**Carlito tem 34 anos, mas vive como se tivesse 60:** não é atleta, carrega a câmera, fuma e dorme mal. Ele anda 2,2 m/s e corre 3,8 m/s; o “Ele” corre 4,4 m/s. O jogador **não ganha na corrida**; ele ganha no esconderijo, no barulho e na câmera. A perseguição é curta, e a sala tem sempre uma saída ou um esconderijo.

---

## 5. Level design

### 5.1 Kit modular

**Grid:** 2 m. **Pé-direito:** 3 m (corredores) / 4 m (salas grandes). **Porta:** 1,1 × 2,2 m. **Corredor:** 2,4–3 m de largura. **Escada:** 0,18 m de espelho, 0,28 m de piso.

| Módulo | Peças | Uso |
|---|---|---|
| Pedra | parede, piso, teto, canto, arco, coluna | corredor, capela, crisálida |
| Concreto | parede, piso, teto, viga, cano, grade | labirinto, arquivo, máquinas |
| Escritório | parede com rodapé, divisória, porta, janela falsa | escritório, observação |
| Hospital | azulejo, cama, biombo, porta de vaivém | enfermaria |
| Industrial | caldeira, passarela, válvula, painel, escada | sala de máquinas |
| Doméstico | papel de parede, carpete, porta de madeira, janela | “Quarto?” (estúdio/darkroom) |
| Props | mesa, cadeira, estante, armário, caixa, laptop, telefone, rádio, TV, fitas | todas |
| Decals | umidade, mofo, mancha, arranhão, sangue seco, papel | todas |

**Regra de ouro:** nada de caixa cinza com uma cor. Um prop hero (mesa, armário, porta, sofá) precisa de pernas, puxadores, molduras, duas famílias de material e uma textura de normal/detalhe. Um prop de blockout pode ser caixa; um prop visto de perto, não.

### 5.2 Os nove locais — ficha técnica

| Local | Tamanho | Kit | Luz | Navegação | Perigo | Save |
|---|---|---|---|---|---|---|
| Corredor de Pedra | 4 × 24 m | pedra | 1 lâmpada industrial + practical | linear | nenhum | não |
| Labirinto | 40 × 40 m | concreto + escritório | fluorescentes, 40% queimadas | grid + 3 loops | vulto scriptado | sim |
| Escritório | 8 × 7 m | escritório | lâmpada de mesa + teto | 1 sala | nenhum (selo) | sim |
| Achados e Perdidos | 18 × 12 m | industrial + prateleiras | 1 lâmpada + luz de emergência | 3 corredores | perseguição | sim |
| Arquivo | 20 × 14 m | concreto + estantes compactas | fluorescente | 4 corredores | aparição | sim |
| Capela | 12 × 10 m | pedra + azulejo | velas + claraboia falsa | 1 sala | nenhum (selo) | sim |
| Enfermaria | 24 × 10 m | hospital | fluorescente piscando | corredor + quartos | “não olhe” | sim |
| Sala de Máquinas | 20 × 16 m | industrial | vermelha + vapor | passarelas | perseguição | sim |
| “Quarto?” / Crisálida | 8 × 8 m + 12 × 12 m | estúdio/darkroom + casa sem escadas + metal/ouro | luz vermelha + dourado doente | linear | final | sim |

**Dimensões de gameplay:** o jogador anda 2,2 m/s (corre 3,8); um corredor de 24 m leva ~11 s; uma sala de 20 × 14 m leva 15–25 s para atravessar. O “Ele” a 4,4 m/s cruza a mesma sala em 7–12 s. O jogador não ganha na corrida; ele ganha no esconderijo. As rotas de fuga precisam ter 2 saídas ou um esconderijo a cada 8–10 m.

### 5.3 Fluxo e backtracking

- O **Labirinto** é o hub: o jogador volta a ele depois de cada item, mas as portas mudam (o “Ele” fecha uma, abre outra). Não é um metroidvania; é um labirinto que se reorganiza com o progresso.
- **Atalhos:** depois de abrir o Arquivo, uma porta lateral liga o Arquivo ao Labirinto; depois da Capela, uma escada liga a Capela ao Escritório. O jogador não precisa refazer o caminho inteiro.
- **Portas one-way:** o elevador do prólogo, a porta da crisálida e a porta do “Quarto?”. O jogador sente o funil.
- **Salas seguras:** escritório e capela. O “Ele” não entra; o jogador pode salvar, ler, respirar. A música muda; a luz é quente; o ritmo desacelera.

### 5.4 Iluminação

**Três zonas de cor** (também na arte):
- **Fria:** pedra/concreto; `Color(0.05, 0.07, 0.09)`; luz de sódio/fria; névoa azulada.
- **Quente:** madeira/âmbar; `Color(0.09, 0.07, 0.05)`; lâmpada incandescente; poeira.
- **Doente:** verde/ouro; `Color(0.06, 0.08, 0.05)`; fluorescente esverdeada; ouro doente na crisálida.

**Método:**
- `LightmapGI` para 80% das salas estáticas (parede, piso, props fixos). Bake com `lightmap_gi` e `LightmapProbe` para os props dinâmicos.
- `SDFGI` só nas salas grandes (labirinto, máquinas, crisálida) e se o custo couber; senão, `VoxelGI` ou `ReflectionProbe`.
- `OmniLight3D`/`SpotLight3D` para practicals; `shadow_enabled = true` só nas luzes que importam (orçamento: 4–6 sombras por sala).
- `FogVolume` para névoa localizada (capela, máquinas, crisálida); `Environment.volumetric_fog` para a névoa global.
- `Decal` para umidade, mofo, manchas, arranhões; `GPUParticles3D` para poeira e vapor (poucas partículas; 100–300).
- `FlickerLight` script: ruído de baixa frequência + falhas; não pisca em 60 Hz (epilepsia).
- `AreaLight3D` (novo no 4.7) para luz de área em janelas falsas e painéis; cuidado com o custo.

**Orçamento de luz:** 8–12 luzes dinâmicas por sala; 4–6 sombras; 1 `WorldEnvironment` por cena; `glow` suave (0,3–0,5); `SSAO`/`SSIL` ligados; exposição fixa (sem auto-exposure, que arruína o terror).

### 5.5 Navegação, oclusão e LOD

- `NavigationRegion3D` por sala; bake com `cell_size = 0.25`, `cell_height = 0.25`, `agent_radius = 0.4`, `agent_height = 1.8`.
- `NavigationObstacle3D` para props dinâmicos (portas, caixas); não rebake a cena inteira por causa de uma cadeira.
- `OccluderInstance3D` para paredes, estantes e portas; bake uma vez por sala.
- `GeometryInstance3D.visibility_range_begin/end` para props pequenos; LOD automático para meshes importadas; `MultiMeshInstance3D` para cadeiras, caixas, lâmpadas repetidas.
- **Teste de navegação:** um `NavigationAgent3D` de teste que vai do spawn ao objetivo; se ele ficar preso, o bake está errado.

### 5.6 Blockout primeiro

1. Cinza: paredes/pisos com `GridMap` ou cenas modulares; escala real; portas; corredores.
2. Jogue: o corredor é escuro o suficiente? O objetivo é visível? A fuga tem 2 saídas?
3. Marque as luzes práticas com `Marker3D`; marque os esconderijos; marque os saves.
4. Só então faça a arte: materiais, props, decals, luz bakeada.
5. **Nunca** comece pela arte de uma sala que você não jogou no blockout.

---

## 6. Arte e assets

### 6.1 Direção de arte

**“Lo-fi realism”:** não é PS1; não é AAA. É uma produção dos anos 2000 vista por uma câmera de 2003:
- Geometria low/mid-poly (5k–20k tris em props hero; 200–800 tris em módulos).
- Texturas PBR 1K/2K; normal maps com detalhe; roughness; metallic; umidade.
- Iluminação bakeada + practicals; névoa; poeira; decals; grime.
- Pós-processamento VHS: grain, chroma, scanlines, vignette, tracking; **sutil**.
- Paleta com três zonas (fria, quente, doente); não deixar o VHS achatar tudo em oliva.

**O que evitar:** low-poly tipo Roblox em props hero; materiais lisos sem normal; luz plana; UI de website; tipografia padrão; pós-processamento que deixa tudo verde-cinza.

### 6.2 Orçamento de assets

| Slot | Tris | Texturas | Materiais |
|---|---|---|---|
| Módulo de parede/piso | 200–800 | 1K/2K trim sheet | 1–2 |
| Prop hero (mesa, armário, porta) | 5k–20k | 1K/2K | 2–3 |
| Prop de suporte (caixa, cadeira) | 1k–5k | 1K | 1–2 |
| Personagem “Ele” | 20k–40k | 2K | 4–6 |
| Braços/câmera do player | 3k–8k | 1K | 2 |
| Arma/pistola? | não há | — | — |

**Cena:** < 2.000 draw calls; < 2M triângulos; < 3 GB de texturas; 1080p 60 fps. Se estourar, corte props, não a luz.

### 6.3 Jogos instalados — o que existe de verdade

Eu inspecionei a biblioteca. **Instalados e com arquivos**: *IMSCARED*, *Outlast*, *Stigmatized Property* e *Please Love My Computer Game*. O resto aparece na lista da Steam, mas está com 0–5 MB (não baixado) — não conte com assets deles sem instalar.

| Jogo | Caminho | Estado | O que pegar | Como extrair |
|---|---|---|---|---|
| **IMSCARED** | `F:/SteamLibrary/steamapps/common/Imscared` (104 MB) | instalado | `data.win` (sprites, sons, fontes, UI); `models/maps/mod_map_labyrinth.gmmod` (referência de labirinto); `models/doors/*.gmmod`; `branch/doesit.png`; `.lang` (tom) | **UndertaleModTool** (GameMaker) |
| **Outlast** | `F:/SteamLibrary/steamapps/common/Outlast` (3,8 GB) | instalado | `OLGame/CookedPCConsole/*.upk` (meshes, texturas, materiais); `Asylum_Exterior_*`, `AdminBlock_*`; `*_Snd.upk`/`AkAudio.upk` (Wwise); `Movies`; `Localization/PTB` | **UE Viewer (umodel)**; áudio Wwise com **wwiseutil/vgmstream** |
| **Stigmatized Property 事故物件** | `F:/SteamLibrary/steamapps/common/Stigmatized Property  事故物件` (3,0 GB) | instalado | `Stigmatized Property_Data/sharedassets*.assets`, `resources.assets` (texturas, meshes, sons); `Assembly-CSharp.dll` (referência de mecânica/UI); `Bakery` (lightmaps) | **AssetRipper** / **AssetStudio** |
| **Please Love My Computer Game** | `F:/SteamLibrary/steamapps/common/Please Love My Computer Game` (1,4 GB) | instalado | `www/data`, `www/js`, `www/img`, `www/audio`, `www/movies` (meta-horror de desktop, janelas falsas, erros, fontes, sons) | RPG Maker MV/NW.js: inspecionar `data/*.json`, `js/plugins.js`; alguns assets podem estar empacotados |
| Phasmophobia | `F:/.../Phasmophobia` / `C:/...` | 1,8–2,2 MB (não baixado) | IA de fantasma, journal, evidências, áudio | instalar; Unity → AssetRipper |
| Control | `F:/.../Control` / `C:/...` | 0 (não baixado) | brutalismo, escritório/lab, UI, luz | instalar; Northlight → difícil; usar como referência |
| The Room Two | `C:/.../TheRoomTwo` | 24 KB (não baixado) | puzzles táteis, caixas, fechaduras, UI | instalar; Unity → AssetRipper |
| The Forest | `C:/.../The Forest` | 2,0 MB (não baixado) | horror de sobrevivência, base, IA | instalar; Unity → AssetRipper |
| Resident Evil 2/4/7/Village/Requiem | `F:/...` / `C:/...` | 2,8–43 MB (não baixado) | inventário, puzzles, save room, portas, UI | instalar; RE Engine/REtool (mais difícil) |
| TheBackroomsLostTape | `F:/...` | 0 (não baixado) | liminar, fluorescente, VHS | instalar; engine a confirmar |
| Half-Life 2 / Portal 2 | `F:/...` | 0 / 93 KB (não baixado) | props industriais/lab, UI, sons | instalar; Source SDK/VPK |
| The Outlast Trials | `F:/...` | 5 KB (não baixado) | perseguição/co-op, UI | instalar; UE5 → FModel |
| The Witness | `F:/...` | 0 (não baixado) | design de puzzle, UI mínima | instalar; Unity → AssetRipper |

**O que eu pegaria primeiro (em ordem):**

1. **IMSCARED** — é o mais próximo da vibe “terror simples indie”. `data.win` contém o jogo inteiro: sprites, sons, fontes, textos, a lógica de “não olhe”, os sustos de quarta parede. Use como **referência de design** e, se quiser, como placeholder de sons/UI. O `mod_map_labyrinth.gmmod` é uma referência direta para o labirinto.
2. **Outlast** — a filmadora, a bateria, a respiração, os passos, as portas, o asilo. Exporte com `umodel`: meshes/texturas para props de laboratório e corredores; `*_Snd.upk` para áudio (Wwise). Use os sons como placeholder e substitua os hero por CC0 se for compartilhar.
3. **Stigmatized Property** — o terror japonês de apartamento; a luz, o silêncio, o cotidiano errado. Exporte com AssetRipper: props domésticos, texturas, sons, UI. Ótimo para o “Quarto?” e para a Enfermaria.
4. **Please Love My Computer Game** — o meta-horror de desktop; ideal para o laptop do Linus, as janelas falsas, os erros de sistema, a estética de “arquivo”. Inspecione `www/data` e `www/js`.

**Aviso de direitos:** você disse que o jogo é pessoal e sem fins monetários; para uso privado, tudo bem usar placeholders. Se um dia compartilhar publicamente, troque os assets extraídos por CC0/CC-BY e mantenha um `CREDITS.md` com o que veio de onde. O documento não vai te impedir; só registra a diferença.

### 6.4 Assets gratuitos (para o que não vale a pena extrair)

| Slot | Fonte | Licença | Nota |
|---|---|---|---|
| Móveis/props hero | **Poly Haven** (`polyhaven.com`) | CC0 | escaneado, PBR; 1K/2K |
| Paredes/pisos/metais | **ambientCG** (`ambientcg.com`) | CC0 | seamless; normal/roughness |
| Portas/cofres | **tevy.dev** | CC0 | GLB métrico; pivôs |
| Props detalhados | **Sketchfab** (CC0/CC-BY) | variável | checar licença por asset |
| Blockout | **Kenney** (`kenney.nl`) | CC0 | ótimo para testar; não para hero |
| Low-poly estilizado | **Quaternius** / **Poly Pizza** | CC0 | suporte/blockout |
| Áudio | **Freesound** | CC0/CC-BY | checar licença; normalizar |
| Música | **OpenGameArt** | CC0/CC-BY | ou compor |
| Ícones | **Game-icons.net** | CC-BY | crédito |
| Fontes | **Google Fonts** | OFL | Cinzel, Cormorant, IBM Plex Mono, Special Elite |
| Animações | **Mixamo** | Adobe | protótipo; verificar termos |
| HDRIs | **Poly Haven** | CC0 | para janelas falsas/reflexos |

**Regra de ouro do `game-asset-sourcing`:** um asset “free” não é automaticamente bom. Para props hero, use escaneado/mid-poly com hardware real; Kenney é para blockout. Um porta ou armário low-poly lê como Roblox e derruba a produção inteira.

### 6.5 Ferramentas

| Ferramenta | Uso |
|---|---|
| **Blender** | modelagem, UV, rig, export GLB |
| **Material Maker** | materiais procedurais PBR |
| **ArmorPaint / Substance** | texturização |
| **GIMP / Krita** | texturas, UI, papel |
| **Audacity** | edição de áudio, loops, normalização |
| **FFmpeg** | conversão para OGG, vídeo, extração |
| **AssetRipper / AssetStudio** | Unity |
| **UE Viewer (umodel)** | Unreal Engine 3/4 |
| **FModel** | Unreal Engine 4/5 |
| **UndertaleModTool** | GameMaker (`data.win`) |
| **Source2Viewer** | Source 2 (Deadlock) |
| **vgmstream** | áudio de jogos (WEM/ADX/etc.) |
| **wwiseutil** | bancos Wwise |
| **Noesis** | modelos/texturas variados |
| **Texconv** | texturas DDS → PNG |

### 6.6 Asset ledger

Crie `assets/CREDITS.md` com uma linha por asset:

```
| Arquivo | Origem | Autor | Licença | Data | Uso |
|---|---|---|---|---|---|
| wall_concrete_01 | ambientCG | ambientCG | CC0 | 2026-12-04 | módulo |
| footstep_stone_03 | Freesound/12345 | fulano | CC0 | 2026-12-04 | SFX |
```

Sem ledger, em 3 meses você não sabe o que pode usar. O ledger é parte do projeto, não burocracia.

---

## 7. Plugins e bibliotecas

### 7.1 Stack mínimo (recomendado)

| Plugin | Versão | Status em 4.7.2 | Uso | Instalação |
|---|---|---|---|---|
| **Jolt Physics** | built-in | **nativo** | física 3D | Project Settings → Physics → 3D → Jolt |
| **Dialogic 2** | 2.0 Alpha 14 (verificar) | **verificar** | diálogos ramificados/legendas | AssetLib/GitHub; se falhar, use um sistema próprio |
| **Phantom Camera** | 0.11.0.4 | **verificar** | câmeras de cutscene/segurança | Asset Store/AssetLib |
| **LimboAI** | 1.8.1 (4.6+) | **verificar** | behavior tree/FSM visual | Asset Library/GitHub |
| **GUT** | 9.x (verificar) | **verificar** | testes unitários | AssetLib |
| **AssetPlacer** | (verificar) | **verificar** | dressing de level | AssetLib |

### 7.2 O que eu realmente usaria

- **Jolt**: sim, sem pensar. É built-in e melhora a estabilidade de portas, corpos e props.
- **Phantom Camera**: **opcional**. O jogo é primeira pessoa; a câmera principal é custom. Use Phantom Camera só para cutscenes, câmeras de segurança e o “elevador” — e só se ela estiver estável no 4.7. Caso contrário, `AnimationPlayer` + `Tween` resolve.
- **LimboAI**: **opcional**. Um inimigo só não precisa de behavior tree; uma FSM de 8 estados é mais simples de debugar. Se você quiser visualizar o comportamento, LimboAI ajuda; mas ele adiciona uma dependência C++ que precisa ser recompilada para exportar. Para o primeiro capítulo, **não use**.
- **Dialogic**: **opcional**. O jogo tem poucas falas lineares (a Voz, o Carlito, a Oribela). Um sistema próprio de `VoiceLine` + `Subtitles` é 100 linhas e não quebra. Use Dialogic só se houver diálogo ramificado (não há no Cap. 1).
- **GUT**: **opcional**. Bom para testar save, inventário e puzzles; mas o `--headless --script` já cobre o essencial.
- **AssetPlacer**: **opcional**. Ajuda a vestir as salas; mas `GridMap` + cenas modulares bastam.

**Decisão:** o stack do Cap. 1 é **Godot puro + Jolt**. Plugins entram só se resolverem um problema real; cada plugin é uma superfície de bug e uma dependência de export.

### 7.3 Como instalar/verificar

1. Abra o **AssetLib** no editor (ou o **Asset Store** novo, se o 4.7 já o usa).
2. Procure o plugin; leia a versão declarada; se só declarar 4.6, abra a issue/repo e veja se há suporte a 4.7.
3. Instale em um **projeto de teste** separado, não no projeto principal.
4. Rode o projeto; exporte um build Windows de teste; veja se o plugin sobrevive ao export.
5. Só então copie para `addons/` do projeto principal e fixe a versão no README.
6. **Nunca** atualize um plugin no meio de uma milestone.

### 7.4 O que evitar

- **Terrain3D / ProtonScatter**: o jogo é indoor; não precisa.
- **GodotSteam**: não há multiplayer/Steam no Cap. 1.
- **Sistemas de inventário de RPG**: o inventário é de chaves, não de 40 itens.
- **Pacotes de “ultimate horror kit”**: trazem 200 assets genéricos que parecem estoque; pioram a direção de arte.
- **Shaders pagos de VHS**: o shader da seção 9 é suficiente; um pacote pode ser referência, não dependência.

---

## 8. UI / GUI

### 8.1 Quatro camadas de material

| Superfície | Material | Função | Onde |
|---|---|---|---|
| **HUD** | viewfinder de filmadora | REC, timecode, bateria, prompt, legenda | `CanvasLayer` 70 (fita) |
| **Terminal** | CRT dentro do mundo | laptop do Linus, keypad, câmeras | `SubViewport` / `Control` (fita) |
| **Desktop** | desktop do laptop do Kali | menu, fitas, LEIA-ME, player, settings | `SubViewport` (moldura) |
| **Papel** | folha física | notas, fichas, mapas, fotos | `Control` full-screen (fita) |

**Regra:** não use o mesmo painel para as quatro. O HUD é câmera; o terminal é CRT; o menu é o **desktop do Kali**; a nota é papel. O VHS é só o filtro dos arquivos; o desktop tem o seu próprio CRT. Isso é o que separa “jogo” de “website com tema escuro”.

### 8.2 Tipografia e paleta

| Papel | Fonte | Uso |
|---|---|---|
| Display | **Cinzel** (SemiBold) | título, menu, “FITA 01” |
| Prosa | **Cormorant Garamond** | descrições, cartas, créditos |
| Mono/OSD | **IBM Plex Mono** | timecode, terminal, HUD, botões |
| Papel | **Special Elite** | notas datilografadas, bilhetes |

**Paleta:**
- `#0B0B0C` — preto de fundo.
- `#D8D1BC` — osso (texto principal).
- `#B3261E` — vermelho da Voz / REC.
- `#6E8B7A` — verde-hospital.
- `#C9A227` — ouro doente.
- `#3A4A52` — azul-aço.
- `#8C8375` — cinza-papel.

**Regras:** 18 px de corpo a 1080p; 14 px só para metadados; nunca 9–11 px. Contraste mínimo 4.5:1; legendas com sombra/backplate; nada de fonte condensada genérica.

### 8.3 Telas

**O laptop do Kali — o desktop.** A moldura é 3D: a Eris sentada no escuro, o laptop na frente, a tela como única luz. O desktop é um `SubViewport` 4:3 **1280×960** (v2: `Desktop.tscn`) renderizado no monitor do laptop, com um shader de CRT (`crt.gdshader`). O wallpaper é a foto do Kali e da Eris. O desktop tem:

```
FITAS
  FITA_01 — C. PASCOAL        [ABRIR]
  FITA_02 — O. NARCISO        [BLOQUEADA ATÉ A 01]
  FITA_03 — K. MINERVA        [GRAVANDO]
LEIA-ME.txt
PLAYER
SISTEMA
LIXEIRA
DESLIGAR
```
- Foco: barra à esquerda + `>`; sem cards; o mouse é o cursor do OS; o teclado é o da Eris.
- A barra de tarefas mostra `13%` de bateria, a hora `03:13` e o ícone de rede morto.
- O `LEIA-ME` é um arquivo de texto; abre em tela cheia **antes** do desktop, com o texto do Kali; o jogador pode fechar e ver os ícones. É a primeira coisa que ele lê.
- O `FITA_03` está `GRAVANDO`: o tamanho do arquivo aumenta, o ponto `REC` pisca, e clicar mostra “O arquivo está em uso. Não é possível reproduzir enquanto a gravação não terminar.” Não há senha; a gravação fecha no Cap. 3. É a fita do Kali (câmera no peito).
- `DESLIGAR` fecha o laptop; o Labirinto fica escuro; o “Ele” se aproxima; o jogador pode reabrir. Não é um “quit” de jogo; é uma ação da ficção. O quit real fica no `SISTEMA`.
- O desktop não tem um “menu de jogo” separado: o menu é ele. As configurações são uma janela do OS (`SISTEMA > CONFIGURAÇÕES`).
- O VHS não cobre o desktop; o CRT do laptop é mais leve (scanlines, phosphor, curvatura, glare). O VHS completo é só quando a fita abre.

**Seleção de fita:** os três arquivos na pasta `FITAS`; a fita em gravação é um ícone com `REC`; a descrição aparece na barra de status, não em um card. Nada de grid de cards com sombra.

**A moldura 3D:** a Eris está sentada em um banco de metal; o laptop em cima de uma caixa; o power bank; o casaco da T.U.R.; a poça; a porta atrás. A tela ilumina o rosto e as mãos da Eris (se você modelar as mãos; senão, a luz no teclado). A silhueta do “Ele” fica no limite da luz; ela avança quando o jogador olha para trás e recua quando ele volta para a tela. A bateria cai; o fan do laptop é o metrônomo.

**HUD:** cantos, não centro.
- Canto superior esquerdo: `● REC` piscando, `SP`, timecode.
- Canto superior direito: `BAT ██████░░░░` (segmentos), `NV` quando ligado.
- Canto inferior esquerdo: nome da sala (2–3 s ao entrar, depois some).
- Canto inferior direito: prompt `[E] EXAMINAR` + keycap; nada de painel.
- Centro: ponto de foco mínimo; sem crosshair de tiro.
- Legendas: duas linhas, acima do prompt; fundo escuro translúcido; não colidir.

**Note reader:** a folha ocupa a tela; textura de papel; dobras; mancha de café; Special Elite; o texto aparece com typewriter; `Esc` fecha; o mundo pausa; o HUD some. Não é um `AcceptDialog`.

**Laptop do escritório (dentro da fita):** tela de login falsa (Windows 7/XP), com `Usuário` e `Senha`; `LineEdit` com foco; `Enter` envia; `Esc` sai; após login, um desktop com ícones; os arquivos abrem em uma janela CRT; o jogador pode fechar. O laptop é um `SubViewport` 4:3 no mundo, com um `Camera3D` no monitor; se o `SubViewport` custar, use um full-screen com bezel de CRT. Não confundir com o laptop da moldura (o do Kali), que é o menu **in-game**; o menu principal é o `Title`.

**Keypad:** 3×4, botões físicos; display de 4 dígitos; `*` cancela; `#` confirma; som de beep; vermelho/verde; sem mouse obrigatório (setas + Enter).

**Pausa do player (dentro da fita):** a barra do player de mídia, ancorada embaixo; `|| PAUSA`, `FITA_01 // PAUSA`, timecode; o mundo congela; `Esc` abre; “Sair da fita” volta ao desktop. Não é deck de VCR nem modal central. **Pausa da moldura:** fechar a tampa do laptop; a tela apaga; o “Ele” se aproxima; reabrir. As configurações são uma janela do OS.

**Settings:** convencional e acessível: vídeo (brilho, qualidade, VHS, grain, FOV), áudio (master/música/SFX/voz), controles (sensibilidade, inverter Y, rebind), acessibilidade (legendas, contraste, flashes, escala de UI), idioma. Não esconda settings atrás de puzzle. Na moldura, é uma janela do desktop (`SISTEMA > CONFIGURAÇÕES`); na fita, é a pausa do player.

### 8.4 Tema (esqueleto)

```gdscript
# ui/theme/archive_theme.gd
class_name ArchiveTheme

const FONT_DISPLAY := preload("res://assets/fonts/Cinzel-SemiBold.ttf")
const FONT_PROSE := preload("res://assets/fonts/CormorantGaramond-Regular.ttf")
const FONT_MONO := preload("res://assets/fonts/IBMPlexMono-Regular.ttf")
const FONT_PAPER := preload("res://assets/fonts/SpecialElite-Regular.ttf")

const INK := Color("#D8D1BC")
const RED := Color("#B3261E")
const GOLD := Color("#C9A227")

static func build() -> Theme:
    var t := Theme.new()
    t.default_font = FONT_MONO
    t.default_font_size = 18

    t.set_type_variation(&"Title", &"Label")
    t.set_font("font", &"Title", FONT_DISPLAY)
    t.set_font_size("font_size", &"Title", 64)
    t.set_color("font_color", &"Title", INK)

    t.set_type_variation(&"MenuAction", &"Button")
    t.set_font("font", &"MenuAction", FONT_PROSE)
    t.set_font_size("font_size", &"MenuAction", 24)
    t.set_color("font_color", &"MenuAction", INK)
    t.set_color("font_hover_color", &"MenuAction", GOLD)
    t.set_color("font_focus_color", &"MenuAction", GOLD)
    t.set_stylebox("normal", &"MenuAction", StyleBoxEmpty.new())
    t.set_stylebox("hover", &"MenuAction", StyleBoxEmpty.new())
    t.set_stylebox("pressed", &"MenuAction", StyleBoxEmpty.new())
    var focus := StyleBoxFlat.new()
    focus.bg_color = Color(0, 0, 0, 0)
    focus.border_width_left = 3
    focus.border_color = GOLD
    t.set_stylebox("focus", &"MenuAction", focus)

    t.set_type_variation(&"NoteBody", &"RichTextLabel")
    t.set_font("normal_font", &"NoteBody", FONT_PAPER)
    t.set_font_size("normal_font_size", &"NoteBody", 22)
    t.set_color("default_color", &"NoteBody", Color("#1B1712"))

    return t
```

**Gotchas do 4.7:**
- `CanvasLayer` **não tem** `theme`; aplique o Theme no `Control` raiz dentro dela.
- `theme_type_variation` é `StringName`.
- Depois de adicionar `.ttf` ou `class_name`, rode `godot --headless --editor --quit` uma vez para importar e popular o cache de classes.
- Não crie `StyleBoxFlat.new()` em `_ready()` para 100 nós; use o Theme.
- Não use `add_theme_*_override` para o estilo global; só para exceções.

### 8.5 HUD: código de desenho

```gdscript
extends Control

@onready var battery_label: Label = $TopRight/Battery
@onready var rec_label: Label = $TopLeft/Rec
@onready var prompt: Label = $BottomRight/Prompt

var rec_time := 0.0
var rec_on := false

func _process(delta: float) -> void:
    if rec_on:
        rec_time += delta
    var f := int(fmod(rec_time, 1.0) * 30.0)
    var s := int(rec_time) % 60
    var m := int(rec_time / 60.0) % 60
    var h := int(rec_time / 3600.0)
    $TopLeft/Timecode.text = "SP %02d:%02d:%02d:%02d" % [h, m, s, f]
    rec_label.visible = rec_on and int(rec_time * 2.0) % 2 == 0
    $TopRight/Battery.text = "BAT " + _battery_bar(player.battery)
    $BottomRight/Prompt.visible = player.current_prompt != ""

func _battery_bar(v: float) -> String:
    var full := int(round(v * 10.0))
    return "█".repeat(full) + "░".repeat(10 - full)
```

**Não** use `ProgressBar` para a bateria; segmentos desenhados são a linguagem de camcorder. **Não** mostre uma barra de vida; não há vida. **Não** mostre um minimapa; o mapa é papel.

### 8.6 Mapa de papel

- `M` abre; o mundo pausa; o HUD some; o mapa ocupa a tela.
- Desenhe com `_draw()` a partir do grid de colisão: células de piso, paredes, portas, ids, títulos, estado de trancada; um triângulo `VOCÊ`.
- Legenda `PORTAS` e uma linha “ESC fecha”; sem marcador do inimigo (o mapa não é onisciente).
- Textura de papel, dobras, manchas; mantenha as manchas longe dos rótulos.
- Teste o caminho de teclado e o fechamento; `InputEventKey` em teste precisa de `physical_keycode`.

### 8.7 Laptop e keypad: foco e teclado

- `LineEdit` com `grab_focus()` ao abrir; `text_submitted`; `Escape` fecha.
- O `Tab` do mundo é desativado enquanto o laptop está aberto; o jogador não anda.
- O keypad aceita setas + Enter; o mouse é opcional.
- O erro pune por lock: keypad 3 erros/60 s; laptop 3 tentativas/30 s; caixa de música 10 s; letras 3 erros. O “Ele se aproxima” só se o `ThreatDirector` existir; senão, stinger/estática scriptada. Sem dica que entregue a resposta.

### 8.8 Acessibilidade

- Legendas para sons importantes (passos, respiração, porta, telefone, sino).
- Slider de **intensidade VHS** que escala os artefatos, não o brilho.
- Slider de **grain** separado; opção de desligar chroma/scanlines.
- Opção de reduzir flashes; o `FlickerLight` nunca pisca em 60 Hz; máximo 3 Hz.
- Escala de UI; contraste; FOV; sensibilidade; inverter Y; remapeamento.
- Modo “fotos sensível”: `fx_strength = 0.2`, sem tracking, sem flashes.

### 8.9 Testes de UI

```gdscript
# tests/test_ui_layout.gd
extends SceneTree

const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1080)]

func _initialize() -> void:
    var failed := 0
    for size in SIZES:
        var vp := SubViewport.new()
        vp.size = size
        root.add_child(vp)
        # v1: substituído por Desktop.tscn (v2); confirme o caminho no prompt antes de copiar
        var ui: Control = load("res://scenes/frame/LaptopDesktop.tscn").instantiate()
        vp.add_child(ui)
        await process_frame
        await process_frame
        var screen := Rect2(Vector2.ZERO, Vector2(size))
        for node in ui.find_children("*", "Control", true, false):
            var c := node as Control
            if c.is_visible_in_tree() and not screen.encloses(c.get_global_rect()):
                failed += 1
                push_error("%s fora da tela em %s: %s" % [ui.get_path_to(c), size, c.get_global_rect()])
        if vp.gui_get_focus_owner() == null:
            failed += 1
            push_error("nada com foco em %s" % size)
        vp.free()
    print("Falhas: %d" % failed)
    quit(1 if failed > 0 else 0)
```

Rode:
```bat
Godot_v4.7.2-stable_win64_console.exe --headless --path "...\game" --script res://tests/test_ui_layout.gd
```

---

## 9. VHS, night vision e pós-processamento

### 9.1 Estrutura

```
FRAME (moldura)
  Frame (Node3D) — canto do Labirinto, laptop, FramePlayer (Eris)
  SubViewport "Desktop" (1280×960)
    Desktop (Control)
  MeshInstance3D "Screen" (ViewportTexture) + crt.gdshader
  CanvasLayer "FrameUI" (layer 10) — prompts da moldura

TAPE (gravação)
  World (Node3D)
    Camera3D
  CanvasLayer "VHS" (layer 8)
    ColorRect (full rect, mouse_filter = IGNORE)
      ShaderMaterial -> vhs.gdshader
  CanvasLayer "HUD" (layer 70)
    Control (HUD)
```

O `ColorRect` cobre a viewport; o shader lê o frame com `hint_screen_texture`; o HUD fica **acima** do VHS para não ser borrado. O VHS é o filtro **dos arquivos**; o desktop tem o seu próprio CRT (`crt.gdshader` no material da tela do laptop) e não é afetado pelo VHS do jogo.

### 9.2 Shader VHS (base)

```glsl
shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;
uniform float fx_strength = 1.0;
uniform float intensity = 1.0;
uniform float noise_amount = 0.028;
uniform float scanline = 0.18;
uniform float chroma = 0.0010;
uniform float tracking = 0.35;
uniform float vignette_strength = 0.42;
uniform float distortion = 0.004;
uniform float grain = 0.028;
uniform float desaturate = 0.18;
uniform float nv = 0.0;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
    vec2 uv = SCREEN_UV;
    vec2 c = uv - 0.5;
    uv += c * dot(c, c) * distortion * fx_strength;

    float band = smoothstep(0.0, 0.09, abs(uv.y - fract(TIME * 0.045)));
    uv.x += (1.0 - band) * (hash(vec2(uv.y * 71.0, TIME)) - 0.5) * 0.010 * tracking * fx_strength;

    float ca = chroma * (0.65 + 0.35 * sin(TIME * 0.7)) * fx_strength;
    vec3 col;
    col.r = texture(screen_texture, uv + vec2(ca, 0.0)).r;
    col.g = texture(screen_texture, uv).g;
    col.b = texture(screen_texture, uv - vec2(ca, 0.0)).b;

    // Night vision (intensificador de tela; não é lanterna)
    if (nv > 0.001) {
        float lum = dot(col, vec3(0.299, 0.587, 0.114));
        float gain = pow(clamp(lum * 2.1, 0.0, 1.0), 0.78);
        vec3 nvc = vec3(gain * 0.14, gain * 1.05, gain * 0.22);
        col = mix(col, nvc, nv);
        col += (hash(uv * 830.0 + TIME * 13.0) - 0.5) * 0.065 * nv;
        col *= 1.0 - 0.10 * nv * (0.5 + 0.5 * sin(uv.y * 1800.0));
    }

    col *= mix(1.0, 0.88 + 0.12 * sin(uv.y * 940.0), scanline * fx_strength);
    col += (hash(uv * vec2(1920.0, 1080.0) + TIME * 61.0) - 0.5) * noise_amount * fx_strength;
    col += (hash(uv * 830.0 + TIME * 13.0) - 0.5) * grain * fx_strength;
    col = mix(col, vec3(dot(col, vec3(0.299, 0.587, 0.114))), desaturate * fx_strength);

    float v = 1.0 - smoothstep(0.28, 0.95, length(c));
    col *= mix(1.0, v, vignette_strength * fx_strength);

    COLOR = vec4(col, 1.0) * intensity;
}
```

**Como ajustar:**
- `intensity` é exposição final; **não** use para “diminuir o VHS” (escurece a cena).
- `fx_strength` é o slider de intensidade: 0 = limpo; 1 = fita. Ele multiplica tracking/chroma/scanline/grain/noise/distortion/desaturate/vignette, não a cena.
- `noise_amount` e `grain` ≤ 0,03; acima disso o jogador não lê os corredores.
- `vignette` 0,4–0,55; mais escuro vira adivinhação.
- `nv` anima com `move_toward`; não troque de 0 para 1 num frame.

**Pitfall:** um frame preto não é automaticamente o shader. Renderize com o overlay desligado; se continuar preto, é câmera/prop/exposição.

### 9.3 Night vision: regras

- `F` liga/desliga quando a câmera está levantada; recusa se `battery <= 0.005`.
- Drena 0,7 %/s; recarrega 0,2 %/s com NV desligada; auto-off em 0. **v2:** `MECANICAS-v2.md` supersedes; use 0,62/0,055.
- O shader é a única fonte de verde; **não** adicione `SpotLight3D` na câmera.
- O mundo precisa ser escuro mas navegável **sem** NV; se for preto total, conserte a luz prática, não o ganho.
- A NV revela o “Ele” mais nítido; a olho nu, ele é silhueta. É a mecânica.

### 9.4 WorldEnvironment

```gdscript
var env := Environment.new()
env.background_mode = Environment.BG_COLOR
env.background_color = Color("#050607")
env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
env.ambient_light_color = Color("#0A0E12")
env.ambient_light_energy = 0.06
env.tonemap_mode = Environment.TONE_MAPPER_AGX
env.tonemap_exposure = 1.0
env.glow_enabled = true
env.glow_intensity = 0.35
env.ssao_enabled = true
env.ssil_enabled = true
env.sdfgi_enabled = true
env.volumetric_fog_enabled = true
env.fog_light_color = Color("#0B1014")
env.fog_density = 0.015
env.adjustment_enabled = true
env.adjustment_saturation = 0.85
```

**Teste sempre por frame capturado**, não por “adjetivo”. Um canto escuro pode estar certo; um rosto sem leitura, não.

---

## 10. Áudio

### 10.1 Buses

```
Master
  ├── Music
  ├── Ambience
  ├── SFX
  ├── Voice
  ├── UI
  └── Reverb (send)
```

- `Master`: `AudioEffectLimiter` (-0,3 dB), `AudioEffectEQ` suave.
- `Music`: -12 a -18 dB; duck -6 dB quando a voz fala.
- `SFX`: -6 a -12 dB; `AudioStreamRandomizer` para variantes.
- `Voice`: -6 dB; compressor; sem reverb no bus (o reverb é por cena).
- `Ambience`: -18 a -24 dB; loops.
- `UI`: -12 dB; não compete com o jogo.

**Gotcha 4.7:** `AudioStreamPlayer3D.area_mask` default 0; se você usa `Area3D` com reverb, marque a layer no player.

### 10.2 Áudio 3D

- `AudioStreamPlayer3D` para passos, portas, props, o “Ele”.
- `unit_size = 4.0`; `max_distance = 30.0`; `attenuation_model = INVERSE_SQUARE`; `panning_strength = 1.0`.
- `doppler_tracking` só para objetos em movimento rápido; não para passos.
- `max_polyphony = 4` em SFX curtos; senão um passo corta o outro.
- O player tem `Footsteps` e `Breath` como `AudioStreamPlayer3D`; o “Ele” tem `Voice` e `Steps`.

### 10.3 Música

- Estados: `frame` (moldura/laptop), `desktop`, `explore`, `tension`, `chase`, `safe`, `ending`.
- Use **duas** `AudioStreamPlayer` e crossfade (1,5–3 s); não empilhe uma por faixa.
- `AudioStreamInteractive` (4.7) pode ser usado para camadas; se for complicar, dois players resolvem.
- O tema da moldura é o fan do laptop + drone; o tema do desktop é um chiado de fita + clique de teclado; o tema da crisálida é coro invertido + ouro.
- **Silêncio** é um estado: o labirinto não tem música; só room tone. A música entra quando o “Ele” aparece.

**Moldura:** fan do laptop, HDD, teclado, mouse, clique do player, aviso de bateria, chiado dos alto-falantes, respiração da Eris, água/gotejamento/vento do Labirinto, passos muito baixos da silhueta. O “Ele” fala pelos alto-falantes do laptop; a voz sai abafada, como se estivesse do outro lado da tela.

### 10.4 Voz e blips

- Cada personagem tem um `VoiceProfile` (pitch, waveform, rate, text color).
- O “blip” é um `AudioStreamWAV` curto (10–30 ms) ou `AudioStreamGenerator`; toque um por sílaba, com `pitch_scale` aleatório ±3%.
- **O “Ele” (voz emprestada):** 70–90 Hz, square, detuned; a fala polida da abertura. A voz real do “Ele” é 60–75 Hz, com poucas palavras e pausas longas; use o mesmo perfil com `pitch_scale` menor e `rate` mais lento.
- **Carlito (forma fria):** 85–100 Hz, triangle com uma rachadura; frases curtas; texto osso.
- **Carlito (forma alegre):** 120–145 Hz, triangle mais brilhante, o mesmo ator; fala rápido, ri; texto osso com um leve calor. A troca de perfil é um `VoiceProfile` no `NarrativeDirector`; a forma alegre tenta voltar e é cortada pela fria.
- Oribela: 180–200 Hz, sine + reverb; texto azul-pálido.
- Glados: 150 Hz, square + clique; texto verde.
- Linus: 100 Hz, saw suave; texto cinza.

**Legendas:** sempre. O jogador pode desligar a voz e ler; o terror não depende de áudio.

### 10.5 De onde vêm os sons

| Som | Fonte | Nota |
|---|---|---|
| Passos (pedra, metal, madeira, carpete, água) | Outlast `*_Snd.upk`; Freesound; gravação própria | 4–6 variantes por superfície |
| Respiração, heartbeat | Outlast; Freesound | loop; pitch com stamina |
| Portas, armários, gavetas | Outlast; Stigmatized Property; Freesound | 3 variantes |
| Câmera (click, whirr, REC, fita) | IMSCARED `data.win`; Freesound; gravação | curto; ícone sonoro do jogo |
| VHS/static/tracking | IMSCARED; Please Love My Computer Game; Freesound | loop + one-shots |
| Telefone, keypad, laptop | Please Love My Computer Game; Freesound | sintetizar se preciso |
| Laptop da moldura (fan, HDD, teclado, mouse, bateria) | Please Love My Computer Game; gravação própria; Freesound | loop + one-shots |
| Player de mídia (click, chiado, fita) | IMSCARED; Freesound | curto |
| Ambiência (fluorescente, vapor, água, vento) | Stigmatized Property; Outlast; Freesound | loop; 3 camadas |
| Música | OpenGameArt; composição própria; Outlast como referência | não copiar a trilha |
| Voz | gravação própria (você); ou TTS com processamento | a Voz precisa de tratamento (pitch/echo) |
| Blips | sintetizar em GDScript/Audacity | 10–30 ms |

**Extração:** Outlast é UE3; `umodel` exporta texturas/meshes; áudio Wwise em `.upk`/`.bnk`/`.wem` com `wwiseutil`/`vgmstream`. IMSCARED é GameMaker; `UndertaleModTool` exporta sons/sprites. Stigmatized Property é Unity; `AssetRipper`. Please Love My Computer Game é RPG Maker MV/NW.js; inspecione `www/data` e `www/audio`.

### 10.6 Mixagem

- Alvo: -16 a -20 LUFS integrado; pico -1 dBTP; limiter no Master.
- Teste em fones e em caixas; o jogo é escuro e depende de graves.
- A voz sempre intelligível; a música duck -6 dB; os passos do “Ele” têm prioridade.
- O jumpscare não é mais alto que o resto; é **mais próximo**. A percepção de perigo vem da direção e do silêncio, não do volume.
- Deixe 40–60% do tempo sem música; o silêncio é o susto.

---

## 11. Performance

### 11.1 Orçamento

| Métrica | Alvo |
|---|---|
| FPS | 60 (1080p; GPU média) |
| Draw calls | < 2.000 |
| Triângulos | < 2M |
| Luzes dinâmicas | 8–12 por sala |
| Sombras | 4–6 por sala |
| Texturas | < 3 GB VRAM |
| Partículas | 100–300 por sala |
| Tempo de frame | < 16,6 ms |

### 11.2 Como medir

```gdscript
func _process(_delta: float) -> void:
    if Engine.get_frames_per_second() < 55:
        print("FPS: %d | draws: %d | prims: %d" % [
            Engine.get_frames_per_second(),
            Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
            Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
        ])
```

- `--verbose` mostra o tempo de carregamento.
- `--write-movie` com `--fixed-fps 12` para capturar frames sem GPU? No Windows, use o executável normal com `--write-movie`; ele abre a janela e renderiza com Forward+.
- Perfile com o Profiler do editor (Debugger → Profiler) e com `--print-fps`.

### 11.3 Otimizações

- `OccluderInstance3D` + `VisibilityRange` + LOD.
- `MultiMeshInstance3D` para props repetidos.
- `LightmapGI` para estático; `SDFGI` só onde precisa.
- `Decal` em vez de geometria para manchas; `GPUParticles3D` com `fixed_fps` e `amount` baixo.
- Não use `SubViewport` para tudo; há dois laptops (o da moldura e o do Linus) e ambos só atualizam quando estão na tela.
- Evite `_process` em 100 nós; use sinais/timers.
- Texturas: 1K para props, 2K para hero; `VRAM Compressed` para 3D; `Lossless` para UI pixel; não deixe PNG gigante sem compressão.
- Feche o jogo antes de medir; o editor mente.

**Moldura:** o desktop é um `SubViewport` **1280×960** (`Desktop.tscn`); `render_target_update_mode = UPDATE_ALWAYS` só com o laptop aberto, `UPDATE_DISABLED` quando fechado. O frame 3D é uma sala pequena; o custo é a tela + o desktop. O `SubViewport` do laptop do Linus (dentro da fita) é separado e só atualiza quando o jogador está na tela.

---

## 12. Testes e verificação

### 12.1 Antes de dizer “pronto”

1. **Abre e roda** o projeto no 4.7.2 sem erro no console.
2. **UI** em 1280×720, 1920×1080, 2560×1080; nada cortado; foco no primeiro botão.
3. **Player** anda, corre, agacha, interage, levanta a câmera, liga NV; não atravessa parede; não cai do mundo.
4. **Portas** abrem/fecham; a interação sobrevive à abertura; o save não corrompe.
5. **Puzzles**: login Vigenère, cadeado 0712, fechadura `PERDICAO`, velas, caixa de música, fusíveis, válvulas `C → A → B`, slots de memória; cada um tem um teste manual, um teste de estado e um teste de bloqueio.
6. **IA**: vê, ouve, persegue, perde, procura, recua ao filmar; não entra em sala segura; não fica presa na navegação.
7. **VHS**: liga/desliga; o slider de `fx_strength` não escurece a cena; o HUD fica nítido.
8. **Áudio**: todos os buses existem; nada estala; a voz é intelligível; o 3D funciona com `area_mask`.
9. **Save/load**: flags, inventário, checkpoint, fita, moldura; recarregar não duplica itens.
10. **Performance**: 60 fps na máquina alvo; sem stutter ao trocar de sala.
11. **Moldura**: a Eris anda, interage com o laptop, lê o `LEIA-ME`, abre a Fita 01, volta ao desktop, a Fita 02 está destravada; olhar para trás aumenta a proximidade; fechar a tampa pausa; reabrir não perde a fita.
12. **Desktop**: os três arquivos, o `LEIA-ME`, o player, o status `GRAVANDO` da Fita 03, o `DESLIGAR`; foco no primeiro item; 3 resoluções.
13. **Puzzles de caminhada**: a chave do armário só existe no Arquivo; `PERDICAO` só abre depois do missal; o laptop só abre com `PIEDADE2004`; a caixa 13 só abre com a chave de fenda; o painel só liga com os três fusíveis; os slots só abrem com os três itens.

### 12.2 Comandos úteis

```bat
:: importar fontes/classes e sair
Godot_v4.7.2-stable_win64_console.exe --headless --editor --quit --path "...\game"

:: teste de layout
Godot_v4.7.2-stable_win64_console.exe --headless --path "...\game" --script res://tests/test_ui_layout.gd

:: capturar frames (Forward+, janela)
Godot_v4.7.2-stable_win64_console.exe --path "...\game" --write-movie "shots/f.png" --fixed-fps 12 --quit-after 40

:: rodar um fluxo de teste
Godot_v4.7.2-stable_win64_console.exe --path "...\game" -- --auto
```

**Nota:** `--quit-after` conta **frames**, não segundos. `--fixed-fps 12` torna o tempo determinístico; 40 frames = 3,3 s. Para o prólogo de 4 s, use 60 frames.

### 12.3 Flags de debug

| Flag | Efeito |
|---|---|
| `--novhs` | desliga o overlay VHS (para julgar a arte) |
| `--devlight` | luz de debug (não usar para julgar) |
| `--auto` | fluxo automático de teste (anda, interage) |
| `--room N` | carrega a sala N |
| `--flow` | imprime o fluxo de cenas e flags |
| `--lookmap` | abre o mapa |
| `--lookoffice` | teleporta ao escritório |
| `--camtest` | testa a câmera/NV |
| `--frame` | abre a moldura (FrameLabyrinth) |
| `--desktop` | abre o desktop (LaptopDesktop) |
| `--tape01` | abre a Fita 01 direto |

---

## 13. Build, export e versionamento

- **Export preset:** Windows Desktop (x86_64); `export_presets.cfg` versionado; templates 4.7.2.
- **Build de teste:** `--export-debug "Windows Desktop" build/debug/game.exe`.
- **Build de release:** `--export-release "Windows Desktop" build/release/game.exe`.
- **Ícone:** 256×256; **splash:** opcional; **console:** desligado no release.
- **Git:** `.gitignore` com `.godot/`, `build/`, `*.tmp`, `shots/`; **Git LFS** para `.glb`, `.psd`, `.wav`, `.ogg` grandes. Não commite assets extraídos de jogos em repo público.
- **Backup:** o projeto em `Documents/Projetos programação/...`; cópia em nuvem/zip; o save do jogador em `%APPDATA%/Godot/app_userdata/...`.
- **Versão:** `version = "0.1.0"` no `project.godot`; tag no git a cada milestone.
- **Crash log:** `user://logs/godot.log`; no Windows, `%APPDATA%/Godot/app_userdata/<projeto>/logs/`.

---

## 14. Cronograma e milestones

| Milestone | Duração | Entrega | Critério de aceite |
|---|---|---|---|
| **M0 — Fundação** | 1 semana | projeto, settings, pastas, tema, moldura (FrameLabyrinth + FramePlayer + LaptopDesktop + LEIA-ME), player, corredor cinza, interação, nota, porta, fade | anda, lê, abre porta; moldura em 3 resoluções; o “não olhe para trás” funciona |
| **M1 — Vertical slice** | 3 semanas | moldura + Fita 01: corredor, elevador, labirinto, escritório, laptop, chave, achados e perdidos, primeira aparição, save, retorno ao desktop com Fita 02 | 15–20 min jogáveis; o “não olhe” funciona |
| **M2 — Capítulo completo** | 6–8 semanas | arquivo, capela, enfermaria, máquinas, “Quarto?”, crisálida; puzzles; IA; áudio; VHS; UI | 2–2,5 h; sem crash; 60 fps |
| **M3 — Polimento** | 3–4 semanas | arte final, luz bakeada, sons, mix, acessibilidade, testes, build | build Windows; playtest com amigos; bugs P0 zerados |
| **M4 — Fitas 02/03** | futuro | reutilizar o kit, o “Ele”, o laptop/moldura | não começar antes de M3 |

**Estimativa solo:** 250–400 h para o Cap. 1 com assets extraídos/CC0. Se você tiver 10 h/semana, são 6–10 meses. O vertical slice é o que decide se o projeto continua; não comece pelos 9 locais.

---

## 15. Riscos e mitigações

| Risco | Impacto | Mitigação |
|---|---|---|
| Escopo de 9 locais | alto | vertical slice primeiro; cortar Capela/Berçário se necessário |
| IA complexa | alto | FSM simples; scripted scares; não fazer behavior tree no M1 |
| Assets extraídos | médio | placeholders; ledger; substituir por CC0 se compartilhar |
| Performance | médio | bake; occlusion; orçamento de luz; testar cedo |
| UI amadora | alto | 4 camadas; fontes; testar em 3 resoluções; sem dashboard |
| Terror repetitivo | alto | ritmo quieto/errado/corrida/silêncio; um susto grande por sala |
| Plugin quebra no 4.7 | médio | stack mínimo; testar em projeto separado; fixar versão |
| Save corrompe | alto | JSON versionado; teste de load; backup |
| Falta de tempo | alto | milestones; cortar conteúdo, não qualidade |

---

## 16. Checklist da primeira semana

1. Trabalhar em `DreamMazeCarlito`, branch `ui-v2`; não criar `game/`. Seguir `PROMPT-OPUS-v2.md` §8.
2. Configurar Forward+, Jolt, 1920×1080, `canvas_items`/`expand`.
3. Criar a moldura: `FrameLabyrinth` (canto do Labirinto), `FramePlayer` (Eris), `LaptopDesktop`, `LEIA-ME`; testar “não olhe para trás”.
4. Criar `Player.tscn` com cápsula, `Head`, `Camera3D`, `InteractRay`, `CameraItem`.
5. Criar `corridor.tscn` cinza: 4×24 m, chão, teto, paredes, porta no fim.
6. Testar andar, olhar, correr, agachar; ajustar velocidade e head bob.
7. Criar `Interactable`, `Note`, `Door`; testar o bilhete e a porta.
8. Criar `GameState` + `FrameState` + save/load; testar fechar e reabrir.
9. Criar o `CanvasLayer` VHS + HUD; testar em 3 resoluções.
10. Criar o prólogo (tela preta, voz, acordar, câmera) com `cinematic`.
11. Capturar 3 frames (moldura, corredor, HUD) e **olhar**; corrigir luz/UI antes de seguir.
12. Fazer o `office.tscn` blockout + laptop + bilhete; testar o fluxo de missão.
13. Commitar M0 e escrever no README o que funciona e o que não funciona.

---

## 17. Pesquisa e fontes

### 17.1 Godot 4.7

- Release 4.7: <https://godotengine.org/releases/4.7/>
- Documentação 4.7: <https://docs.godotengine.org/en/4.7/>
- Lista de features: <https://docs.godotengine.org/en/4.7/about/list_of_features.html>
- Upgrade 4.6 → 4.7: <https://docs.godotengine.org/en/4.7/tutorials/migrating/upgrading_to_godot_4.7.html>
- UI skinning: <https://docs.godotengine.org/en/4.7/tutorials/ui/gui_skinning.html>
- Theme type variations: <https://docs.godotengine.org/en/4.7/tutorials/ui/gui_theme_type_variations.html>
- Custom post-processing: <https://docs.godotengine.org/en/4.7/tutorials/shaders/custom_postprocessing.html>
- Jolt Physics: <https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html>
- Saving games: <https://docs.godotengine.org/en/4.7/tutorials/io/saving_games.html>
- Installing plugins: <https://docs.godotengine.org/en/4.7/tutorials/plugins/editor/installing_plugins.html>
- Asset Library: <https://docs.godotengine.org/en/4.7/community/asset_library/what_is_assetlib.html>
- Changelog 4.7.2: <https://github.com/godotengine/godot/blob/4.7.2-stable/CHANGELOG.md>

### 17.2 Plugins

- **Phantom Camera**: <https://phantom-camera.dev/> · <https://store.godotengine.org/asset/ramokz/phantom-camera/> · <https://github.com/ramokz/phantom-camera/releases>
- **Dialogic**: <https://docs.dialogic.pro/> · <https://github.com/dialogic-godot/dialogic/releases>
- **LimboAI**: <https://github.com/limbonaut/limboai> · <https://godotengine.org/asset-library/asset/4852>
- **Godot Asset Store**: <https://store.godotengine.org/>
- **Magnum PostFX Pro**: <https://posthuman-interactive.itch.io/magnum-postfx-pro>
- **Obssidian Analog Horror VHS**: <https://obssidian-art.itch.io/obssidian-analog-horror-vhs-godot-4>
- **Godot 4 FPS Controller**: <https://godotlearning.com/tools/fps-controller>
- **Alien Isolation controller em Godot 4.7**: <https://jettelly.com/blog/recreating-alien-isolation-s-first-person-controller-in-godot-4-7>

### 17.3 Assets e ferramentas

- Poly Haven: <https://polyhaven.com/>
- ambientCG: <https://ambientcg.com/>
- Kenney: <https://kenney.nl/assets>
- Quaternius: <https://quaternius.com/>
- Poly Pizza: <https://poly.pizza/>
- Sketchfab: <https://sketchfab.com/>
- Freesound: <https://freesound.org/>
- OpenGameArt: <https://opengameart.org/>
- Game-icons.net: <https://game-icons.net/>
- Google Fonts: <https://fonts.google.com/>
- Mixamo: <https://www.mixamo.com/>
- AssetRipper: <https://assetripper.github.io/>
- AssetStudio: <https://github.com/Perfare/AssetStudio>
- UE Viewer (umodel): <https://www.gildor.org/en/projects/umodel>
- FModel: <https://fmodel.app/>
- UndertaleModTool: <https://github.com/UnderminersTeam/UndertaleModTool>
- Source2Viewer: <https://s2v.app/>
- vgmstream: <https://vgmstream.org/>
- wwiseutil: <https://github.com/withmorten/wwiseutil>
- Blender: <https://www.blender.org/>
- Material Maker: <https://www.materialmaker.org/>
- Audacity: <https://www.audacityteam.org/>
- FFmpeg: <https://ffmpeg.org/>

### 17.4 Referências de jogo (para estudar, não copiar)

- *Outlast* — câmera, bateria, perseguição, arquitetura.
- *IMSCARED* — meta-horror, “não olhe”, fake crashes, UI mínima.
- *Stigmatized Property* — terror doméstico japonês, ritmo, silêncio.
- *Please Love My Computer Game* — desktop/meta-horror, janelas falsas.
- *The Backrooms* — liminar, fluorescente, repetição.
- *The Room* — puzzles táteis, caixas, fechaduras.
- *Resident Evil* — inventário, save room, documentos.
- *Control* — brutalismo, escritórios, tipografia, luz.

---

## 18. Apêndice A — manifest de assets do Capítulo 1

| Categoria | Asset | Quantidade | Fonte primária | Fallback |
|---|---|---|---|---|
| Módulos | parede/piso/teto de pedra | 1 kit (8 peças) | Blender próprio | Poly Haven/ambientCG |
| Módulos | parede/piso/teto de concreto | 1 kit (8 peças) | Blender próprio | ambientCG |
| Módulos | parede/piso/teto de escritório | 1 kit (6 peças) | Blender próprio | Poly Haven |
| Módulos | azulejo hospital | 1 kit (4 peças) | ambientCG | Stigmatized Property |
| Módulos | industrial (caldeira/passarela) | 1 kit (10 peças) | Blender próprio + Outlast | Poly Haven |
| Props | mesa, cadeira, estante, armário, sofá | 8–12 | Poly Haven/Sketchfab | Outlast |
| Props | laptop, telefone, rádio, TV, VHS | 6 | Blender próprio | Please Love My Computer Game |
| Moldura | laptop do Kali, caixa/mesa, power bank, cabos, teclado, mouse, banco, casaco, mochila, poça | 10–14 | Blender próprio | Please Love My Computer Game (referência de desktop) |
| Estúdio | câmeras antigas, rolos de filme, cubas de revelação, ampliador, bancada de conserto, luz vermelha, parede de fotos, escada sem destino | 15–20 | Blender próprio | Poly Haven/Stigmatized Property |
| Personagem | forma alegre do Carlito (jovem, 25–30 anos; reflexo/gravação) | 1 | Blender próprio | — |
| UI | desktop do Kali (ícones, wallpaper, player, LEIA-ME, status REC, bateria) | 1 kit | próprio | — |
| Props | camas, berços, biombos, móbile | 8 | Blender próprio | Stigmatized Property |
| Props | velas, estátua, altar, confessionário | 6 | Blender próprio | Sketchfab |
| Props | fusíveis, válvulas, cabos, ferramentas | 10 | Blender próprio | Outlast |
| Props | fitas, caixas, papéis, fotos | 10 | Blender próprio | IMSCARED/PLMCG |
| Personagem | “Ele” (rig + 6 animações) | 1 | Blender próprio | — |
| Player | braços + filmadora | 1 | Blender próprio | — |
| Áudio | passos, respiração, portas, câmera, VHS | 40–60 | Outlast/IMSCARED/Freesound | gravação própria |
| Áudio | ambiências (3 por sala) | 20 | Stigmatized Property/Outlast/Freesound | Freesound |
| Áudio | música (6 estados) | 6 | composição própria/OpenGameArt | — |
| Áudio | voz (Ele emprestado, Ele real, Carlito frio, Carlito alegre, Oribela, Glados, Linus) | 7 perfis | gravação própria/TTS | — |
| Áudio | laptop (fan, HDD, teclado, mouse), player de mídia | 10 | gravação própria/PLMCG | Freesound |
| UI | fontes (4) | 4 | Google Fonts | — |
| UI | ícones (bateria, REC, setas, fitas) | 12 | Game-icons.net/próprio | — |
| UI | texturas de papel, CRT, VHS | 6 | próprio/ambientCG | — |
| Shaders | VHS, flicker, dust, CRT | 4 | próprio | — |

---

## 19. Apêndice B — o que eu faria nos próximos 7 dias

0. **Dia 0:** escrever o `LEIA-ME` e o layout do desktop; é a primeira coisa que o jogador vê.
1. **Dia 1:** criar o projeto, settings, pastas, README, git; `FrameLabyrinth` vazio + `LaptopDesktop` com o `LEIA-ME`.
2. **Dia 2:** `FramePlayer` + laptop interagível + “não olhe para trás”; testar 5 min.
3. **Dia 3:** player + corredor cinza + luz prática + interação + nota + porta + save.
4. **Dia 4:** VHS + HUD + tema; testar 3 resoluções; capturar frames.
5. **Dia 5:** prólogo (tela preta, voz, acordar, câmera) + abertura da Fita 01 pelo desktop; testar o timing.
6. **Dia 6:** escritório blockout + laptop do Linus + bilhete; testar o fluxo de missão.
7. **Dia 7:** jogar a moldura + os 15 min da Fita 01; anotar o que está chato; cortar/adicionar; commitar M0.

**Critério para continuar:** se o corredor de 15 min já dá medo com caixas cinza, o jogo funciona. Se não dá, o problema é ritmo/som/luz, não arte. Conserte antes de modelar móveis.

---

*Fim do documento técnico. O roteiro (`ROTEIRO-CAP1.md`) é a fonte da narrativa; este documento é a fonte da construção.*
