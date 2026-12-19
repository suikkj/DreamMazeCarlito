#!/usr/bin/env python3.12
"""Verificação mínima do v7: binário do EO-01, andar 11 e Vigenère do EO-06."""

def vigenere_decrypt(cipher: str, key: str) -> str:
    out = []
    for i, ch in enumerate(cipher):
        out.append(chr((ord(ch) - 65 - (ord(key[i % len(key)]) - 65)) % 26 + 65))
    return "".join(out)


def main() -> None:
    bits = "0111 0000 0011 0100".split()
    values = [int(g, 2) for g in bits]
    assert values == [7, 0, 3, 4]
    assert "".join(str(v) for v in values[1:]) == "034"

    assert int("1011", 2) == 11
    roman = {"I": 1, "V": 5, "X": 10}
    value = 0
    for i, ch in enumerate("XI"):
        n = roman[ch]
        nxt = roman["XI"[i + 1]] if i + 1 < len("XI") else 0
        value += -n if n < nxt else n
    assert value == 11

    key = "TAMN"
    cipher = "TRCHBVUFMA"
    assert vigenere_decrypt(cipher, key) == "ARQUIVISTA"

    print("EO-01: 7-034 OK")
    print("EO-03: XI/1011 -> 11 OK")
    print("EO-06: TRCHBVUFMA / TAMN -> ARQUIVISTA OK")
    print("V7 CHECKS PASSED")


if __name__ == "__main__":
    main()
