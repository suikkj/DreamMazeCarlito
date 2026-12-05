# PROMPT — O VILÃO “ELE” (C-01) — v4
## *Entre Monstros e Máquinas — As Fitas* · cowboy inteiro em silhueta preta, olhos vermelhos

> **Substitui `PROMPT-VILAO-v3.md`.** O usuário decidiu: o **cowboy inteiro** do VPK é uma **silhueta preta**, com **apenas os olhos vermelhos brilhantes**. O sorriso, os dentes, o forro vermelho, a garra vermelha e a pele exposta **não são mais leitura de cor**; tudo vira forma preta. Os olhos são a única exceção.
>
> **Status:** contrato de arte e animação. **Nada foi implementado, extraído ou convertido.** O runtime ainda é cápsula; o VPK ainda não foi aberto no Blender.
>
> **Escopo:** este modelo, a silhueta preta e os olhos vermelhos valem **somente** para o “Ele” (C-01). O protagonista é um **humano comum, branco**, com materiais normais; **não** usar este rig, material ou paleta no jogador, Carlito, Eris, Kali ou Oribela.
>
> **Animação:** ver `PROMPT-VILAO-ANIM-v1.md` para `rise`, `walk`, `idle`, `hunt`, `listen`, `attack/grab`, `turn_in_place` e interações de mão.

---

## 0. Fonte de verdade

- **`cowboy_drifter_fixed_dir.vpk`** (64,4 MB; 24 entradas): modelo `models/heroes_wip/drifter/drifter.vmdl_c`, materiais `drifterhat.vmat_c`, `newupperdrif.vmat_c`, `newlowerdrif.vmat_c`, texturas de chapéu/torso/pernas e dois sons.
- O `drifter.glb` antigo **não é a base do cowboy**: tem um único mesh (`drifter.vmdl_c.coat`) e nenhum node de chapéu; o chapéu pode estar dentro da malha, mas o VPK tem `drifterhat.vmat_c` e texturas `hatdrifter_*`, evidência forte de geometria/material próprio. Usar o VPK como base.
- O VPK **não mostra arquivo de animação na listagem** (24 entradas: 1 `vmdl_c`, 3 `vmat_c`, 18 `vtex_c`, 2 `vsnd_c`). O `.vmdl_c` pode embutir clipes; **não afirmar que não tem walk antes de extrair**. Se não tiver, a walk continua sendo autorada.
- O `.vmdl_c` não abre no Blender/Godot. O caminho é SourceIO (`Downloads/SourceIO.zip`) ou Source2Viewer/VRF; **a compatibilidade com Blender 5.0 ainda não foi testada**.
- O VPK tem a geometria do chapéu e da garra, mas o sentido da garra (esquerda da tela vs braço esquerdo do personagem) só se confirma no turnaround.

**Direitos:** asset da Valve + mod privado do usuário. Guardar em `assets_sourced/private/`, adicionar ao `.gitignore` antes de qualquer `git add -A`, não redistribuir, não commitar em repositório público.

---

## 1. Regra visual

**Silhueta chapada, 100% preta.** Não é “casaco escuro com detalhes”: é uma mancha preta com contorno legível. O cowboy inteiro entra:

- chapéu de aba curva e copa alta;
- gola alta pontuda;
- ombros largos e postura inclinada;
- caudas rasgadas do casaco;
- **garra enorme assimétrica** (a maior massa depois do chapéu);
- pernas afastadas e botas;
- torso exposto apenas como forma/negative space, nunca como pele colorida.

**Não existe:**
- sorriso, dentes, boca ou face legível;
- forro vermelho, garra vermelha, pele, cabelo ou olhos brancos;
- rim light, brilho especular, normal map, AO ou reflexo;
- contorno branco/azul de seleção;
- transparência que deixe ver o cenário através do corpo.

A única cor é o **vermelho dos olhos**. Se o sorriso voltar, será um pedido novo — a última instrução (“apenas uma silhueta preta com olhos brilhantes vermelhos”) retirou a faixa de dentes.

**Contraste:** preto sobre corredor preto desaparece. O level design precisa de contraluz, névoa ou parede clara atrás do cowboy; testar em `--devlight` e no NV. **Não** resolver com rim light ou contorno no modelo — isso quebraria a silhueta chapada.

---

## 2. Olhos

- Dois pontos pequenos, sob a aba, separados por 0,07–0,10 m; formato de amêndoa/rasgo, não de bola de LED.
- Meshes ou quads emissivos separados, com `emission` vermelho (1,0, 0,04, 0,02), `emission_energy_multiplier` 3–6.
- Não usar `OmniLight3D` forte; se usar, um vermelho fraquíssimo (energia 0,15–0,3, range 1,2 m) só para dar presença no rosto.
- Os olhos precisam sobreviver ao modo de visão noturna **vermelhos**, não verdes. Se o shader de NV tingir a cena, excluir os olhos do grade ou usar um material não afetado.
- Em 15 m, os olhos podem ser dois pixels; o chapéu e a garra continuam vendendo a silhueta. Em 3–6 m, os olhos são a assinatura.

---

## 3. Materiais no Godot

Para cada superfície do cowboy:

```gdscript
var black := StandardMaterial3D.new()
black.albedo_color = Color(0, 0, 0, 1)
black.roughness = 1.0
black.metallic = 0.0
black.metallic_specular = 0.0
black.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
```

- `unshaded` garante que nenhuma luz do corredor revele costura, músculo ou forro.
- Se precisar de sombra/oclusão, usar `albedo (0.005,0.005,0.005)` com `roughness 1` e `specular 0`; testar sob luz forte e contraluz para não aparecer relevo.
- `cull_mode` correto para não abrir buracos na silhueta; conferir casaco, caudas e garra.
- Os olhos são material separado, emissivo, não afetado pelo preto.
- Nada de `next_pass` com rim; nada de fresnel.

**Teste:** render com fundo claro e fundo escuro; a silhueta deve ser a mesma mancha preta. Se aparecer qualquer cinza, o material está recebendo luz.

---

## 4. Walk — a forma em movimento

Não há walk confirmada no VPK; a listagem não mostra arquivo de animação e o `.vmdl_c` pode embutir clipes. Se não houver, autorar no rig exportado:

- **32–40 frames a 24 fps**, loop, sem root motion.
- Contato → down → passing → up → contato oposto; pelvis 2–3 cm; ombros contra-rotacionam.
- A silhueta preta depende da forma: exagerar o balanço das caudas do casaco (2–4 frames de atraso), a inclinação do chapéu e o peso da garra.
- A garra balança com massa, não como um braço normal; o lado humano compensa.
- **Sem T-pose/A-pose no runtime**: frame 0 é contato de caminhada. A bind pose pode ser T/A para modelagem, mas o clipe exportado não pode começar/terminar nela.
- Pés sem deslizar; contato plantado.
- Exportar `walk`, `idle`, `hunt`, `listen`, `attack`; remover bones/malhas de arma.

**Aceite da walk:** frames 0/meio renderizados; nenhum T; loop sem pop; pé plantado; captura em 1280/1920.

---

## 5. Pipeline

1. Extrair `drifter.vmdl_c` + texturas do VPK.
2. Abrir com SourceIO/Source2Viewer; exportar GLB com esqueleto.
3. Remover armas, munição e bones não usados.
4. Decimar para **8–12k tris LOD0**, 3–5k LOD1, ~1k LOD2; preservar pesos de ombro, cotovelo, quadril, joelho e caudas.
5. Aplicar o material preto; olhos separados.
6. Exportar para `assets_sourced/private/drifter_ele/ele_cowboy.glb`.
7. Integrar em `ElePresence` só quando autorizado; manter cápsula/`ele.glb` procedural como fallback.

**Não** afirmar que o VPK “já tem o modelo pronto para Godot”: ele tem o `.vmdl_c` compilado, que ainda precisa de conversão.

---

## 6. Aceite

- [ ] Silhueta preta chapada, sem sorriso/dentes/forro/garra vermelha.
- [ ] Chapéu, gola, caudas, garra, pernas e botas legíveis a 3, 8 e 15 m.
- [ ] Apenas os olhos vermelhos; nenhuma outra cor.
- [ ] Fundo claro e escuro: mesma mancha preta, sem relevo.
- [ ] Walk 32–40f/24fps, sem T-pose, sem root motion, pés plantados.
- [ ] NV mantém olhos vermelhos.
- [ ] Asset privado, fora do git; créditos locais.
- [ ] Nada implementado ainda.

**Pendências:** confirmar o sentido da garra no turnaround e testar SourceIO no Blender 5.0. O resto é decisão fechada.
