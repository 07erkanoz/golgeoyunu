#!/usr/bin/env python3
"""Kandilci'nin yüzeyini oyunun düz tonlu dilinde yeniden çizer.

Dış biçim eski çizimin saydamlığından gelir (aynı boy, aynı duruş, aynı
eklem yerleri); içi temiz biçimlerle doldurulur: koyu is kahvesi pelerin,
kapüşonun karanlığı, omuz katı, yen, uzun kumaş kıvrımları, deri çizme.
Fenere bakan önde soğuk, arkada ılık ince bir kenar ışığı durur.

  python3 tools/kandilci_duzle.py <eski çizimlerin klasörü> <hedef klasör>
"""
import pathlib
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

K = 4  # büyütülmüş çizilir, sonra küçültülür
SOGUK = (122, 214, 198)
ILIK = (190, 122, 74)


def egri(pts, n=24):
    """Noktalardan geçen yumuşak eğri (Catmull-Rom)."""
    p = [pts[0], *pts, pts[-1]]
    out = []
    for i in range(1, len(p) - 2):
        a, b, c, d = (np.array(p[j], float) for j in range(i - 1, i + 3))
        for k in range(n):
            t = k / n
            out.append(tuple(0.5 * ((2 * b) + (c - a) * t
                       + (2 * a - 5 * b + 4 * c - d) * t * t
                       + (3 * b - a - 3 * c + d) * t ** 3)))
    out.append(tuple(map(float, pts[-1])))
    return out


class Tuval:
    def __init__(self, yol):
        im = Image.open(yol).convert("RGBA")
        self.boy = im.size
        a = im.getchannel("A").resize((im.width * K, im.height * K), Image.LANCZOS)
        # Kenardaki kumaş tüyleri silinir, biçim yumuşar.
        a = a.filter(ImageFilter.GaussianBlur(5))
        v = np.asarray(a, float) / 255
        self.alfa = np.clip((v - 0.5) * 7 + 0.5, 0, 1)
        self.im = Image.new("RGB", a.size, (0, 0, 0))

    def gecis(self, ust, alt, maske=None, yan=0.0):
        h, w = self.alfa.shape
        y, x = np.mgrid[0:h, 0:w]
        t = np.clip(y / h * (1 - yan) + (1 - x / w) * yan, 0, 1)[..., None]
        g = np.array(ust, float) * (1 - t) + np.array(alt, float) * t
        g = Image.fromarray(np.uint8(g), "RGB")
        self.im.paste(g, (0, 0), maske)

    def maske(self, pts, yum=1.2, duz=False):
        m = Image.new("L", self.im.size, 0)
        q = pts if duz else egri(pts + [pts[0]])
        ImageDraw.Draw(m).polygon([(x * K, y * K) for x, y in q], fill=255)
        return m.filter(ImageFilter.GaussianBlur(yum))

    def bicim(self, pts, renk, alfa=1.0, yum=1.2):
        m = self.maske(pts, yum)
        if alfa < 1:
            m = m.point(lambda v: int(v * alfa))
        self.im.paste(Image.new("RGB", self.im.size, renk), (0, 0), m)

    def cizgi(self, pts, renk, w0, w1=None, alfa=1.0):
        """Ucu incelen çizgi."""
        w1 = w0 if w1 is None else w1
        q = egri(pts)
        m = Image.new("L", self.im.size, 0)
        d = ImageDraw.Draw(m)
        for i, (x, y) in enumerate(q):
            r = (w0 + (w1 - w0) * i / (len(q) - 1)) * K / 2
            d.ellipse([x * K - r, y * K - r, x * K + r, y * K + r],
                      fill=int(255 * alfa))
        self.im.paste(Image.new("RGB", self.im.size, renk), (0, 0),
                      m.filter(ImageFilter.GaussianBlur(1)))

    def kenar(self, on=0.95, arka=0.5):
        a = self.alfa
        kay = lambda dx, dy: np.roll(np.roll(a, dy, 0), dx, 1)
        r = np.asarray(self.im, float)
        for (dx, dy), renk, g in (((9, 6), ILIK, arka), ((-9, 6), SOGUK, on)):
            m = np.clip(a - kay(dx, dy), 0, 1)[..., None] * g
            r = r * (1 - m) + np.array(renk, float) * m
        self.im = Image.fromarray(np.uint8(r), "RGB")

    def yaz(self, yol):
        o = self.im.convert("RGBA")
        o.putalpha(Image.fromarray(np.uint8(self.alfa * 255)))
        o.resize(self.boy, Image.LANCZOS).save(yol)


def govde(kay, hed):
    t = Tuval(kay)
    t.gecis((50, 37, 35), (26, 19, 19))
    # Pantolon ve çizmeler pelerinin altında, daha koyu.
    t.bicim([(0, 318), (90, 330), (215, 322), (240, 439), (0, 439)], (24, 18, 19))
    t.bicim([(26, 338), (72, 352), (66, 378), (22, 364)], (74, 50, 38))
    t.bicim([(0, 372), (40, 384), (78, 420), (80, 436), (0, 436)], (58, 40, 32))
    t.bicim([(118, 364), (174, 364), (172, 390), (120, 388)], (74, 50, 38))
    t.bicim([(114, 388), (172, 390), (208, 418), (208, 439), (112, 439)], (58, 40, 32))
    # Etek kıvrımları: gölgeler sonra ışıklar.
    golge, isik = (17, 12, 13), (78, 57, 51)
    for p in ([(96, 186), (76, 250), (34, 318)], [(120, 200), (108, 270), (92, 330)],
              [(142, 214), (148, 280), (142, 332)], [(74, 184), (48, 240), (14, 300)]):
        t.cizgi(p, golge, 5, 20, 0.8)
    for p in ([(108, 192), (92, 260), (64, 324)], [(131, 208), (128, 276), (118, 330)],
              [(158, 230), (172, 280), (178, 326)], [(84, 184), (62, 244), (26, 308)]):
        t.cizgi(p, isik, 2, 8, 0.55)
    # Omuz katı.
    t.bicim([(40, 176), (44, 140), (78, 116), (150, 116), (168, 134), (158, 158),
             (112, 172), (70, 196), (46, 194)], (62, 46, 42))
    t.cizgi([(42, 186), (72, 194), (112, 170), (160, 154)], golge, 5, 3, 0.9)
    t.cizgi([(56, 156), (92, 146), (136, 128)], golge, 3, 6, 0.6)
    t.cizgi([(50, 172), (90, 164), (140, 142)], isik, 2, 5, 0.6)
    # Kapüşon.
    t.bicim([(28, 28), (60, 18), (112, 6), (160, 18), (198, 44), (178, 58),
             (158, 84), (156, 112), (170, 126), (120, 132), (78, 122), (58, 92),
             (52, 54)], (58, 43, 40))
    t.bicim([(30, 28), (62, 30), (72, 70), (92, 118), (72, 116), (54, 84), (50, 50)],
            (32, 23, 23), 0.9)
    t.cizgi([(104, 16), (100, 60), (116, 116)], golge, 3, 9, 0.5)
    t.cizgi([(128, 14), (124, 60), (136, 112)], isik, 2, 7, 0.5)
    # Kapüşonun ağzı: içi karanlık, dudağı ışıklı.
    t.bicim([(199, 44), (180, 58), (162, 84), (158, 104), (170, 122), (186, 124),
             (199, 96)], (9, 7, 9))
    t.cizgi([(200, 42), (178, 56), (158, 84), (155, 106), (168, 126)],
            (128, 98, 84), 5, 4, 0.95)
    # Asa.
    t.bicim([(206, 60), (240, 0), (286, 0), (286, 44), (240, 60), (232, 439),
             (204, 439)], (92, 62, 42))
    t.cizgi([(223, 60), (216, 250), (210, 430)], (142, 100, 66), 4, 4, 0.8)
    # Yen ve eldivenli el.
    t.bicim([(120, 160), (150, 150), (196, 150), (210, 168), (204, 244), (178, 232),
             (150, 206), (128, 184)], (56, 41, 38))
    t.cizgi([(130, 188), (154, 212), (180, 234), (202, 246)], golge, 5, 5, 0.9)
    t.cizgi([(152, 164), (176, 192), (194, 226)], golge, 3, 8, 0.55)
    t.cizgi([(168, 158), (190, 182), (201, 214)], isik, 2, 6, 0.6)
    t.bicim([(196, 152), (206, 134), (226, 126), (241, 134), (240, 154), (226, 168),
             (206, 172)], (112, 78, 58))
    for y in (140, 149, 158):
        t.cizgi([(222, y), (240, y + 1)], (54, 36, 30), 2.4, 2.4, 0.9)
    t.kenar()
    t.yaz(hed)


def bacak(kay, hed, koyu):
    t = Tuval(kay)
    k = 0.72 if koyu else 1.0
    r = lambda *c: tuple(int(v * k) for v in c)
    t.gecis(r(48, 36, 35), r(26, 19, 20), yan=0.35)
    for p in ([(20, 60), (60, 96), (110, 100)], [(16, 150), (56, 180), (100, 176)],
              [(10, 226), (50, 262), (92, 262)]):
        t.cizgi(p, r(20, 14, 15), 4, 16, 0.6)
    for p in ([(28, 44), (70, 76), (116, 80)], [(20, 132), (62, 160), (104, 156)]):
        t.cizgi(p, r(84, 63, 57), 2, 9, 0.5)
    t.bicim([(-6, 352), (90, 352), (130, 396), (214, 420), (224, 474), (-6, 480)],
            r(82, 56, 42))
    t.bicim([(-4, 440), (216, 440), (222, 480), (-4, 480)], r(34, 23, 20))
    t.cizgi([(94, 372), (134, 406), (196, 424)], r(136, 96, 70), 5, 7, 0.8)
    t.bicim([(-4, 304), (106, 304), (104, 356), (-4, 352)], r(104, 72, 52))
    t.cizgi([(0, 350), (52, 356), (104, 352)], r(30, 20, 18), 6, 6, 0.9)
    t.kenar(0.0 if koyu else 0.7, 0.4)
    t.yaz(hed)


def fener(kay, hed):
    """Demir çerçeveli fener: düz cam, içinde soğuk alev."""
    t = Tuval(kay)
    demir, parlak = (44, 31, 26), (134, 94, 62)
    t.gecis((70, 48, 36), demir)
    cam = [(26, 184), (165, 184), (158, 340), (33, 340)]
    m = t.maske(cam, 1.2, duz=True)
    t.gecis((52, 118, 116), (150, 226, 214), m)
    # Alev.
    t.bicim([(95, 214), (118, 268), (124, 304), (96, 332), (68, 304), (73, 268)],
            (98, 224, 226))
    t.bicim([(96, 262), (110, 296), (108, 318), (95, 328), (82, 318), (82, 296)],
            (238, 255, 250))
    for x in (28, 163):
        t.cizgi([(x, 178), (x + (4 if x < 90 else -4), 344)], demir, 11, 11)
    for x in (72, 119):
        t.cizgi([(x, 184), (x, 340)], demir, 4, 4, 0.7)
    t.cizgi([(6, 174), (95, 180), (185, 174)], demir, 15, 15)
    t.cizgi([(8, 168), (95, 174), (183, 168)], parlak, 4, 4, 0.9)
    t.cizgi([(14, 346), (95, 352), (177, 346)], demir, 15, 15)
    t.cizgi([(16, 340), (95, 346), (175, 340)], parlak, 4, 4, 0.9)
    t.cizgi([(38, 150), (58, 128), (84, 118)], parlak, 4, 6, 0.7)
    t.cizgi([(70, 24), (82, 12), (100, 10)], parlak, 5, 5, 0.7)
    t.kenar(0.25, 0.3)
    t.yaz(hed)


if __name__ == "__main__":
    kay, hed = map(pathlib.Path, sys.argv[1:3])
    govde(kay / "guard_body.png", hed / "guard_body.png")
    bacak(kay / "leg_near.png", hed / "leg_near.png", False)
    bacak(kay / "leg_far.png", hed / "leg_far.png", True)
    fener(kay / "lantern.png", hed / "lantern.png")
