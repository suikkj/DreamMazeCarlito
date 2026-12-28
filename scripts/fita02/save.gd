class_name Fita02Save
extends RefCounted
## Save da Fita 02. Arquivo próprio: nunca abre nem escreve o dreammaze_save.json da Fita 01.

const CAMINHO := "user://dreammaze_fita02.json"
const VERSAO := 2

var caminho := CAMINHO                   # a Fita 01 nova usa o dela (Fita01Save)
var d := novo()


func _vazio() -> Dictionary:
	return novo()


static func novo() -> Dictionary:
	return {
		"versao": VERSAO, "andar": "a", "ponto": "inicio", "itens": [], "marcas": {}, "poses": 24, "bateria": 100.0,
		"album": {}, "escadas": [], "jogos": {}, "salas": [], "notas": [], "diario": [], "objetivo": "",
		"tempo": 0.0, "capturas": 0, "aviso": false, "abertura": false, "final": "",
	}


static func existe() -> bool:
	return FileAccess.file_exists(CAMINHO)


## "" sem gravação | "aberta" destrancada, ainda no começo | "em curso" | "vista"
static func estado() -> String:
	if not existe():
		return ""
	var sv := Fita02Save.new()
	if not sv.carregar():
		return "aberta"
	if str(sv.d["final"]) != "":
		return "vista"
	return "em curso" if bool(sv.d["abertura"]) else "aberta"


func carregar() -> bool:
	if not FileAccess.file_exists(caminho):
		return false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(caminho))
	if not v is Dictionary:
		push_warning("[FITA02] save ilegível, mantido em .ruim")
		DirAccess.copy_absolute(ProjectSettings.globalize_path(caminho), ProjectSettings.globalize_path(caminho + ".ruim"))
		return false
	d = _vazio()
	for k: String in d:
		if v.has(k) and typeof(v[k]) == typeof(d[k]) or v.has(k) and d[k] is float and v[k] is float:
			d[k] = v[k]
	d["poses"] = int(v.get("poses", 24))
	d["capturas"] = int(v.get("capturas", 0))
	d["versao"] = VERSAO
	return true


## Grava num temporário e troca: queda de energia no meio não perde o save anterior.
func gravar() -> void:
	var tmp := caminho + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("[FITA02] não consegui gravar o save")
		return
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(caminho))


static func apagar() -> void:
	for c: String in [CAMINHO, CAMINHO + ".tmp"]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(c))
	var pasta := ProjectSettings.globalize_path("user://fita02_fotos")
	if DirAccess.dir_exists_absolute(pasta):
		for f in DirAccess.get_files_at(pasta):
			DirAccess.remove_absolute(pasta + "/" + f)
