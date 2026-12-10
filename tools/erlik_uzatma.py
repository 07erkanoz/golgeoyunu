#!/usr/bin/env python3
"""Erlik'in katına üç kesit ekler (bir kez çalışır): Kıl Köprü'den sonra,
Çalkuyruk Kuyusu'ndan önce.

1. Ağu Irmağı: zehirli ırmağın üstünde ışık (`l`) ve gölge (`n`)
   tahtaları sık sık değişir; kavanozu açıp örterek geçilir. Tepede açık
   kavanoza gelen Körmösler (`b`), ortada dinlenme kayası.
2. Kara Zindan: iki kut kafesi (`a`) yüksekte. Birine yalnız ışıkta
   beliren tahta basamaklarla, öbürüne zincirle çıkılır; her kafes
   sıradaki kapıyı açar.
3. Ölüler Köprüsü: ölülerin ırmağının üstünde üç kıl köprü (bölüm
   tanımında hairBridges); koşanın altında sallanır, Körmösler tepede.

Sonraki sütunlar kaydırılır: harita ve fısıltı planındaki ağaç sütunları.
Kıl köprüler, bölge adları ve fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/erlik_uzatma.py
"""
import pathlib
import re

AT = 297
N = 240
ROWS = 48
CEIL = 20   # mağaranın tavanı (bu satırdan aşağısı boş)
FLOOR = 31  # ilk katı satır; yürünen satır 30


def build() -> list[list[str]]:
    g = [["#"] * N for _ in range(ROWS)]
    for r in range(CEIL, FLOOR):
        for c in range(N):
            g[r][c] = "."

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    def river(c0, c1, spikes=False):
        """Ağu ırmağı: yarık, dipte zehirli su."""
        fill(c0, FLOOR, c1, 38, ".")
        fill(c0, 39, c1, 41, "w")

    def gate(c):
        fill(c, CEIL, c, 24)
        fill(c, 25, c, 30, "H")

    # ---------------------------------------------- 1 · Ağu Irmağı
    # Umay ağacı yok: Kıl Köprü'nün ağacı (293) hemen solda.
    put(3, 30, "p"); put(5, 30, "("); put(7, 30, "B")
    put(9, 30, "F")
    river(12, 34)
    for c0, ch in [(12, "l"), (15, "n"), (18, "l"), (20, "n"), (23, "l"),
                   (26, "n"), (28, "l"), (30, "n"), (32, "l")]:
        w = {12: 3, 15: 3, 18: 2, 20: 3, 23: 3, 26: 2, 28: 2, 30: 2, 32: 3}[c0]
        fill(c0, FLOOR, c0 + w - 1, FLOOR, ch)
    # Dinlenme kayası.
    fill(35, FLOOR, 37, 41)
    put(36, 30, "F")
    river(38, 58)
    for c0, w, ch in [(38, 2, "n"), (40, 2, "l"), (42, 2, "n"), (44, 3, "l"),
                      (47, 2, "n"), (49, 2, "l"), (51, 3, "n"), (54, 2, "l"),
                      (56, 3, "n")]:
        fill(c0, FLOOR, c0 + w - 1, FLOOR, ch)
    put(24, 24, "b"); put(47, 24, "b")
    put(64, 30, "B")

    # ---------------------------------------------- 2 · Kara Zindan
    put(76, 30, "K"); put(77, 30, "p"); put(79, 30, ")"); put(81, 30, "F")
    # Birinci kafes: ışıkta beliren tahta basamaklar.
    fill(90, 29, 91, 29, "l")
    fill(93, 27, 95, 27, "l")
    fill(97, 25, 104, 25)
    put(101, 24, "a")
    put(108, 25, "b")
    gate(118)
    put(122, 30, "F")
    # İkinci kafes: zincirle çıkılan raf.
    fill(137, 24, 137, 30, "|")
    fill(138, 25, 143, 25)
    put(141, 24, "a")
    put(130, 24, "b")
    gate(150)
    put(154, 30, "B")

    # ---------------------------------------------- 3 · Ölüler Köprüsü
    put(160, 30, "K"); put(161, 30, "p"); put(163, 30, "["); put(164, 30, "F")
    for a, b in BRIDGES:
        river(a, b)
    # Köprüler arasında dinlenme kayaları.
    put(190, 24, "b"); put(212, 24, "b")
    put(230, 30, "F"); put(234, 30, "B")
    return g


# Kıl köprüler (göreli sütunlar): arada iki karelik dinlenme kayaları.
BRIDGES = [(168, 181), (184, 198), (201, 216)]


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapErlik ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 350, (len(rows), len(rows[0]))
    for r in range(ROWS):
        want = "." if CEIL <= r < FLOOR else "#"
        assert rows[r][AT] == want, (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    lv = pathlib.Path("lib/game/levels.dart")
    t = lv.read_text()
    old = "hairBridges: [(257, 271, 31), (274, 288, 31)],"
    assert old in t
    more = ", ".join(f"({AT + a}, {AT + b}, {FLOOR})" for a, b in BRIDGES)
    lv.write_text(t.replace(old, f"hairBridges: [(257, 271, 31), (274, 288, 31), {more}],"))

    plan = pathlib.Path("lib/game/anlatim_plani.dart")
    t = plan.read_text()
    i = t.index("  14: {")
    j = t.index("  },", i)
    blk = re.sub(r"WhisperPlace\.agac, (\d+)\)",
                 lambda m: f"WhisperPlace.agac, {int(m.group(1)) + (N if int(m.group(1)) >= AT else 0)})",
                 t[i:j])
    plan.write_text(t[:i] + blk + t[j:])

    for r in range(CEIL - 1, 42):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
