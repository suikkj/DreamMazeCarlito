class_name Fita02Trilha
extends Node
## Trilha da Fita 02. O normal é o silêncio do lugar; a música entra por quatro motivos, do mais forte ao mais fraco:
##   cena      a abertura e os finais pedem a faixa com cena("mus_...") e mandam até ela acabar ou até cena("")
##   caça      uma criatura está indo atrás dela e chama main.caca() a cada quadro enquanto for
##   perto     main.ameaca(v) passou de 0,12: alguma coisa está perto e ainda não viu
##   passeio   uma passada do piano ao chegar num andar novo, e outra só depois de minutos de sossego (andar.musica)
## O coração bate no medo e cala na perseguição, porque lá ele já está na música.

# faixa: [volume em dB, segundos para entrar, segundos para sair, repete]
# antes dos canais: passeio e perseguição a -27 dB (a altura da Fita 01), tensão a -29, final a -20
const FAIXAS := {
	"mus_abertura": [0.0, 0.3, 2.5, false],
	"mus_andar": [3.0, 2.5, 5.0, false],
	"mus_andar_2": [3.0, 2.5, 5.0, false],
	"mus_andar_3": [3.0, 2.5, 5.0, false],
	"mus_tensao": [-5.0, 2.4, 4.5, true],
	"mus_perseguicao": [-12.0, 0.9, 2.2, true],
	"mus_campo": [1.0, 1.0, 2.2, false],
}
const CACA_SEGURA := 3.0                # quanto a perseguição dura depois do último aviso
const PERTO_SEGURA := 6.0

var main: Node
var tocando := ""                       # a faixa de agora; "" = silêncio
var _cena := ""
var _t_caca := 0.0
var _t_perto := 0.0
var _calma := 0.0                       # segundos de sossego e silêncio
var _espera := 200.0                    # quanto sossego pede a próxima passada do piano
var _vozes: Array[AudioStreamPlayer] = []
var _faixa: Array[String] = ["", ""]
var _k: Array[float] = [0.0, 0.0]
var _vez := 0
var _baixa := 0.0                       # 1 = abaixada: há janela, telefonema ou fliperama na frente
var _coracao: AudioStreamPlayer
var _medo := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		_vozes.append(_voz(&"Music"))
	_coracao = _voz(&"SFX")
	_coracao.stream = Fita02Som.fluxo("coracao", true)


func _voz(canal: StringName) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = canal
	p.volume_db = -80.0
	add_child(p)
	return p


## Uma cena pede a faixa dela. "" devolve a trilha ao jogo.
func cena(nome: String) -> void:
	_cena = nome
	_calma = 0.0
	_espera = randf_range(150.0, 260.0)


## A faixa da cena ainda não acabou?
func em_cena() -> bool:
	return _cena != ""


func caca() -> void:
	_t_caca = CACA_SEGURA


## Chegou num andar. A primeira vez em cada um tem música; voltar, só depois de muito sossego.
func chegou(primeira: bool) -> void:
	if _cena == "":
		tocando = ""                                 # a do andar de antes termina de sair
	_t_caca = 0.0
	_t_perto = 0.0
	_calma = 0.0
	_espera = 3.0 if primeira else randf_range(150.0, 260.0)


## A fita arrebenta: tudo para no mesmo instante.
func corta() -> void:
	_cena = ""
	_t_caca = 0.0
	_t_perto = 0.0
	_calma = 0.0
	_medo = 0.0
	tocando = ""
	for i in 2:
		_k[i] = 0.0
		_vozes[i].stop()
	_coracao.stop()


func _process(delta: float) -> void:
	var parado := get_tree().paused
	if not parado:
		_t_caca = maxf(0.0, _t_caca - delta)
		_t_perto = PERTO_SEGURA if main._ameaca > 0.12 else maxf(0.0, _t_perto - delta)
	if _cena != "" and tocando == _cena and not _vozes[_vez].playing:
		_cena = ""                                   # a faixa da cena chegou ao fim
	var quer := _quer(0.0 if parado else delta)
	if quer != tocando:
		_trocar(quer)
	_baixa = move_toward(_baixa, 1.0 if main.em_janela() or main.jogando != null else 0.0, delta * 2.5)
	for i in 2:
		if _faixa[i] == "":
			continue
		var f: Array = FAIXAS[_faixa[i]]
		var sobe := i == _vez and tocando != ""
		_k[i] = move_toward(_k[i], 1.0 if sobe else 0.0, delta / float(f[1] if sobe else f[2]))
		if _k[i] <= 0.0 and not sobe:
			_vozes[i].stop()
			_faixa[i] = ""
			continue
		_vozes[i].volume_db = maxf(-80.0, float(f[0]) + linear_to_db(sin(_k[i] * PI * 0.5)) - 9.0 * _baixa)
	_bater(delta, parado)


func _quer(delta: float) -> String:
	if _cena != "":
		return _cena
	if main.andar == null or main.trocando or main.capturando:
		return ""
	if _t_caca > 0.0 or _t_perto > 0.0:
		_calma = 0.0
		return "mus_perseguicao" if _t_caca > 0.0 else "mus_tensao"
	var p: String = main.andar.musica
	if p == "" or main.jogando != null or main.ambiencia_de_agora().begins_with("mus_") or _lugar_canta():
		return ""
	if tocando == p and _vozes[_vez].playing:
		return p                                     # a passada do piano vai até o fim
	_calma += delta
	if _calma < _espera:
		return ""
	_calma = 0.0
	_espera = randf_range(190.0, 330.0)
	return p


## Algum piano, caixinha ou realejo do próprio lugar está ao alcance do ouvido dela?
func _lugar_canta() -> bool:
	for s: AudioStreamPlayer3D in get_tree().get_nodes_in_group("fita02_canta"):
		if s.playing and s.volume_db > -50.0 and s.global_position.distance_to(main.player.global_position) < s.max_distance:
			return true
	return false


func _trocar(nome: String) -> void:
	tocando = nome
	if nome == "":
		return
	_vez = 1 - _vez
	if _faixa[_vez] == nome and _vozes[_vez].playing:
		return                                       # ainda estava saindo: volta de onde está
	var p := _vozes[_vez]
	_faixa[_vez] = nome
	_k[_vez] = 0.0
	p.stream = Fita02Som.fluxo(nome, FAIXAS[nome][3])
	p.volume_db = -80.0
	if p.stream != null:
		p.play()


func _bater(delta: float, parado: bool) -> void:
	var alvo: float = 0.0 if parado or _t_caca > 0.0 or main.trocando or main.capturando else main._ameaca
	_medo = move_toward(_medo, alvo, delta * (1.2 if alvo > _medo else 0.45))
	if _medo > 0.14 and not _coracao.playing and _coracao.stream != null:
		_coracao.play()
	elif _medo < 0.05 and _coracao.playing:
		_coracao.stop()
	if _coracao.playing:
		_coracao.volume_db = lerpf(-27.0, -10.0, _medo)
		_coracao.pitch_scale = lerpf(0.95, 1.40, _medo)
