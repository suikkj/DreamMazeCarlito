# Biblioteca de Recursos (Godot Asset Library) — levantamento

**Data:** 03/12/2026
**Fonte:** API pública `https://godotengine.org/asset-library/api/asset` e páginas `browse_url` de cada item.
**Consulta base:** `?filter=<termo>&godot_version=4.3..4.7&max_results=6&sort=last_updated`
(usar `godot_version` é obrigatório na prática: sem ele a API devolve o catálogo antigo 2.1).

## 1. O que o jogo precisa

| Necessidade | Tipo | Prioridade |
|---|---|---|
| Controlador primeira pessoa (câmera, colisão, input) | código | alta (feito à mão) |
| Texturas de parede/piso/teto (concreto, azulejo, madeira, metal) | arte | alta (geradas) |
| Props de cena (caixas, barris, macas, estantes, velas) | arte | média (primitivas) |
| Sons de passos por material | áudio | alta (gerados) |
| Drone, batimento, respiração, perseguição, stingers | áudio | alta (gerados) |
| Pós-processo VHS/PSX (scanlines, chroma, grão) | shader | alta (feito à mão) |
| Névoa/iluminação de horror | engine | alta (Environment) |
| IA de perseguição em grade | código | alta (feita à mão) |
| Save/load | código | média (feito à mão) |
| Inventário/documentos | UI | média |
| Fonte monoespaçada | fonte | baixa (SystemFont) |

## 2. O que a Asset Library realmente tem

A biblioteca é **majoritariamente de plugins/código**, não de arte. Buscas por `horror`, `vhs`, `camcorder`,
`flashlight`, `hospital`, `sky` retornam **0 resultados** com filtro 4.3+. O que existe e é relevante:

### Achados aproveitáveis (código/shader)

| ID | Nome | Categoria | Godot | Licença | Link |
|---:|---|---|---|---|---|
| 4687 | PS1 / PSX Visuals — GD4 Port | Shaders | 4.1+ | MIT | https://github.com/scolastico/psx_visuals_gd4 |
| 2695 | PSX Style Camera Shader (fog, dither, noise) | Shaders | 4.3 | MIT | https://github.com/GEG-fairbear8974/PSX-Style-Camera-Shader |
| 5493 | PSX Look Free | 3D Tools | 4.x | CC-BY-4.0 | https://github.com/Spyridon-Pikoulas/godot-psx-look-free |
| 2989 | Ultimate Retro Shader Collection | Shaders | 4.2 | MIT | https://github.com/Zorochase/ultimate-retro-shader-collection |
| 5397 | tkCRTshader (emulator) | Shaders | 4.x | MIT | https://github.com/TSUISHI/CRTshader |
| 4122 | Godot Material Footsteps | 3D Tools | 4.0+ | MIT | https://github.com/COOKIE-POLICE/godot-material-footsteps |
| 3409 | Interaction Kit 3D | 3D Tools | 4.3 | MIT | https://github.com/ninetailsrabbit/interaction-kit-3d |
| 5478 | Save Vault | Tools | 4.3 | MIT | https://github.com/Static-Signal/godot-save-vault |
| 5293 | Audio Manager Lite | Scripts | 4.4 | MIT | https://github.com/godot-forge/audio-manager-lite-godot |
| 4043 | Polyrinthes, 3D Maze Generator | 3D Tools | 4.1 | MIT | https://github.com/BetterBlood/Polyrinthes_addon |
| 1432 | Dialogue Manager 2 | Tools | 4.1 | MIT | https://github.com/nathanhoad/godot_dialogue_manager |

### Achados de arte (poucos, e com licença de atribuição)

| ID | Nome | Conteúdo | Licença | Link |
|---:|---|---|---|---|
| 5560 | PSX Horror UI Free | tema de menu survival horror (9-slice) | CC-BY-4.0 | https://github.com/Spyridon-Pikoulas/godot-psx-horror-ui-free |
| 5559 | PSX Halloween Props Free | 12 props PS1 (abóbora, caldeirão etc.) | CC-BY-4.0 | https://github.com/Spyridon-Pikoulas/godot-psx-halloween-props-free |
| 5493 | PSX Look Free | shader de wobble/warping 240p | CC-BY-4.0 | https://github.com/Spyridon-Pikoulas/godot-psx-look-free |

### O que **não** existe (e por isso foi gerado)

- Texturas de arquivo/hospital/igreja com grunge em resolução utilizável.
- Pack de som de terror com drone + batimento + perseguição + passos.
- Criatura pronta com estética de "Ele".
- Kit de salas (enfermaria, capela, caldeirão) em escala humana.

## 3. Decisão

**Não instalei nenhum addon no protótipo.** Motivos:

1. O controlador, a IA, a interação e o save são pequenos e específicos; um addon genérico adicionaria
   dependência e estilo de código diferente.
2. A arte disponível é PSX de Halloween, não de arquivo/igreja; usar exigiria retrabalho e atribuição CC-BY
   em todas as telas.
3. O visual do projeto é procedural por decisão de direção (texturas geradas + malha simples), o que mantém
   o jogo coerente e sem risco de licença.

**O que foi gerado em vez disso (e está no repositório):**

- `tools/gen_textures.py` → 13 texturas tileable (concreto, azulejo, madeira, metal, teto, pedra) + normal maps.
- `tools/gen_audio.py` → 17 sons (drone, batimento, perseguição, respiração, passos, porta, papel, stinger,
  glitch, hiss, música do menu).
- `shaders/vhs.gdshader`, `shaders/menu_bg.gdshader`, `shaders/vignette.gdshader`.

## 4. Candidatos para a segunda fase (se precisar)

- **PSX Look Free** (CC-BY): wobble de vértices + 240p; útil se o VHS próprio não bastar. Exige crédito.
- **PSX Horror UI** (CC-BY): tema de menu; o menu atual já está no estilo, mas o 9-slice pode melhorar
  botões/painéis.
- **Godot Material Footsteps** (MIT): passos por material; hoje os passos são por velocidade, não por superfície.
- **Save Vault** (MIT): save criptografado multi-slot; hoje o save é JSON simples.
- **Polyrinthes** (MIT): gerador de labirinto 3D; o nosso é braided com salas, então não é necessário.
- **Dialogue Manager 2** (MIT): se as notas virarem diálogos ramificados.

## 5. Fontes complementares (CC0) para arte que a Asset Library não cobre

- **Kenney** — props low-poly, UI, ícones (CC0): https://kenney.nl/assets
- **Poly Haven** — HDRIs, texturas PBR, modelos (CC0): https://polyhaven.com
- **ambientCG** — texturas PBR (CC0): https://ambientcg.com
- **Freesound** — sons (verificar licença por arquivo; CC0/CC-BY): https://freesound.org
- **OpenGameArt** — arte variada (verificar licença): https://opengameart.org
- **Google Fonts** — fontes (Apache/OFL): https://fonts.google.com

## 6. Checklist de licença para quando integrar algo

- [ ] Licença permite uso comercial e modificação.
- [ ] Crédito exigido (CC-BY) está no menu/créditos e no README.
- [ ] GPL não entra em projeto fechado.
- [ ] Asset não é rip de jogo comercial (IMSCARED, Bad Parenting, ROAM etc.).
- [ ] Textura/som foi baixado da fonte oficial, não de repositório de rip.
