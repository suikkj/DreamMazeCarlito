extends RefCounted
## Fase de QA `laptop` (a14) — o laptop do Escritório abre DE VERDADE ao interagir:
## tampa na dobradiça (0 → 105° em 0,78 s, ease-out com leve peso), tela acende
## (emissivo azul-esverdeado + luz fraca no teclado) e SÓ ENTÃO a interface abre;
## estado persistente em Game.run.flags["laptop_aberto"] (volta à sala / save);
## antes da primeira interação, fechado; prompt "LAPTOP — abrir" → "LAPTOP — usar".
## Rode:  bash C:/dm-work/agents/tools/qa_slot.sh <tag> laptop

const FLAG := "laptop_aberto"
const VIEW_DZ := 0.92
const AIM_UP := 0.175
const AIM_DZ := -0.11


static func _lid(q) -> Variant:
	var area: Area3D = q._area_prefix("laptop")
	if area == null:
		return null
	return area.get_parent()


## Mesma pose de câmera para todas as capturas: em pé diante da mesa, mirando a tela.
static func _pose(q, lid: Variant) -> void:
	var o: Vector3 = (lid as Node3D).global_position
	q.main.player.teleport(Vector3(o.x, 0.05, o.z + VIEW_DZ), 0.0)
	await q._pframes(3)
	await q._aim_at(o + Vector3(0.0, AIM_UP, AIM_DZ))
	await q._frames(5)


static func _wait_lock(q, ms: int) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		if q.main.lock != null and q.main.lock.visible:
			return true
		await q._frames(1)
	return q.main.lock != null and q.main.lock.visible


static func _aabb_of(n: Node3D) -> AABB:
	var mi := n as MeshInstance3D
	var ab: AABB = mi.get_aabb()
	return mi.global_transform * ab


## Câmera livre de evidência (close do laptop aberto), sem mexer na câmera do jogador.
static func _closeup(q, lid: Variant, name: String) -> void:
	var o: Vector3 = (lid as Node3D).global_position
	var cam := Camera3D.new()
	cam.fov = 46.0
	q.main.world.add_child(cam)
	cam.global_position = o + Vector3(0.34, 0.44, 0.62)
	cam.look_at(o + Vector3(0.0, 0.15, -0.10), Vector3.UP)
	cam.current = true
	await q._frames(4)
	await q._shot(name)
	if is_instance_valid(cam):
		cam.queue_free()
	await q._frames(1)
	if q.main.player != null and is_instance_valid(q.main.player):
		q.main.player.camera.current = true


static func _fresh_office(q) -> void:
	WorldState.clear()
	Game.new_run(20261224)
	q.main._load_location("escritorio", "", false)
	await q._w(1.2)
	q._connect_player()


static func run(q) -> void:
	Game.story_bypass = false
	Game.save_disabled = true
	q.main.debug_noai = true
	WorldState.clear()
	Game.new_run(20261220)
	q.main._load_location("escritorio", "", false)
	await q._w(1.2)
	q._connect_player()
	var main = q.main

	# ---------------- 1) o laptop existe e começa FECHADO
	var area: Area3D = q._area_prefix("laptop")
	q._check("Escritório tem hit_laptop", area != null)
	if area == null:
		return
	var lid: Variant = _lid(q)
	q._check("tampa é Interactable3D com o script novo (laptop_lid.gd)", lid is Interactable3D and str(((lid as Node).get_script() as Script).resource_path).ends_with("laptop_lid.gd"), str((lid as Node).get_script()))
	var pivot: Node3D = (lid as Node).get_node_or_null("LidPivot")
	var lid_mesh: Node3D = (lid as Node).get_node_or_null("LidPivot/Lid")
	var base_mesh: Node3D = (lid as Node).get_node_or_null("Base")
	var keys_mesh: Node3D = (lid as Node).get_node_or_null("Keys")
	var screen: Node3D = (lid as Node).get_node_or_null("LidPivot/Screen")
	var glow: OmniLight3D = (lid as Node).get_node_or_null("ScreenGlow") as OmniLight3D
	q._check("peças do laptop existem (pivô, tampa, base, teclado, tela, luz)", pivot != null and lid_mesh != null and base_mesh != null and keys_mesh != null and screen != null and glow != null)

	await _pose(q, lid)
	var base_ab := _aabb_of(base_mesh)
	var keys_ab := _aabb_of(keys_mesh)
	var lid_ab := _aabb_of(lid_mesh)
	var open_deg: float = rad_to_deg(float(lid.get("angle")))
	q._check("antes da primeira interação: tampa fechada (ângulo ≈ 0°)", open_deg < 0.5 and absf(float(pivot.rotation.x) - PI * 0.5) < 0.02, "angle=%.2f° rot.x=%.3f" % [open_deg, float(pivot.rotation.x)])
	q._check("fechado: tela apagada e luz da tela desligada", not screen.visible and not glow.visible and float(glow.light_energy) <= 0.001, "screen=%s glow=%s e=%.2f" % [str(screen.visible), str(glow.visible), float(glow.light_energy)])
	q._check("fechado: flags laptop_aberto/laptop_open falsas", not bool(Game.get_flag(FLAG, false)) and not bool(Game.get_flag("laptop_open", false)))
	q._check("fechada, a tampa não atravessa base nem teclado", lid_ab.position.y >= base_ab.end.y + 0.001 and lid_ab.position.y >= keys_ab.end.y + 0.0005 and lid_ab.position.z >= base_ab.position.z - 0.002 and lid_ab.end.z <= base_ab.end.z + 0.002, "tampa_y=%.4f base_topo=%.4f teclas_topo=%.4f" % [lid_ab.position.y, base_ab.end.y, keys_ab.end.y])
	q._check("prompt fechado: 'LAPTOP — abrir'", str(main.player.current_prompt) == "LAPTOP — abrir", str(main.player.current_prompt))
	await q._w(0.15)
	var h = main.hud
	q._check("HUD v5 mostra 'laptop' na 1ª linha e 'E abrir' na 2ª (sem 'E examinar')", str(h._prompt_name.text) == "laptop" and str(h._prompt_key.text) == "E" and str(h._prompt_text.text) == "abrir" and h._prompt_root.visible, "nome='%s' tecla='%s' acao='%s'" % [str(h._prompt_name.text), str(h._prompt_key.text), str(h._prompt_text.text)])
	await q._shot("laptop_00_prompt_abrir")

	# ---------------- 2) capturas da animação (0 / 33 / 66 / 100 %) na mesma pose
	h.visible = false   # só o HUD sai: o prompt não cobre a tela; a camada VHS continua
	lid.call("qa_set_progress", 0.0)
	await q._frames(3)
	await q._shot("laptop_00_fechado")
	var stages: Array = []
	for p in [0.33, 0.66, 1.0]:
		var a: float = rad_to_deg(float(lid.call("qa_set_progress", p)))
		await q._frames(3)
		stages.append(a)
		var lab := "33" if absf(p - 0.33) < 0.01 else ("66" if absf(p - 0.66) < 0.01 else "100")
		await q._shot("laptop_%s_abrindo" % lab)
		var ab := _aabb_of(lid_mesh)
		q._check("captura %s%%: tampa em %.1f°, acima do tampo (sem atravessar mesa/teclado)" % [lab, a], ab.position.y >= base_ab.end.y + 0.0005, "y_min=%.4f base_topo=%.4f" % [ab.position.y, base_ab.end.y])
	q._check("curva da abertura: 33% ≈ 55°, 66% ≈ 96°, 100% = 105° (ease-out com peso)", float(stages[0]) > 40.0 and float(stages[0]) < 70.0 and float(stages[1]) > 85.0 and float(stages[1]) < 104.0 and float(stages[2]) >= 104.8, "33%%=%.1f 66%%=%.1f 100%%=%.1f" % [float(stages[0]), float(stages[1]), float(stages[2])])
	lid.call("qa_set_progress", 0.66)
	await q._frames(2)
	q._check("a tela acende com a tampa aberta (emissivo visível + luz fraca no teclado)", screen.visible and glow.visible and float(glow.light_energy) > 0.6, "screen=%s glow=%s e=%.2f" % [str(screen.visible), str(glow.visible), float(glow.light_energy)])
	var smat: StandardMaterial3D = (screen as MeshInstance3D).material_override as StandardMaterial3D
	q._check("tela é emissiva/unshaded azul-esverdeada (textura gerada, sem luz da cena)", smat != null and smat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and smat.albedo_texture != null and glow.light_color.b > glow.light_color.r, "cor=%s" % str(glow.light_color))
	lid.call("qa_set_progress", 1.0)
	await q._frames(3)
	await _closeup(q, lid, "laptop_close_aberto")
	# volta ao estado fechado (sem salvar): o teste de interação parte do zero
	lid.call("qa_set_progress", 0.0)
	await q._frames(3)
	h.visible = true
	q._check("qa_set_progress(0) volta fechado e com tela apagada", rad_to_deg(float(lid.get("angle"))) < 0.01 and not screen.visible and not glow.visible)

	# ---------------- 3) interação real (E): anima, acende e SÓ ENTÃO abre a interface
	await _pose(q, lid)
	q._check("mirando o laptop fechado o prompt é 'LAPTOP — abrir'", str(main.player.current_prompt) == "LAPTOP — abrir", str(main.player.current_prompt))
	q._key(KEY_E, true)
	await q._frames(3)
	q._key(KEY_E, false)
	var t0 := Time.get_ticks_msec()
	await q._w(0.24)
	var a_mid: float = rad_to_deg(float(lid.get("angle")))
	var lock_at_mid: bool = main.lock != null and main.lock.visible
	q._check("E abre a tampa em animação (≈0,24 s: 20–80°), sem pular na interface", a_mid > 20.0 and a_mid < 80.0 and not lock_at_mid, "angle=%.1f° lock=%s" % [a_mid, str(lock_at_mid)])
	await q._w(0.26)
	q._check("no meio da abertura (≈0,5 s) a tela já está acesa e a luz da tela ligada", screen.visible and glow.visible and float(glow.light_energy) > 0.6 and not (main.lock != null and main.lock.visible), "angle=%.1f° screen=%s e=%.2f" % [rad_to_deg(float(lid.get("angle"))), str(screen.visible), float(glow.light_energy)])
	var opened: bool = await _wait_lock(q, 1600)
	var elapsed := float(Time.get_ticks_msec() - t0) / 1000.0
	var end_deg: float = rad_to_deg(float(lid.get("angle")))
	q._check("a interface (login KALI-OS) abre depois da animação: 0,55–1,15 s, tampa ≥ 100°", opened and elapsed >= 0.55 and elapsed <= 1.15 and end_deg >= 100.0, "ms=%.0f angle=%.1f°" % [elapsed * 1000.0, end_deg])
	q._check("login aberto no contexto do laptop e jogo em modal", opened and str(main.lock.get("_mode")) == "login" and str(main.get("lock_context")) == "laptop" and bool(main.get("_modal")), "mode=%s ctx=%s modal=%s" % [str(main.lock.get("_mode")), str(main.get("lock_context")), str(main.get("_modal"))])
	q._check("flag persistente laptop_aberto=true e WorldState angle=105°", bool(Game.get_flag(FLAG, false)) and absf(float(WorldState.get_state("escritorio/laptop_lid").get("angle", 0.0)) - deg_to_rad(105.0)) < 0.01, str(WorldState.get_state("escritorio/laptop_lid")))
	await q._shot("laptop_ui_login")
	main.lock.call("cancel")
	await q._w(0.45)
	q._check("cancelar o login devolve o controle (sem modal/pausa)", not bool(main.get("_modal")) and not q.get_tree().paused, "modal=%s paused=%s" % [str(main.get("_modal")), str(q.get_tree().paused)])

	# ---------------- 4) depois de aberto: tela acesa, prompt 'usar'
	await _pose(q, lid)
	q._check("aberto: tela acesa, luz ligada e tampa a 105°", screen.visible and glow.visible and float(glow.light_energy) > 0.6 and rad_to_deg(float(lid.get("angle"))) >= 104.8, "e=%.2f angle=%.1f" % [float(glow.light_energy), rad_to_deg(float(lid.get("angle")))])
	q._check("prompt aberto: 'LAPTOP — usar'", str(main.player.current_prompt) == "LAPTOP — usar" and bool(lid.call("is_open")), str(main.player.current_prompt))
	await q._w(0.15)
	q._check("HUD v5 aberto: 'laptop' + 'E usar'", str(h._prompt_name.text) == "laptop" and str(h._prompt_text.text) == "usar" and str(h._prompt_key.text) == "E", "nome='%s' acao='%s'" % [str(h._prompt_name.text), str(h._prompt_text.text)])
	await q._shot("laptop_aberto_pose")
	# E de novo (prompt 'usar'): a interface abre na hora, sem reanimar a tampa
	var t_use := Time.get_ticks_msec()
	q._key(KEY_E, true)
	await q._frames(3)
	q._key(KEY_E, false)
	var reopened: bool = await _wait_lock(q, 600)
	var use_ms := float(Time.get_ticks_msec() - t_use)
	q._check("E de novo com o laptop aberto ('usar'): a interface abre na hora (<300 ms), sem reanimar", reopened and use_ms < 300.0 and rad_to_deg(float(lid.get("angle"))) >= 104.8, "ms=%.0f lock=%s" % [use_ms, str(reopened)])
	if main.lock != null and main.lock.visible:
		main.lock.call("cancel")
	await q._w(0.4)

	# ---------------- 5) voltar à sala: continua aberto
	main._load_location("escritorio", "", false)
	await q._w(1.2)
	q._connect_player()
	lid = _lid(q)
	await _pose(q, lid)
	pivot = (lid as Node).get_node_or_null("LidPivot")
	screen = (lid as Node).get_node_or_null("LidPivot/Screen")
	glow = (lid as Node).get_node_or_null("ScreenGlow") as OmniLight3D
	q._check("ao recarregar a sala o laptop continua aberto (flag), tela acesa e prompt 'usar'", rad_to_deg(float(lid.get("angle"))) >= 104.8 and screen.visible and glow.visible and float(glow.light_energy) > 0.6 and str(main.player.current_prompt) == "LAPTOP — usar" and not bool(Game.get_flag("laptop_open", false)), "angle=%.1f° prompt='%s' logado=%s" % [rad_to_deg(float(lid.get("angle"))), str(main.player.current_prompt), str(bool(Game.get_flag("laptop_open", false)))])
	await q._shot("laptop_apos_recarregar")

	# ---------------- 6) save → run nova (fechado) → load_run (aberto)
	Game.save_disabled = false
	Game.save_game(true)
	Game.save_disabled = true
	var raw := ""
	if FileAccess.file_exists("user://dreammaze_save.json"):
		raw = FileAccess.get_file_as_string("user://dreammaze_save.json")
	q._check("save gravado em user:// com \"laptop_aberto\": true", raw.contains("\"laptop_aberto\": true"), raw.substr(0, 80))
	WorldState.clear()
	Game.new_run(20261221)
	main._load_location("escritorio", "", false)
	await q._w(1.2)
	q._connect_player()
	lid = _lid(q)
	await _pose(q, lid)
	q._check("run nova (sem a flag): o laptop volta fechado e com prompt 'abrir'", rad_to_deg(float(lid.get("angle"))) < 0.5 and not bool(Game.get_flag(FLAG, false)) and str(main.player.current_prompt) == "LAPTOP — abrir", "angle=%.1f prompt='%s'" % [rad_to_deg(float(lid.get("angle"))), str(main.player.current_prompt)])
	var loaded: bool = Game.load_run()
	main._load_location("escritorio", "", false)
	await q._w(1.2)
	q._connect_player()
	lid = _lid(q)
	await _pose(q, lid)
	screen = (lid as Node).get_node_or_null("LidPivot/Screen")
	glow = (lid as Node).get_node_or_null("ScreenGlow") as OmniLight3D
	q._check("load_run restaura laptop_aberto: tampa aberta, tela acesa e prompt 'usar'", loaded and bool(Game.get_flag(FLAG, false)) and rad_to_deg(float(lid.get("angle"))) >= 104.8 and screen.visible and glow.visible and str(main.player.current_prompt) == "LAPTOP — usar", "loaded=%s angle=%.1f flag=%s prompt='%s'" % [str(loaded), rad_to_deg(float(lid.get("angle"))), str(bool(Game.get_flag(FLAG, false))), str(main.player.current_prompt)])

	# ---------------- 7) arrasto (E + mouse) continua abrindo à mão: −70 px ≈ 59° (igual ao código antigo)
	await _fresh_office(q)
	lid = _lid(q)
	await _pose(q, lid)
	q._key(KEY_E, true)
	await q._frames(2)
	var mm := InputEventMouseMotion.new()
	mm.relative = Vector2(0, -70)
	mm.position = Vector2(640, 360)
	Input.parse_input_event(mm)
	await q._frames(3)
	q._key(KEY_E, false)
	await q._frames(4)
	var drag_deg: float = rad_to_deg(float(lid.get("angle")))
	var wsl: Dictionary = WorldState.get_state("escritorio/laptop_lid")
	q._check("arrasto (E + mouse −70 px): tampa entreaberta (30–75°), sem interface e sem flag", drag_deg > 30.0 and drag_deg < 75.0 and not (main.lock != null and main.lock.visible) and not bool(Game.get_flag(FLAG, false)), "angle=%.1f°" % drag_deg)
	q._check("arrasto parcial salva o ângulo no WorldState escritorio/laptop_lid", float(wsl.get("angle", 0.0)) > 0.6, str(wsl))
	await _pose(q, lid)
	q._key(KEY_E, true)
	await q._frames(3)
	q._key(KEY_E, false)
	var opened2: bool = await _wait_lock(q, 1600)
	q._check("E na tampa entreaberta completa a abertura e abre o login", opened2 and rad_to_deg(float(lid.get("angle"))) >= 100.0 and bool(Game.get_flag(FLAG, false)), "lock=%s angle=%.1f" % [str(opened2), rad_to_deg(float(lid.get("angle")))])
	if main.lock != null and main.lock.visible:
		main.lock.call("cancel")
	await q._w(0.4)

	# ---------------- 8) E com o mouse tremido não é engolido: abre de verdade
	await _fresh_office(q)
	lid = _lid(q)
	await _pose(q, lid)
	q._key(KEY_E, true)
	await q._frames(2)
	var mm2 := InputEventMouseMotion.new()
	mm2.relative = Vector2(0, -8)
	mm2.position = Vector2(640, 360)
	Input.parse_input_event(mm2)
	await q._frames(2)
	q._key(KEY_E, false)
	var opened3: bool = await _wait_lock(q, 1600)
	q._check("E com tremor de mouse (≈7 px) conta como toque: tampa abre até 105° e o login abre", opened3 and rad_to_deg(float(lid.get("angle"))) >= 104.8 and bool(Game.get_flag(FLAG, false)), "lock=%s angle=%.1f" % [str(opened3), rad_to_deg(float(lid.get("angle")))])
	if main.lock != null and main.lock.visible:
		main.lock.call("cancel")
	await q._w(0.35)
	q._check("estado final: aberto, logado=false (login não foi respondido), sem modal", bool(Game.get_flag(FLAG, false)) and not bool(Game.get_flag("laptop_open", false)) and not bool(main.get("_modal")) and not q.get_tree().paused)
