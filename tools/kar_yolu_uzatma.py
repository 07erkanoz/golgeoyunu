#!/usr/bin/env python3
"""Kar Yolu'na üç kesit ekler (bir kez çalışır): gölge kapısından (332) ve
Umay ağacından (338) sonra, Ejder'in Eteği'nden önce.

1. Donmuş Çağlayan: kaygan buz basamaklar (`-`) ve zincirle (`|`)
   çağlayanın tepesine; uçurumun üstünde ince buz köprü (`/`), durmadan
   koşulur.
2. Kervan Köprüsü: derin boğazın üstünde çürük tahtalardan köprü (`u`),
   arada dinlenme direkleri. Sâye'yi taşır, Kandilciyi taşımaz: karşı
   yakada nöbet tutan Kandilci ateşböceğine yönelip tahtaya basınca
   köprünün ucu çöker, Kandilci düşer; kalan boşluk süzülerek aşılır.
3. Kale Kapısı: Kandilci kapıyı açan kolun önünde nöbette; ateşböceği
   sal, ışığa dalınca kola koş.

Sonraki sütunlar kaydırılır: harita. Bölge adları ve fısıltılar
levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/kar_yolu_uzatma.py
"""
import pathlib
import re

AT = 341
N = 220
ROWS = 26
FLOOR = 20  # ilk katı satır; yürünen satır 19


def build() -> list[list[str]]:
    g = [["."] * N for _ in range(ROWS)]
    for r in range(FLOOR, ROWS):
        for c in range(N):
            g[r][c] = "#"

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    def chasm(c0, c1, top=FLOOR):
        fill(c0, top, c1, ROWS - 1, ".")
        fill(c0, ROWS - 1, c1, ROWS - 1, "^")

    # ---------------------------------------------- 1 · Donmuş Çağlayan
    put(3, 19, "p"); put(5, 19, "9"); put(7, 19, "B")
    # Kaygan buz basamaklar ve yerden çıkan zincir.
    fill(10, 18, 13, 18, "-")
    fill(15, 16, 18, 16, "-")
    fill(20, 14, 23, 14, "-")
    fill(25, 8, 25, 19, "|")
    fill(26, 9, 40, 19)
    put(30, 8, "F")
    # Uçurumun üstünde ince buz köprü.
    chasm(41, 52, top=9)
    fill(41, 9, 52, 9, "/")
    fill(53, 9, 58, 19)
    # İniş.
    fill(59, 12, 61, 19)
    fill(62, 15, 64, 19)
    put(66, 19, "F")

    # ---------------------------------------------- 2 · Kervan Köprüsü
    put(72, 19, "K"); put(73, 19, "p"); put(75, 19, "("); put(77, 19, "F")
    put(78, 19, "F")
    chasm(82, 126)
    # Çürük tahtalar, aralarında dinlenme direkleri (iki kare, dibe dek).
    for c0, c1 in [(82, 89), (92, 99), (102, 109), (112, 119)]:
        fill(c0, FLOOR, c1, FLOOR, "u")
    for c in (90, 100, 110, 120):
        fill(c, FLOOR, c + 1, ROWS - 1)
    # Son parça: Kandilci basınca çöker; kalan boşluk süzülerek aşılır.
    fill(122, FLOOR, 126, FLOOR, "u")
    put(132, 19, "G")
    put(140, 19, "B")

    # ---------------------------------------------- 3 · Kale Kapısı
    put(150, 19, "K"); put(151, 19, "p"); put(153, 19, ")"); put(155, 19, "F")
    put(156, 19, "F")
    put(168, 19, "I"); put(169, 19, "I")
    put(180, 19, "G")
    put(186, 19, "L")
    fill(194, 2, 194, 13)
    fill(194, 14, 194, 19, "H")
    put(204, 19, "F"); put(212, 19, "B")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapKarYolu ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 400, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if r >= FLOOR else "."), (r, rows[r][AT])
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
