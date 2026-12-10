#!/usr/bin/env python3
"""Gökyolu'na üç kesit ekler (bir kez çalışır): Güneşin Kapısı'nın son
Umay ağacından (462) sonra, çıkış adasının içine.

1. Sağanak Adaları: yağmur alanında (`<` sol üst, `>` sağ alt) kanatlar
   ıslanır, süzülünmez; gidip gelen (`R`) ve yükselip inen (`V`) adalar
   arasında zıplanarak geçilir.
2. Fener Balonları: Kandilcilerin gök fenerleri (`N`) adaların üstünde
   süzülür, ışığında kalanı yakalatır; adaların saçağının altında
   saklanılır.
3. Yükselen Akımlar: rüzgâr akımlarıyla (`r`) yükselip çöken bulutlardan
   (`O`) geçerek adadan adaya süzülüş.

Sonraki sütunlar kaydırılır: harita (yalnız çıkış). Bölge adları ve
fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/gokyolu_uzatma.py
"""
import pathlib
import re

AT = 464
N = 240
ROWS = 22


def build() -> list[list[str]]:
    g = [["."] * N for _ in range(ROWS)]

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    def island(c0, c1, top=8, bottom=11):
        fill(c0, top, c1, bottom)

    # ---------------------------------------------- 1 · Sağanak Adaları
    island(0, 6)
    put(2, 7, "p"); put(4, 7, ")")
    put(8, 0, "<"); put(60, 21, ">")
    island(10, 12, 8, 9)
    put(15, 8, "R")
    island(24, 26, 8, 9)
    put(29, 11, "V")
    island(32, 34, 6, 7)
    put(33, 5, "F")
    put(37, 6, "R")
    island(45, 47, 8, 9)
    put(50, 8, "R")
    island(58, 66)
    put(62, 7, "B")

    # ---------------------------------------------- 2 · Fener Balonları
    island(76, 84)
    put(78, 7, "K"); put(79, 7, "p"); put(81, 7, "[")
    # Adalar ve saçakları (saçağın altı fenerin gölgesi).
    # Saçaklar kısa (üç kare): ada çoğunlukla açıkta, fener geçerken
    # saçağın altına sığınılır.
    for c0, c1, roof in [(89, 96, (92, 94)), (101, 107, (103, 105)),
                         (112, 119, (115, 117)), (124, 131, (126, 128)),
                         (136, 143, (139, 141))]:
        island(c0, c1)
        fill(roof[0], 4, roof[1], 4)
    put(98, 1, "N"); put(122, 1, "N"); put(140, 1, "N")
    put(116, 7, "F")
    island(148, 158)
    put(152, 7, "B")

    # ---------------------------------------------- 3 · Yükselen Akımlar
    island(162, 172)
    put(164, 7, "K"); put(165, 7, "p"); put(167, 7, "]")
    fill(175, 3, 176, 21, "r")
    island(179, 185, 3, 4)
    put(182, 2, "F")
    for c in range(188, 197, 2):
        put(c, 5, "O")
    fill(199, 5, 200, 21, "r")
    island(203, 211)
    put(207, 7, "F")
    for c in range(214, 223, 2):
        put(c, 9, "O")
    island(226, N - 1)
    put(232, 7, "B")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapGokyolu ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 470, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if 8 <= r <= 11 else "."), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)
    for r in range(ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
