#!/usr/bin/env python3
"""Nemrut'a üç kesit ekler (bir kez çalışır): Kartalın Gözü'nden sonra,
Tümülüs'ten önce.

1. Vasiyet Duvarı: Antiochos'un vasiyetini kazıttığı duvar. Zincirlerle
   iki kat tırmanılır, tepedeki kol (`L`) duvarın ardındaki kapıyı açar.
   Soldaki Gözcü duvarın yüzünü tarar (zincirde oyalanan görülür);
   depremde tepeye gevşek taşlar (`%`) düşer.
2. Aslanlar Yolu: iki Kandilci devriye gezer, düşmüş dev başların
   gölgesinde (`;` `I`) saklanılır. Kol yüksek taşın üstünde: sandık
   (`C`) basamak olur (yerden çıkılmaz).
3. Fırtına Sırtı: karşıdan esen fırtınada dikenli yarıklar; çıkıntılardan
   sarkan iplerle (`S`) sallanarak geçilir.

Sonraki sütunlar kaydırılır: harita, fısıltı planındaki ağaç sütunları,
bölüm tanımındaki sürpriz ve testlerdeki sabit konumlar. Bölge adları ve
fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/nemrut_uzatma.py
"""
import pathlib
import re

AT = 199
N = 240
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

    def gate(c):
        fill(c, 2, c, 13)
        fill(c, 14, c, 19, "H")

    def pit(c0, c1):
        fill(c0, FLOOR, c1, ROWS - 1, ".")
        fill(c0, ROWS - 1, c1, ROWS - 1, "^")

    # ---------------------------------------------- 1 · Vasiyet Duvarı
    # Umay ağacı yok: Kartalın Gözü'nün ağacı (195) hemen solda.
    put(3, 19, "p"); put(5, 19, "9"); put(7, 19, "B")
    # Gözcü duvarın önündeki direkte, duvarın yüzüne bakar.
    fill(6, 9, 9, 9); put(7, 8, "g")
    put(10, 19, "F")
    # Alt kat ve zinciri.
    fill(14, 13, 38, 19)
    fill(13, 12, 13, 19, "|")
    # Üst kat ve zinciri.
    fill(23, 7, 38, 12)
    fill(22, 6, 22, 12, "|")
    put(17, 12, "F")
    # Tepede kol; depremde düşen gevşek taşlar.
    put(34, 6, "L"); put(27, 6, "B")
    put(26, 2, "%"); put(31, 1, "%"); put(36, 2, "%")
    # Duvarın ardı: iniş ve kapı. Sağ yüzde zincir: kol çekilmeden inen
    # geri tırmanır (duvarla kapı arasında sıkışmasın).
    fill(39, 6, 39, 19, "|")
    gate(46)
    put(50, 19, "F"); put(56, 19, "B")

    # ---------------------------------------------- 2 · Aslanlar Yolu
    put(66, 19, "K"); put(67, 19, "p"); put(69, 19, "("); put(71, 19, "F")
    put(72, 19, "F"); put(74, 19, "B")
    for c in (82, 96, 110):
        put(c, 19, ";"); put(c + 1, 19, "I")
    put(90, 19, "G"); put(104, 19, "G")
    put(78, 19, ",")
    # Sandık ve yüksek taşın üstündeki kol.
    put(118, 19, "C")
    fill(126, 16, 132, 19)
    put(130, 15, "L")
    # Taşın sağ yüzünde zincir: kol çekilmeden inen geri tırmanır.
    fill(133, 15, 133, 19, "|")
    gate(140)
    put(146, 19, "B")

    # ---------------------------------------------- 3 · Fırtına Sırtı
    put(154, 19, "K"); put(155, 19, "p"); put(157, 19, ")"); put(159, 19, "F")
    # Yarıklar; her birinin üstünde ipin bağlandığı çıkıntı.
    gaps = [(166, 173, [169]), (181, 189, [185]), (197, 207, [200, 204]),
            (215, 223, [219])]
    for a, b, ropes in gaps:
        pit(a, b)
        fill(a, 7, b, 8)
        for c in ropes:
            fill(c, 9, c, 18, "S")
    put(177, 19, "F"); put(193, 19, "B"); put(211, 19, "K")
    put(213, 19, "F")
    put(230, 19, "B")
    return g


def shift_numbers(path: str, pats: list[str]) -> None:
    """Testlerdeki AT'den sonraki sabit sütunları N kaydırır."""
    p = pathlib.Path(path)
    t = p.read_text()
    for pat in pats:
        def sub(m):
            v = int(m.group(1))
            if v < AT:
                return m.group(0)
            return m.group(0).replace(m.group(1), str(v + N), 1)
        t, n = re.subn(pat, sub, t)
        assert n, (path, pat)
    p.write_text(t)


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapNemrut ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 390, (len(rows), len(rows[0]))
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
    i = t.index("  6: {")
    j = t.index("  },", i)
    blk = re.sub(r"WhisperPlace\.agac, (\d+)\)",
                 lambda m: f"WhisperPlace.agac, {int(m.group(1)) + (N if int(m.group(1)) >= AT else 0)})",
                 t[i:j])
    plan.write_text(t[:i] + blk + t[j:])

    shift_numbers("test/nemrut_yamac_test.dart",
                  [r"r\.x > (\d+) \* kTile", r"r\.x < (\d+) \* kTile",
                   r"Vector2\((\d+) \* kTile, 19"])

    for r in range(ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
