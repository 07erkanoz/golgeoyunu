#!/usr/bin/env python3
"""Ağrı'ya üç kesit ekler (bir kez çalışır): Aziz Hakob Manastırı'nın
kapısından (318) ve Umay ağacından (321) sonra, Tufanın Eşiği'nden önce.

1. Buz Gölü: donmuş gölde sağlam buz adacıkları (`-`) ve ince buz (`/`):
   ince buzda durulursa çatlar, kırılır. Saçaktan buz sarkıtları (`i`)
   düşer: koşanın başına iner, sağlam adacıkta durup çatırtıyı dinleyen
   kurtulur, sonra koşar.
2. Kurtların Ovası: karşı yakadaki kurt (`b`) kokunu alıp ince buzlu
   gölün üstünden sana gelir; ağırdır, buzu kırıp düşer. Öbür kurttan yüksek
   kayalarda (kurt tırmanamaz) ve ateşböceğiyle korunulur.
3. Ayaz Ata'nın Sarayı: kaygan buz zemin (`-`), tavandan buz sarkıtları,
   hızlı geçince çalıp Kandilciyi çağıran çan (`c`), gölgeler (`~`).

Sonraki sütunlar kaydırılır: harita ve testlerdeki sabit konumlar.
Bölge adları ve fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/agri_uzatma.py
"""
import pathlib
import re

AT = 320
N = 240
ROWS = 26
FLOOR = 17  # ilk katı satır; yürünen satır 16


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

    def lake(c0, c1):
        """Donmuş göl: buzun altında soğuk su."""
        fill(c0, FLOOR, c1, 21, ".")
        fill(c0, 22, c1, ROWS - 1, "w")

    # ---------------------------------------------- 1 · Buz Gölü
    put(4, 16, "p"); put(6, 16, "8"); put(8, 16, "B")
    lake(10, 60)
    for c0, c1, ch in [(10, 12, "-"), (13, 17, "/"), (18, 20, "-"),
                       (21, 26, "/"), (27, 29, "-"), (30, 36, "/"),
                       (37, 39, "-"), (40, 47, "/"), (48, 50, "-"),
                       (51, 60, "/")]:
        fill(c0, FLOOR, c1, FLOOR, ch)
    # Saçak ve sarkıtlar: ince buzun başında düşer.
    fill(36, 8, 57, 9)
    put(41, 10, "i"); put(52, 10, "i")
    put(38, 16, "F")
    put(66, 16, "F"); put(72, 16, "B")

    # ---------------------------------------------- 2 · Kurtların Ovası
    put(80, 16, "K"); put(81, 16, "p"); put(83, 16, "9")
    put(98, 16, "F")
    # İnce buzlu göl; kurt karşı yakada: kokunu alıp sana gelirken buzu
    # kırar, düşer. Sen kıyıda bekle.
    lake(104, 110)
    fill(104, FLOOR, 110, FLOOR, "/")
    put(111, 16, "b")
    put(120, 16, "F")
    # Yüksek kayalar (kurt tırmanamaz) ve öbür kurt.
    fill(128, 14, 130, 16)
    put(140, 16, "b")
    fill(146, 14, 148, 16)
    fill(152, 13, 154, 16)
    put(153, 12, "F")
    put(158, 16, "B")

    # ---------------------------------------------- 3 · Ayaz Ata'nın Sarayı
    put(164, 16, "K"); put(165, 16, "p"); put(167, 16, "(")
    # Saray: buz tavan, kaygan buz zemin.
    fill(172, 0, 230, 10)
    fill(172, FLOOR, 230, FLOOR, "-")
    put(182, 15, "c")
    put(190, 11, "i"); put(200, 11, "i"); put(221, 11, "i")
    put(195, 16, "~"); put(196, 16, "~")
    put(206, 16, "G")
    put(214, 16, "~"); put(215, 16, "~")
    put(226, 16, "F")
    put(236, 16, "B")
    return g


def shift_numbers(path: str, pats: list[str]) -> None:
    p = pathlib.Path(path)
    t = p.read_text()
    for pat in pats:
        def sub(m):
            v = float(m.group(1))
            if v < AT:
                return m.group(0)
            nv = v + N
            txt = f"{nv:g}" if "." in m.group(1) else str(int(nv))
            return m.group(0).replace(m.group(1), txt, 1)
        t, n = re.subn(pat, sub, t)
        assert n, (path, pat)
    p.write_text(t)


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapAgri ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 374, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if r >= FLOOR else "."), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    plan = pathlib.Path("lib/game/anlatim_plani.dart")
    t = plan.read_text()
    i = t.index("  4: {")
    j = t.index("  },", i)
    blk = re.sub(r"WhisperPlace\.agac, (\d+)\)",
                 lambda m: f"WhisperPlace.agac, {int(m.group(1)) + (N if int(m.group(1)) >= AT else 0)})",
                 t[i:j])
    plan.write_text(t[:i] + blk + t[j:])

    shift_numbers("test/physics_test.dart",
                  [r"place\(game, 4, (\d+), 14\)", r"jumpFrom: (333\.6)",
                   r"goal: (343)\)"])

    for r in range(ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
