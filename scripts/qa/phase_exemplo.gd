extends RefCounted
## Fase de QA "exemplo": rode com   bash C:/dm-work/agents/tools/qa_slot.sh t1 exemplo
## O arquivo precisa se chamar phase_<nome>.gd e ter `static func run(q)`; `q` é o qa_playtest (tem main, _check, _w, _shot...).
## Copie este arquivo para scripts/qa/phase_<sua_fase>.gd e troque o corpo.


static func run(q) -> void:
	Game.story_bypass = true          # sem travas de história; para testar a história de verdade, deixe false
	Game.save_disabled = true         # nunca grava save (o QA já usa APPDATA isolado, isto é cinto e suspensório)
	q.main.debug_noai = true          # sem Drifter; para testar o inimigo, deixe false
	Game.new_run(20261220)
	q.main._load_location("corredor", "", false)
	await q._w(1.5)
	q._connect_player()
	var player = q.main.player
	q._check("o jogador existe e está no corredor", player != null and q.main.current_location == "corredor", "loc=%s" % q.main.current_location)
	# poses/capturas:  player.teleport(Vector3(x, 0, z), yaw_em_radianos);  player.set_pitch(-0.1)
	#                  await q._shot("minha_captura")  ->  <out>/minha_captura.png   (a cena + HUD, como o jogador vê)
	#                  var img: Image = await q._grab_scene()  ->  só a cena 3D
	# teclas:          await q._tap(KEY_E)    cliques: q._click(control)    andar: await q._walk_to(Vector3(...))
	# mirar:           q._aim_at(Vector3(...))
	await q._shot("exemplo")
