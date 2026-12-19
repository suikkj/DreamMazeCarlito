#!/usr/bin/env python3.12
"""Verificação mínima do EO-01: morse falso -> binário -> 7-034.

Não verifica o vídeo, o tablet, o elevador ou a jogabilidade.
"""

BITS = "0111 0000 0011 0100"


def main() -> None:
    groups = BITS.split()
    assert groups == ["0111", "0000", "0011", "0100"]
    assert all(len(g) == 4 and set(g) <= {"0", "1"} for g in groups)
    values = [int(g, 2) for g in groups]
    floor = values[0]
    code = "".join(str(v) for v in values[1:])
    assert (floor, code) == (7, "034")
    print("bits   :", BITS)
    print("nibbles:", values)
    print("andar  :", floor)
    print("cadeado:", code)
    print("EO-01 BINARY CHECK PASSED")


if __name__ == "__main__":
    main()
