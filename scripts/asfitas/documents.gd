class_name AsFitasDocs
extends RefCounted
## Textos dos documentos (papeis, fichas, avisos e arquivos do desktop).
## Fonte: docs/TEXTOS-PAPEIS-E-DOCUMENTOS-NOVOS.md. Chave = id do interato "doc_<id>".
## Cada item: title (titulo no leitor), meta (rodape) e body (texto da carta).

const DOCS := {
	"lacre": {
		"title": "AVISO DE LACRE — SETOR LESTE",
		"meta": "LABIRINTO  ·  CORREDOR",
		"body": "T.U.R. — AVISO\n\nOs corredores do setor leste foram lacrados por ordem do Dr. Linus. Nenhum funcionário deve permanecer no labirinto depois do sinal.\n\nA direção agradece a compreensão.\n\nNa base do papel, a grafite: “o sinal não tocou.”",
	},
	"aviso_func": {
		"title": "AVISO AOS FUNCIONÁRIOS",
		"meta": "LABIRINTO  ·  MURAL",
		"body": "Se o alto-falante chamar por um nome que não é o seu, não responda.\n\nSe chamar pelo seu, confira o ramal antes de sair da sala.\n\nO setor de pessoal não faz visitas depois das 22h.",
	},
	"ramais": {
		"title": "LISTA DE RAMAIS",
		"meta": "ESCRITÓRIO  ·  MESA DO LINUS",
		"body": "RAMAIS\nDiretoria — 0 (não há externo)\nArquivo Morto — 13 (se não atender, disque 13 de novo)\nAchados e Perdidos — 09\nEnfermaria — 04\nCapela — 05\nSala de Máquinas — 08\n\nAo lado do 13, a lápis: “é o único que ainda atende.”",
	},
	"requisicao": {
		"title": "REQUISIÇÃO DE MATERIAL",
		"meta": "ESCRITÓRIO  ·  MESA DO LINUS",
		"body": "T.U.R. — REQUISIÇÃO Nº 117/5913\nSolicitante: C. Pascoal, guia de expedição\nMaterial: 4 caixas de fita VHS · 2 latas de revelador · 1 lente 50 mm · 1 pacote de café\nJustificativa: “A expedição não pediu. Eu pedi.”\nDespacho: deferido em parte.\n\nNa margem, a lápis: “Só o café veio.”",
	},
	"anotacao_carlito": {
		"title": "ANOTAÇÃO DO CARLITO",
		"meta": "ESCRITÓRIO  ·  QUADRO DE CORTIÇA",
		"body": "Já que o pessoal do Refúgio vai ler essas anotações, queria enfatizar A MISÉRIA DE SUPRIMENTO. VTNC T.U.R. EMPRESA DE MERDA.",
	},
	"prateleiras": {
		"title": "AVISO DAS PRATELEIRAS",
		"meta": "ACHADOS E PERDIDOS  ·  BALCÃO",
		"body": "Depois de trinta dias sem dono, o objeto deixa de estar perdido; passa a estar arquivado.\n\nA etiqueta leva o número da ficha, não o nome de quem perdeu.\n\nQuem chegar depois não vai encontrar aqui.",
	},
	"mochila_tag": {
		"title": "FICHA DE OBJETO — MOCHILA",
		"meta": "ACHADOS E PERDIDOS  ·  PRATELEIRA 4",
		"body": "MOCHILA — O. NARCISO. Etiqueta 5874.\n\nUm diário com adesivos e a letra grande de sempre; uma máquina compacta, sem filme; um frasco de perfume, quase vazio; meio pacote de balas; um folheto do Refúgio Camaleão.\n\nO zíper ficou aberto. O nome está no saco plástico, com os outros.",
	},
	"mochila_diario": {
		"title": "DIÁRIO DA BELA — O. NARCISO",
		"meta": "ACHADOS E PERDIDOS  ·  MOCHILA",
		"body": "ALÔ! Eu tô saindo hoje em expedição! Parece emocionante!!!! Viajar, ver coisas novas, tirar foto de novas coisas... TÃO LEGAL!\n\nO Jericó é bem legal. E BONITO TAMBÉM! Espero que nos demos bem.\n\nNos vemos jaja diarinho :3",
	},
	"ficha_c11": {
		"title": "FICHA C-11",
		"meta": "ARQUIVO MORTO  ·  FICHA",
		"body": "Nome: Jericó. C-11.\nIdade: 31. Função: vaso. Estado: arquivado.\nObservação: consertou a câmera do guia. O guia escolheu ele.\nManter o recibo na sala de memória.",
	},
	"ficha_c01": {
		"title": "FICHA C-01",
		"meta": "ARQUIVO MORTO  ·  FICHA",
		"body": "C-01.\nNome: riscado até furar o papel.\nFunção: guia. Estado: fora do arquivo.\nObservação: é o primeiro. Todos os outros passam por ele.\nSem data de entrada.",
	},
	"log_lynnus": {
		"title": "LOG DO LINUS — TRECHO",
		"meta": "ARQUIVO MORTO  ·  LOG",
		"body": "A crisálida não preserva. Ela substitui. O corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou.\n\nEu escrevi isso no relatório e ninguém leu. O comitê queria resultados. Eu dei resultados.\n\nSe você está lendo isto, não olhe para ele. Ele aprende pelo olhar. A câmera é uma testemunha: enquanto ela grava, ele não pode tomar tudo.\n\n— L. Linus, 12/07/5913",
	},
	"diario_carlito": {
		"title": "DIÁRIO DO CARLITO — ÚLTIMA PÁGINA",
		"meta": "ARQUIVO MORTO  ·  CAIXA DE EFEITOS PESSOAIS",
		"body": "Eu não queria ter feito isso. Eu não queria ter feito isso. Eu não queria ter feito isso.\n[...]\nEle era tão gentil comigo. Por que eu escolhi ele? Ele só queria meu bem. Por que eu escolhi ele? Ele consertou minha câmera. Por que eu escolhi ele?\n[...]\nQueria que alguém cuidasse bem das minhas câmeras.",
	},
	"analise_jerico": {
		"title": "ANÁLISE DO EXTERIOR — JERICÓ",
		"meta": "ARQUIVO MORTO  ·  MESA DE LEITURA",
		"body": "Ele é agressivo, impulsivo e pelo jeito um pouco ritualístico. Todas as conversas que tivemos, Ele dizia poucas palavras, como se não tivesse muito vocabulário.\n\nNão tentem dialogar com Ele. Ele não parece alguém capaz de compreender o que dizemos.\n\nTenham coragem cósmica. Não sejam o Pietro da história.",
	},
	"desk_chrysalis": {
		"title": "CHRYSALIS_PROTOCOL.txt",
		"meta": "L. LINUS  ·  DESKTOP",
		"body": "Protocolo Crisálida — resumo interno.\nA crisálida não preserva. Ela substitui.\nO corpo que entra não sai; o que sai aprendeu a falar com a voz de quem entrou.\nA memória recente é apagada por protocolo. O corpo lembra.\nO guia não é paciente. O guia traz os outros.\nRevisão 11 — 12/07/5913 — L. Linus",
	},
	"desk_subjects": {
		"title": "SUBJECTS.csv",
		"meta": "L. LINUS  ·  DESKTOP",
		"body": "C-01 — guia — fora do arquivo\nC-02 a C-10 — vaso — arquivados\nC-11 — vaso — arquivado\nC-12 — vaso — estável — entrada 5874\nC-13 — guia — cooperativo — memória 87%\n\nNenhuma linha diz o que é um vaso.",
	},
	"desk_fita01": {
		"title": "FITA_01.log",
		"meta": "L. LINUS  ·  DESKTOP",
		"body": "PASCOAL, CARLITO — C-13\nGuia de expedição. Cooperativo.\nMemória recente: 87% intacta.\nRemorso: sim.\nObservação: não se lembra de Oribela nem de Jericó. Manter assim.\nA forma alegre ainda tenta. Sedar se necessário.",
	},
	"desk_carta_glados": {
		"title": "CARTA_GLADOS.txt",
		"meta": "L. LINUS  ·  DESKTOP",
		"body": "Sr. Linus,\n\nEncontrei a chave do seu armário nos corredores. Creio que tenha caído do seu jaleco.\n\nLevei a chave aos Achados e Perdidos, como manda o protocolo. Não é seguro deixar a chave na sua sala.\n\nSe o senhor está lendo este bilhete, é porque o meu acordo já não está de pé. Eu cumpri a minha parte.\n\nNão confie no que o guia da expedição lembra. A memória dele já não é dele.\n\nEncarecidamente,\nGlados Voltorn",
	},
	"desk_fe009": {
		"title": "FE-009.txt",
		"meta": "L. LINUS  ·  DESKTOP",
		"body": "FE-009.\nFicha de efeito elaborada.\nNome: —\nSobrevivente.\n\nO resto da página está em branco. A margem direita foi cortada com tesoura.",
	},
	"medicacao": {
		"title": "QUADRO DE MEDICAÇÃO",
		"meta": "ENFERMARIA  ·  POSTO",
		"body": "C-01 a C-10 — em observação\nC-11 — suspenso\nC-12 — uma flor desenhada a lápis, ao lado do número\nC-13 — riscado\n\nOs horários estão borrados.",
	},
	"etiqueta_berco": {
		"title": "ETIQUETA DE BERÇO",
		"meta": "ENFERMARIA  ·  BERÇÁRIO",
		"body": "Etiqueta amarrada na grade do último berço:\n\nNÃO É CRIANÇA. NÃO CHORA. NÃO RECEBER VISITA.\n\nA tinta está fresca. O número do berço ficou em branco.",
	},
	"ordem_servico": {
		"title": "ORDEM DE SERVIÇO — TURNO DA NOITE",
		"meta": "SALA DE MÁQUINAS  ·  PAINEL",
		"body": "T.U.R. — ORDEM DE SERVIÇO\n\nNível -3 sem energia entre 02h10 e 02h45.\nVálvulas 2 e 4: vazamento.\nO elevador de serviço voltou a parar no andar 7 sem chamado.\nPedido de reposição: fusíveis de porcelana (3), fita VHS (12).",
	},
	"caderno_maquinista": {
		"title": "CADERNO DO MAQUINISTA",
		"meta": "SALA DE MÁQUINAS  ·  BANCADA",
		"body": "2 — o vapor subiu antes da hora. Fechei a principal.\n4 — a caldeira bateu a noite inteira. Não era a caldeira.\n7 — o gerador não é para a luz do corredor. É para o poço.\n11 — quem anda no corredor não sou eu.\n\nNa margem, a mesma letra: “não desligue o painel; ele ouve.”",
	},
	"pedido_piedade": {
		"title": "O PEDIDO DE PIEDADE",
		"meta": "CAPELA  ·  SARCÓFAGO",
		"body": "É tudo que eu peço a quem estiver lendo isso. Piedade.\n\nMinha alma... ela foi corrompida pelo vazio capaz de preencher até o maior vão. O vazio está em mim. E se você está aqui, o vazio está em você.\n\nA chave para se manter é se perder de si mesmo. Uma mente incapaz de pensar. Uma alma incapaz de sentir.\n\nO que você escolhe? Não ser você, ou se perder de si mesmo? Se deseja a salvação, perante os riscos da perdição, abra os portões.",
	},
	"quarta_palavra": {
		"title": "A QUARTA PALAVRA",
		"meta": "CAPELA  ·  MURAL",
		"body": "O selo tem quatro nomes.\n\nO triângulo é Agaleon. O olho fechado é Piedade. A boca aberta é Perdição.\n\nA mão virada é o que fica.\n\nOs três primeiros se dizem em voz alta. O quarto não se diz.",
	},
	"recibo_jerico": {
		"title": "RECIBO DE CONSERTO — JERICÓ",
		"meta": "QUARTO?  ·  BANCADA",
		"body": "RECIBO — JERICÓ\nData: 12/07/5913.\n\nRecebi de C. Pascoal uma câmera de ombro: engrenagem da fita comida, lente riscada. Troquei a engrenagem, limpei a lente. Ficou boa.\n\nPagamento: obrigado.\nJericó",
	},
	"aviso_crisalida": {
		"title": "AVISO NA ENTRADA",
		"meta": "CRISÁLIDA  ·  ANTESSALA",
		"body": "Antes de entrar, deixe a câmera.\n\nO que fica não precisa dela.",
	},
}


static func get_doc(id: String) -> Dictionary:
	return DOCS.get(id, {})


## Texto do desktop do Dr. Linus: os 5 arquivos, um embaixo do outro.
static func desktop_text() -> String:
	var parts: Array[String] = []
	for k in ["desk_chrysalis", "desk_subjects", "desk_fita01", "desk_carta_glados", "desk_fe009"]:
		var d: Dictionary = DOCS[k]
		parts.append(str(d["title"]) + "\n" + str(d["body"]))
	return "\n\n".join(parts)


## Design (imagem) de cada papel que tem design próprio: título do leitor → PNG.
## Estes papéis são MOSTRADOS pelo zoom na imagem (o objeto/folha em si), no lugar
## de uma folha de texto que explicava o objeto. Gerados por tools/gen_doc_designs.py
## (os que usam arte já existente apontam para assets/props).
const DESIGNS := {
	"AVISO DE LACRE — SETOR LESTE": "res://assets/docs/lacre.png",
	"AVISO AOS FUNCIONÁRIOS": "res://assets/docs/aviso_func.png",
	"LISTA DE RAMAIS": "res://assets/docs/ramais.png",
	"REQUISIÇÃO DE MATERIAL": "res://assets/docs/requisicao.png",
	"ANOTAÇÃO DO CARLITO": "res://assets/docs/anotacao_carlito.png",
	"AVISO DAS PRATELEIRAS": "res://assets/docs/prateleiras.png",
	"FICHA DE OBJETO — MOCHILA": "res://assets/docs/mochila_tag.png",
	"DIÁRIO DA BELA — O. NARCISO": "res://assets/docs/mochila_diario.png",
	"FICHA C-11": "res://assets/docs/ficha_c11.png",
	"FICHA C-01": "res://assets/docs/ficha_c01.png",
	"FICHA C-13": "res://assets/docs/ficha_c13.png",
	"FICHA C-12": "res://assets/docs/ficha_c12.png",
	"LOG DO LINUS — TRECHO": "res://assets/docs/log_lynnus.png",
	"DIÁRIO DO CARLITO — ÚLTIMA PÁGINA": "res://assets/docs/diario_carlito.png",
	"ANÁLISE DO EXTERIOR — JERICÓ": "res://assets/docs/analise_jerico.png",
	"QUADRO DE MEDICAÇÃO": "res://assets/docs/medicacao.png",
	"ETIQUETA DE BERÇO": "res://assets/docs/etiqueta_berco.png",
	"ORDEM DE SERVIÇO — TURNO DA NOITE": "res://assets/docs/ordem_servico.png",
	"CADERNO DO MAQUINISTA": "res://assets/docs/caderno_maquinista.png",
	"O PEDIDO DE PIEDADE": "res://assets/docs/pedido_piedade.png",
	"A QUARTA PALAVRA": "res://assets/docs/quarta_palavra.png",
	"RECIBO DE CONSERTO — JERICÓ": "res://assets/docs/recibo_jerico.png",
	"AVISO NA ENTRADA": "res://assets/docs/aviso_crisalida.png",
	"TÍQUETE A-0417 — VERSO": "res://assets/docs/tiquete_a0417.png",
	"CADERNO DE REGISTRO": "res://assets/docs/caderno_registro.png",
	"CARTÃO DE HINO — FRENTE E VERSO": "res://assets/docs/cartao_hino.png",
	"MANUAL DE CRIPTOGRAFIA": "res://assets/docs/manual_criptografia.png",
	"PLANTA DA CASA": "res://assets/docs/planta_casa.png",
	"ARQUIVO MORTO — DOCUMENTOS": "res://assets/docs/arquivo_documentos.png",
	"QUADRO DE CORTIÇA": "res://assets/docs/quadro_cortica.png",
	"NOTA AMARELA": "res://assets/docs/nota_amarela.png",
	"CALENDÁRIO": "res://assets/props/calendar.png",
	"FOTO DO PEIXE": "res://assets/props/fish_photo.png",
	"MISSAL DE AGALEON": "res://assets/docs/missal.png",
	"BILHETE — G. VOLTORN": "res://assets/docs/bilhete_glados.png",
	"GAVETA — VOLTORN, G.": "res://assets/docs/caderno_transferencias.png",
}


static func design_for_title(title: String) -> String:
	return str(DESIGNS.get(title, ""))


## Caminho do design (PNG) de um documento pelo id do interato ("doc_<id>").
## Fonte única: o mesmo título que _show_note usa para abrir o zoom.
static func design_for_doc(doc_id: String) -> String:
	var d: Dictionary = DOCS.get(doc_id, {})
	if d.is_empty():
		return ""
	return design_for_title(str(d.get("title", "")))


## Textura compartilhada do papel do documento `doc_id`: exatamente a imagem
## que o zoom abre ao interagir (DESIGNS), com mipmaps para uso em 3D (parede).
## O cache é por id; devolve null para id desconhecido ou sem design.
static var _doc_tex_cache: Dictionary = {}

static func texture_for(doc_id: String) -> Texture2D:
	if _doc_tex_cache.has(doc_id):
		return _doc_tex_cache[doc_id]
	var path := design_for_doc(doc_id)
	if path == "" or not ResourceLoader.exists(path):
		return null
	var src: Texture2D = load(path)
	if src == null:
		return null
	var out: Texture2D = src
	var img: Image = src.get_image()
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if not img.has_mipmaps():
			img.generate_mipmaps()
		out = ImageTexture.create_from_image(img)
	_doc_tex_cache[doc_id] = out
	return out



## Verso próprio (opcional) de alguns papéis — chave = título do design (como em
## DESIGNS). Campos: `stamp` (carimbo, maiúsculas, 1–2 linhas; `stamp_angle`,
## `stamp_pos`), `note` (anotação a lápis; `note_angle`, `note_pos`). Posições
## em fração da folha VISTA DE COSTAS ([0,0] = canto superior esquerdo do
## verso). Papel sem entrada aqui recebe o verso procedural do visor (tinta da
## frente atravessada + dobras + manchas). Sem spoiler de senha/solução.
const BACKS := {
	"AVISO AOS FUNCIONÁRIOS": {
		"stamp": "RECEBIDO
SETOR DE PESSOAL",
		"stamp_pos": [0.70, 0.16],
		"note": "afixar no mural do corredor — C.",
		"note_pos": [0.5, 0.72],
	},
	"AVISO DE LACRE — SETOR LESTE": {
		"stamp": "CIENTE
T.U.R. · DIRETORIA",
		"stamp_pos": [0.30, 0.80],
		"stamp_angle": -6.0,
	},
	"REQUISIÇÃO DE MATERIAL": {
		"stamp": "DEFERIDO EM PARTE
Nº 117/5913",
		"stamp_pos": [0.66, 0.82],
		"stamp_angle": -6.0,
	},
	"RECIBO DE CONSERTO — JERICÓ": {
		"stamp": "QUITADO
12/07/5913",
		"stamp_pos": [0.70, 0.20],
		"stamp_angle": -9.0,
		"note": "obrigado pela paciência. — J.",
		"note_pos": [0.5, 0.64],
		"note_angle": 3.5,
	},
	"DIÁRIO DA BELA — O. NARCISO": {
		"stamp": "ACHADOS E PERDIDOS
ETIQUETA 5874",
		"stamp_pos": [0.66, 0.15],
		"note": "encontrado aberto na mochila.",
		"note_pos": [0.5, 0.76],
	},
	"LISTA DE RAMAIS": {
		"stamp": "CONFERIDO
12/07/5913",
		"stamp_pos": [0.70, 0.84],
		"stamp_angle": -5.0,
	},
	"FICHA C-11": {
		"stamp": "ARQUIVADO
C-11",
		"stamp_pos": [0.72, 0.80],
	},
}


static func back_for_title(title: String) -> Dictionary:
	return BACKS.get(title, {})
