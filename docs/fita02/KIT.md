# Kit dos andares — Fita 02 (Oribela Narciso)

Manual de `scripts/fita02/andar.gd`. Cada andar é **um arquivo** em `scripts/fita02/andares/<arquivo>.gd`:

```gdscript
extends Fita02Andar
func construir() -> void: ...        # obrigatório: chão, paredes, luzes, modelos, pontos, zonas, alvos
func ambiente(env: Environment) -> void: ...   # opcional: ajustes no Environment (já vem decente)
func ao_entrar() -> void: ...        # opcional: depois do save aplicado e a player no lugar (botões, estados)
func ao_renascer() -> void: ...      # opcional: a player voltou à barraca depois de capturada
func roteiro() -> Array: ...         # passos do robô de teste (ver abaixo)
func vistas() -> Array: ...          # [[nome, Vector3 dos pés, yaw°, pitch°], ...] para a revisão visual
```

Arquivos por bloco: `a_patio`, `b_vila`, `c_piscinas`, `d_fliperama`, `e_escola`, `f_shopping`, `g_praia`,
`h_hotel`, `i_conjunto`, `j_ginasio`, `k_jardim`, `l_campo` (tabela `ANDARES` de `fita02_main.gd`).
**Unidades em metros.** Chão em y = 0. **Yaw 0 olha para −Z** (norte). Para olhar para uma direção `d`:
`yaw = atan2(-d.x, -d.z)`. As peças (caixa, parede, cilindro…) juntam-se por malha+material+pedaço do mapa
(24×9×24 m) em MultiMesh — pode abusar da quantidade, custo baixo. Texturas nunca "chapadas": use `pbr()`.

## Dados do fluxo (fonte única: tools/fita02/fluxo.py → data/fita02/*.json)

- `main.Fita02Dados.salas()`: `salas` (id, nome, bloco, tipo, medidas [x, y, z], da {}, texto), `caminhos`, `escadas`
  (codigo E1..E14, de, para, exige[]), `pistas` (de, para, texto), `fios`.
- `main.Fita02Dados.item(id)`: `{nome, texto, modelo?/imagem?}` (data/fita02/itens.json). Objetos do jogo: `main.tem(id)`,
  `main.ganhar(id)`, `main.gastar(id)`. **Marcas** (estados): `main.marcar("x")`, `main.marcado("x")`, `main.feito("x")`,
  `main.valor("x", padrao)` (guarda o que quiser: `marcar("x", {"a": 1})`).
- `main.FOTOS` (chaves `foto_patio`… `foto_ginasio`) e `main.FOTOS[id]` = legenda. Foto só conta depois de
  `alvo_foto(id, pos, ate, quando, ao, album)` (ver abaixo) + o jogador mirar do lugar certo (≤ `ate` m, cone 17°, sem parede).
- Saída de cada andar: `passagem(codigo, ...)` da escada E*, `porta(...)` para outras transições, `main.descer_para(bloco, ponto, t_out, t_in, texto)` para quedas/portões (fade + troca de andar; NÃO use `await` depois de chamar: o andar é liberado na troca).

## Peças (método de `Fita02Andar`; todas criam visual e colisão salvo indicado)

```gdscript
pbr(nome, metros, tinta := Color.WHITE, o := {}) -> Material    # textura PBR CC0 (assets/fita02/ph/tex) ou própria (assets/fita02/tex)
    # nome = "plastered_wall_04", "wood_planks_dirt", "rubber_tiles", … (veja assets/fita02/ph/tex/*_diff.jpg)
    # o: {"rug": 1.0, "metal": 0.0, "brilho": 0.0 (emissivo), "normal": 1.0, "uv": false}
liso(cor: Color, rug := 0.8, metal := 0.0, brilho := 0.0)         # cor lisa; brilho > 0 = aceso
liso_duplo(cor, rug := 0.5, metal := 0.0, brilho := 0.0)         # visto por dentro e por fora (tubos, tendas)
imagem(caminho, brilho := 0.0, alfa := false) -> Material         # imagem num quad (cartaz, tela, mural)
com_shader(caminho, params := {}) -> ShaderMaterial
piso(x0, z0, x1, z1, y, m, esp := 0.3)        # placa horizontal, topo em y  (chão: y = 0)
teto(x0, z0, x1, z1, y, m, esp := 0.3)        # placa por cima (face de baixo em y)
caixa(tam: Vector3, em: Vector3 (centro), m, colide := true, giro := Vector3.ZERO, lote := "")
cilindro(raio, alt, em, m, colide := true, giro := Vector3.ZERO, raio_topo := -1.0, lote := "", lados := 28)
esfera(raios: Vector3, em, m, colide := false, giro := Vector3.ZERO, lote := "")
parede(a: Vector3, b: Vector3, alt, esp, m, vaos := [], o := {})
    # vaos: [{"em": m desde a até o centro do vão, "larg":, "alt":, "base": 0}]
    # o: {"rodape": Material, "alt_rodape": 0.12, "moldura": Material, "larg_moldura": 0.10, "lote": "nome"}
escada_reta(em (centro da base), yaw, larg, altura, comp, m, lateral := null)
escada_caracol(em, raio, altura, voltas, m, miolo := 0.25, yaw := 0.0)   # colisão em rampa contínua
guarda(a, b, metal, painel := null, alt := 1.05, passo := 1.6)           # guarda-corpo com colisão
tubo(pts: PackedVector3Array, raio, m, colide := false, curva := true, lados := 12) -> MeshInstance3D
prisma(planta: PackedVector2Array (XZ), alt, em, m, colide := true)
malha(mesh, onde: Transform3D, m := null, colide := false) -> MeshInstance3D     # colisão = trimesh dos dois lados
bloqueio(tam, em, giro := Vector3.ZERO, de_vidro := false) -> CollisionShape3D  # colisão invisível
luz(em, cor: Color, energia, alcance, sombra := false) -> OmniLight3D
foco(em, para, cor, energia, alcance, abertura_graus := 40.0, sombra := true) -> SpotLight3D
placa(texto, em, yaw := 0.0, alt := 0.3, cor := Color("e8dcc0"), fonte := "Oswald", brilho := 0.0) -> Label3D
letras(texto, em, yaw, alt, m, prof := 0.08, fonte := "Oswald") -> MeshInstance3D   # texto em relevo
cartaz(caminho_da_imagem, em, yaw, alt (m), inclina := 0.0, alfa := false) -> MeshInstance3D   # quad com imagem
pano(tam: Vector2, em (meio da borda de cima), yaw, tex := null, o := {}) -> MeshInstance3D  # balança (cor, forca, ritmo, atravessa, dobras)
tela(tex: Texture2D, em, yaw, tam: Vector2, o := {}) -> MeshInstance3D    # tela acesa CRT/chuvisco
agua(x0, z0, x1, z1, nivel, o := {}) -> MeshInstance3D    # agua.gdshader: cor, funda, turva, onda, brilho, caustica, refracao
onda_em(p: Vector3, forca := 1.0)                         # anel na água
grama(x0, z0, x1, z1, y, o := {})                         # grama por folhas (MultiMesh): dens, alt, larg, fora:[Rect2], longe, sintetica, cores
som3d(nome_do_som, em, db := -6.0, alcance := 14.0, laco := true, tocar := true) -> AudioStreamPlayer3D
particulas("poeira"|"garoa"|"vapor", em, tam, qtd := 0)
sonda(em, tam, forca := 1.0) -> ReflectionProbe           # reflexo em piso molhado/mármore
decalque(tex, em, tam, giro := Vector3.ZERO, cor := Color.WHITE) -> Decal
```

**Modelos**: `modelo(nome, em (pés no chão), yaw := 0.0, o := {}) -> Node3D`. `nome` = nome no catálogo
(`data/fita02/modelos.json`: Poly Haven com nomes como `rubber_duck_toy`, `painted_wooden_bench`, `wooden_stool_01`,
`steel_frame_shelves_01`, `street_lamp_01`, `planter_box_01`, `old_tyre`, `metal_trash_can`; arcade `arc_cab_*`; etc — veja
`docs/fita02/catalogo/*.jpg`) **ou** `assets/fita02/mod/<nome>.glb` dos modelos próprios (`f02_*`, `cri_*`).
`o`: `{"alt": altura em m, "esc": escala, "colide": "caixa"|"malha"|"", "sombra": true, "tinta": Color}`.
Para objetos pequenos (< 0,4 m) use `"colide": ""` — colisão em brinquedinho atrapalha o caminhar.
`espalhar(nome, [Transform3D...], o)` põe centenas de cópias (MultiMesh). `modelo` inexistente só avisa e devolve vazio.

**Lotes** (ligar/desligar em grupo): passe `lote: "nome"` em `caixa/cilindro/esfera`. Lotes cujo nome começa com `luz` nascem
escondidos. `lote("nome", true/false)` liga/desliga. Lotes não-`luz` e não-`vidro` também podem entrar em occluders.

## O jogo (métodos de `main`, disponíveis como `main.`)

```gdscript
ponto(nome, pos, yaw)                       # "inicio", códigos "E1".. (passagem já cria), "barraca", "portao", …
zona(id, centro, tam, o := {})              # sala: {"piso": "tile|wood|carpet|concrete|metal|grass|rubber", "eco": [sala, damping, wet, spread], "amb": "nome_do_som", "amb_db": -16}
interagir(em (centro), tam, texto, ao_usar: Callable, ligado := true) -> Area3D    # E em cima: prompt = texto. Desligada sai da camada de mira.
Fita02Andar.prompt(area, texto, ligado)     # troca o texto/liga-desliga
porta(em, yaw, o := {}) -> Fita02Porta       # {"nome": "PORTA", "larg": 0.95, "alt": 2.1, "tranca": "id_item" | Callable "pode abrir?",
                                             #  "id": "porta_x" (marca ao destrancar), "aviso": texto se trancada, "abre": 1|-1, "aberta": bool, "mat": Material, "lisa": true}
pegar(item_id, em, tam, visual: Node3D, ao_pegar := Callable) -> Area3D   # some sozinho se já tem; usa Fita02Itens.visual(id) no visual
barraca(em, yaw)                            # barraca de expedição (f02_barraca): salva, enche poses, ponto "barraca", "BARRACA — DESCANSAR"
passagem(codigo, em (centro da área), tam, texto, chegada: Vector3, yaw_chegada, marca_em := Vector3.INF, marca_yaw := 0.0) -> Area3D
marca(em, yaw, "para_<bloco>", tam := 0.9, deitada := false)   # desenho de giz que SÓ a foto tirada vê (camada CAMADA_FOTO)
alvo_foto(id, pos, ate, quando: Callable, ao: Callable, album := false)   # alvo de foto; quando() diz se "já dá" (senão "Quase…"); album: true = foto do álbum (FOTOS)
assar_nav(raio := 0.35, altura := 1.7, celula := 0.2)    # OBRIGATÓRIO no fim de construir(); contorna o andar
main.objetivo(texto)                        # linha do objetivo (F3) — só muda se diferente
main.legenda(texto, seg := 0.0, quem := "") / main.falas([["fala", seg], ...])   # legendas
main.dica(["SHIFT", "correr", ...], seg := 7.0)                    # rodapé de teclas (HorrorUI.key_hints)
main.anotar(chave, texto) / main.diario("502".."512")             # diário (J) e páginas do Setor 05
await main.ler(titulo, texto, imagens := [], o := {"letra": "maquina"|"mao", "papel": "papel"|"papel_pautado"|"papel_velho"|"papel_branco"|"papel_pgpm"})
var r: String = await main.digitar(titulo, dica, {"max": 24, "numeros": false, "exemplo": "?"})   # devolve MAIÚSCULAS ("" = desistiu)
var i: int = await main.escolher(titulo, [opções], {"texto": "", "pode_sair": true})              # índice, -1 desistiu
await main.ligacao([["", "fala da Oribela"], ["voz", "fala do outro"], ...], "voz"|"atendente"|"aurora"|"magrelo")
var a := await main.janela(control_com_signal_fechar)   # janela própria (pausa o mundo)
main.tocar(nome_do_som, db := -8.0, tom := 1.0)    # som pontual (assets/fita02/som/<nome>.ogg — cai para assets/audio/)
main.ambiencia(nome, db := -14.0)                   # laço do lugar ("" = silêncio); o db pedido vale pela metade, para nenhuma sala ficar muda
musica = "mus_andar" | "mus_andar_2" | "mus_andar_3" | ""      # no começo de construir(): a passada do piano ao chegar; "" = o lugar já canta
main.trilha.cena("mus_...")                        # uma cena manda na música até ela acabar ou até cena(""); main.trilha.corta() para na hora
main.caca()                                        # a criatura chama a cada quadro enquanto vem atrás dela: música de perseguição
main.pista(de_sala, para_sala)                     # anota no diário a pista do fluxo
main.ameaca(v)  (0..1: aperta o medo no HUD)       /  main.capturar(frase, depois, bicho)   # captura: o rosto do bicho em cima da lente (pose `pega` ou `abraco`), tela preta, frase, volta à barraca
main.tremer(forca := 1.0, seg := 0.8)
main.descer_para(bloco, ponto, t_out := 1.0, t_in := 1.6, texto := "")    # fade e troca de andar (portão, queda)
main.sentar(gabinete) / main.levantar()           # minijogo do fliperama: Fita02Gabinete
main.base_ambiente(energia, exp := -1.0), main.cor_ambiente(c), main.fill_luz(v)   # luz do andar em tempo real
main.save.d["marcas"] / main.save.d["album"] / main.save.d["notas"] / main.save.d["diario"] / main.save.d["itens"]
```

### Criatura (ameaça)

`Fita02Ameaca` (`scripts/fita02/ameaca.gd`) é CharacterBody3D com colisão própria:

```gdscript
class Minha extends Fita02Ameaca:
    var t := 0.0
    func agir(delta: float) -> void:        # chamado a 60 Hz só quando o jogo está valendo (sem janela, sem troca de andar, sem --sem-ameacas)
        olhar_para(main.player.global_position, delta, 4.0)
        var chegou := ir_ate(casa, 1.2, delta)      # anda pela malha de navegação (cai para linha reta se não houver rota)
        if ve_jogador(20.0, 55.0): ...              # cone + parede
        if sendo_vista(): ...                        # câmera do jogador vê a criatura e não tem parede
        if pegar_se_perto(9.0): return              # aperta o HUD e captura (uma vez)
var c := Minha.new()
c.montar(self, "cri_salvavidas", Vector3(0, 0.05, -8), PI, 1.95)   # (andar, modelo, onde, yaw, altura em m)
c.frase = "…"   # aparece na tela preta da captura
c.som_passo = "mascote_passo"   # toca mascote_passo_1..3 ao andar
c.animar("andar", 1.0) / c.falar("apito_perto", -4.0) / c.voltar_para_casa()
```
Regras do plano: quem captura volta à barraca (`main.capturar`). Passe quem pegou no terceiro argumento, senão a tela só apaga; `bote_perto` diz a que distância da lente o rosto para (cabeça grande pede mais). O Magrelo do tutorial não captura.

### Minijogo no gabinete

`Fita02Gabinete` (`scripts/fita02/gabinete.gd`): `var g := Fita02Gabinete.new(); add_child(g); g.montar("id", "arc_cab_cryptcrawler", Fita02Comilao.new())`;
`g.jogo.carregar(main.save.d["jogos"].get("id", {}))`; `main.sentar(g)`; `g.jogo.meta_batida.connect(...)` → `main.marcar("bilhetes_1")` etc.
Ver `scripts/fita02/andares/d_fliperama.gd`.

## Robô de teste (`--robo=<bloco>` ou `--robo=tudo`) — roteiro() devolve uma lista de passos

```gdscript
["usar", "trecho do prompt"]            # acha a interação ligada+visível mais próxima cujo prompt contém o trecho, vai até ela, mira, aperta E
["usar", "trecho", Vector3]             # idem, escolhendo a mais perto desse ponto
["ir", "ponto" | Vector3]               # anda pela malha de navegação (abre porta se travar)
["reto", [Vector3, ...], folga := 0.7]  # anda em linha reta pelos pontos (tubos, corredores estreitos, vãos)
["foto", "id", Vector3 de onde]         # vai, mira o alvo e dispara a câmera; FAIL se o id não estiver em foto.ultimos
["passagem", "E3"]                      # usa a escada/passagem e confere que trocou de andar
["responder", "texto", ...]             # enfileira respostas para digitar()/escolher()
["esperar", Callable -> bool, segundos, "rótulo"]   # espera virar verdade
["conferir", "rótulo", Callable -> bool] / ["item", "id"] / ["agachar", true|false] / ["recarregar"]
["fazer", Callable]                     # atalho: prefira "usar"/"ir"; use para trechos que exigem pulo manual (ex.: minijogos: j.trapaca())
```
Rode: `bash C:/dm-work/f02/g.sh 280 --headless scenes/fita02.tscn -- --robo=b` (imprime PASS/FAIL; 0 falhas = andar completo).

Com `--com-ameacas` as criaturas ficam ligadas e `scripts/test/fita02_regras.gd` diz o que faria quem entendeu a regra de cada uma: parar quando o giz cala, esperar o Atendente sumir, fotografar na direção dos passos de pelúcia, fugir da Bailarina por onde ela não chega antes. A resposta sai com 0,28 s de atraso, como a de gente. Criatura parada que a dica manda atravessar não pega no quadro em que acorda: dá cerca de 1 s de aviso, com som (`--robo=corda` confere a Bailarina). **A ronda é sorteada: uma rodada sem captura pode ser sorte.** Repetir pelo menos três vezes antes de dizer que passou. `--quebra` faz o contrário e confere que quem desrespeita é pego e acorda longe da criatura.

Corpo que anda com `move_and_slide()` tem de chamar `PlayerCharacter.solta_da_quina(self, antes, queria, delta)` logo depois, com a posição de antes e a velocidade que ele queria: o motor prende o corpo em quina de parede. `Fita02Ameaca.ir_ate` já faz isso. `--robo=quina` prova a jogadora no Jardim, `--robo=<andar> --empurra` prova que encostar em parede não sacode a câmera, e `scenes/test/quina2.tscn` é a bancada (com `--modo=puro` ela tem de travar). E criatura que chega aonde viu a personagem precisa trocar de animação: `ir_ate` devolve `true` ao chegar, e sem olhar isso ela marcha no lugar.

O robô só anda para a frente, então dois testes partem do save de uma partida inteira: `--robo=revisita --save=<json>` volta a cada andar pronto (nada pode pedir o que já foi feito nem dar o mesmo objeto de novo) e `--robo=faltas --save=<json>` tira um objeto por vez e confere que o objetivo diz onde ele ficou. Por isso, no código do andar: **"já pegou?" é `main.feito(id)`; `main.tem(id)` é só "está na mochila agora"** e vira falso depois de `gastar`.

## Capturas de revisão (`--vistas=<bloco> --saida=<pasta>`)

`vistas()` devolve `[[nome, Vector3 pés, yaw°, pitch°], ...]`; o script grava `<nome>.jpg`, uma folha de contato `<bloco>_folha.jpg` e imprime ms/quadro. `--marcas=a,b` liga marcas antes (ex.: `--marcas=luz_patio`), `--so=nome1,nome2` filtra. Sempre **olhe as capturas** (vision_analyze em arquivo reduzido a ~900px) e conserte: escuro demais, vazio, atravessando, torto.
