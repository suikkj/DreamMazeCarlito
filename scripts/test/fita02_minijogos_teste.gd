extends Node
## Prova dos cinco minijogos novos sem janela: um robô joga cada um do começo até a meta.
##   bash C:/dm-work/f02/g.sh 600 --headless scenes/test/fita02_minijogos_teste.tscn
## Imprime PASS/FAIL por jogo e uma linha de falhas no fim.

var _falhas := 0


func _ok(nome: String, v: bool, info := "") -> void:
	print("[F02] %s %s %s" % ["PASS" if v else "FAIL", nome, info])
	_falhas += int(not v)


func _novo(j: Fita02Minijogo) -> Fita02Minijogo:
	return j.get_script().new() as Fita02Minijogo


func _prova(nome: String, j: Fita02Minijogo, seg: float) -> void:
	print("[F02] --- %s ---" % nome)
	var batidas := [0]
	j.meta_batida.connect(func() -> void: batidas[0] += 1)
	j.iniciar()
	var t0 := Time.get_ticks_msec()
	var ok: bool = j.robo_joga(seg)
	var ms := Time.get_ticks_msec() - t0
	_ok(nome + " robô bate a meta", ok and j.meta_ok, "pontos=%d estado=%d ganhou=%s ms=%d" % [j.pontos, j.estado, str(j.ganhou), ms])
	_ok(nome + " venceu a partida", j.estado == Fita02Minijogo.FIM and j.ganhou and j.derrotas == 0, "derrotas=%d" % j.derrotas)
	_ok(nome + " recorde guardado", j.recorde == j.pontos and j.recorde > 0, "recorde=%d" % j.recorde)
	_ok(nome + " meta_batida disparou uma vez", batidas[0] == 1, "vezes=%d" % batidas[0])
	var q := _novo(j)
	q.carregar(j.dados())
	_ok(nome + " recorde e meta sobrevivem ao save", q.recorde == j.recorde and q.meta_ok and q.derrotas == j.derrotas, "rec=%d meta=%s" % [q.recorde, str(q.meta_ok)])
	q.free()
	var z := _novo(j)
	z.trapaca()
	_ok(nome + " trapaca marca a meta", z.meta_ok)
	z.free()


## Terceira derrota derruba a meta (sem ganhar nada): a instância nova já começa com 2 derrotas.
func _tombo(nome: String, derruba: Callable) -> void:
	var r := _novo_por_nome(nome)
	var batidas := [0]
	r.meta_batida.connect(func() -> void: batidas[0] += 1)
	r.derrotas = 2
	r.iniciar()
	var limpa := not r.meta_ok
	derruba.call(r)
	_ok(nome + " parado não ganha meta", limpa)
	_ok(nome + " 3ª derrota faz a meta cair", r.derrotas >= 3 and r.meta_ok and batidas[0] == 1, "derrotas=%d meta=%s" % [r.derrotas, str(r.meta_ok)])
	r.free()


func _novo_por_nome(nome: String) -> Fita02Minijogo:
	match nome:
		"passo_certo": return Fita02PassoCerto.new()
		"rota13": return Fita02Rota13.new()
		"invasao": return Fita02Invasao.new()
		"encaixe": return Fita02Encaixe.new()
		"quebra_ceu": return Fita02QuebraCeu.new()
	return null


func _derrota_ociosa(j: Fita02Minijogo, limite: float) -> void:
	var t := 0.0
	while j.estado == Fita02Minijogo.JOGANDO and t < limite:
		j.passo(1.0 / 60.0)
		t += 1.0 / 60.0


func _afunda_bola(r: Fita02Minijogo) -> void:
	r.vidas = 1
	r.bola["presa"] = false
	r.bola["x"] = 12.0
	r.bola["y"] = 340.0
	r.bola["vx"] = 0.0
	r.bola["vy"] = 120.0
	r.passo(0.05)


func _ready() -> void:
	# 1) PASSO CERTO
	var pc := Fita02PassoCerto.new()
	_prova("passo_certo", pc, 400.0)
	_ok("passo_certo tocou as três músicas", pc.faixa == 2 and pc.musica_3, "faixa=%d musica_3=%s" % [pc.faixa, str(pc.musica_3)])
	var pcs := Fita02PassoCerto.new()
	pcs.carregar(pc.dados())
	_ok("passo_certo musica_3 sobrevive ao save", pcs.musica_3)
	pcs.free()
	pc.free()
	_tombo("passo_certo", func(r: Fita02Minijogo) -> void: _derrota_ociosa(r, 60.0))

	# 2) ROTA 13
	var r13 := Fita02Rota13.new()
	_prova("rota13", r13, 200.0)
	_ok("rota13 completou as três voltas", r13.volta >= 3, "volta=%d" % r13.volta)
	r13.free()
	_tombo("rota13", func(r: Fita02Minijogo) -> void: _derrota_ociosa(r, 120.0))

	# 3) INVASÃO
	var inv := Fita02Invasao.new()
	_prova("invasao", inv, 400.0)
	_ok("invasao derrotou o chefe na sexta onda", inv.onda == 5 and inv.chefe.is_empty(), "onda=%d" % (inv.onda + 1))
	inv.free()
	_tombo("invasao", func(r: Fita02Minijogo) -> void: _derrota_ociosa(r, 90.0))

	# 4) ENCAIXE
	var enc := Fita02Encaixe.new()
	_prova("encaixe", enc, 300.0)
	_ok("encaixe chegou ao nível 10 com as lascas", enc.nivel == 10 and enc.linhas >= 40, "nivel=%d linhas=%d" % [enc.nivel, enc.linhas])
	enc.free()
	_tombo("encaixe", func(r: Fita02Minijogo) -> void: _derrota_ociosa(r, 200.0))

	# 5) QUEBRA-CÉU
	var qc := Fita02QuebraCeu.new()
	_prova("quebra_ceu", qc, 1200.0)
	_ok("quebra_ceu abriu as cinco telas e revelou o campo", qc.revelado and qc.tela_idx == 4, "tela=%d revelado=%s" % [qc.tela_idx + 1, str(qc.revelado)])
	_ok("quebra_ceu soltou os três bônus", qc.bonus_dados == 3, "bonus=%d pegos=%d" % [qc.bonus_dados, qc.bonus_pegos])
	qc.free()
	_tombo("quebra_ceu", _afunda_bola)

	print("[F02] MINIJOGOS falhas=%d" % _falhas)
	get_tree().quit(_falhas)
