# Drifter / SourceIO — pipeline C (verificação)

**Fonte:** `C:/Users/lucas/Downloads/Drifter Ele/Final Version/pak70_dir.vpk`
(56 entradas, 171 778 562 bytes), extraída para
`assets_sourced/private/drifter_ele/` e coberta pelo `.gitignore`/`.gdignore`.
O `.vpk` e o modelo compilado **não** entram no build.

**Ferramentas:** Blender 5.0.1 + SourceIO 5.3.0. O addon foi copiado para
`%TEMP%/sourceio_test` apenas para a conversão. A cópia temporária recebeu
duas correções de importação; o addon completo não é versionado.

## Patches locais no SourceIO

Em `SourceIO/blender_bindings/source2/vmdl_loader.py`:

1. Em `_add_vertex_groups`, o modelo usa o atributo plural `BLENDWEIGHTS`, mas
   o loader procurava `BLENDWEIGHT`. A detecção passou a usar
   `used_vertices.dtype.names` e um `weight_name` que aceita ambos; a leitura
   passou a ser `used_vertices[weight_name]`.
2. No ramo sem `BLENDWEIGHT`, `BLENDINDICES` do casaco chega como dtype
   `np.int16` (formato de atributo `R16G16B16A16_SINT`). O ramo passou a
   converter esse dtype com `indices_array.astype(np.uint32)` em vez de
   levantar `NotImplementedError`.

Essas alterações são só da ferramenta local; não alteram o runtime Godot.
Nenhum arquivo do SourceIO foi commitado.

## Resultado da importação

- `bpy.ops.sourceio.vmdl(... import_materials=False)` → `{'FINISHED'}`.
- 1 armature `drifter_ARM`, 325 ossos.
- 7 meshes: `coat`, `eyes`, `hair`, `head`, `lower_body`, `teeth`,
  `upper_body`; 325 vertex groups por mesh e armature modifier ativo.
- Soma de pesos dentro de 0,99–1,01 em todas as malhas (`bad_sum 0`,
  `bad_bone 0`).
- 0 actions; não há walk/idle/attack no VPK importado.
- Dimensões de mundo: 0,797 × 2,126 × 2,765 m. A altura de 2,76 m precisa de
  decisão de escala antes de qualquer integração.
- Materiais importados sem texturas no teste (`import_materials=False`).
- Silhuetas `front/side/back.png` e `drifter_import.blend` em
  `assets_sourced/private/drifter_ele/silhouette/` (ignorados).
- **Não** há GLB exportado, animação retargetada nem integração no Godot.

## Limites

- O crânio/capuz e o chapéu são ambíguos na silhueta; o VPK tem cabeça e
  dentes, então **não** é um “cowboy” pronto. A decisão B (cowboy v4) ainda
  precisa de modelagem/verificação humana.
- Asset de terceiro/Valve: uso privado, sem redistribuição no build público.
- O `pak70_dir.vpk` menor (23 MB) contém `vnmskel`/`animgraph`, mas ainda não
  foi inventariado para extrair clipes.

## Comando usado

```bash
BLENDER_USER_SCRIPTS="$TEMP/sourceio_test/scripts" \
  "C:/Program Files/Blender Foundation/Blender 5.0/blender.exe" \
  -b --factory-startup --python "$TEMP/sourceio_test/import_test2.py"
```
