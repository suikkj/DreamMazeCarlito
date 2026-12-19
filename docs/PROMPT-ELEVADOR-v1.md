# PROMPT — ELEVADOR: INTERIOR, COLISÃO E DESCIDA — v1 — **OBSOLETO**
> **OBSOLETO:** use `PROMPT-ELEVADOR-v2.md`. O v1 era um contrato de implementação; o v2 é a especificação detalhada de cabine e portas, com a descida como fase futura e sem alterar código.
## *Entre Monstros e Máquinas — As Fitas* · Corredor e elevador de carga

> **Status:** diagnóstico + contrato de implementação. **Nada foi alterado no elevador ainda.** O `world_builder.gd` e o `asfitas_main.gd` atuais continuam sendo a verdade.
>
> **Alvo:** `C:/Users/lucas/Documents/Projetos programação/DreamMazeCarlito`.
>
> **Problema do usuário:** o elevador “não tem parte de dentro”, pode ser atravessado e não tem animação de descida.

---

## 0. Diagnóstico verificado

### 0.1 Geometria e colisão

Em `scripts/asfitas/world_builder.gd`, `_elevator()` (linha ~506) constrói a cabine atrás das portas com `box(..., false)`:

```gdscript
box(Vector3(2.28, 2.46, 0.10), Vector3(0, 1.23, -0.62), _mat_metal, false, root)  # fundo
box(Vector3(0.08, 2.46, 0.86), Vector3(-1.10, 1.23, -0.18), _mat_dark_metal, false, root)
box(Vector3(0.08, 2.46, 0.86), Vector3(1.10, 1.23, -0.18), _mat_dark_metal, false, root)
box(Vector3(2.28, 0.10, 0.86), Vector3(0, 2.48, -0.18), _mat_dark_metal, false, root)
box(Vector3(2.24, 0.07, 0.86), Vector3(0, 0.035, -0.18), _mat_metal, false, root)
```

O quinto argumento é `collide`; `false` significa **sem `StaticBody3D`**. O `box()` (linha ~129) só cria colisão quando `collide=true`. Por isso o jogador atravessa o fundo, as laterais e o piso da cabine. As paredes externas de pedra usam `true`, mas a cabine não.

A cabine tem apenas **0,86 m de profundidade** e o fundo em `z=-0,62`; é mais um nicho do que um interior. O jogador não tem para onde recuar quando as portas fecham.

### 0.2 Portas

O GLB `assets_sourced/vinish/elevator_doors.glb` tem **5 nodes**:

- `Frame`
- `Button_Up`
- `Button_Down`
- `Door_L` — translation `[0, 0.0165, -0.04]`
- `Door_R` — translation `[0, 0.0165, -0.04]`

**Nenhuma animação.** `open_elevator()` (linha ~576) encontra `Door_L/Door_R` e faz tween de `position:x` em ±0,54 m por 1,15 s. O log do teste com `--openlift` imprime `[LIFT] opening Door_L Door_R`, mas a captura de `--look=elevator_near` não mostra as portas abertas; o enquadramento pode estar dentro/colado no vão, ou o movimento não está aparecendo. **Não concluir que o tween funciona sem uma captura de fora e sem ler as posições em runtime.**

### 0.3 Fluxo atual

- `take_map()` (em `asfitas_main.gd`, ~linha 960) tweena o jogador até a porta, chama `world.open_elevator()`, espera, faz fade e `_load_location("labirinto", "corredor")`. **Não há descida; é um teleporte.**
- `freight_elevator()` (~linha 1480) chama `goto_location("quarto")` direto. **Também não há descida.**
- `elevator_dead()` (~linha 1220) é a recusa antes das válvulas; não confundir com a cabine.
- `--openlift` só abre as portas; não coloca o jogador dentro nem desce.

### 0.4 Captura

`shots/elevator_v3/` foi gerado com:

```bash
Godot --path . --resolution 1280x720 --write-movie shots/elevator_v3/f.png \
  --fixed-fps 10 --quit-after 36 -- --loc=corredor --openlift --look=elevator_near
```

O frame final mostra o elevador **fechado**, sem cabine visível. Isso é consistente com a falta de colisão e com o enquadramento, mas **não prova** que o tween falhou. A próxima implementação precisa de um teste de posição das portas e de uma captura de fora.

---

## 1. Requisitos

1. **Interior real:** cabine com 1,4–1,8 m de profundidade, piso, teto, fundo, laterais, corrimão, luz e painel interno.
2. **Colisão:** o jogador não atravessa piso, fundo, laterais, teto nem portas fechadas. Portas abertas liberam a passagem.
3. **Portas:** abrem ao chamar; fecham quando o jogador entra e aciona a descida; não prendem o jogador fora.
4. **Descida:** animação visível de 2,5–3,0 m (ou equivalente) com porta fechada, câmera tremendo, luz piscando, som de motor/cabo, fade e chegada.
5. **Sem teleporte:** `take_map()` e `freight_elevator()` não devem chamar `_load_location()` antes da descida.
6. **Sem softlock:** se o jogador sair antes de fechar, a porta reabre; se a cena falhar, há fallback para o comportamento atual.
7. **IDs preservados:** `elevator`, `elevator_panel`, `freight`.
8. **Teste:** `--loc=corredor --openlift`, `--look=elevator`, `--look=elevator_near`, `--chain`.

---

## 2. Implementação recomendada

### 2.1 Cabine sólida

Criar um `CabRoot` (Node3D) dentro de `Elevator` e mover para ele o piso, teto, fundo, laterais, corrimão, luz e painel. Trocar `false` por `true` nos volumes:

```gdscript
box(Vector3(2.28, 2.46, 0.12), Vector3(0, 1.23, -1.55), _mat_metal, true, cab)      # fundo
box(Vector3(0.10, 2.46, 1.55), Vector3(-1.10, 1.23, -0.78), _mat_dark_metal, true, cab)
box(Vector3(0.10, 2.46, 1.55), Vector3(1.10, 1.23, -0.78), _mat_dark_metal, true, cab)
box(Vector3(2.28, 0.10, 1.55), Vector3(0, 2.48, -0.78), _mat_dark_metal, true, cab)
box(Vector3(2.28, 0.08, 1.55), Vector3(0, 0.04, -0.78), _mat_metal, true, cab)
```

O `box()` já cria `StaticBody3D` na layer 1. O piso precisa de colisão; sem ele o jogador cai ou atravessa. O vão da parede tem 2,50 m; a cabine pode ir a 1,55 m de profundidade sem sair do nicho.

**Atenção:** a parede de pedra atrás do elevador precisa de um vão real; não deixar uma parede sólida dentro da cabine. Verificar o `_build_corridor` (parede do fundo) e o `_elevator` na mesma cena.

### 2.2 Colisão das portas

`Door_L`/`Door_R` são nós visuais do GLB. Adicionar a cada um um `AnimatableBody3D` + `CollisionShape3D` (BoxShape 1,02×2,16×0,07) como filho, com `collision_layer=1` e `collision_mask=0`. O `AnimatableBody3D` acompanha o tween da porta sem “teleportar” a colisão. Não usar `StaticBody3D` filho de porta em movimento sem testar o sync.

Quando as portas abrem, a colisão sai junto; quando fecham, bloqueia. O vão central não deve ter um `StaticBody` fixo na frente.

### 2.3 Trigger de entrada

Criar `Area3D` dentro da cabine (2,0×2,2×1,2), layer 4, monitorando o corpo do jogador. Ao entrar:

- `player.in_cab = true`;
- prompt `ENTRAR / DESCER` (ou `FECHAR E DESCER`);
- `elevator_panel` dentro da cabine também chama a descida;
- não iniciar a descida só por entrar; esperar o input, para o jogador poder olhar.

### 2.4 Sequência de descida

Criar `start_elevator_ride(target: String)` em `world_builder.gd` ou `asfitas_main.gd` (preferir `asfitas_main`, que já controla fade/HUD):

1. `ride_state = MOVING`; bloquear input do player (`set_cinematic(true)`), mouse visível? Não; câmera travada.
2. Fechar portas em 0,8 s; tocar `door_creak`; esperar 0,2 s.
3. `Tween` do `CabRoot` em Y de 0 para -3,0 m em 2,4 s, `TRANS_SINE`, `EASE_IN_OUT`.
4. O jogador precisa descer junto:
   - **Opção A (recomendada):** reparentar o player para `CabRoot` durante a viagem (`reparent(cab, true)`), restaurar para o mundo no fim. Testar `CharacterBody3D` e câmera.
   - **Opção B:** mover `player.global_position.y` no mesmo tween; simples, mas o player pode escorregar.
   - **Opção C:** `AnimatableBody3D` no piso e deixar o player em cima; a plataforma move o corpo. Testar.
5. Câmera: shake de 0,03–0,05 m, frequência 8–12 Hz; não usar `Camera3D` nova. Luz da cabine pisca 2–3 vezes; som de motor/cabo.
6. Fade para preto em 0,8 s; `_load_location(target)`; `_fade_to(0.0)`; restaurar player/input.
7. `freight_elevator()` usa a mesma sequência com `target="quarto"`; `take_map()` usa `target="labirinto"` e só abre as portas no início, sem `_load_location` direto.

**Tempo total:** 4–6 s. Não fazer uma descida de 20 s.

### 2.5 Fallback

Se o reparent/tween falhar, manter o comportamento atual (`open_elevator` + fade + `_load_location`) atrás de `settings.elevator_ride = false`. O jogador nunca fica preso.

---

## 3. Testes

```bash
# portas e cabine de fora
Godot --path . --resolution 1280x720 --write-movie shots/elevator_v4/out.png \
  --fixed-fps 10 --quit-after 36 -- --loc=corredor --openlift --look=elevator

# perto da porta, para ver o vão
Godot --path . --resolution 1280x720 --write-movie shots/elevator_v4/near.png \
  --fixed-fps 10 --quit-after 36 -- --loc=corredor --openlift --look=elevator_near

# fluxo completo
Godot --path . --headless -- --chain
```

Checklist:
- [ ] Caminhar contra o fundo/laterais/piso: não atravessa.
- [ ] Portas abertas: passagem livre; portas fechadas: bloqueiam.
- [ ] Entrar, acionar, portas fecham, descida visível, chegada em `labirinto`/`quarto`.
- [ ] Sair antes de acionar: porta reabre; sem softlock.
- [ ] `--chain` passa.
- [ ] Capturas 1280/1920; sem clipping de câmera.
- [ ] Sem mudar IDs/puzzles.

---

## 4. O que **não** fazer

- Não mover o `Elevator` root inteiro se ele contém a parede de pedra; mover só `CabRoot` + portas.
- Não animar CSG; usar `Tween`/`AnimatableBody3D`.
- Não usar `box(..., false)` no piso/laterais/fundo da cabine.
- Não chamar `_load_location()` antes do fim da descida.
- Não commitar o GLB da Valve; o elevador da Vinish é CC BY 4.0 (crédito).
- Não afirmar que o elevador foi corrigido sem captura e teste de colisão.

**Status:** o próximo passo é implementar 2.1–2.4 em branch separada e capturar. O repositório está com outra sessão ativa (`title_ui.gd` modificado); não sobrescrever.
