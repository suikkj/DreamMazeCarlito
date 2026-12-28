extends Node
## Mede todas as vistas dos andares: milissegundos da placa e do processador, chamadas de desenho, carga e memória.
##   bash g.sh 1200 --resolution 1920x1080 scenes/fita02.tscn -- --desempenho --saida=C:/pasta [--andares=a,b] [--q=0,2,3] [--voltas=2] [--foto]
## --foto: em cada vista tira uma foto e mede o pior quadro dela. É a ação principal da fita: não pode travar.
## Na segunda volta só carrega e confere a memória: o que cresce de uma volta para a outra é vazamento.

var main: Node
var args := {}
var _linhas := []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rodar.call_deferred()


func _quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _mb(b: float) -> float:
	return b / 1048576.0


func _compilados() -> int:
	return int(Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_DRAW) + Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SURFACE) + Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_MESH) + Performance.get_monitor(Performance.PIPELINE_COMPILATIONS_SPECIALIZATION))


func _custo_da_foto(nome: String) -> Array:
	var alvos: Array = main.andar.alvos.duplicate()
	main.andar.alvos.clear()                           # só o custo: nenhuma foto entra no álbum nem dispara cena
	main.save.d["poses"] = 24
	main.foto._pronta = 0.0
	var c0 := _compilados()
	var pior := 0.0
	var tq := Time.get_ticks_usec()
	main.foto.tirar()
	for i in 30:
		await get_tree().process_frame
		var ag := Time.get_ticks_usec()
		pior = maxf(pior, (ag - tq) / 1000.0)
		tq = ag
	while main.foto.ocupada:
		await get_tree().process_frame
	main.andar.alvos.assign(alvos)
	return [pior, _compilados() - c0, nome]


func _rodar() -> void:
	Game.set_setting("vsync", 0, false)
	Game.set_setting("max_fps", 0, false)
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	main.sem_ameacas = true
	main.save.d["aviso"] = true
	main.save.d["abertura"] = true
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var andares := str(args.get("andares", "a,b,c,d,e,f,g,h,i,j,k,l")).split(",")
	var qs := Array(str(args.get("q", "2")).split(",")).map(func(x: String) -> int: return int(x))
	var mem := {}
	for volta in int(str(args.get("voltas", "1"))):
		for b: String in andares:
			main.dar_tudo_antes_de(b)
			var t0 := Time.get_ticks_msec()
			await main.trocar_andar(b, "")
			var carga := Time.get_ticks_msec() - t0
			main._veu.color.a = 0.0
			await _quadros(30)
			var m := [_mb(Performance.get_monitor(Performance.MEMORY_STATIC)), _mb(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_COUNT))]
			if volta > 0:
				var a: Array = mem[b]
				print("[DESEMP] volta %d %s carga %d ms | memória %.0f MB (%+.0f) vídeo %.0f MB (%+.0f) nós %d (%+d) órfãos %d objetos %+d" % [volta + 1, b, carga, m[0], m[0] - a[0], m[1], m[1] - a[1], m[2], m[2] - a[2], m[3], m[4] - a[4]])
				continue
			mem[b] = m
			for q: int in qs:
				Game.set_setting("quality_preset", q, false)
				Game.set_setting("vsync", 0, false)
				DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
				await _quadros(20)
				var r := []
				var fotos := []
				for v: Array in main.andar.vistas():
					main.player.teleport(v[1], deg_to_rad(float(v[2])))
					main.player.set("_target_yaw", deg_to_rad(float(v[2])))
					var pi := deg_to_rad(float(v[3]) if v.size() > 3 and not v[3] is Callable else 0.0)
					main.player.set("_pitch", pi)
					main.player.set("_target_pitch", pi)
					await _quadros(24)
					if args.has("foto"):
						fotos.append(await _custo_da_foto(str(v[0])))
						continue
					var gpu := 0.0
					var cpu := 0.0
					var pior := 0.0
					var tq := Time.get_ticks_usec()
					var ini := tq
					for i in 36:
						await get_tree().process_frame
						var ag := Time.get_ticks_usec()
						pior = maxf(pior, (ag - tq) / 1000.0)
						tq = ag
						gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
						cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu()
					r.append([(tq - ini) / 36000.0, gpu / 36.0, cpu / 36.0, pior, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)) / 1000, str(v[0]),
						Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
				if args.has("foto"):
					var fs := fotos.map(func(x: Array) -> float: return x[0])
					fs.sort()
					fotos.sort_custom(func(x: Array, y: Array) -> bool: return x[0] > y[0])
					print("[DESEMP] %s q%d foto em %d vistas: pior quadro mediano %.1f ms, pior de todos %.1f | %s" % [b, q, fs.size(), fs[fs.size() / 2], fs[-1], ", ".join(fotos.slice(0, 4).map(func(x: Array) -> String: return "%s %.0f ms (%d compilações)" % [x[2], x[0], x[1]]))])
					continue
				var ms := r.map(func(x: Array) -> float: return x[0])
				ms.sort()
				r.sort_custom(func(x: Array, y: Array) -> bool: return x[1] > y[1])
				print("[DESEMP] %s q%d carga %d ms | %d vistas, quadro mediano %.1f ms, pior %.1f | memória %.0f MB vídeo %.0f MB nós %d" % [b, q, carga, r.size(), ms[ms.size() / 2], ms[-1], m[0], m[1], m[2]])
				for x: Array in r.slice(0, 3):
					print("[DESEMP]    %-22s placa %.1f ms  processador %.1f ms  quadro %.1f (pior %.1f)  desenhos %d  %d mil triângulos  lógica %.1f física %.1f" % [x[6], x[1], x[2], x[0], x[3], x[4], x[5], x[7], x[8]])
	for id: int in Node.get_orphan_node_ids():
		var n := instance_from_id(id) as Node
		if n != null and n.get_parent() == null:
			print("[DESEMP] órfão %s %s roteiro=%s filhos=%s" % [n.get_class(), n.name, (n.get_script() as Script).resource_path if n.get_script() != null else "-", n.get_children().map(func(c: Node) -> String: return "%s:%s" % [c.get_class(), c.name])])
	print("[DESEMP] FIM")
	get_tree().quit(0)
