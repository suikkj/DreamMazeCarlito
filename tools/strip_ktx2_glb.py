#!/usr/bin/env python3
"""Remove KTX2/Basis textures de um GLB mantendo geometria e materiais básicos.

Godot 4.7 não importa KHR_texture_basisu em GLB (os assets da tevy usam KTX2).
O jogo aplica materiais PBR próprios nas malhas, então aqui removemos apenas as
referências de imagem/textura e deixamos os fatores de material.
"""
from __future__ import annotations

import json
import struct
import sys
from pathlib import Path


def strip(path: Path, out: Path) -> None:
    raw = path.read_bytes()
    magic, version, _length = struct.unpack_from("<III", raw, 0)
    if magic != 0x46546C67:
        raise SystemExit(f"não é GLB: {path}")
    offset = 12
    chunks: list[tuple[int, bytes]] = []
    while offset < len(raw):
        clen, ctype = struct.unpack_from("<II", raw, offset)
        data = raw[offset + 8 : offset + 8 + clen]
        chunks.append((ctype, data))
        offset += 8 + clen
    if not chunks or chunks[0][0] != 0x4E4F534A:
        raise SystemExit("primeiro chunk não é JSON")
    j = json.loads(chunks[0][1].decode("utf-8").rstrip("\0 "))

    j.pop("images", None)
    j.pop("textures", None)
    j.pop("samplers", None)
    for mat in j.get("materials", []):
        pbr = mat.setdefault("pbrMetallicRoughness", {})
        for key in ("baseColorTexture", "metallicRoughnessTexture"):
            pbr.pop(key, None)
        for key in ("normalTexture", "occlusionTexture", "emissiveTexture"):
            mat.pop(key, None)
        pbr.setdefault("baseColorFactor", [0.52, 0.55, 0.50, 1.0])
        pbr.setdefault("metallicFactor", 0.55)
        pbr.setdefault("roughnessFactor", 0.55)

    used = [e for e in j.get("extensionsUsed", []) if e != "KHR_texture_basisu"]
    required = [e for e in j.get("extensionsRequired", []) if e != "KHR_texture_basisu"]
    if used:
        j["extensionsUsed"] = used
    else:
        j.pop("extensionsUsed", None)
    if required:
        j["extensionsRequired"] = required
    else:
        j.pop("extensionsRequired", None)

    json_bytes = json.dumps(j, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    json_bytes += b" " * ((4 - len(json_bytes) % 4) % 4)
    new_chunks: list[tuple[int, bytes]] = [(0x4E4F534A, json_bytes)]
    for ctype, data in chunks[1:]:
        pad = b"\0" * ((4 - len(data) % 4) % 4)
        new_chunks.append((ctype, data + pad))
    total = 12 + sum(8 + len(d) for _, d in new_chunks)
    output = bytearray(struct.pack("<III", magic, version, total))
    for ctype, data in new_chunks:
        output += struct.pack("<II", len(data), ctype) + data
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(output)
    print(f"{path.name} -> {out.name} ({len(output)//1024} KB)")


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("uso: strip_ktx2_glb.py <entrada.glb> <saida.glb>")
    strip(Path(sys.argv[1]), Path(sys.argv[2]))
