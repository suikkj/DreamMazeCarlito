extends Node
## Prova do Comilão sem janela: um robô joga até ganhar, outro parado perde.
##   godot --headless --path . scenes/test/fita02_comilao_teste.tscn

var _falhas := 0


func _ok(nome: String, v: bool, info := "") -> void:
	print("[F02] %s %s %s" % ["PASS" if v else "FAIL", nome, info])
	_falhas += int(not v)


func _partida(s: int, joga: bool, j: Fita02Comilao = null) -> Fita02Comilao:
	if j == null:
		j = Fita02Comilao.new()
	j.semente(s)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--cautela="):
			j.cautela = int(a.get_slice("=", 1))
	j.iniciar()
	var t := 0.0
	while j.estado == Fita02Minijogo.JOGANDO and t < 900.0:
		j.direcao = j.robo() if joga else Vector2i.ZERO
		j.passo(1.0 / 60.0)
		t += 1.0 / 60.0
	j.set_meta("t", t)
	return j


func _ready() -> void:
	var vit := 0
	var metas := 0
	var alas := []
	for s in 20:
		var j := _partida(s + 1, true)
		vit += int(j.ganhou)
		metas += int(j.meta_ok)
		alas.append("%d:%d%%/%ds" % [j.fase + 1, 100 - 100 * j.past.size() / j.total, int(j.get_meta("t"))])
		j.free()
	_ok("robô ganha as três alas em alguma partida", vit > 0, "vitórias=%d/20 alas=%s" % [vit, alas])
	_ok("meta da história alcançável", metas > 0, "metas=%d/20" % metas)
	var p := _partida(1, false)
	_ok("parado perde logo", p.get_meta("t") < 90.0 and p.estado == Fita02Minijogo.FIM and not p.ganhou and p.derrotas == 1, "t=%.0fs pontos=%d" % [p.get_meta("t"), p.pontos])
	_ok("parado não ganha bilhetes", not p.meta_ok)
	_ok("recorde guardado", p.recorde == p.pontos)
	p.derrotas = 3
	p.iniciar()
	p.pausa = 0.0
	for c: Vector2i in p.past.keys().slice(0, int(p.total * 0.62)):
		p.past.erase(c)
	p.passo(0.05)
	_ok("depois de 3 derrotas a meta cai", p.meta_ok)
	var q := Fita02Comilao.new()
	q.carregar(p.dados())
	_ok("recorde e meta sobrevivem ao save", q.recorde == p.recorde and q.meta_ok and q.derrotas == 3)
	p.free()
	q.free()
	print("[F02] COMILAO falhas=%d" % _falhas)
	get_tree().quit(_falhas)
