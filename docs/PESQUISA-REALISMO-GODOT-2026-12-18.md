# Pesquisa: interações físicas realistas em terror 1ª pessoa — Godot 4.3–4.7 (DreamMaze)

Data: 2026-12-18 · Alvo: Godot 4.7.2, Forward+, Jolt, CharacterBody3D, sem combate.
Método: ~40 buscas na web e ~25 páginas abertas, mais metadados de 19 repos pela API do GitHub (estrelas/licença/último push consultados em 18/12/2026). As threads do Reddit voltaram **bloqueadas** (paywall/login, inclusive old.reddit e .json). Elas aparecem nas fontes só com título/URL vistos na busca, e o conteúdo delas não foi usado como evidência.

---

## 1) Resumo executivo

- Hoje o DreamMaze faz "teleporte de estado": a flag muda e o mundo fica igual. Para chegar ao nível Amnesia/RE7, a regra é que **toda mudança de estado precisa de um intermediário físico ou animado e visível** (a válvula gira, o fusível se move até o soquete, a gaveta desliza). A flag só muda **ao fim** desse movimento.
- A Frictional (Thomas Grip) diz que passou "uma semana" só ajustando a conversão de **movimento 2D do mouse em forças 3D** nas portas de Amnesia. Lá o jogador pode clicar em qualquer ponto da porta, ela "não volta contra você" e o mesmo aprendizado serve para alavancas (fonte 1). O objeto continua 100% simulado, sem viagem para uma pose fixa como em Crysis, e a rotação é feita segurando um botão.
- No Godot 4.4+ o Jolt é o motor padrão e vem embutido. Joints com Jolt **ignoram propriedades de softness/bias/relaxation** e tratam o corpo único como `node_b` (fonte 6). Na prática: **porta = RigidBody3D + HingeJoint3D com limites** (ou um cálculo cinemático) e **gaveta = SliderJoint3D ou eixo travado + limite manual**.
- Para pegar objetos, o modelo mais estável é o **controlador por velocidade** (definir `linear_velocity`/`angular_velocity` rumo ao alvo, com teto), não `apply_force` com número mágico. A thread do fórum de 2026 (fonte 3) mostra o dilema rigidez × realismo dos joints 6DOF.
- O visual realista mais barato e estável num labirinto interno é **LightmapGI + ReflectionProbes + fog volumétrica + texturas PBR CC0 (Poly Haven/ambientCG)**, com exposição/tonemap AgX/Filmic. SDFGI fica só para testes.
- Áudio: **Godot Material Footsteps** (MIT) para passos e **Nexus Resonance** (Steam Audio, MIT) para oclusão e reverb físicos. A alternativa barata é raycast + `Area3D` reverb bus.

---

## 2) Padrões de interação física (portas, gavetas, válvulas)

### 2.1 Duas escolas
| Abordagem | Como funciona | Prós | Contras |
|---|---|---|---|
| **Física (RigidBody3D + HingeJoint3D)** | A porta é um corpo dinâmico preso a um StaticBody pelo hinge. O mouse aplica torque ou velocidade angular | Empurra caixas, inimigo pode bater, inércia natural | Jitter, pode atravessar o jogador e é difícil de salvar |
| **Cinemática (AnimatableBody3D / Node3D com ângulo próprio)** | Você integra `angle += vel*dt`, com `vel` vindo do mouse, damping e limites | Determinística, fácil de salvar e de travar (fechadura) | Não reage sozinha a impactos, então os empurrões precisam ser simulados |

Para o DreamMaze (sem combate, muitos saves, labirinto) a recomendação é a **cinemática com "física fake"**: velocidade angular, damping, batida no limite com som, e `AnimatableBody3D` para empurrar rigid bodies. O template AdeelTariq (fonte 12) e o ThiDiamondDev (fonte 14) implementam portas e gavetas "Amnesia style" arrastadas pelo mouse.

### 2.2 Mouse → ângulo (o "truque Amnesia")
A ideia da Frictional é projetar o movimento do mouse na direção em que o ponto agarrado se moveria se a porta girasse:

```gdscript
# Door.gd (AnimatableBody3D, pivô no eixo da dobradiça; eixo Y local)
extends AnimatableBody3D
@export var min_deg := 0.0
@export var max_deg := 100.0
@export var sensitivity := 0.004
@export var damping := 6.0
var angle := 0.0; var ang_vel := 0.0
var grabbed := false; var grab_point_local := Vector3.ZERO

func drag(mouse_rel: Vector2, cam: Camera3D) -> void:
    # direção tangente do ponto agarrado em torno da dobradiça
    var p := global_transform * grab_point_local
    var axis := global_basis.y
    var r := p - global_position
    var tangent := axis.cross(r).normalized()
    # converte o movimento do mouse em deslocamento no mundo (plano da câmera)
    var world_move := cam.global_basis.x * mouse_rel.x - cam.global_basis.y * mouse_rel.y
    # puxar para trás (afastar a câmera) também conta: use o eixo -Z da câmera para mouse_rel.y
    world_move += -cam.global_basis.z * -mouse_rel.y
    ang_vel += world_move.dot(tangent) * sensitivity / max(r.length(), 0.3) * 60.0

func _physics_process(dt: float) -> void:
    ang_vel = lerp(ang_vel, 0.0, 1.0 - exp(-damping * dt))
    var new_angle := clampf(angle + rad_to_deg(ang_vel * dt), min_deg, max_deg)
    if new_angle != angle + rad_to_deg(ang_vel * dt) and abs(ang_vel) > 1.0:
        $SlamSfx.play(); ang_vel = -ang_vel * 0.15   # quica no batente
    angle = new_angle
    rotation.y = deg_to_rad(angle)
```
Pontos-chave:
- **Dividir por `r`**: agarrar perto da dobradiça dá mais giro por pixel, que é o fisicamente certo (torque = r × F).
- **Sinal pelo lado da porta**: como o produto vetorial é feito com a posição do jogador, o sentido "puxar/empurrar" sai certo dos dois lados. Esse é exatamente o problema da thread "Inverting mouse motion for doors" (fonte 38).
- Enquanto arrasta, **trave a rotação da câmera** (ou reduza a sensibilidade a ~20%), como Amnesia/Penumbra.

### 2.3 Versão física (HingeJoint3D)
- `HingeJoint3D`: `node_a` = StaticBody (batente), `node_b` = porta RigidBody3D, `angular_limit/enable`, `lower/upper`, e opcionalmente motor (`PARAM_MOTOR_TARGET_VELOCITY`/`MAX_IMPULSE`) para mola de fechamento (fonte 5).
- No Jolt, `bias/softness/relaxation` **não são suportados** (gera warning), e com um único corpo ele usa `node_b` (fonte 6).
- Para arrastar: `door.apply_torque(axis * k * mouse_component)` ou, de forma mais estável, `door.angular_velocity = axis * target_w`. Coloque `angular_damp` em ~3–6 para ter "peso".

### 2.4 Gaveta
Pode ser cinemática com `pos = clamp(pos + mouse·(-cam.z)·s, 0, max)` ou SliderJoint3D. Faça a gaveta ser `AnimatableBody3D` e os itens dentro dela RigidBody3D, assim eles se movem junto (sync_to_physics).

### 2.5 Válvula (girar com o mouse)
Use ângulo acumulado pelo **giro do cursor em torno do centro da válvula na tela** (gesto circular, como RE7/Amnesia):
```gdscript
var prev_dir: Vector2
func valve_drag(mouse_pos: Vector2, cam: Camera3D):
    var c := cam.unproject_position(global_position)
    var d := (mouse_pos - c).normalized()
    if prev_dir != Vector2.ZERO:
        turned += rad_to_deg(prev_dir.angle_to(d))   # +horário/-anti
        rotate_object_local(Vector3.FORWARD, prev_dir.angle_to(d))
        $Creak.pitch_scale = 0.9 + abs(prev_dir.angle_to(d)) * 3.0
    prev_dir = d
    if turned >= 720.0: emit_signal("opened")  # 2 voltas
```
Com o mouse capturado, use um "cursor virtual" acumulando `event.relative`. Mais simples ainda: `turned += event.relative.x * s`, só que é menos imersivo. Acrescente **resistência**: multiplicador < 1 nos primeiros 30°, como se estivesse emperrada, e **rangido em loop com pitch proporcional à velocidade**.

### 2.6 CharacterBody3D empurrando RigidBody (Jolt)
Por padrão, o `move_and_slide` **não empurra** rigid bodies. A receita do KidsCanCode (fonte 7) aplica impulso nos `get_slide_collision()`:
```gdscript
for i in get_slide_collision_count():
    var c := get_slide_collision(i)
    if c.get_collider() is RigidBody3D:
        c.get_collider().apply_central_impulse(-c.get_normal() * push_force * delta)
```
Com Jolt há relatos de **lançamento violento** de personagem e corpo ao colidir rápido (fonte 8). As mitigações: zerar o componente Y do impulso, limitar a massa mínima dos props (~2 kg), excluir do `floor` corpos leves e usar a camada "props" separada da do jogador quando o objeto está sendo segurado.

---

## 3) Sistemas de encaixe (socket/slot): fusível, fita no VCR, chave

Padrão recomendado: **`Socket3D`** = Node3D com `Marker3D` (pose final), `Area3D` (zona de aceitação), `accepts: Array[StringName]` e sinais.

Fluxo (RE7/Amnesia):
1. O jogador mira o socket com o item equipado (ou segurando um RigidBody). O prompt "Inserir fusível" aparece, ou um **ghost** translúcido do item aparece na pose final (padrão também visto em kits de placement, fonte 22).
2. Ao confirmar, o item é **reparentado** para o socket preservando o transform global e depois **tweenado em duas fases**: (a) aproximação até um ponto de pré-inserção (`marker.position + approach_axis*0.08`); (b) inserção linear curta com `TRANS_QUAD`.
3. No fim da fase (b): som "clunk", pequeno camera shake e luz/LED do painel acendendo. **Só então** a flag é setada.

```gdscript
func insert(item: Node3D) -> void:
    var gt := item.global_transform
    item.reparent(self); item.global_transform = gt
    if item is RigidBody3D: item.freeze = true
    var pre := $Pose.transform.translated_local(Vector3(0, 0, 0.08))
    var tw := create_tween().set_trans(Tween.TRANS_QUAD)
    tw.tween_property(item, "transform", pre, 0.35).set_ease(Tween.EASE_OUT)
    tw.tween_property(item, "transform", $Pose.transform, 0.12).set_ease(Tween.EASE_IN)
    tw.tween_callback(func(): $Clunk.play(); filled.emit(item))
```
- **Tween de `transform` interpola a Basis**. Para rotações grandes é melhor usar `Quaternion.slerp` em `tween_method`.
- Fita no VCR: na fase 2 deslize a fita para dentro, o mesh fica oculto pela tampa e você troca para o "estado tocando" (tela com shader de VHS).
- Chave: insira e depois **gire 90°** com animação (o jogador pode girar com o mouse, reaproveitando 2.5). Depois disso a porta destrava.
- Feedback de erro (item errado): o item "bate" (tween de ida e volta), som metálico seco e nada muda. Isso reforça a materialidade.

---

## 4) Pegar, segurar e arremessar

Três técnicas encontradas:
1. **Força proporcional** `apply_force((target-pos)*k)`: lenta e atravessa paredes (fonte 3).
2. **Joint (Generic6DOFJoint3D com spring)** entre um StaticBody/AnimatableBody "mão" e o objeto: o autor da fonte 3 relata que spring rígido faz objetos leves empurrarem pesados demais, e o mole fica "lento".
3. **Controle direto de velocidade**, o mais usado (fonte 3 e fonte 4):
```gdscript
# no _physics_process do jogador
var target := cam.global_position - cam.global_basis.z * hold_dist
var to := target - held.global_position
held.linear_velocity = (to / delta).limit_length(max_speed / sqrt(held.mass))
# rotação: alinhar à orientação desejada
var q := (hold_basis * held.global_basis.inverse()).get_rotation_quaternion()
held.angular_velocity = q.get_axis() * q.get_angle() / delta * 0.5 if q.get_angle() > 0.001 else Vector3.ZERO
if to.length() > break_dist: drop()   # solta se travar em parede (Amnesia/HL2)
```
- **Massa importa**: velocidade máxima ~ 1/√massa, e acima de X kg só permite arrastar (sem levantar).
- Ao segurar: `held.gravity_scale = 0`, colisão com a camada do jogador desligada (evita "surf" no próprio objeto) e `continuous_cd = true`.
- **Arremesso**: `held.apply_central_impulse(-cam.global_basis.z * throw_force / held.mass ** 0.3)`, depois restaure a gravidade.
- Rotação enquanto segura (botão R): leia `event.relative` e aplique em `hold_basis` girando nos eixos da câmera, com a câmera travada. A Frictional destaca exatamente esse modo de rotação (fonte 1).
- **Jitter**: a física roda a 60 Hz e o render não. Ative `physics/common/physics_interpolation` (Godot ≥4.4) ou use a técnica do fórum, com o visual `top_level` interpolado por `Engine.get_physics_interpolation_fraction()` (fonte 4, fontes 30–31).
- Para referência de código: Interaction Kit 3D (fonte 15), Kanishkhan pick-up-and-place (fonte 16), xxdbali/godot-pickup-system (fonte 17).

---

## 5) Item na mão / viewmodel e câmera (filmadora)

- **Viewmodel sem clipping**: shader do majikayogames (CC0) que comprime a profundidade e aplica FOV próprio aos meshes da mão. Ele também desliga sombras do viewmodel (fonte 18). A alternativa é SubViewport com câmera separada, com os exemplos comparados em chafmere/Viewport_Examples (fonte 19). Na 4.7 o shader é mais barato que SubViewport e mantém a luz do mundo.
- **Filmadora estilo Outlast**: o modelo da câmera segurado e a visão alternando para o "LCD" ou para tela cheia com overlay. O template ThiDiamondDev já tem **camcorder com visão noturna e recarga** (fonte 14). Na postmortem de Outlast, a Red Barrels discute a filmadora como mecânica central de vulnerabilidade (fonte 34).
- **Inércia/sway**: o viewmodel segue a câmera com atraso (`basis = basis.slerp(target, 1-exp(-k*dt))`) e o offset vem do `event.relative` do mouse.
- **Head bob** sincronizado com o passo: o seno da distância percorrida dispara o som de passo no vale (fontes 25 e 26). Inclinação leve (roll) ao fazer strafe.
- Quando o jogador agarra uma porta ou válvula, **o viewmodel abaixa** (tween) e a mão IK pode ir até o ponto. `SkeletonIK3D` foi descontinuado e a 4.6+ usa `SkeletonModifier3D`/IK modifiers, então **confirme na doc da sua versão**. Para começar, um tween da mão até o `grab_point` já basta.

---

## 6) Inventário com modelo 3D e inspeção

- **Inventário visual em 3D**: exiskra/godot-3D-UI usa modelos 3D no lugar de ícones (fonte 20). Para dados, use Rubonnek/inventory-manager (fonte 21) ou Swift-Inventory (fonte 39), que são data-driven.
- **Inspeção estilo RE7**: um SubViewport com `own_world_3d = true`, câmera, luz de três pontos e o mesh duplicado (`item_scene.instantiate()` sem colisão). O mouse gira com `rotate_y(rel.x*s)` / `rotate_object_local(X, rel.y*s)`, a roda dá zoom e o DOF do `CameraAttributesPractical` desfoca o fundo do jogo atrás. Pausar só a lógica (não o SubViewport): `process_mode = PROCESS_MODE_ALWAYS` no inspetor.
- **"Detalhe escondido"**: girar até certo ângulo revela algo (por exemplo, um código atrás do fusível). Para checar, use o `dot` entre a normal local de um Marker3D e a direção da câmera de inspeção.
- MacdonaldRobinson/Godot4-3D-inventory-and-interaction-system (fonte 23) e ThiDiamondDev (fonte 14, com crafting) são referências completas.

---

## 7) Realismo visual no Godot 4.7

**Iluminação/GI** (fontes 9, 10, 27, 28):
- Labirinto interno estático → **LightmapGI** (custo de runtime quase zero, pode guardar luz direta e funciona em PC fraco). Ele não dá reflexos, então combine com **ReflectionProbe** por sala (fonte 28). Use UV2 (importe com "Lightmap UV") e texel ~0.05–0.1 m.
- Luzes que piscam/lanterna: deixe em `bake_mode = Dynamic` ou Disabled. A lanterna do jogador deve ser SpotLight3D com sombra, máscara "projector" e leve sway.
- SDFGI é feito para mundos abertos grandes e vaza luz em paredes finas de corredor. VoxelGI serve para salas médias com objetos móveis.
- **Fog volumétrica** (fonte 9): `Environment.volumetric_fog_enabled`, densidade baixa (~0.01–0.03), `FogVolume` local com `FogMaterial` + textura de ruído 3D para poeira/vapor. As luzes têm `volumetric_fog_energy`, o que dá o feixe da lanterna.

**Materiais**: PBR com texturas 2K de **Poly Haven** (CC0, fonte 36) e **ambientCG** (CC0, fonte 37). Roughness/normal corretos importam mais que albedo. Use decals (`Decal`) para sujeira, manchas e marcas de mão, quebrando a repetição. A RE7 usou **fotogrametria** extensamente para ambientes e monstros (fontes 32 e 33). A versão indie disso são assets fotoescaneados CC0.

**Pós/câmera** (fonte 11): tonemap AgX (4.4+) ou Filmic, exposição via `CameraAttributesPhysical`/auto exposure lento (olho se adaptando ao escuro), SSAO/SSIL baixos, glow sutil e grão/aberração/VHS num shader de tela para a filmadora.

**Performance**: occlusion culling (OccluderInstance3D) num labirinto rende muito. Use LODs automáticos, sombras só nas luzes próximas e `volumetric_fog` com tamanho de volume 64–96.

---

## 8) Realismo de áudio

- **Passos por material**: COOKIE-POLICE/godot-material-footsteps (MIT, ~65★, ativo em 2026) detecta via metadata, GridMap ou material da superfície (fonte 13). A opção mais simples é gongpha/gd4-simple-mat-footsteps (fonte 24). Dispare no vale do head bob, com 4–6 variações, randomização de pitch ±5% e um volume diferente para agachado.
- **Oclusão/reverb**: Nexus Resonance (Steam Audio no Godot 4, MIT, ~90★, push em dez/2026) faz oclusão física, reverb assado por probe e pathing (fonte 29). Fallback barato: raycast fonte→ouvinte; se bater em parede, `AudioEffectLowPassFilter` no bus + −6 dB. Também há Spatial Audio Extended na AssetLib (fonte 35).
- **Reverb por sala**: `Area3D` tem `reverb_bus_*` nativo (fonte 40). Monte um bus "Room_Small", "Corredor" e "Porão" com `AudioEffectReverb` (fonte 10).
- Sons das interações físicas: **contínuos e parametrizados pela velocidade** (rangido da porta: volume ∝ |ang_vel|; arrasto de caixa: volume ∝ velocidade linear sobre o chão; impacto: `body_entered` + `contact_monitor` com volume ∝ velocidade relativa, com cooldown).

---

## 9) Repos/addons recomendados

Metadados da API do GitHub em 18/12/2026; ★ aproximadas.

| Repo | Godot | Licença | ★ | Último push | O que reaproveitar |
|---|---|---|---|---|---|
| [AdeelTariq/First-Person-Horror-Template](https://github.com/AdeelTariq/First-Person-Horror-Template) | 4.5 | "Other"/NOASSERTION (verificar) | 15 | 2026-11 | Portas e gavetas Amnesia, objetos físicos, controller modular |
| [ThiDiamondDev/horror-fps-template](https://github.com/ThiDiamondDev/horror-fps-template) | 4.3 | MIT (arquivado) | 45 | 2025-08 | Inventário, crafting, portas/gavetas arrastáveis, camcorder com visão noturna |
| [ninetailsrabbit/interaction-kit-3d](https://github.com/ninetailsrabbit/interaction-kit-3d) (AssetLib 3409) | 4.3 | MIT | n/d | 2025-04 (AssetLib) | Pegar/arremessar e interações genéricas |
| [MASSHUU12/godot-interaction-system](https://github.com/MASSHUU12/godot-interaction-system) | 4.x | MIT | 56 | 2025-10 | Arquitetura de interactable/interactor |
| [alvarognnzz/Godot-Interaction-System](https://github.com/alvarognnzz/Godot-Interaction-System) | 4.x | sem licença | 17 | 2024-01 | Só ideias (composição), não copiar código |
| [mbiggeri/Aura_Interaction-Godot3D](https://github.com/mbiggeri/Aura_Interaction-Godot3D) | 4.x | MIT | 6 | 2025-07 | Interação 3D |
| [Kanishkhan/…Pick-up-and-Place-System](https://github.com/Kanishkhan/Godot-3D-A-Simple-Pick-up-and-Place-System) | 4.x | Unlicense | 1 | 2026-07 | Pegar/rotacionar/colocar e empurrar rigid |
| [xxdbali/godot-pickup-system](https://github.com/xxdbali/godot-pickup-system) | 4.x | MIT | 1 | 2025-09 | Pickup |
| [MacdonaldRobinson/Godot4-3D-inventory-and-interaction-system](https://github.com/MacdonaldRobinson/Godot4-3D-inventory-and-interaction-system) | 4.x | sem licença | 19 | 2024-06 | Só referência |
| [exiskra/godot-3D-UI](https://github.com/exiskra/godot-3D-UI) | 4.x | MIT | 15 | 2025-06 | Inventário com modelos 3D |
| [Rubonnek/inventory-manager](https://github.com/Rubonnek/inventory-manager) | 4.x | sem SPDX (verificar) | 77 | 2026-06 | Backend de inventário |
| [BlodyxCZ/Swift-Inventory-Godot-Addon](https://github.com/BlodyxCZ/Swift-Inventory-Godot-Addon) | 4.x | MIT | 12 | 2026-11 | Inventário data-driven |
| [VP-GAMES/Godot4InventoryEditor](https://github.com/VP-GAMES/Godot4InventoryEditor) | 4.0 | MIT | 28 | 2023-02 | Editor de itens (antigo) |
| [COOKIE-POLICE/godot-material-footsteps](https://github.com/COOKIE-POLICE/godot-material-footsteps) | 4.x | MIT | 65 | 2026-06 | **Passos por material** |
| [gongpha/gd4-simple-mat-footsteps](https://github.com/gongpha/gd4-simple-mat-footsteps) | 4.x | MIT | 32 | 2023-12 | Detecção de material de superfície |
| [undomick/godot-nexus-resonance](https://github.com/undomick/godot-nexus-resonance) | 4.x | MIT | ~90 | 2026-12 | **Oclusão/reverb Steam Audio** |
| [chafmere/Viewport_Examples](https://github.com/chafmere/Viewport_Examples) | 4.x | MIT | 14 | 2024-09 | Técnicas anti-clipping de viewmodel |
| [majikayogames gist (shader viewmodel)](https://gist.github.com/majikayogames/94ac6c76650a609e4db09febb82ab197) | 4.3 | CC0 | — | 2024-10 | **Shader anti-clipping + FOV** |
| [etherealxx/xufficient](https://github.com/etherealxx/xufficient) | 4.x | MIT | 1 | 2024-12 | Framework de terror 1ª pessoa |
| [CommunityPokeOrg/godot-fps-horror](https://github.com/CommunityPokeOrg/godot-fps-horror) | 4.x | sem licença | 4 | 2026-09 | Referência (lanterna/sanidade) |
| [jtnicholl/godot4-vr-physics-template](https://github.com/jtnicholl/godot4-vr-physics-template) | 4.x | MIT | 13 | 2023-08 | Mãos físicas (VR) para ideias de grab |

Repos **sem licença** só servem para estudar: legalmente, não se pode copiar o código.

---

## 10) Armadilhas conhecidas

1. **Joints no Jolt**: softness/bias/relaxation ignorados, `node_a` = mundo e corpo único em `node_b`. O setting `Jolt Physics 3D > Joints > World Node` muda isso (fonte 6).
2. **Collision margin do Jolt** encolhe e arredonda shapes pequenas (fusível, chave). Ajuste `Collision Margin Fraction` ou use shapes ligeiramente maiores (fonte 6).
3. **Penetração resolve devagar** no Jolt (Baumgarte só em posição): objeto solto dentro de outro "derrete" para fora lentamente (fonte 6).
4. **Tunneling**: objetos pequenos e rápidos atravessam paredes. Use `continuous_cd`, colisores de parede mais grossos e limite de velocidade do arremesso (fonte 27).
5. **Jitter do objeto segurado/câmera**: render ≠ tick de física. Ative a physics interpolation, chame `reset_physics_interpolation()` ao teleportar e não mexa no transform de RigidBody fora do `_physics_process`/`_integrate_forces` (fontes 4, 30, 31).
6. **Lançamento CharacterBody × RigidBody** com Jolt (fonte 8): restrinja camadas e massa mínima, e nunca deixe o jogador ficar em pé no objeto que está segurando.
7. **Pausa**: `get_tree().paused` congela a física, mas tweens e AnimationPlayer sem `process_mode` correto continuam ou param de forma inconsistente. Defina `process_mode` explicitamente em sockets e portas.
8. **Save do estado físico**: salve `global_transform`, `linear_velocity`/`angular_velocity` e o `sleeping`. Ao carregar, aplique com `freeze=true`, espere 1 frame de física e depois descongele. Em portas cinemáticas, basta salvar `angle`. Itens encaixados guardam o id do socket, nunca a pose.
9. **Reparent de RigidBody** (encaixe/pegar): sempre `freeze = true` antes e restaure `global_transform`. Caso contrário ele "pula".
10. **Mouse capturado + valve/door drag**: consuma o `InputEventMouseMotion` no interactable (`get_viewport().set_input_as_handled()`) para a câmera não girar junto.

---

## 11) Fontes (abertas ou vistas)

1. Frictional Games — "Let's not forget about Physics" (Amnesia) — https://frictionalgames.com/2010-09-lets-not-forget-about-physics/
2. Frictional Games — Penumbra Black Plague Dev Diary #3 — https://frictionalgames.com/2008-01-penumbra-black-plague-developer-diary-3-screens/
3. Godot Forum — HL2/Amnesia-Style Physics Object Manipulation (4.6.1) — https://forum.godotengine.org/t/hl2-amnesia-style-physics-object-manipulation/133886
4. Godot Forum — Instant grab system for Rigidbodies — https://forum.godotengine.org/t/how-can-i-make-an-instant-grab-system-for-rigidbodies/70423
5. Docs — HingeJoint3D — https://docs.godotengine.org/en/stable/classes/class_hingejoint3d.html
6. Docs — Using Jolt Physics — https://docs.godotengine.org/en/latest/tutorials/physics/using_jolt_physics.html
7. KidsCanCode — Character to Rigid Body Interaction (4.x) — https://kidscancode.org/godot_recipes/4.x/physics/character_vs_rigid/
8. Godot Forum — Jolt causing CharacterBody3D/RigidBody3D launch — https://forum.godotengine.org/t/jolt-physics-causing-insane-characterbody3d-and-rigidbody3d-launch-upon-collision/135988
9. Docs — Volumetric fog and fog volumes — https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html
10. Docs — Audio buses — https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html
11. Docs — Environment and post-processing — https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html
12. GitHub — AdeelTariq/First-Person-Horror-Template — https://github.com/AdeelTariq/First-Person-Horror-Template
13. GitHub — COOKIE-POLICE/godot-material-footsteps — https://github.com/COOKIE-POLICE/godot-material-footsteps
14. GitHub — ThiDiamondDev/horror-fps-template — https://github.com/ThiDiamondDev/horror-fps-template
15. Godot Asset Library — Interaction Kit 3D — https://godotengine.org/asset-library/asset/3409
16. GitHub — Kanishkhan/Godot-3D-A-Simple-Pick-up-and-Place-System — https://github.com/Kanishkhan/Godot-3D-A-Simple-Pick-up-and-Place-System
17. GitHub — xxdbali/godot-pickup-system — https://github.com/xxdbali/godot-pickup-system
18. Gist — majikayogames viewmodel clip shader — https://gist.github.com/majikayogames/94ac6c76650a609e4db09febb82ab197
19. GitHub — chafmere/Viewport_Examples — https://github.com/chafmere/Viewport_Examples
20. GitHub — exiskra/godot-3D-UI — https://github.com/exiskra/godot-3D-UI
21. GitHub — Rubonnek/inventory-manager — https://github.com/Rubonnek/inventory-manager
22. Stack Overflow — Godot 4 drag, drop and snap issue — https://stackoverflow.com/questions/75925166/godot-4-drag-drop-and-snap-issue
23. GitHub — MacdonaldRobinson/Godot4-3D-inventory-and-interaction-system — https://github.com/MacdonaldRobinson/Godot4-3D-inventory-and-interaction-system
24. GitHub — gongpha/gd4-simple-mat-footsteps — https://github.com/gongpha/gd4-simple-mat-footsteps
25. The Godot Barn — First-person headbobbing — https://thegodotbarn.com/contributions/snippet/14/first-person-headbobbing
26. YouTube — First-Person Head Bobbing in Godot 4 — https://www.youtube.com/watch?v=YlLgOOq3ljQ
27. Docs — Troubleshooting physics issues — https://docs.godotengine.org/en/stable/tutorials/physics/troubleshooting_physics_issues.html
28. Docs — Using Lightmap GI — https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_lightmap_gi.html · Reflection probes — https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/reflection_probes.html · Intro GI — https://docs.godotengine.org/en/4.6/tutorials/3d/global_illumination/introduction_to_global_illumination.html
29. GitHub — undomick/godot-nexus-resonance — https://github.com/undomick/godot-nexus-resonance
30. Docs — Physics interpolation intro — https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html · Using — https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/using_physics_interpolation.html
31. Godot Forum — Camera jitter with physics interpolation — https://forum.godotengine.org/t/camera-jitter-with-physics-interpolation/112186
32. Kill Screen — How RE7's monsters are made (fotogrametria) — https://www.killscreen.com/capcom-using-photogrammetry-creat/
33. CG Record — RE VII Photogrammetry — https://www.cgrecord.net/2016/09/resident-evil-vii-photogrammerty.html · Tese Uppsala "Photogrammetry for Game Environments 2014-2019" — https://uu.diva-portal.org/smash/get/diva2:1498677/FULLTEXT01.pdf
34. Game Developer — How Red Barrels outlasted Outlast — https://www.gamedeveloper.com/design/horror-in-the-making-how-red-barrels-outlasted-i-outlast-i-
35. Godot Asset Library — Spatial Audio Extended — https://www.godotengine.org/asset-library/asset/edit/21110
36. Poly Haven — License (CC0) — https://polyhaven.com/license
37. ambientCG — License (CC0) — https://docs.ambientcg.com/license/
38. Reddit r/godot (bloqueado, só título/URL): "Inverting mouse motion for doors" https://www.reddit.com/r/godot/comments/1k6yi7f/ · "How do I make Amnesia style door physics?" https://www.reddit.com/r/godot/comments/1bwfn8v/ · "Amnesia style door mechanic" https://www.reddit.com/r/godot/comments/1hqdgyy/ · "Amnesia style physics interactions in Godot 4.5" https://www.reddit.com/r/godot/comments/1nyq5pq/ · "Physics based locked door" https://www.reddit.com/r/godot/comments/1j7sddk/ · "Got some decent mouse-controlled door interaction" https://www.reddit.com/r/godot/comments/1hnssyn/ · "How do I make my CharacterBody3D interact properly with Rigidbodies?" https://www.reddit.com/r/godot/comments/1aqhlnh/
39. GitHub — BlodyxCZ/Swift-Inventory-Godot-Addon — https://github.com/BlodyxCZ/Swift-Inventory-Godot-Addon
40. Docs — Area3D (reverb bus, overrides) — https://docs.godotengine.org/en/stable/classes/class_area3d.html
41. GitHub — MASSHUU12/godot-interaction-system — https://github.com/MASSHUU12/godot-interaction-system
42. GitHub — mbiggeri/Aura_Interaction-Godot3D — https://github.com/mbiggeri/Aura_Interaction-Godot3D
43. GitHub — alvarognnzz/Godot-Interaction-System — https://github.com/alvarognnzz/Godot-Interaction-System
44. GitHub — etherealxx/xufficient · CommunityPokeOrg/godot-fps-horror · jtnicholl/godot4-vr-physics-template · VP-GAMES/Godot4InventoryEditor (links na tabela §9)
45. YouTube — "Use Your Mouse To Open Doors! Amnesia-Like Doors for Godot" — https://www.youtube.com/watch?v=enX2vsufe3U · "Physics Hinge Doors in Godot in 11 Minutes" — https://www.youtube.com/watch?v=QrfMWdMe7pg
46. Docs — FogVolume / FogMaterial — https://docs.godotengine.org/en/stable/classes/class_fogvolume.html · https://docs.godotengine.org/en/stable/classes/class_fogmaterial.html
47. Godot Jolt extension (manutenção) — https://github.com/godot-jolt/godot-jolt

---

## Top 10 recomendações para o DreamMaze
1. Regra de ouro: a flag só muda **no fim** de um movimento visível (tween/física) com som.
2. Portas e gavetas **cinemáticas** (`AnimatableBody3D`) com ângulo/vel/damping e mouse→tangente/r (§2.2). Física de verdade só em props soltos.
3. Válvula por **gesto circular** acumulando ângulo, com resistência inicial e rangido com pitch pela velocidade.
4. Um `Socket3D` genérico (fusível/fita/chave): ghost → aproximação → inserção → clunk → sinal.
5. Pegar objetos por **controle de velocidade** com teto ~1/√massa, rotação com R, quebra de pegada por distância.
6. Ligar **physics interpolation** e checar os settings do Jolt (margem, World Node) antes de afinar qualquer interação.
7. Viewmodel com o **shader anti-clipping CC0** do majikayogames. A filmadora vem do template ThiDiamondDev (MIT).
8. Inspeção em SubViewport `own_world_3d` com rotação por mouse e segredos revelados por ângulo.
9. Visual: LightmapGI + ReflectionProbes + fog volumétrica + PBR 2K CC0 + decals + AgX + auto-exposure lento.
10. Áudio: godot-material-footsteps no vale do head bob + Area3D reverb por sala. Avaliar Nexus Resonance para oclusão real.
