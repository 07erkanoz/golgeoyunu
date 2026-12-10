#!/usr/bin/env python3
"""Ergenekon'a üç kesit ekler (bir kez çalışır): Akan Demir'den sonra,
Sisli Çayır'ın Umay ağacından (146) önce.

1. Kızgın Merdiven: diken çukurunun üstünde yükselen taş sütunlar,
   aralarında akkor demir kanalları (`u`): sırayla soğuyup köprü olur,
   dalga gibi bir ritimle yukarı çıkılır.
2. Kurt İzi: ikinci sisli tarla (bölüm tanımında mists); çukurlar farklı
   aralıklarla, yalnız Gökbörü'nün izleri (pawTrails) güvenli karelerde.
3. Demir Dağın Yamacı: zincirler (`|`), çöken taşlar (`O`) ve yarasa
   yuvalarıyla (`b`) tırmanış.

Sonraki sütunlar kaydırılır: harita, bölüm tanımındaki her sütun (gölge
taşı ve eşiği, körükler, sis, izler, Asena, iç mekân, Nevruz, Gökbörü),
fısıltı planı, denetimdeki gölge taşı ve eşiği, testlerdeki sabitler.
Bölge adları ve fısıltılar ayrıca eklenir.
Kullanım: python3 tools/ergenekon_uzatma.py
"""
import pathlib
import re

AT = 143
N = 200
ROWS = 44
FLOOR = 35  # ilk katı satır; yürünen satır 34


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

    # ---------------------------------------------- 1 · Kızgın Merdiven
    put(1, 34, "K"); put(2, 34, "p"); put(4, 34, "9"); put(6, 34, "F")
    fill(10, FLOOR, 52, 40, ".")
    fill(10, 41, 52, 41, "^")
    # Kanal, sütun, kanal, sütun... her basamak iki satır yukarı.
    fill(10, 35, 15, 35, "u")
    fill(16, 33, 17, 41)
    fill(18, 33, 23, 33, "u")
    fill(24, 31, 25, 41)
    fill(26, 31, 31, 31, "u")
    fill(32, 29, 33, 41)
    fill(34, 29, 40, 29, "u")
    fill(41, 29, 43, 41)
    put(42, 28, "F")
    # İniş: sütundan zemine kanal.
    fill(44, 31, 49, 31, "u")
    fill(50, 31, 52, 41)
    put(60, 34, "B")

    # ---------------------------------------------- 2 · Kurt İzi
    put(72, 34, "K"); put(73, 34, "p"); put(75, 34, "("); put(77, 34, "F")
    # Sisin altında dar diken çukurları (iki kare), arada tek kare.
    for c in (84, 89, 93, 98, 102, 107, 112, 116, 121, 125, 130):
        fill(c, FLOOR, c + 1, 40, ".")
        fill(c, 41, c + 1, 41, "^")
    put(136, 34, "B")

    # ---------------------------------------------- 3 · Demir Dağın Yamacı
    put(142, 34, "K"); put(143, 34, "p"); put(145, 34, ")")
    fill(150, 30, 155, 34)
    fill(149, 29, 149, 34, "|")
    fill(155, 25, 155, 29, "|")    # ikinci taşın yüzünde zincir
    fill(156, 26, 161, 34)
    put(158, 25, "b")
    fill(162, 23, 162, 34, "|")    # sağ yüzde zincir (öbür yandan iniş)
    for c, r in [(165, 24), (168, 23), (171, 22), (174, 23)]:
        put(c, r, "O")
    fill(177, 21, 183, 34)
    put(180, 20, "F")
    put(182, 20, "b")
    fill(184, 20, 184, 34, "|")
    put(192, 34, "B")
    return g


# Sisli tarla ve izler (göreli sütun).
MIST = (80, 26, 134, 37)
PAWS = (80, 134, 34)


def shift(v: int) -> int:
    return v + N if v >= AT else v


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapErgenekon ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 332, (len(rows), len(rows[0]))
    for r in range(ROWS):
        assert rows[r][AT] == ("#" if r >= FLOOR else "."), (r, rows[r][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    # Bölüm tanımı: sütunlar kayar; yeni sis ve izler eklenir.
    lv = pathlib.Path("lib/game/levels.dart")
    t = lv.read_text()
    i = t.index("title: 'XVII · ERGENEKON'")
    j = t.index("map: kMapErgenekon,", i)
    blk = t[i:j]

    def rep(old, new_):
        nonlocal blk
        assert blk.count(old) == 1, old
        blk = blk.replace(old, new_)

    rep("gokboruWatch: [(316, 5)],", f"gokboruWatch: [({shift(316)}, 5)],")
    m0, r0, m1, r1 = MIST
    rep("pawTrails: [(152, 213, 34)],",
        f"pawTrails: [({AT + PAWS[0]}, {AT + PAWS[1]}, {PAWS[2]}), ({shift(152)}, {shift(213)}, 34)],")
    rep("mists: [(152, 26, 213, 37)],",
        f"mists: [({AT + m0}, {r0}, {AT + m1}, {r1}), ({shift(152)}, 26, {shift(213)}, 37)],")
    rep("cameos: [('asena', 227, 34)],", f"cameos: [('asena', {shift(227)}, 34)],")
    rep("shadowStones: [(225, 34)],", f"shadowStones: [({shift(225)}, 34)],")
    rep("shadowPlates: [(216, 34)],", f"shadowPlates: [({shift(216)}, 34)],")
    rep("nevruz: (316, 6),", f"nevruz: ({shift(316)}, 6),")
    rep("interiors: [(287, 0, 310, 34)],", f"interiors: [({shift(287)}, 0, {shift(310)}, 34)],")
    k = blk.index("    bellows: [")
    e = blk.index("    ],", k)
    blk = blk[:k] + re.sub(r"\((\d+), (\d+), (\d+)\)",
                           lambda m: f"({shift(int(m.group(1)))}, {m.group(2)}, {m.group(3)})",
                           blk[k:e]) + blk[e:]
    lv.write_text(t[:i] + blk + t[j:])

    plan = pathlib.Path("lib/game/anlatim_plani.dart")
    t = plan.read_text()
    i = t.index("  15: {")
    j = t.index("  },", i)
    plan.write_text(t[:i] + re.sub(r"WhisperPlace\.agac, (\d+)\)",
                                   lambda m: f"WhisperPlace.agac, {shift(int(m.group(1)))})",
                                   t[i:j]) + t[j:])

    au = pathlib.Path("tools/audit.py")
    t = au.read_text()
    for old, new_ in [("'kMapErgenekon': [(225, 34)],", f"'kMapErgenekon': [({shift(225)}, 34)],"),
                      ("SHADOW_PLATES = {'kMapErgenekon': [(216, 34)]}",
                       f"SHADOW_PLATES = {{'kMapErgenekon': [({shift(216)}, 34)]}}")]:
        assert t.count(old) == 1, old
        t = t.replace(old, new_)
    au.write_text(t)

    # Testlerdeki sütunlar (143-331 arası sayılar bu dosyada hep sütun).
    tf = pathlib.Path("test/ergenekon_map_test.dart")
    t = tf.read_text()

    def num(m):
        v = float(m.group(1))
        if not (AT <= v <= 331):
            return m.group(0)
        nv = v + N
        return f"{nv:g}" if "." in m.group(1) else str(int(nv))
    tf.write_text(re.sub(r"(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])", num, t))

    for r in range(18, ROWS):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
