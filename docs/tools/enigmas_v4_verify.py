#!/usr/bin/env python3.12
"""Verificação determinística dos seis enigmas originais (EO-01..EO-06).

Não usa rede, não abre o jogo e não altera arquivos. Só recalcula os valores
que o documento ENIGMAS-CRUZADOS-v4.md afirma.
"""
from __future__ import annotations
import hashlib
import itertools


def check_nihilist() -> tuple[list[int], str]:
    key = "KALI"
    alphabet = "ABCDEFGHIKLMNOPQRSTUVWXYZ"  # sem J
    seen: list[str] = []
    for c in key + alphabet:
        if c not in seen:
            seen.append(c)
    square = [seen[i * 5:(i + 1) * 5] for i in range(5)]
    coord = {c: (r + 1, col + 1) for r, row in enumerate(square) for col, c in enumerate(row)}
    plain = "OELEESCUTA"
    kk = (key * ((len(plain) + len(key) - 1) // len(key)))[:len(plain)]
    nums = []
    for a, b in zip(plain, kk):
        ar, ac = coord[a]
        br, bc = coord[b]
        nums.append((ar + br) * 10 + (ac + bc))
    out = []
    for n, k in zip(nums, kk):
        r, c = divmod(n, 10)
        br, bc = coord[k]
        out.append(square[r - br - 1][c - bc - 1])
    assert "".join(out) == plain
    return nums, plain


def check_xor() -> tuple[str, str, str]:
    plain = "OELENAOPISCA"
    key_text = "C13FITA"
    key = key_text.encode()
    data = plain.encode()
    enc = bytes(c ^ k for c, k in zip(data, key * ((len(data) + len(key) - 1) // len(key))))
    dec = bytes(c ^ k for c, k in zip(enc, key * ((len(data) + len(key) - 1) // len(key)))).decode()
    assert dec == plain
    return key_text, enc.hex(), plain


def hamming_encode(n: int) -> list[int]:
    d1, d2, d3, d4 = (n >> 3) & 1, (n >> 2) & 1, (n >> 1) & 1, n & 1
    p1 = d1 ^ d2 ^ d4
    p2 = d1 ^ d3 ^ d4
    p4 = d2 ^ d3 ^ d4
    return [p1, p2, d1, p4, d2, d3, d4]


def hamming_syndrome(bits: list[int]) -> int:
    p1, p2, d1, p4, d2, d3, d4 = bits
    s1 = p1 ^ d1 ^ d2 ^ d4
    s2 = p2 ^ d1 ^ d3 ^ d4
    s4 = p4 ^ d2 ^ d3 ^ d4
    return s1 + 2 * s2 + 4 * s4


def hamming_decode_block(bits: list[int]) -> tuple[int, int]:
    b = bits[:]
    s = hamming_syndrome(b)
    if s:
        b[s - 1] ^= 1
    p1, p2, d1, p4, d2, d3, d4 = b
    return (d1 << 3) | (d2 << 2) | (d3 << 1) | d4, s


def check_hamming() -> tuple[str, str, list[int]]:
    msg = "DORME"
    bits: list[int] = []
    for ch in msg:
        n = ord(ch)
        for nib in (n >> 4, n & 15):
            bits += hamming_encode(nib)
    corr = bits[:]
    for block, pos in [(0, 3), (1, 5), (2, 7)]:
        corr[block * 7 + pos - 1] ^= 1
    nibbles = []
    syndromes = []
    for i in range(0, len(corr), 7):
        n, s = hamming_decode_block(corr[i:i + 7])
        nibbles.append(n)
        syndromes.append(s)
    decoded = "".join(chr((nibbles[i] << 4) | nibbles[i + 1]) for i in range(0, len(nibbles), 2))
    assert decoded == msg
    assert syndromes[:3] == [3, 5, 7]
    return "".join(map(str, corr)), decoded, syndromes


def graph_paths(edges: set[tuple[str, str]]) -> list[str]:
    nodes = "COR BER ENF ARQ CAP ACH MAQ QRT".split()
    out = []
    for perm in itertools.permutations(nodes[1:]):
        seq = ("COR",) + perm
        if seq[-1] != "QRT":
            continue
        if all(tuple(sorted((seq[i], seq[i + 1]))) in edges for i in range(len(nodes) - 1)):
            out.append("-".join(seq))
    return out


def check_graph() -> tuple[list[str], list[str], str]:
    base = {tuple(sorted(e)) for e in [
        ("ARQ", "ENF"), ("ARQ", "CAP"), ("COR", "BER"), ("COR", "CAP"),
        ("ENF", "BER"), ("ACH", "MAQ"), ("MAQ", "QRT"), ("BER", "CAP"),
    ]}
    # O site mostra três pontes candidatas; o jogo sela ACH–ARQ e ACH–BER.
    site = base | {tuple(sorted(("ACH", "ARQ"))), tuple(sorted(("ACH", "BER")))}
    game = base | {tuple(sorted(("ACH", "CAP")))}
    site_paths = graph_paths(site)
    game_paths = graph_paths(game)
    assert len(site_paths) == 2
    assert game_paths == ["COR-BER-ENF-ARQ-CAP-ACH-MAQ-QRT"]
    return sorted(site), sorted(game), game_paths[0]


def check_file() -> tuple[str, str]:
    plain = "AFITANAOACABA"
    key = b"1313"
    data = plain.encode()
    enc = bytes(c ^ k for c, k in zip(data, key * ((len(data) + len(key) - 1) // len(key))))
    dec = bytes(c ^ k for c, k in zip(enc, key * ((len(data) + len(key) - 1) // len(key)))).decode()
    assert dec == plain
    return enc.hex(), plain


def check_phase() -> int:
    """Cancela o ruído comum e recupera a voz, sem gravar áudio."""
    noise = [3, -2, 5, 0, -1, 4, 2, -3]
    voice = [1, 2, 1, 0, 3, 1, 2, 1]
    left = [n + v for n, v in zip(noise, voice)]
    right = [n - v for n, v in zip(noise, voice)]
    recovered = [(l - r) // 2 for l, r in zip(left, right)]
    assert recovered == voice
    return len(recovered)


def main() -> None:
    nums, nih = check_nihilist()
    xor_key, xor_hex, xor_plain = check_xor()
    ham_bits, ham_plain, syndromes = check_hamming()
    site_edges, full_edges, path = check_graph()
    file_hex, file_plain = check_file()
    phase_samples = check_phase()

    print("EO-01 NIHILIST")
    print(" ciphertext :", " ".join(map(str, nums)))
    print(" plaintext  :", nih)
    print("EO-02 GRAPH")
    print(" site edges :", " ".join("".join(e) for e in site_edges))
    print(" game edges :", " ".join("".join(e) for e in full_edges))
    print(" unique path:", path)
    print("EO-03 XOR")
    print(" key        :", xor_key)
    print(" hex        :", xor_hex)
    print(" plaintext  :", xor_plain)
    print("EO-04 HAMMING")
    print(" corrupted  :", ham_bits)
    print(" syndromes  :", syndromes)
    print(" plaintext  :", ham_plain)
    print("EO-05 FILE")
    print(" payload    :", file_hex)
    print(" plaintext  :", file_plain)
    print("EO-06 PHASE")
    print(" samples    :", phase_samples)
    print(" cancellation: OK")
    print("ALL CHECKS PASSED")


if __name__ == "__main__":
    main()
