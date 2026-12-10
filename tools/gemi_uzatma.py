#!/usr/bin/env python3
"""Nuh'un Gemisi'ne üç kesit ekler (bir kez çalışır): güvertenin son Umay
ağacından (400) sonra, çıkıştan önce. Kurgu: tufan dinerken Nuh önce
kuzgunu, sonra güvercini salar.

1. Fıçı Güvertesi: fırtınada bağı kopan fıçılar yük kulelerinin arasında
   yalpayla gidip gelir (bölüm tanımında barrels); kulelerde beklenir,
   fıçı geçince koşulur.
2. Kuzgunun Nöbeti: kuzgunlar (`k`) güvertede tüner, koşanı görünce
   bağırıp Kandilciyi (`G`) çağırır; parmak ucunda, gölgelerde (`~`)
   geçilir.
3. Güvercinin Dalı: direğe zincirle (`|`) çıkılır, serende çöken tahta
   (`O`), tepedeki kol (`L`) güverteyi kapatan kapıyı (`H`) açar.

Sonraki sütunlar kaydırılır: harita (yalnız çıkış). Bölge adları,
fısıltılar ve fıçılar levels.dart'a eklenir.
Kullanım: python3 tools/gemi_uzatma.py
"""
import pathlib
import re

AT = 404
N = 200
ROWS = 30
FLOOR = 8  # güverte: ilk katı satır; yürünen satır 7

# Fıçı bölmeleri (göreli ilk sütun, son sütun, evre).
BARRELS = [(13, 24, 0.0), (28, 39, 1.6), (43, 54, 3.2)]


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

    # ---------------------------------------------- 1 · Fıçı Güvertesi
    put(3, 7, "p"); put(5, 7, "("); put(7, 7, "B")
    # Yük kuleleri (üç kare): fıçı geçerken üstünde beklenir.
    for c in (10, 25, 40, 55):
        fill(c, 5, c + 2, 7)
    put(26, 4, "F"); put(41, 4, "F")
    put(64, 7, "B")

    # ---------------------------------------------- 2 · Kuzgunun Nöbeti
    put(72, 7, "K"); put(73, 7, "p"); put(75, 7, ")")
    # Kuzgunlar güvertenin üstündeki tüneklerde: altından geçen ancak
    # koşarsa (sesle) ürkütür; parmak ucunda yürüyen geçer.
    for c in (88, 104, 120):
        put(c, 5, "#")
        put(c, 4, "k")
    for c in (95, 111):
        put(c, 7, "~"); put(c + 1, 7, "~")
    put(130, 7, "G")
    put(126, 7, "~"); put(127, 7, "~")
    put(136, 7, "F")

    # ---------------------------------------------- 3 · Güvercinin Dalı
    put(142, 7, "K"); put(143, 7, "p"); put(145, 7, "[")
    # Direk: zincir ve seren.
    fill(150, 1, 150, 7, "|")
    fill(151, 2, 157, 2, "=")
    put(158, 2, "O"); put(159, 2, "O")
    fill(160, 2, 167, 2, "=")
    put(153, 1, "F"); put(165, 1, "L")
    # Güverteyi kapatan kapı (kol açar).
    fill(180, 0, 180, 1)
    fill(180, 2, 180, 7, "H")
    put(186, 7, "F"); put(192, 7, "B")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapGemi ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 424, (len(rows), len(rows[0]))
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
    old = "      (308, 314, 26, 0.8),\n    ],"
    assert t.count(old) == 1
    more = "".join(f"      ({AT + c0}, {AT + c1}, {FLOOR}, {ph}),\n"
                   for c0, c1, ph in BARRELS)
    lv.write_text(t.replace(old, "      (308, 314, 26, 0.8),\n" + more + "    ],"))

    for r in range(0, 12):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 12])


if __name__ == "__main__":
    main()
