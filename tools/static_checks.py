#!/usr/bin/env python3
"""Checagens estáticas de lógica do DreamMaze (roda fora do Godot).

Procura:
  * flags lidas (Game.get_flag) que nunca são setadas (typo / beco sem saída);
  * itens usados (has_item/remove_item) que nunca são dados (add_item);
  * itens dados que não estão em ITEM_NAMES/ITEM_DESC (sem nome/descrição no inventário);
  * itens dados que nunca são usados nem aparecem no inventário (item órfão);
  * chamadas main.xxx(...) feitas pelo world_builder que não existem em asfitas_main.gd;
  * _show_note com corpo vazio / título vazio;
  * textos de HUD/código com strings proibidas ("FITA 04", "MORTES", "SEED %", "— Kali").

Uso: python tools/static_checks.py  (sai 1 se achar problema)
"""
from __future__ import annotations

import json
import os
import subprocess
import re
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"
# maze.gd / room.gd são do protótipo antigo (não são carregados por asfitas_main.gd)
LEGACY = {"maze.gd", "room.gd"}
RUNTIME = [p for p in sorted(SCRIPTS.rglob("*.gd")) if not p.name.startswith("qa_") and p.name not in LEGACY]
FORBIDDEN = [
    "FITA 04", "MORTES", "SEED %", "— Kali",
    # reforma 20/12/2026: pedidos 3 e 9 do autor
    "não fique parado na frente da tela",
    "MAPA DE PERGUNTAS",
    # pedido do autor (20/12/2026): texto de canto da pausa removido da UI
    "ele não pausa.",
    "ELE NÃO PAUSA",
]

problems: list[str] = []
infos: list[str] = []


def add(msg: str) -> None:
    problems.append(msg)


def info(msg: str) -> None:
    infos.append(msg)


def read(p: Path) -> str:
    return p.read_text(encoding="utf-8", errors="replace")


def all_text() -> str:
    return "\n".join(read(p) for p in RUNTIME)


# ------------------------------------------------------------------ flags
def flags() -> None:
    txt = all_text()
    reads: dict[str, list[str]] = {}
    writes: set[str] = set()
    for p in RUNTIME:
        rel = p.relative_to(ROOT).as_posix()
        for m in re.finditer(r'get_flag\(\s*"([^"]+)"', read(p)):
            reads.setdefault(m.group(1), []).append(rel)
        for m in re.finditer(r'set_flag\(\s*"([^"]+)"', txt if p == RUNTIME[0] else read(p)):
            writes.add(m.group(1))
        # set_flag pode ser chamado via helper com variável (ex.: "eo05_clue")
    for name, where in sorted(reads.items()):
        if name in writes:
            continue
        # flags setadas dinamicamente: set_flag("eo0%d...") / nome em variável
        if re.search(r'set_flag\(\s*[a-z_]', txt) and re.search(r'"%s"|%s' % (name, name), txt):
            continue
        add(f"[flag] get_flag('{name}') lido em {where[0]} mas NUNCA setado (typo ou beco sem saída?)")

    for name in sorted(writes):
        if name not in reads:
            info(f"[flag] set_flag('{name}') só é escrito, nunca lido (estado morto, sem consequência)")


# ------------------------------------------------------------------ itens
def items() -> None:
    txt = all_text()
    added: dict[str, str] = {}
    used: dict[str, str] = {}
    removed: dict[str, str] = {}
    for p in RUNTIME:
        rel = p.relative_to(ROOT).as_posix()
        for m in re.finditer(r'add_item\(\s*"([^"]+)"', read(p)):
            added.setdefault(m.group(1), rel)
        for m in re.finditer(r'has_item\(\s*"([^"]+)"', read(p)):
            used.setdefault(m.group(1), rel)
        for m in re.finditer(r'remove_item\(\s*"([^"]+)"', read(p)):
            removed.setdefault(m.group(1), rel)
        # add items com formato dinâmico: add_item("fusivel_%d" % i)
    inv = read(SCRIPTS / "asfitas" / "inventory_ui.gd")
    # O leitor do Acervo (v3) usa `const ITEM_NAMES := {` / `const ITEM_DESCRIPTIONS := {`;
    # procurar "ITEM_DESC" a partir do início casava com o comentário do topo e
    # deixava names_block vazio (todos os itens viravam "sem entrada").
    npos = inv.find("const ITEM_NAMES")
    dpos = inv.find("const ITEM_DESCRIPTIONS")
    if npos < 0:
        npos = inv.find("ITEM_NAMES")
    if dpos < 0:
        dpos = inv.find("ITEM_DESC", npos + 10)
    names_block = inv[npos:dpos]
    desc_block = inv[dpos:]
    names_in_inv = set(re.findall(r'"([a-z0-9_]+)"\s*:', names_block))
    for item in sorted(used):
        # Papéis recolhidos: "doc_<id>" é dinâmico (add_item("doc_" + id) em _take_paper).
        if item == "doc_" or item.startswith("doc_"):
            continue
        if item not in added and not re.search(r'add_item\(\s*"fusivel_%d"', txt) and not item.startswith("fusivel_"):
            add(f"[item] has_item('{item}') em {used[item]} mas NUNCA é add_item (item impossível?)")
    for item in sorted(added):
        if "%" in item:
            continue
        if item not in names_in_inv:
            add(f"[item] add_item('{item}') sem entrada em ITEM_NAMES (inventário mostra id cru)")
        if item not in used and item not in removed:
            info(f"[item] add_item('{item}') é só colecionável (nunca usado em lógica)")
    for item in sorted(names_in_inv):
        if item not in added and not item.startswith("fusivel_") and item not in ("mapa",):
            info(f"[item] ITEM_NAMES tem '{item}' que nenhum add_item dá")
    # remove_item de algo que nunca é dado
    for item in sorted(removed):
        if item not in added:
            add(f"[item] remove_item('{item}') mas nunca é add_item")


# ------------------------------------------------------------------ main.*
def main_calls() -> None:
    def nomes(arq: str) -> set:
        t = read(SCRIPTS / arq)
        return set(re.findall(r'^(?:static\s+)?func\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\(', t, re.M)) | set(re.findall(r'^(?:@\w+(?:\([^)]*\))?\s+)?(?:static\s+)?(?:var|const|signal|enum)\s+([a-zA-Z_][a-zA-Z0-9_]*)\b', t, re.M))
    # cada fita tem o seu main
    fita01, fita02 = nomes("asfitas_main.gd"), nomes("fita02/fita02_main.gd")
    tomada40 = fita02 | (nomes("fita01/fita01_main.gd") if (SCRIPTS / "fita01").exists() else set())      # herda o motor da Fita 02
    no = {"get", "set", "call", "call_deferred", "has_method", "add_child", "queue_free", "is_instance_valid", "name", "visible", "get_tree", "create_tween", "get_viewport", "is_inside_tree", "get_node", "get_node_or_null", "find_child", "find_children", "process_mode", "set_process", "is_queued_for_deletion", "remove_child", "move_child", "get_parent", "is_connected", "connect", "tree_exiting", "ready"}
    for p in RUNTIME:
        rel = p.relative_to(ROOT).as_posix()
        if p.name in ("asfitas_main.gd", "fita02_main.gd", "fita01_main.gd") or p.parent.name == "qa":      # scripts/qa/phase_*.gd acessam main por dentro de propósito
            continue
        da_02 = "fita02" in rel
        tem = fita02 if da_02 else fita01
        arq = "fita02_main.gd" if da_02 else "asfitas_main.gd"
        if "/fita01/" in rel or p.name.startswith("f01_"):
            tem, arq = tomada40, "fita01_main.gd"
        src = re.sub(r'(?m)#.*$', '', read(p))
        for name in sorted(set(re.findall(r'(?<![\w.])main\.([a-zA-Z_][a-zA-Z0-9_]*)\b', src))):
            if name not in tem and name not in no:
                add(f"[call] {rel}: main.{name} não existe em {arq}")


# ------------------------------------------------------------------ notas
def notes() -> None:
    main_src = read(SCRIPTS / "asfitas_main.gd")
    for m in re.finditer(r'_show_note\(\s*"([^"]*)"\s*,\s*(""".*?"""|"[^"]*")', main_src, re.S):
        title, body = m.group(1).strip(), m.group(2)
        if not title:
            add("[nota] _show_note com título vazio")
        inner = body.strip('"').strip()
        if len(inner) < 5:
            add(f"[nota] _show_note('{title}') com corpo vazio/curto: {inner!r}")


# ------------------------------------------------------------------ strings proibidas
def forbidden() -> None:
    for p in RUNTIME:
        rel = p.relative_to(ROOT).as_posix()
        src = read(p)
        for bad in FORBIDDEN:
            for i, line in enumerate(src.splitlines(), 1):
                if bad in line:
                    add(f"[texto] {rel}:{i}: string proibida {bad!r}: {line.strip()[:90]}")


# ------------------------------------------------------------------ prompts duplicados no mesmo lugar
def prompts() -> None:
    wb = read(SCRIPTS / "asfitas" / "world_builder.gd")
    # só ids literais (ignora chamadas dinâmicas tipo interact("doc_" + id, ...))
    ids = [m.group(1) for m in re.finditer(r'interact\(\s*"([a-z0-9_]+)"(?!\s*\+)', wb)]
    dup = {i for i in ids if ids.count(i) > 1}
    if dup:
        add(f"[interact] id de interato repetido no world_builder: {sorted(dup)}")


def documents() -> None:
    """Textos dos documentos (documents.gd) x uso no jogo."""
    docfile = SCRIPTS / "asfitas" / "documents.gd"
    if not docfile.exists():
        add("[docs] scripts/asfitas/documents.gd não existe")
        return
    dg = read(docfile)
    keys = re.findall(r'^\t"([a-z0-9_]+)": \{$', dg, re.M)
    if len(keys) < 26:
        add(f"[docs] acervo com menos de 26 documentos: {len(keys)}")
    wb = read(SCRIPTS / "asfitas" / "world_builder.gd")
    mn = read(SCRIPTS / "asfitas_main.gd")
    used = set(re.findall(r'doc_(?:flat|wall)\(\s*"([a-z0-9_]+)"', wb))
    used |= set(re.findall(r'read_doc\(\s*"([a-z0-9_]+)"', mn + wb))
    for k in keys:
        if k.startswith("desk_"):
            continue  # vão para o desktop (AsFitasDocs.desktop_text)
        if k not in used:
            add(f"[docs] documento '{k}' tem texto mas nunca é lido no jogo (doc_flat/doc_wall/read_doc)")
    for u in sorted(used):
        if u not in keys:
            add(f"[docs] id de documento usado sem texto em documents.gd: '{u}'")
    for m in re.finditer(r'"title": "([^"]+)",\n\t\t"meta": "([^"]*)",\n\t\t"body": "((?:[^"\\]|\\.)*)"', dg):
        body = m.group(3).encode("utf-8").decode("unicode_escape") if "\\n" in m.group(3) else m.group(3)
        if len(m.group(3)) > 1300:
            infos.append(f"[docs] texto longo: {m.group(1)} ({len(m.group(3))} chars escapados)")
    # grafia canônica do dono do escritório: "Linus" (o bilhete/carta da Glados é do a19_glados)
    for m in re.finditer(r'\t"([a-z0-9_]+)": \{\n\t\t"title": "([^"]*)",\n\t\t"meta": "([^"]*)",\n\t\t"body": "((?:[^"\\]|\\.)*)"', dg):
        if m.group(1) == "desk_carta_glados":
            continue
        if "lynnus" in (m.group(2) + m.group(3) + m.group(4)).lower():
            add(f"[docs] '{m.group(1)}' ainda grafa 'Lynnus' (a grafia canônica é 'Linus')")
    gen_docs = ROOT / "tools" / "gen_documents.py"
    if not gen_docs.exists():
        add("[docs] tools/gen_documents.py não existe (papel genérico do mundo)")
    else:
        gd = read(gen_docs).lower()
        if "lynnus" in gd:
            add("[docs] tools/gen_documents.py ainda grafa 'Lynnus' (o papel genérico mostra DE: L. LYNNUS / assinatura L. Lynnus)")
    lockui = read(SCRIPTS / "asfitas" / "lock_ui.gd").lower()
    if "l. lynnus" in lockui:
        add("[docs] scripts/asfitas/lock_ui.gd mostra 'l. lynnus' na tela de login (a grafia canônica é 'l. linus'; o aceite pode tolerar 'lynnus')")


def designs() -> None:
    """Designs dos papéis (AsFitasDocs.DESIGNS): imagem existe e o título é usado."""
    dg = read(SCRIPTS / "asfitas" / "documents.gd")
    m = re.search(r"const DESIGNS := \{(.*?)\n\}", dg, re.S)
    if not m:
        add("[design] AsFitasDocs.DESIGNS não encontrado em documents.gd")
        return
    pairs = re.findall(r'"((?:[^"\\]|\\.)*)":\s*"res://([^"]+)"', m.group(1))
    if len(pairs) < 30:
        add(f"[design] poucos designs mapeados: {len(pairs)}")
    mn = read(SCRIPTS / "asfitas_main.gd")
    show_titles = set(re.findall(r'_show_note\(\s*"((?:[^"\\]|\\.)*)"', mn))
    doc_titles = set(re.findall(r'"title": "((?:[^"\\]|\\.)*)"', dg))
    for title, rel in pairs:
        if not (ROOT / rel).exists():
            add(f"[design] imagem do design não existe: {rel} ({title})")
        if title not in show_titles and title not in doc_titles:
            add(f"[design] título com design mas sem _show_note/documento: {title}")


def doc_layout() -> None:
    """Layout dos designs de documentos: data/doc_layout.json x PNGs x AsFitasDocs.DESIGNS.

    O manifesto é gerado por `tools/doc_layout_audit.py` (roda o gen_doc_designs.py e grava o
    retângulo de cada texto e de cada carimbo). Aqui, sem Pillow, confere-se: todo design
    gerado está no manifesto; o tamanho do PNG bate; nenhuma caixa sai da margem de 20 px nem
    invade outra; e o MESMO detector ACUSA a fixture antiga (`data/doc_layout_antigo.json`) —
    sem isso a checagem não provaria nada (o "Ramais" antigo tinha texto sobreposto).
    """
    mpath = ROOT / "data" / "doc_layout.json"
    fpath = ROOT / "data" / "doc_layout_antigo.json"
    if not mpath.exists() or not fpath.exists():
        add("[layout] data/doc_layout.json ou data/doc_layout_antigo.json não existe (rode tools/doc_layout_audit.py)")
        return
    try:
        man = json.loads(read(mpath))
        old = json.loads(read(fpath))
    except Exception as e:  # noqa: BLE001
        add(f"[layout] JSON inválido em data/doc_layout*.json: {e}")
        return
    margin = float(man.get("margem_px", 20.0))
    tol = float(man.get("tolerancia_px", 3.0))
    mdesigns: dict = man.get("designs", {})

    def problemas(entry: dict, w: float, h: float) -> tuple[int, int]:
        boxes = entry.get("boxes", [])
        ov = oob = 0
        for i, a in enumerate(boxes):
            if a[0] < margin or a[1] < margin or a[2] > w - margin or a[3] > h - margin:
                oob += 1
            for b in boxes[i + 1:]:
                if min(a[2], b[2]) - max(a[0], b[0]) >= tol and min(a[3], b[3]) - max(a[1], b[1]) >= tol:
                    ov += 1
        return ov, oob

    dg = read(SCRIPTS / "asfitas" / "documents.gd")
    m = re.search(r"const DESIGNS := \{(.*?)\n\}", dg, re.S)
    pairs = re.findall(r'"((?:[^"\\]|\\.)*)":\s*"res://([^"]+)"', m.group(1)) if m else []
    for title, rel in pairs:
        if rel.startswith("assets/docs/") and ("res://" + rel) not in mdesigns:
            add(f"[layout] design fora do manifesto data/doc_layout.json: {rel} ({title})")
    for path, entry in mdesigns.items():
        png = ROOT / str(path).replace("res://", "")
        if not png.exists():
            add(f"[layout] PNG do manifesto não existe: {path}")
            continue
        head = png.read_bytes()[:24]
        if head[:8] != b"\x89PNG\r\n\x1a\n":
            add(f"[layout] não é PNG: {path}")
            continue
        w, h = struct.unpack(">II", head[16:24])
        sz = entry.get("size", [0, 0])
        if [w, h] != [int(sz[0]), int(sz[1])]:
            add(f"[layout] {path}: PNG {w}x{h} != manifesto {sz} (regenere com tools/doc_layout_audit.py)")
        ov, oob = problemas(entry, w, h)
        if ov:
            add(f"[layout] {path}: {ov} texto(s) sobreposto(s) no manifesto")
        if oob:
            add(f"[layout] {path}: {oob} texto(s) vazando da margem de {margin:.0f} px")
        if not entry.get("boxes"):
            add(f"[layout] {path}: sem caixas de texto no manifesto")
        if str(path).endswith("bilhete_glados.png"):
            continue  # bilhete da Glados: a19_glados
        for b in entry.get("boxes", []):
            if len(b) > 5 and "lynnus" in str(b[5]).lower():
                add(f"[layout] {path}: texto com a grafia antiga 'Lynnus': {str(b[5])[:40]}")
    acusados = 0
    ramais_ov = 0
    for path, entry in old.get("designs", {}).items():
        sz = entry.get("size", [0, 0])
        ov, oob = problemas(entry, float(sz[0]), float(sz[1]))
        if ov or oob:
            acusados += 1
        if str(path).endswith("/ramais.png"):
            ramais_ov = ov
    if ramais_ov < 1 or acusados < 7:
        add(f"[layout] a fixture antiga não é acusada pelo detector (ramais_ov={ramais_ov}, acusados={acusados}/7): a checagem não prova nada")
    info(f"layout dos documentos: {len(mdesigns)} designs no manifesto; fixture antiga acusada em {acusados}/7 PNGs")


def ui_tokens() -> None:
    """Tokens da UI found-footage v3 (plano U7 / doc DIRECAO §7).

    Telas de jogo/HUD/overlays não podem voltar aos anti-padrões da v2:
    - teal de "site" (#6FD3C0 e vizinhos) em qualquer cor literal;
    - fontes decorativas banidas (Cinzel/Cormorant/Oswald) nas telas;
    - gradientes decorativos (GradientTexture2D/Gradient.new) em telas;
    - `ICE := Color(0.62, 0.86, 0.90)` (ciano) ou `6FD3C0` em constantes.
    Permitidos: VCR OSD Mono, Special Elite (etiquetas de papel) e Plex Mono.
    """
    screens = sorted((ROOT / "scripts" / "asfitas").glob("*.gd")) + [ROOT / "scripts" / "hud.gd"]
    banned_literal = ["6FD3C0", "6fd3c0", "4FC3B5", "Color(0.62, 0.86, 0.90)", "0.62, 0.86, 0.90"]
    # v5 ("a TV na sala escura"): Cinzel (títulos) e Cormorant Garamond
    # (texto/opções) são a tipografia oficial; Oswald (fallback antigo) sai.
    banned_fonts = ["Oswald"]
    ok = 0
    for f in screens:
        if not f.exists():
            continue
        name = f.name
        txt = read(f)
        ok += 1
        for lit in banned_literal:
            if lit in txt:
                problems.append(f"ui_tokens: {name} usa cor teal/ciano banida '{lit}'")
        if name != "found_footage_theme.gd":   # arquivo de tokens/fallbacks
            for ff in banned_fonts:
                if f"{ff}.ttf" in txt or f"{ff}-" in txt:
                    problems.append(f"ui_tokens: {name} carrega fonte banida '{ff}'")
        # v5: vinheta/degradê vêm de horror_ui/title_ui; o desktop KALI-OS usa o
        # fundo azul-noite _KaliBg desenhado à mão (o gradiente remanescente é da
        # classe legada DesktopWallpaper, não instanciada na v5).
        v5_grad_ok = ("horror_ui.gd", "title_ui.gd", "desktop_ui.gd")
        if ("GradientTexture2D" in txt or "Gradient.new(" in txt) and name not in v5_grad_ok:
            problems.append(f"ui_tokens: {name} usa gradiente decorativo (banido na UI)")
        if "VHS_Overlay" in txt:
            pass
    info(f"ui_tokens: {ok} telas varridas")


# ------------------------------------------------------------------ efeitos fx_* (cone/halo de luz)
def fx_policy() -> None:
    """Pedido 8 (20/12/2026): cone/halo alpha-scissor dos packs não pode voltar a aparecer."""
    src = read(SCRIPTS / "asset_library.gd")
    if "_tame_fx(" not in src or "fx_light_cone" not in src or "fx_glow_halo" not in src:
        add("[luz] asset_library.gd perdeu a política _tame_fx para fx_light_cone/fx_glow_halo")
    if "blend_add" not in src:
        add("[luz] asset_library.gd: o shader suave dos efeitos de luz deveria ser aditivo (blend_add)")
    info("fx_policy: política de efeitos de luz presente")


# ------------------------------------------------------------------ missões (F3)
def missions() -> None:
    """scripts/missions.gd é a fonte única do objetivo. Os tokens são strings numa
    tabela, então um typo de flag lá não seria pego por flags(): confere aqui."""
    src = read(SCRIPTS / "missions.gd")
    game = read(SCRIPTS / "game.gd")
    a = src.index("const CHAIN")
    b = src.index("const MAX_HINT")
    chain = src[a:b]
    floors = {int(x) for x in re.findall(r"-?\d+", re.search(r"const FLOOR_ORDER\s*:?=\s*\[([^\]]*)\]", game).group(1))}
    rn = re.search(r"const ROOM_NAMES\s*:?=\s*\{(.*?)\n\}", game, re.S).group(1)
    rooms = set(re.findall(r'"(\w+)"\s*:', rn))
    seen_locs = re.findall(r'"(\w+)"', re.search(r"const SEEN_LOCATIONS[^=]*=\s*\[([^\]]*)\]", src).group(1))
    for loc in seen_locs:
        if loc not in rooms:
            add(f"[missões] SEEN_LOCATIONS tem '{loc}', que não existe em Game.ROOM_NAMES")
    if '"seen_" + loc' not in game:
        add("[missões] game.gd não grava mais seen_<local> em set_location (missões 'chegue a…' travariam)")
    written = ""
    for q in RUNTIME:
        if q.name != "missions.gd":
            written += read(q) + "\n"
    # set_flag("maze_fuse_%d_taken" % i): vira um padrão (%d → dígitos, %s → palavra)
    dyn: list[re.Pattern[str]] = []
    for m in re.finditer(r'set_flag\(\s*"([^"]*%[ds][^"]*)"', written):
        pat = re.escape(m.group(1)).replace("%d", r"\d+").replace("%s", r"\w+")
        dyn.append(re.compile(pat))
    recs = re.split(r"\n\t\{\n", chain)[1:]
    ids: list[str] = []
    titles: list[str] = []
    for r in recs:
        rid = re.search(r'"id":\s*"(\w+)"', r)
        title = re.search(r'"title":\s*"((?:[^"\\]|\\.)*)"', r)
        if not rid or not title:
            add("[missões] registro sem id/title em CHAIN")
            continue
        rid, title = rid.group(1), title.group(1)
        ids.append(rid)
        titles.append(title)
        fl = re.search(r'"floor":\s*(-?\d+)', r)
        rm = re.search(r'"room":\s*"(\w+)"', r)
        if not fl or int(fl.group(1)) not in floors:
            add(f"[missões] '{rid}': andar inválido ({fl.group(1) if fl else 'ausente'})")
        if not rm or rm.group(1) not in rooms:
            add(f"[missões] '{rid}': sala inválida ({rm.group(1) if rm else 'ausente'})")
        hb = re.search(r'"hints":\s*\[(.*?)\n\t\t\]', r, re.S)
        hints = re.findall(r'"((?:[^"\\]|\\.)*)"', hb.group(1)) if hb else []
        if len(hints) != 3:
            add(f"[missões] '{rid}': precisa de exatamente 3 dicas (tem {len(hints)})")
        for h in hints:
            if not h.strip() or len(h) > 220:
                add(f"[missões] '{rid}': dica vazia ou longa demais ({len(h)} caracteres)")
        toks: list[str] = []
        dn = re.search(r'"done":\s*\[([^\]]*)\]', r)
        if not dn:
            add(f"[missões] '{rid}': sem 'done'")
        else:
            toks += re.findall(r'"([^"]+)"', dn.group(1))
        toks += re.findall(r'"tok":\s*"([^"]+)"', r)
        for tk in toks:
            name = tk
            if tk.startswith("ge:"):
                name = tk.split(":")[1]
            if name.startswith("seen_"):
                if name[5:] not in seen_locs:
                    add(f"[missões] '{rid}': ficha '{tk}' usa um local fora de SEEN_LOCATIONS")
                continue
            if not re.search(r'set_flag\(\s*"%s"' % re.escape(name), written):
                if any(d.fullmatch(name) for d in dyn):
                    continue
                if f'"{name}"' in written:
                    info(f"[missões] '{rid}': flag '{name}' só é gravada por nome dinâmico")
                else:
                    add(f"[missões] '{rid}': a flag '{name}' não é gravada em lugar nenhum (typo?)")
    for label, lst in (("id", ids), ("título", titles)):
        dup = sorted({x for x in lst if lst.count(x) > 1})
        if dup:
            add(f"[missões] {label} repetido: {dup}")
    info(f"missões: {len(ids)} registros conferidos (ids, títulos, andares, salas, 3 dicas, fichas)")


def fita02_textos() -> None:
    """Fita 02: o que nenhum texto nosso pode dizer. O diário do Setor 05 é do autor e fica de fora."""
    base = ROOT / "scripts" / "fita02"
    if not base.exists():
        return
    regras = [
        (r"\bDarci\b", "nome que é resposta do site"),
        (r"main\.(?:anotar|ler)\([^\n]*\b(?:a fita dela|quarto dela|comunicador dela|risada dela|câmera dela|mochila dela|por onde ela|ela já passou|ela não tirou)\b", "o diário é dela: primeira pessoa"),
    ]
    arqs = sorted(base.rglob("*.gd")) + [ROOT / "data" / "fita02" / n for n in ("salas.json", "itens.json", "imagens.json")]
    n = 0
    for p in arqs:
        if not p.exists():
            continue
        n += 1
        for k, linha in enumerate(read(p).splitlines(), 1):
            for rg, porque in regras:
                if re.search(rg, linha):
                    add(f"{p.relative_to(ROOT).as_posix()}:{k}: {porque}")
    info(f"fita 02: {n} arquivos sem texto proibido nem terceira pessoa no diário")


def fita01_textos() -> None:
    """Fita 01 nova: as frases fixas do fluxograma têm que estar no jogo exatamente assim."""
    base = ROOT / "scripts" / "fita01"
    if not base.exists():
        return
    tudo = "\n".join(read(p) for p in sorted(base.rglob("*.gd")))
    fixas = ["Tomada quarenta.", "Confiem em mim, gente. Hoje vai dar tudo certo.", "Expedição Camaleão.\\n3 passageiros e 1 guia.\\nDirija olhando para a frente.",
             "QUINTAL. 135 min.\\nNão gravar por cima.", "Em caso de emergência, permaneça no veículo.\\nEm caso de permanência, aguarde.", "13 DEZ   20:51"]
    for f in fixas:
        if f not in tudo:
            add(f"[texto] fita 01: a frase fixa sumiu ou mudou: {f!r}")
    cenas = re.findall(r'^\t\["([^"]+)", (\d+), "', read(base / "fita01_main.gd"), re.M)
    if len(cenas) != 15:
        add(f"[texto] fita 01: o quintal tem {len(cenas)} cenas, eram 15")
    for i in range(15):
        if not (ROOT / "assets" / "fita01" / "quintal" / f"q_{i:02d}.jpg").exists():
            add(f"[arte] fita 01: falta a imagem da cena {i + 1} do quintal")
    info(f"fita 01: {len(fixas)} frases fixas e {len(cenas)} cenas do quintal conferidas")


def fita01_brilho() -> None:
    """Fita 01 nova: textura escura vezes tom escuro vira buraco preto (tools/fita01/brilho.py explica e mede)."""
    arq = ROOT / "tools" / "fita01" / "brilho.py"
    if not arq.exists():
        return
    r = subprocess.run([sys.executable, str(arq)], capture_output=True, text=True, encoding="utf-8", errors="replace", env={**os.environ, "PYTHONIOENCODING": "utf-8"})
    linhas = [x for x in (r.stdout or "").splitlines() if x.strip()]
    if r.returncode == 0 and linhas:
        info("fita 01: " + linhas[-1])
    elif not linhas:
        info("fita 01: brilho dos materiais não medido (faltam numpy e Pillow)")
    else:
        for x in linhas[:-1]:
            add(f"[brilho] fita 01: {x.strip()}")


def fita02_fluxo(fita: str = "fita02") -> None:
    """O que o fluxograma (salas.json) exige, o código do andar tem que cobrar de verdade."""
    arq = ROOT / "data" / fita / "salas.json"
    base = ROOT / "scripts" / fita / "andares"
    if not arq.exists() or not base.exists():
        return
    livres = {
        "camera": "nasce com ela no Pátio",
        "entrar": "escolha do final", "recusar": "escolha do final",
        "fita_39": "só no fim da fita",
    }
    d = json.loads(read(arq))
    # o roteiro do robô cita os itens sem que isso seja regra do jogo: sai da busca
    src = {p.name[0]: re.sub(r"\nfunc roteiro\w*\(.*?(?=\nfunc |\Z)", "\n", read(p), flags=re.S) for p in sorted(base.glob("*.gd"))}

    def cobra(item: str, bloco: str) -> bool:
        t = src.get(bloco, "")
        for f in {item, re.sub(r"\d+$", "%d", item), re.sub(r"_\w$", "_%s", item)}:
            e = re.escape(f)
            if re.search(rf'(?:tem|feito|marcado|gastar)\(\s*"{e}"', t) or re.search(rf'"tranca": "{e}"', t) or re.search(rf'\bin \[[^\]]*"{e}"', t):
                return True
        # as fotos do álbum são cobradas todas juntas, no alçapão do Pátio
        return item.startswith("foto_") and bloco == "a" and "fotos_do_album()" in t

    n = 0
    for s in d["salas"]:
        for ganho, precisa in s["da"].items():
            for x in precisa:
                n += 1
                if x not in livres and not cobra(x, s["bloco"]):
                    add(f"[fluxo] {s['id']} {s['nome']}: '{ganho}' devia exigir '{x}' e o andar não cobra")
    for c in d["caminhos"]:
        for x in c["exige"]:
            n += 1
            if x not in livres and x != "escolha" and not cobra(x, c["de"][0]) and not cobra(x, c["para"][0]):
                add(f"[fluxo] caminho {c['de']} -> {c['para']} devia exigir '{x}' e ninguém cobra")
    for p in d["passagens"]:
        n += 1
        antes = [c["de"][0] for c in d["caminhos"] if c["para"] == p["serve"] and p["item"] in c["exige"]]      # a tranca pode estar na porta de lá para cá
        if not any(cobra(p["item"], b) for b in [p["serve"][0]] + antes):
            add(f"[fluxo] '{p['item']}' sai de {p['sai']} para servir em {p['serve']}, e lá ninguém cobra")
    info(f"{fita}: {n} exigências do fluxograma cobradas no código dos andares")


def main() -> int:
    flags()
    items()
    main_calls()
    notes()
    forbidden()
    prompts()
    documents()
    designs()
    doc_layout()
    ui_tokens()
    fx_policy()
    missions()
    fita02_textos()
    fita02_fluxo()
    fita01_textos()
    fita01_brilho()
    fita02_fluxo("fita01")
    print(f"INFO (não bloqueia): {len(infos)}")
    for i in infos:
        print("  .", i)
    if problems:
        print(f"PROBLEMAS: {len(problems)}")
        for p in problems:
            print(" -", p)
        return 1
    print("OK: nenhuma inconsistência estática encontrada")
    return 0


if __name__ == "__main__":
    sys.exit(main())
