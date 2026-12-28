extends Node
## Capturas dos cinco minijogos (temporário): titulo, meio de jogo e fim.


func _sim(j: Fita02Minijogo, seg: float) -> void:
	var t := 0.0
	while j.estado == Fita02Minijogo.JOGANDO and t < seg:
		j._auto()
		j.passo(1.0 / 60.0)
		t += 1.0 / 60.0


func _sim_ate(j: Fita02Minijogo, cond: Callable, limite: float) -> void:
	var t := 0.0
	while j.estado == Fita02Minijogo.JOGANDO and t < limite and not cond.call():
		j._auto()
		j.passo(1.0 / 60.0)
		t += 1.0 / 60.0


func _foto(sv: SubViewport, arq: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	sv.get_texture().get_image().save_png(arq)
	print("[VIS] ", arq)


func _nova(j: Fita02Minijogo) -> SubViewport:
	var sv := SubViewport.new()
	sv.size = j.tela
	sv.disable_3d = true
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(sv)
	sv.add_child(j)
	j.set_process(false)
	return sv


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute("C:/dm-work/f02/ajud/shots_jogos")
	var d := "C:/dm-work/f02/ajud/shots_jogos/"

	# PASSO CERTO
	var pc := Fita02PassoCerto.new()
	var sv := _nova(pc)
	await _foto(sv, d + "passo_certo_titulo.png")
	pc.iniciar()
	_sim(pc, 14.0)
	pc.queue_redraw()
	await _foto(sv, d + "passo_certo_jogo.png")
	_sim_ate(pc, func() -> bool: return pc.faixa == 2 and pc.relogio > 20.0, 190.0)
	pc.queue_redraw()
	await _foto(sv, d + "passo_certo_dorme.png")
	_sim(pc, 300.0)
	pc.queue_redraw()
	await _foto(sv, d + "passo_certo_fim.png")
	sv.queue_free()

	# ROTA 13
	var r := Fita02Rota13.new()
	sv = _nova(r)
	await _foto(sv, d + "rota13_titulo.png")
	r.iniciar()
	_sim(r, 5.0)
	r.queue_redraw()
	await _foto(sv, d + "rota13_jogo.png")
	_sim(r, 4.0)
	r.queue_redraw()
	await _foto(sv, d + "rota13_jogo2.png")
	_sim(r, 200.0)
	r.queue_redraw()
	await _foto(sv, d + "rota13_fim.png")
	sv.queue_free()

	# INVASÃO
	var inv := Fita02Invasao.new()
	sv = _nova(inv)
	await _foto(sv, d + "invasao_titulo.png")
	inv.iniciar()
	_sim(inv, 6.0)
	inv.queue_redraw()
	await _foto(sv, d + "invasao_onda1.png")
	_sim_ate(inv, func() -> bool: return inv.onda == 2 and inv._onda_t > 3.0, 120.0)
	inv.queue_redraw()
	await _foto(sv, d + "invasao_onda3.png")
	_sim_ate(inv, func() -> bool: return not inv.chefe.is_empty() and float(inv.chefe["y"]) > 100.0, 200.0)
	inv.queue_redraw()
	await _foto(sv, d + "invasao_chefe.png")
	_sim(inv, 200.0)
	inv.queue_redraw()
	await _foto(sv, d + "invasao_fim.png")
	sv.queue_free()

	# ENCAIXE
	var e := Fita02Encaixe.new()
	sv = _nova(e)
	await _foto(sv, d + "encaixe_titulo.png")
	e.iniciar()
	_sim(e, 0.30)
	e.queue_redraw()
	await _foto(sv, d + "encaixe_jogo.png")
	_sim_ate(e, func() -> bool: return e.nivel >= 10, 60.0)
	e.queue_redraw()
	await _foto(sv, d + "encaixe_lascas.png")
	_sim(e, 60.0)
	e.queue_redraw()
	await _foto(sv, d + "encaixe_fim.png")
	sv.queue_free()

	# QUEBRA-CÉU
	var q := Fita02QuebraCeu.new()
	sv = _nova(q)
	await _foto(sv, d + "quebra_ceu_titulo.png")
	q.iniciar()
	_sim(q, 6.0)
	q.queue_redraw()
	await _foto(sv, d + "quebra_ceu_jogo.png")
	_sim_ate(q, func() -> bool: return q.tela_idx == 2 and q.tijolos.size() < 22, 400.0)
	q.queue_redraw()
	await _foto(sv, d + "quebra_ceu_tela3.png")
	_sim(q, 1200.0)
	q.queue_redraw()
	await _foto(sv, d + "quebra_ceu_campo.png")
	sv.queue_free()

	get_tree().quit(0)
