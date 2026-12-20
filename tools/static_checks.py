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

import re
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
    main_src = read(SCRIPTS / "asfitas_main.gd")
    funcs = set(re.findall(r'^func\s+([a-zA-Z_][a-zA-Z0-9_]*)\s*\(', main_src, re.M))
    vars_ = set(re.findall(r'^var\s+([a-zA-Z_][a-zA-Z0-9_]*)\b', main_src, re.M))
    for p in RUNTIME:
        if p.name == "asfitas_main.gd":
            continue
        src = read(p)
        rel = p.relative_to(ROOT).as_posix()
        for m in re.finditer(r'\bmain\.([a-zA-Z_][a-zA-Z0-9_]*)\s*\(', src):
            name = m.group(1)
            if name in ("get", "set", "call", "call_deferred", "has_method", "add_child", "queue_free"):
                continue
            if name not in funcs and name not in vars_:
                add(f"[call] {rel}: main.{name}() não existe em asfitas_main.gd")
        for m in re.finditer(r'\bmain\.([a-zA-Z_][a-zA-Z0-9_]*)\b(?!\s*\()', src):
            name = m.group(1)
            if name in ("get", "set", "call", "call_deferred", "has_method", "is_instance_valid", "name", "visible"):
                continue
            if name not in vars_ and name not in funcs:
                add(f"[call] {rel}: main.{name} não existe em asfitas_main.gd (var/func)")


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


def main() -> int:
    flags()
    items()
    main_calls()
    notes()
    forbidden()
    prompts()
    documents()
    designs()
    ui_tokens()
    fx_policy()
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
