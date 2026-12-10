#!/usr/bin/env python3
"""Kule'nin altına üç kesit ekler (bir kez çalışır). Bölüm aşağıdan yukarı
tırmanılır; yeni kesitler haritanın en altına, Kulenin Zindanı'nın da
altına eklenir: eski satırların sırası değişmez (testler ve bölüm
tanımı kaymaz). Sâye kulenin kuyusunda başlar, zindanın tabanındaki
zincirle (sütun 26) eski başlangıç odasına çıkar.

1. Kulenin Kuyusu: basamaklar ve zincir; yolda aralıklarla alev püskürten
   bacalar (`!`).
2. Taş Asansörler: yükselip inen kayalarla (`V`) kat kat çıkış; karga
   nöbette (`k`).
3. Nöbet Rafı: uzun tahtada devriye gezen Kandilci (`G`), gölgelerde
   (`~`) saklanılır; sonra zindana çıkan zincir.

Kullanım: python3 tools/kule_uzatma.py
"""
import pathlib
import re

W = 30
OLD_ROWS = 212
N = 60  # eklenen satır


def build() -> list[list[str]]:
    g = [["#", "#"] + ["."] * (W - 4) + ["#", "#"] for _ in range(N)]

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    fill(0, N - 2, W - 1, N - 1)  # dip

    # ---------------------------------------------- 1 · Kulenin Kuyusu
    put(4, 57, "P"); put(5, 57, "p"); put(7, 57, "("); put(9, 57, "F")
    fill(8, 56, 13, 56, "=")
    fill(15, 54, 20, 54, "=")
    # Umay ağaçları, Kule'deki öbür ağaçların sütunlarından (3, 7, 9, 12,
    # 19, 21, 23, 24) en az iki uzakta: rivayet doğru ağaçta anlatılsın.
    put(16, 53, "K")
    put(19, 53, "!")
    fill(22, 52, 26, 52, "=")
    put(24, 51, "B")
    # Zincir ve üstündeki iki bacalı raf.
    fill(27, 42, 27, 51, "|")
    fill(18, 43, 26, 43)
    put(24, 42, "!"); put(20, 42, "!")
    fill(11, 41, 16, 41, "=")
    put(13, 40, "F")

    # ---------------------------------------------- 2 · Taş Asansörler
    fill(3, 39, 9, 39, "=")
    put(4, 38, "p"); put(5, 38, "K"); put(7, 38, ")")
    put(11, 38, "V")
    fill(13, 35, 18, 35)
    put(16, 34, "k")
    put(20, 34, "V")
    fill(22, 31, 26, 31)
    put(24, 30, "F")
    put(17, 29, "V")
    fill(9, 26, 15, 26)
    put(12, 25, "B")
    # Zincirle nöbet rafına.
    fill(8, 17, 8, 25, "|")
    fill(2, 18, 7, 18)

    # ---------------------------------------------- 3 · Nöbet Rafı
    put(4, 17, "p"); put(6, 17, "[")
    fill(9, 16, 13, 16, "=")
    fill(9, 14, 25, 14, "=")
    put(11, 13, "~"); put(12, 13, "~")
    put(14, 13, "K")
    put(18, 13, "G")
    put(21, 13, "~"); put(22, 13, "~")
    # Zindana çıkan zincir (eski tabanı deler).
    fill(26, 0, 26, 13, "|")
    put(24, 6, "F")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapKule ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == OLD_ROWS and len(rows[0]) == W, (len(rows), len(rows[0]))
    rows = [list(r) for r in rows]
    # Eski başlangıç kalkar; zindanın tabanından zincir.
    assert rows[209][4] == "P"
    rows[209][4] = "."
    for r in (209, 210, 211):
        assert rows[r][26] in ".#", (r, rows[r][26])
        rows[r][26] = "|"
    new = ["".join(r) for r in rows] + ["".join(r) for r in build()]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)
    for i in range(205, len(new)):
        print(f"{i:3}", new[i])


if __name__ == "__main__":
    main()
