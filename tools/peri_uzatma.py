#!/usr/bin/env python3
"""Peri Bacaları'na üç kesit ekler (bir kez çalışır): Perilerin Dansı'ndan
sonra, Uçhisar'ın gölge taşından (399) önce.

1. Güvercin Tünekleri: iki yol. Aşağıda devriye gezen Kandilci (`G`) ve
   gölgeler (`I`); yukarıda peri bacaları arasındaki tahtalarda (`=`)
   tüneklerdeki güvercinler (`k`) koşanı ele verir, parmak ucunda geçilir.
2. Albastı'nın Bağı: kızıl gölge Albastı ışığa gelir (bölüm tanımında
   albastis); kavanozu ört, demir nalların (irons) çevresine sığın.
3. Zelve Yarığı: derin yarıklar, çıkıntılardan sarkan iplerle (`S`)
   sallanarak geçilir.

Sonraki sütunlar kaydırılır: harita ve bölüm tanımındaki gölge taşı ile
gölge köprüsü. Bölüm tanımına nallar ve Albastılar eklenir; bölge adları
ve fısıltılar ayrıca.
Kullanım: python3 tools/peri_uzatma.py
"""
import pathlib
import re

AT = 392
N = 230
ROWS = 30
FLOOR = 26  # ilk katı satır; yürünen satır 25

IRONS = [(95, 25), (108, 25), (121, 25), (134, 25), (147, 25)]
ALBASTIS = [(115, 19), (140, 17)]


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

    def chasm(c0, c1):
        fill(c0, FLOOR, c1, ROWS - 1, ".")
        fill(c0, ROWS - 1, c1, ROWS - 1, "^")

    # ---------------------------------------------- 1 · Güvercin Tünekleri
    put(1, 25, "K"); put(2, 25, "p"); put(4, 25, "("); put(6, 25, "F")
    # Alt yol: Kandilci ve gölgeler.
    put(30, 25, "I"); put(31, 25, "I")
    put(40, 25, "G")
    put(50, 25, "I"); put(51, 25, "I")
    # Üst yol: kayalardan sarkan sarmaşıkla çıkılan tahtalar, tüneklerde
    # güvercinler. Alt yol açık kalır.
    fill(17, 14, 17, 25, "|")
    fill(18, 15, 60, 15, "=")
    fill(61, 14, 61, 25, "|")
    for c in (28, 42, 54):
        put(c, 12, "#")
        put(c, 11, "k")
    put(36, 14, "F")
    put(70, 25, "B")

    # ---------------------------------------------- 2 · Albastı'nın Bağı
    put(82, 25, "K"); put(83, 25, "p"); put(85, 25, ")"); put(87, 25, "F")
    for c in (101, 114, 127, 140):
        fill(c, 23, c, 25, "|")      # bağ kütükleri (sarmaşık)
    put(152, 25, "B")

    # ---------------------------------------------- 3 · Zelve Yarığı
    put(162, 25, "K"); put(163, 25, "p"); put(165, 25, "["); put(167, 25, "F")
    for a, b, ropes in [(170, 177, [173]), (185, 193, [189]),
                        (201, 211, [204, 208])]:
        chasm(a, b)
        fill(a, 11, b, 12)
        for c in ropes:
            fill(c, 13, c, 24, "S")
    put(181, 25, "F"); put(197, 25, "B")
    put(220, 25, "F")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapPeri ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 458, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if r >= FLOOR else "."), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    lv = pathlib.Path("lib/game/levels.dart")
    t = lv.read_text()
    for old, new_ in [
        ("shadowStones: [(399, 25)],", f"shadowStones: [({399 + N}, 25)],"),
        ("shadowBridges: [(401, 409, 26)],", f"shadowBridges: [({401 + N}, {409 + N}, 26)],"),
        ("irons: [(207, 25), (222, 25), (237, 25), (252, 25), (262, 25)],",
         "irons: [(207, 25), (222, 25), (237, 25), (252, 25), (262, 25), "
         + ", ".join(f"({AT + c}, {r})" for c, r in IRONS) + "],"),
        ("albastis: [(231, 19), (247, 17)],",
         "albastis: [(231, 19), (247, 17), "
         + ", ".join(f"({AT + c}, {r})" for c, r in ALBASTIS) + "],"),
    ]:
        assert t.count(old) == 1, old
        t = t.replace(old, new_)
    lv.write_text(t)

    for r in range(8, ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
