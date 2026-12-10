#!/usr/bin/env python3
"""Göğün Katları'na üç yeni kat ekler (bir kez çalışır): Kuş Yolu'nun ışık
nehrinin indiği yerden (385), çıkış platformundan önce. Her kat bir
öncekinden aydınlık: ay gecesi, yıldız gecesi, gün doğumu.

1. Davul Katı: Kam'ın davul vuruşuyla sırayla beliren bulutlarda (`u`,
   dört sütunluk takımlar) ritimle sekilir; sonra yükselen bir ışık
   nehrine binilir, tepede yine davul bulutları.
2. Çolpan Katı: ters yönlere dönen yıldız çarklarından atlaya atlaya
   yüksek adaya çıkılır, öbür çift aşağıdaki adaya indirir; oradan ışık
   nehri bir tepe çizip Yel Ana'nın adasına akar.
3. Yel Ana'nın Soluğu: rüzgâr akımıyla (`r`) yükselip arkadan esen
   soluğa kapılarak ateşböceği izi boyunca uzun süzülüş; sonda iki yol:
   önden esen soluğa karşı uçmak ya da altından davul bulutlarıyla inmek.

Bölüm tanımına çarklar, yel alanları, ışık nehirleri ve gökler eklenir;
çıkış kayar. Bölge adları ve fısıltılar levels.dart'a ayrıca eklenir.
Kullanım: python3 tools/gok_uzatma.py
"""
import pathlib
import re

AT = 385
N = 240
ROWS = 48

# Yıldız çarkları (göreli sütun, satır, yarıçap, yıldız, tur sn, tür).
WHEELS = [(96, 19, 3.5, 3, 8, 0), (103, 14, 3.5, 3, -8, 0),
          (119, 14, 3.5, 3, 8, 0), (126, 18, 3.5, 3, -8, 0)]
# Yel alanları (sol, üst, sağ, alt, yön).
YEL = [(175, 3, 200, 11, 1), (208, 2, 228, 10, -1)]
# Işık nehirleri (göreli hücre noktaları; akış ilk noktadan sona).
STREAMS = [
    [(42, 23), (48, 19), (54, 15), (60, 12), (66, 10)],
    [(141, 21), (146, 17), (152, 15), (158, 17), (163, 20)],
]
# Gökler (göreli sütun, tür): yıldız gecesi, yel sabahı, gün.
SKIES = [(86, 1), (164, 3)]


def build() -> list[list[str]]:
    g = [["."] * N for _ in range(ROWS)]

    def fill(c0, r0, c1, r1, ch="#"):
        for r in range(r0, r1 + 1):
            for c in range(c0, c1 + 1):
                g[r][c] = ch

    def put(c, r, ch):
        assert g[r][c] == ".", (c, r, g[r][c], ch)
        g[r][c] = ch

    def cloud(j, r):
        """Davul bulutu: dört sütunluk takımın ilk üç sütunu."""
        assert (AT + j) % 4 == 0, j
        fill(j, r, j + 2, r, "u")

    # ---------------------------------------------- 1 · Davul Katı
    fill(0, 24, 9, 25)
    put(3, 23, "K"); put(4, 23, "p"); put(6, 23, "["); put(8, 23, "F")
    for j, r in [(11, 24), (15, 24), (19, 23), (23, 22), (27, 22), (31, 23)]:
        cloud(j, r)
    put(24, 20, "F")
    fill(35, 24, 41, 25)
    put(38, 23, "F"); put(40, 23, "B")
    # Nehrin ucunda sabit bir taş (bulut sönükken boşluğa düşülmesin),
    # ardından yine davul bulutları.
    fill(66, 11, 69, 12)
    for j, r in [(71, 11), (75, 10), (79, 11)]:
        cloud(j, r)
    put(76, 8, "F")

    # ---------------------------------------------- 2 · Çolpan Katı
    fill(86, 23, 92, 24)
    put(88, 22, "K"); put(89, 22, "p"); put(91, 22, "]")
    # İlk iki çark yukarı, yüksek adaya; son iki çark aşağı, alçak adaya.
    fill(108, 11, 115, 12)
    put(111, 10, "F"); put(113, 10, "B")
    fill(131, 22, 140, 23)
    put(134, 21, "F"); put(137, 21, "B")

    # ---------------------------------------------- 3 · Yel Ana'nın Soluğu
    fill(164, 21, 170, 22)
    put(166, 20, "K"); put(167, 20, "p"); put(169, 20, "{")
    # Rüzgâr akımı: süzülen yükselir, arkadan esen soluğa varır.
    fill(173, 5, 174, 20, "r")
    for c in (180, 185, 190, 195):
        put(c, 7, "F")
    # Uzun ada: soluktan inen nereye konarsa konsun tutar.
    fill(195, 13, 220, 14)
    put(203, 12, "B"); put(212, 12, "F")
    # Adanın ucundan davul bulutlarıyla çıkışa iniş (önden esen soluk
    # yukarıda kalır).
    for j, r in [(223, 16), (227, 19)]:
        cloud(j, r)
    fill(231, 24, N - 1, 25)
    put(234, 23, "F"); put(237, 23, "B")
    return g


def main() -> None:
    maps = pathlib.Path("lib/game/maps.dart")
    s = maps.read_text()
    a = s.index("const kMapGok ")
    b = s.index("];", a)
    rows = [r.replace("\\$", "$") for r in re.findall(r"'([^']*)'", s[a:b])]
    assert len(rows) == ROWS and len(rows[0]) == 404, (len(rows), len(rows[0]))
    # Ekleme yeri çıkış platformunun ilk sütunu.
    assert rows[24][AT] == "#" and rows[23][AT] == ".", (rows[23][AT], rows[24][AT])
    g = build()
    new = [rows[r][:AT] + "".join(g[r]) + rows[r][AT:] for r in range(ROWS)]
    head = s[a:s.index("[", a) + 1]
    s = s[:a] + head + "\n" + "".join(
        f"  '{r.replace('$', chr(92) + '$')}',\n" for r in new) + s[b:]
    maps.write_text(s)

    lv = pathlib.Path("lib/game/levels.dart")
    t = lv.read_text()
    i = t.index("title: 'XVIII · GÖĞÜN KATLARI'")
    j = t.index("map: kMapGok,", i)
    blk = t[i:j]

    def rep(old, new):
        nonlocal blk
        assert blk.count(old) == 1, old
        blk = blk.replace(old, new)

    rep("skies: [(0, 0), (121, 1), (198, 2), (290, 1)],",
        "skies: [(0, 0), (121, 1), (198, 2), (290, 1), "
        + ", ".join(f"({AT + c}, {k})" for c, k in SKIES) + "],")
    rep("      [(362, 11), (367, 14), (373, 18), (379, 22), (384, 23)],\n    ],",
        "      [(362, 11), (367, 14), (373, 18), (379, 22), (384, 23)],\n"
        + "".join("      [" + ", ".join(f"({AT + c}, {r})" for c, r in pts) + "],\n"
                  for pts in STREAMS) + "    ],")
    rep("      (174, 9, 3, 2, 8, 1),\n    ],",
        "      (174, 9, 3, 2, 8, 1),\n"
        + "".join(f"      ({AT + c}, {r}, {rad}, {n}, {per}, {kind}),\n"
                  for c, r, rad, n, per, kind in WHEELS) + "    ],")
    rep("(244, 4, 272, 22, -1)],",
        "(244, 4, 272, 22, -1), "
        + ", ".join(f"({AT + c0}, {r0}, {AT + c1}, {r1}, {d})" for c0, r0, c1, r1, d in YEL) + "],")
    lv.write_text(t[:i] + blk + t[j:])

    audit = pathlib.Path("tools/audit.py")
    u = audit.read_text()
    old = "         + _stream([(362, 11), (367, 14), (373, 18), (379, 22), (384, 23)])\n"
    assert old in u
    extra = "".join(
        "         + _stream([" + ", ".join(f"({AT + c}, {r})" for c, r in pts) + "])\n"
        for pts in STREAMS)
    audit.write_text(u.replace(old, old + "         # Göğün Katları uzatması: Davul ve Çolpan katlarının nehirleri.\n" + extra))

    for r in range(0, 30):
        print(f"{r:2d}", new[r][AT - 4:AT + N + 6])


if __name__ == "__main__":
    main()
