class_name Fita02Minijogo
extends Control
## Base dos seis jogos do Fliperama. Roda dentro de um SubViewport (a tela do gabinete).
## A regra fica em passo(delta), separada do desenho, para o teste jogar sem janela.

signal meta_batida      ## a história recebe os bilhetes desta máquina (uma vez)
signal acabou(ganhou: bool)
signal som(nome: String)

const TELA := Vector2i(228, 288)   ## padrão; o jogo pode trocar `tela` no _init()
enum { TITULO, JOGANDO, FIM }

var estado := TITULO
var pontos := 0
var recorde := 0
var derrotas := 0
var meta_ok := false
var ganhou := false
var direcao := Vector2i.ZERO   ## o que o jogador está pedindo agora
var tela := TELA                ## resolução interna: a proporção tem de ser a do vidro do gabinete
var fonte: Font
var _t := 0.0
var calmo := false              ## Opções > fotossensibilidade: sem piscada rápida


func _ready() -> void:
	size = Vector2(tela)
	fonte = load("res://assets/fonts/IBMPlexMono-Medium.ttf")


func _process(delta: float) -> void:
	_t += delta
	calmo = bool(Game.get_setting("fotossensibilidade", false))
	if estado == JOGANDO:
		passo(delta)
	queue_redraw()


func iniciar() -> void:
	pontos = 0
	ganhou = false
	estado = JOGANDO


func passo(_delta: float) -> void:
	pass


## Toque numa direção (uma vez por aperto). `direcao` é o que está segurado.
func apertar(_dir: Vector2i) -> void:
	pass


## E ou espaço durante a partida (tiro, girar peça, soltar a bola).
func acionar() -> void:
	pass


## Joga sozinho para o teste automático: devolve true se a meta da história é alcançável.
func robo_joga(_segundos: float) -> bool:
	return meta_ok


## Só para o robô que atravessa a fita: bate a meta sem jogar.
func trapaca() -> void:
	bater_meta()


func terminar(venceu: bool) -> void:
	estado = FIM
	ganhou = venceu
	recorde = maxi(recorde, pontos)
	if not venceu:
		derrotas += 1
	acabou.emit(venceu)


func bater_meta() -> void:
	if not meta_ok:
		meta_ok = true
		meta_batida.emit()


func dados() -> Dictionary:
	return {"recorde": recorde, "derrotas": derrotas, "meta": meta_ok}


func carregar(d: Dictionary) -> void:
	recorde = int(d.get("recorde", 0))
	derrotas = int(d.get("derrotas", 0))
	meta_ok = bool(d.get("meta", false))


func texto(t: String, y: float, tam := 14, cor := Color.WHITE) -> void:
	draw_string(fonte, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, tela.x, tam, cor)
