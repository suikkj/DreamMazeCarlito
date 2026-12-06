#!/usr/bin/env python3.12
"""Verificação do v8: binário do EO-01, conta de datas do EO-03 e Vigenère do EO-06."""

def vigenere_decrypt(cipher: str, key: str) -> str:
    return "".join(
        chr((ord(ch) - 65 - (ord(key[i % len(key)]) - 65)) % 26 + 65)
        for i, ch in enumerate(cipher)
    )


def main() -> None:
    groups = "0111 0000 0011 0100".split()
    values = [int(g, 2) for g in groups]
    assert values == [7, 0, 3, 4]
    assert "".join(str(v) for v in values[1:]) == "034"

    assert 5874 - 5863 == 11
    assert vigenere_decrypt("TRCHBVUFMA", "TAMN") == "ARQUIVISTA"

    print("EO-01: 7-034 OK")
    print("EO-03: 5874 - 5863 = 11 OK")
    print("EO-06: TRCHBVUFMA / TAMN -> ARQUIVISTA OK")
    print("V8 CHECKS PASSED")


if __name__ == "__main__":
    main()
